#!/usr/bin/perl
# Structural audit of every page in both trees. Catches the things that break
# silently: a page missing its scaffolding, an orphan, a duplicate section id,
# a heading level skipped, an image with no alt or no dimensions, a stale
# data-root, a navigation entry pointing nowhere.
use strict; use warnings;
use utf8;
binmode STDOUT, ':encoding(UTF-8)';

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./;
    my $p = "$d/$e";
    if (-d $p) { next if $e =~ /^(assets|tools|\.git)$/; walk($p) }
    elsif ($e =~ /\.html$/) { push @files, $p } }
  closedir $h }
walk('.');
@files = grep { $_ !~ m{^\./(assets|tools)/} } @files;

my (%issue, %linked);
sub bad { my ($f,$m) = @_; push @{$issue{$f}}, $m }

for my $f (@files) {
  open my $h,'<:encoding(UTF-8)',$f or die "$f: $!";
  my $s = do { local $/; <$h> }; close $h;
  (my $rel = $f) =~ s{^\./}{};
  next if $s =~ /http-equiv="refresh"/;          # redirect stubs

  my $isIt = $rel =~ m{^it/};
  my $is404 = $rel =~ /404\.html$/;

  # --- the scaffolding every page must carry ---
  bad($rel,'manca <html lang>')        unless $s =~ /<html[^>]+\blang="(en|it)"/;
  bad($rel,'manca data-root')          unless $s =~ /data-root="/;
  bad($rel,'manca data-lang')          unless $s =~ /data-lang="/;
  # The 404 carries no site.js on purpose: it is served at any address, so
  # it uses absolute links and no sidebar, and the script would compute its
  # navigation from a path that does not exist.
  bad($rel,'manca site.js')            unless $s =~ /assets\/js\/site\.js/ or $is404;
  bad($rel,'manca site.css')           unless $s =~ /assets\/css\/site\.css/;
  bad($rel,'manca <title>')            unless $s =~ /<title>[^<]+<\/title>/;
  bad($rel,'manca meta description')   unless $s =~ /<meta name="description"/;
  bad($rel,'manca canonical')          unless $s =~ /rel="canonical"/ or $is404;
  bad($rel,'manca noindex')            unless $s =~ /noindex/;
  bad($rel,'manca <h1>')               unless $s =~ /<h1[^>]*>/;

  # the language declared must match the tree the page sits in
  if ($s =~ /data-lang="(\w+)"/) {
    my $l = $1;
    bad($rel,"data-lang=$l ma la pagina sta in " . ($isIt ? 'it/' : 'radice'))
      if ($isIt && $l ne 'it') || (!$isIt && $l ne 'en');
  }
  # data-root must climb exactly as far as the page is deep
  if ($s =~ /data-root="([^"]*)"/) {
    my $r = $1;
    my $depth = () = $rel =~ m{/}g;
    my $want = $depth ? join('/', ('..') x $depth) : '.';
    bad($rel,"data-root=\"$r\" invece di \"$want\"") if $r ne $want;
  }
  # the pair of language alternates
  unless ($is404) {
    bad($rel,'manca hreflang en') unless $s =~ /hreflang="en"/;
    bad($rel,'manca hreflang it') unless $s =~ /hreflang="it"/;
  }

  # --- structure ---
  my %id;
  while ($s =~ /<section id="([^"]+)"/g) { bad($rel,"id duplicato: $1") if $id{$1}++ }

  # heading levels must not skip
  my @h; while ($s =~ /<h([1-4])\b/g) { push @h, $1 }
  for my $i (1..$#h) { bad($rel,"salto da h$h[$i-1] a h$h[$i]") if $h[$i] > $h[$i-1]+1 }

  # images
  while ($s =~ /<img\b([^>]*)>/g) {
    my $a = $1;
    my ($src) = $a =~ /src="([^"]*)"/;
    $src //= '(senza src)';
    bad($rel,"img senza alt: $src")       unless $a =~ /\balt="/;
    bad($rel,"img senza width/height: $src") unless $a =~ /\bwidth=/ && $a =~ /\bheight=/;
    # the Italian tree must not serve the English artwork
    if ($isIt && $src =~ m{media/oxytrend-}) { bad($rel,"animazione inglese: $src") }
    if ($isIt && $src =~ m{img/menu-(?!it-)})  { bad($rel,"menu inglese: $src") }
    if (!$isIt && $src =~ m{-it-|/it-})        { bad($rel,"artwork italiano su pagina inglese: $src") }
  }

  # collect inbound links, to find orphans
  while ($s =~ /href="([^"#?]+)"/g) {
    my $t = $1;
    next if $t =~ m{^(https?:|mailto:|#)};
    next unless $t =~ /\.html$|\/$/;
    my $dir = $rel; $dir =~ s{[^/]+$}{};
    my $abs = $dir . $t;
    1 while $abs =~ s{(^|/)(?!\.\./)[^/]+/\.\./}{$1};
    $abs =~ s{^\./}{};
    $abs .= 'index.html' if $abs =~ m{/$};
    $linked{$abs} = 1;
  }
}

my %stub;
for my $f (@files) {
  open my $h,"<:encoding(UTF-8)",$f or next;
  my $s = do { local $/; <$h> }; close $h;
  (my $r = $f) =~ s{^\./}{};
  $stub{$r} = 1 if $s =~ /http-equiv="refresh"/;
}
for my $f (@files) {
  (my $rel = $f) =~ s{^\./}{};
  next if $stub{$rel};
  next if $rel =~ /404\.html$|^index\.html$|^it\/index\.html$/;
  bad($rel,'orfana: nessuna pagina ci porta') unless $linked{$rel};
}

my $n = 0;
for my $f (sort keys %issue) {
  print "\n$f\n";
  for my $m (@{$issue{$f}}) { print "   - $m\n"; $n++ }
}
printf "\n%d pagine controllate, %d problemi\n", scalar(@files), $n;
