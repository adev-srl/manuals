#!/usr/bin/perl
# Finds text that is byte-identical in the English page and its Italian twin.
# The two trees have the same structure, so an identical block of prose means
# the Italian copy was never translated -- a far surer test than looking for
# English words, which trips over "range", "ppm" and the instrument's own
# vocabulary.
#
# Blocks that are genuinely the same in both languages (part numbers, menu
# codes, formulas, units) are skipped by the rules below.
use strict; use warnings;
use utf8;
binmode STDOUT, ':encoding(UTF-8)';

my @f;
sub w { my($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h){ next if $e=~/^\./; my $p="$d/$e";
    if(-d $p){ next if $e=~/^(assets|tools|\.git|it)$/; w($p) } elsif($e=~/\.html$/){ push @f,$p } } closedir $h }
w('.');

my $UNIT = qr{^(?:[\d\s.,:;%()\/+\u00b1\u00f7<>=-]|
                 ppm|mA|VDC|mbar|kPa|bar|µA|uA|ohm|Ω|°C|°F|nm|mm|NPT|AISI|IP\d+|
                 R\d\d|A\d{5}|HR|IR|O2|CO2|H2S|N2|ModBUS|ModBus|RS485|NAMUR|NE43|
                 ATEX|CESI|Ex|db|tb|IIC|IIIC|Gb|Db|OxyTrend|ADEV|PLC|DCS|HMI|
                 KOH|AutoRange|Custom|Off|On|ON|OFF|OK|Slave|Master|Gain|
                 [A-Z]{1,4}\d*|s|min|h|l\/min|V|W|k|M|&\w+;|\s)+$}x;

my ($pairs,$hits) = (0,0);
for my $p (@f) {
  (my $r = $p) =~ s{^\./}{};
  next if $r eq '404.html';
  my $q = "./it/$r";
  next unless -f $q;

  my @txt;
  for my $file ($p,$q) {
    open my $h,'<:encoding(UTF-8)',$file or die $!;
    my $s = do { local $/; <$h> }; close $h;
    $s =~ s{<script\b.*?</script>}{}gis;
    $s =~ s{<style\b.*?</style>}{}gis;
    my @b;
    # innermost block-level units, which is what a translator works on
    while ($s =~ m{<(p|li|h1|h2|h3|figcaption|summary|td|th|dt|dd)\b[^>]*>(.*?)</\1>}gs) {
      my $t = $2;
      next if $t =~ /<(p|li|h1|h2|h3|figcaption|summary|td|th|dt|dd)\b/;
      $t =~ s/\s+/ /g; $t =~ s/^ | $//g;
      push @b, $t if length $t;
    }
    # labelled divs carry text too
    while ($s =~ m{<div class="(?:tag|d|t|nm|lede|eyebrow|sub|n)"[^>]*>([^<]*)</div>}g) {
      my $t = $1; $t =~ s/\s+/ /g; $t =~ s/^ | $//g;
      push @b, $t if length $t;
    }
    push @txt, \@b;
  }
  $pairs++;
  next if @{$txt[0]} != @{$txt[1]};     # structure already checked elsewhere

  my @same;
  for my $i (0 .. $#{$txt[0]}) {
    my $e = $txt[0][$i];
    next unless $e eq $txt[1][$i];
    next if $e =~ $UNIT;                # the same in both languages by nature
    # a block that is nothing but code, or code plus punctuation, is the
    # same in both languages because it is what the instrument writes
    my $nocode = $e;
    $nocode =~ s{<code>.*?</code>}{}gs;
    $nocode =~ s{<kbd>.*?</kbd>}{}gs;
    $nocode =~ s/<[^>]+>//g;
    $nocode =~ s/&\w+;/ /g;
    next unless $nocode =~ /[A-Za-z]{3}/;
    next if $nocode =~ $UNIT;
    push @same, $e;
  }
  if (@same) {
    print "\nit/$r (" . scalar(@same) . ")\n";
    print "   - $_\n" for @same;
    $hits += @same;
  }
}
print "\n$pairs coppie, $hits blocchi identici\n";
