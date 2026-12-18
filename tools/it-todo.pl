#!/usr/bin/perl
# Lists the strings in the Italian tree that still read as English, so the
# translation has a work list and, afterwards, an audit.
#
# The test is a set of English function words with no Italian homograph:
# crude, but it catches whole sentences reliably and almost never fires on
# Italian. Each hit is printed with its inline markup intact, so it can be
# pasted straight into a replacement.
use strict; use warnings; use utf8;
binmode(STDOUT, ':encoding(UTF-8)');

my $EN = qr/(?<![\w’'])(the|and|of|is|are|that|with|which|you|your|for|from|this|these|what|when|press|does|will|been|only|each|into|then|they|there|where|how|its|has|have|but|not|all|any|one|two|three|four|five|first|second|next|same|other|than|also|just|still|would|should|cannot|never|always|something|anything|nothing|needs|read|set|shows|stays|keep|make|made|take|put|back|down|again|before|after|while|about|through|between|under|over|without|most|more|less|many|much|few|both|either|neither)(?![\w’'])/i;

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./; my $p="$d/$e";
    if (-d $p) { walk($p) } elsif ($e =~ /\.html$/) { push @files,$p } }
  closedir $h; }
my $arg = @ARGV ? $ARGV[0] : "it";
# accept a single file as well as a directory
if (-f $arg) { @files = ($arg) } else { walk($arg) }

my $total = 0;
for my $f (sort @files) {
  open my $fh,'<:encoding(UTF-8)',$f or next; local $/; my $h=<$fh>; close $fh;
  $h =~ s/<(script|style)\b.*?<\/\1>//gs;
  my (@hits, %seen);
  my $add = sub {
    my ($kind,$s) = @_;
    # what the instrument itself writes is not prose to translate
    my $t = $s; $t =~ s{<(code|kbd)>.*?</\1>}{}gs;
    return unless $t =~ $EN;
    $s =~ s/\s+/ /g; $s =~ s/^ | $//g;
    return if length($s) < 4 || $seen{$s}++;
    push @hits, "$kind $s";
  };

  while ($h =~ /(?:name|property)="(?:description|og:description|og:title)" content="([^"]*)"/g) { $add->('META ', $1) }
  while ($h =~ /\balt="([^"]*)"/g)   { $add->('ALT  ', $1) }
  while ($h =~ /\btitle="([^"]*)"/g) { $add->('TITLE', $1) }

  my $body = $h; $body =~ s/^.*?<body\b[^>]*>//s;
  # innermost block units first: no nested block tag inside the capture
  my $B = 'p|li|h1|h2|h3|h4|figcaption|summary|td|th|dt|dd';
  while ($body =~ m{<($B)\b[^>]*>((?:(?!<(?:$B)\b).)*?)</\1>}gs) {
    $add->('TEXT ', $2);
  }
  # standalone divs that carry a label, e.g. the note tags
  while ($body =~ m{<div class="(?:tag|n|d|t|eyebrow|nm|ds)"[^>]*>([^<]*)</div>}gs) {
    $add->('TEXT ', $1);
  }

  next unless @hits;
  $total += @hits;
  print "\n### $f (" . scalar(@hits) . ")\n";
  print "  $_\n" for @hits;
}
print "\n== $total strings still English ==\n";
