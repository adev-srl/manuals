#!/usr/bin/perl
# Resolves every relative src/href in every page against the file that
# holds it, and reports the ones that land on nothing. Needed because a
# wrong address on the live site answers 200 with the 404 page, so no
# check based on HTTP status can find a broken internal link.
use strict; use warnings;
use File::Basename; use File::Spec;

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./;
    my $p = "$d/$e";
    if (-d $p) { next if $e =~ /^(assets|tools|\.git)$/; walk($p) }
    elsif ($e =~ /\.html$/) { push @files, $p } }
  closedir $h; }
walk('.');

my ($n, $bad) = (0, 0);
for my $file (@files) {
  open my $fh,'<',$file or next; local $/; my $h=<$fh>; close $fh;
  my $dir = dirname($file);
  while ($h =~ /(?:src|href)="([^"]+)"/g) {
    my $u = $1;
    next if $u =~ m{^(https?:|//|mailto:|data:|#)};
    $u =~ s/#.*//; $u =~ s/\?.*//;
    next unless length $u;
    $n++;
    # An absolute path is resolved from the site root. Cloudflare serves
    # /foo as foo.html, so both spellings count as found.
    my $from = ($u =~ m{^/}) ? "." : $dir;
    my $rel  = ($u =~ m{^/}) ? substr($u, 1) : $u;
    my $target = ($rel =~ m{/$} || $rel eq "") ? File::Spec->catfile($from, $rel, "index.html")
                                                : File::Spec->catfile($from, $rel);
    unless (-e $target || -e "$target.html" || -e File::Spec->catfile($target, "index.html")) {
      $bad++;
      printf "  BROKEN  %-44s -> %s\n", $file, $u;
    }
  }
}
printf "\n  %d references checked, %d broken\n", $n, $bad;
exit($bad ? 1 : 0);
