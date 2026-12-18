#!/usr/bin/perl
# Builds the search index from the published HTML: one record per
# <section id>, plus one per page for the hero and one per FAQ entry.
#
# Run it twice, once per language:
#   perl tools/build-search-index.pl        -> assets/search-index.json
#   perl tools/build-search-index.pl it     -> assets/search-index-it.json
# Paths in each index are relative to that language root, so the same
# record shape serves both.
use strict; use warnings;

my $LANG = (@ARGV && $ARGV[0] eq "it") ? "it" : "";
my $ROOT = $LANG ? "./$LANG" : ".";
my $OUT  = $LANG ? "assets/search-index-$LANG.json" : "assets/search-index.json";

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./;
    my $p = "$d/$e";
    if (-d $p) { next if $e eq "assets" || $e eq "tools" || $e eq ".git";
                 next if !$LANG && $e eq "it";   # the Italian tree has its own index
                 walk($p) }
    elsif ($e =~ /\.html$/) { push @files, $p } }
  closedir $h; }
walk($ROOT);

sub strip {
  my ($s) = @_;
  $s =~ s/<script\b.*?<\/script>//gis;
  $s =~ s/<style\b.*?<\/style>//gis;
  # Captions are kept: on this site they carry real content, not just
  # a label (the fig. 3.12 caption explains the earthing, for instance).
  $s =~ s/<[^>]+>/ /gs;
  $s =~ s/&nbsp;/ /g; $s =~ s/&minus;/-/g; $s =~ s/&mdash;/-/g; $s =~ s/&rarr;/->/g;
  $s =~ s/&amp;/&/g; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&sub\d;//g;
  $s =~ s/&[a-z]+;/ /g;
  $s =~ s/\s+/ /g; $s =~ s/^\s+|\s+$//g;
  return $s;
}

my @recs;
for my $f (@files) {
  open my $fh,'<',$f or next; local $/; my $html=<$fh>; close $fh;
  next if $html =~ /meta http-equiv="refresh"/i;   # redirect stubs
  my $path = $f; $path =~ s|^\./||; $path =~ s|^$LANG/|| if $LANG;

  my ($title) = $html =~ m{<title>(.*?)</title>}s;
  $title = strip($title // $path);
  $title =~ s/\s*—\s*OxyTrend\s*—\s*ADEV\s*$//;
  $title =~ s/\s*—\s*ADEV\s*$//;

  my ($sect) = $html =~ m{<div class="eyebrow">(.*?)</div>}s;
  $sect = $sect ? strip($sect) : '';

  # hero record
  my ($h1)   = $html =~ m{<h1>(.*?)</h1>}s;
  my ($lede) = $html =~ m{<h1>.*?</h1>\s*<p>(.*?)</p>}s;
  if ($h1) {
    push @recs, { p=>$path, a=>'', t=>$title, s=>$sect, h=>strip($h1), x=>strip($lede//'') };
  }

  # one record per section
  while ($html =~ m{<section id="([^"]+)">(.*?)</section>}gs) {
    my ($id,$body) = ($1,$2);
    my ($h2) = $body =~ m{<h2>(.*?)</h2>}s;
    my $txt = strip($body);
    next if length($txt) < 40;
    $txt = substr($txt,0,2200);
    push @recs, { p=>$path, a=>$id, t=>$title, s=>$sect, h=>strip($h2//''), x=>$txt };
  }

  # FAQ question/answer pairs get their own records
  while ($html =~ m{<details class="qa"(?: id="([^"]*)")?><summary>(.*?)</summary>(.*?)</details>}gs) {
    my ($qid,$q,$a) = ($1,$2,$3);
    push @recs, { p=>$path, a=>($qid // ""), t=>$title, s=>"Common question", h=>strip($q), x=>substr(strip($a),0,1800) };
  }
}

sub esc { my $s=shift; $s =~ s/\\/\\\\/g; $s =~ s/"/\\"/g; $s =~ s/[\x00-\x1f]/ /g; return $s }
open my $o,">",$OUT or die $!;
print $o "[\n";
for my $i (0..$#recs) {
  my $r = $recs[$i];
  printf $o '{"p":"%s","a":"%s","t":"%s","s":"%s","h":"%s","x":"%s"}%s',
    esc($r->{p}), esc($r->{a}), esc($r->{t}), esc($r->{s}), esc($r->{h}), esc($r->{x}),
    ($i < $#recs ? ",\n" : "\n");
}
print $o "]\n";
close $o;
my $sz = -s "assets/search-index.json";
printf "%d records, %d KB\n", scalar(@recs), int($sz/1024);
