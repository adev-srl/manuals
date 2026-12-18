#!/usr/bin/perl
# Mirrors the English pages into /it/ with the shell already adapted, and
# cross-links the two languages. It only touches the scaffolding: the prose
# is translated by hand afterwards, page by page.
#
# Safe to re-run: a page that already exists under /it/ is left alone, so a
# translated page is never overwritten. Pass --force to rebuild one anyway.
use strict; use warnings;

my $force = grep { $_ eq '--force' } @ARGV;
my $SITE  = 'https://adev-manuals.pages.dev';

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./;
    my $p = "$d/$e";
    if (-d $p) { next if $e =~ /^(assets|tools|it)$/; walk($p) }
    elsif ($e =~ /\.html$/) { push @files, $p } }
  closedir $h; }
walk('.');

my ($made,$kept,$linked) = (0,0,0);
for my $f (@files) {
  my $path = $f; $path =~ s|^\./||;
  next if $path eq '404.html';
  open my $fh,'<',$f or next; local $/; my $h=<$fh>; close $fh;
  next if $h =~ /http-equiv="refresh"/i;

  my $url_en = $path; $url_en =~ s|index\.html$||; $url_en =~ s|\.html$||;
  my $href_en = "$SITE/$url_en";
  my $href_it = "$SITE/it/$url_en";

  # --- cross links on the English page -------------------------------
  my $before = $h;
  $h =~ s{\n<link rel="alternate"[^>]*>}{}g;
  $h =~ s{(<link rel="canonical"[^>]*>)}
         {$1\n<link rel="alternate" hreflang="en" href="$href_en">\n<link rel="alternate" hreflang="it" href="$href_it">\n<link rel="alternate" hreflang="x-default" href="$href_en">};
  $h =~ s{(<body [^>]*?)(\s+data-lang="[^"]*")?>}{$1 data-lang="en">};
  if ($h ne $before) {
    open my $o,'>',$f or next; print $o $h; close $o; $linked++;
  }

  # --- the Italian copy ----------------------------------------------
  my $dest = "it/$path";
  if (-e $dest && !$force) { $kept++; next }
  my $dir = $dest; $dir =~ s|/[^/]+$||;
  my @parts = split m{/}, $dir; my $acc = '';
  for my $p (@parts) { $acc = $acc ? "$acc/$p" : $p; mkdir $acc unless -d $acc }

  my $it = $h;
  # one level deeper, so data-root gains a ../
  $it =~ s{(<body [^>]*?)data-root="([^"]*)"}{
      my ($head,$r) = ($1,$2);
      my $nr = ($r eq '.' || $r eq '') ? '..' : "../$r";
      qq{$head data-root="$nr"}
  }e;
  $it =~ s{data-lang="en"}{data-lang="it"};
  $it =~ s{<html lang="en">}{<html lang="it">};
  $it =~ s{<link rel="canonical" href="[^"]*">}{<link rel="canonical" href="$href_it">};
  $it =~ s{<meta property="og:url" content="[^"]*">}{<meta property="og:url" content="$href_it">};
  # Only asset paths gain a level. Links between pages must NOT change:
  # source and target move into /it/ together, so their relationship is
  # unchanged, and bumping them would send every page one level too high.
  for my $a (qw(src href)) {
    # One pass, so a rewritten path is never rewritten again. Covers the
    # three forms these pages use: assets/, ./assets/ and ../../assets/
    $it =~ s{(\s$a=")(?:\./)?((?:\.\./)*)assets/}{$1../$2assets/}g;
  }
  open my $o,'>',$dest or next; print $o $it; close $o; $made++;
}
print "English pages cross-linked: $linked\n";
print "Italian pages created: $made, already present and left alone: $kept\n";
