#!/usr/bin/perl
# Points every page at adev-manuals.pages.dev: the og:image, and a
# canonical link that tells search engines which of the two addresses
# the site actually lives at.
use strict; use warnings;
my $SITE = 'https://adev-manuals.pages.dev';

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./;
    my $p = "$d/$e";
    if (-d $p) { next if $e eq 'assets' || $e eq 'tools' || $e eq '.git'; walk($p) }
    elsif ($e =~ /\.html$/) { push @files, $p } }
  closedir $h; }
walk('.');

my ($done,$skipped) = (0,0);
for my $f (@files) {
  open my $fh,'<',$f or next; local $/; my $h=<$fh>; close $fh;
  if ($h =~ /meta http-equiv="refresh"/i) { $skipped++; next }   # redirect stubs

  my $path = $f; $path =~ s|^\./||;
  my $url = $path;
  $url =~ s|index\.html$||;      # directory form
  $url =~ s|\.html$||;           # Cloudflare serves these without the suffix
  $url = "$SITE/$url";

  my $before = $h;
  $h =~ s{<meta property="og:image" content="https://adev-srl\.github\.io/manuals/assets/img/og-oxytrend\.jpg">}
         {<meta property="og:image" content="$SITE/assets/img/og-oxytrend.jpg">};
  $h =~ s{(<meta property="og:type")}{<link rel="canonical" href="$url">\n<meta property="og:url" content="$url">\n$1}
    unless $h =~ /rel="canonical"/;

  next if $h eq $before;
  open my $o,'>',$f or next; print $o $h; close $o;
  $done++;
}
print "$done pages updated, $skipped redirect stubs left alone\n";
