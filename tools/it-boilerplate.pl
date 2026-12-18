#!/usr/bin/perl
# Translates the recurring shell of the Italian pages: titles, breadcrumbs,
# headings that name a menu entry, the previous/next strip and the footer.
# Only the structural parts, so it can be re-run safely; the prose of each
# page is translated by hand.
#
# Menu names are the ones the instrument itself shows in Italian, taken
# from user manual mnOxyTrend rel. 2.4_it.
use strict; use warnings;
use utf8;
binmode(STDOUT, ':encoding(UTF-8)');

my %M = (
  # --- menu entries, exactly as the instrument writes them --------------
  'Zero Calibration'        => 'Calibrazione Zero',
  'Span Calibration'        => 'Calibrazione Span',
  'Sensor Life'             => 'Vita Sensore',
  'Frozen Output in CAL'    => 'Uscita Bloccata in CAL',
  'Display Mode'            => 'Modo Display',
  'O2 Range Display'        => 'Visualizzazione Range O2',
  'Temp. Meas. Unit'        => 'Unità Misura Temperatura',
  'Adjust Contrast'         => 'Regola Contrasto',
  'mA Output Range'         => 'Range Uscita mA',
  'mA Output Error'         => 'Errore Uscita mA',
  'Custom Range'            => 'Range Personalizzato',
  'Manual Output'           => 'Uscita Manuale',
  'Automatic Output'        => 'Uscita Automatica',
  'Alarms'                  => 'Allarmi',
  'Language'                => 'Lingua',
  'Damping'                 => 'Smorzamento',
  'Diagnostic'              => 'Diagnostica',
  'Sensor Type'             => 'Tipo Sensore',
  'Force Output'            => 'Forza Uscita',
  'Load Factory Defaults'   => 'Carica Impostazioni di Fabbrica',
  'HW Info'                 => 'Info Hardware',
  'Calibration'             => 'Calibrazione',
  'mA Output'               => 'Uscita mA',
  'Settings'                => 'Impostazioni',
  # --- reference pages, our own names ----------------------------------
  'Getting into the menu'   => 'Accedere ai menu',
  'Electrical connections'  => 'Collegamenti elettrici',
  'Wiring diagrams'         => 'Schemi di collegamento',
  'Gas connections and flow'=> 'Collegamenti gas e portata',
  'Relay outputs'           => 'Uscite relè',
  'Digital inputs'          => 'Ingressi digitali',
  'Sensor cells'            => 'Celle di misura',
  'ModBus register map'     => 'Mappa registri ModBus',
  'Common questions'        => 'Domande frequenti',
  'Reference'               => 'Riferimento',
  'Products'                => 'Manuali ADEV',
  'ADEV instruction manuals'=> 'Manuali di istruzioni ADEV',
  # --- recurring headings ----------------------------------------------
  'Watch it first'              => 'Guarda prima il video',
  'Related'                     => 'Collegamenti',
  'What you see on the instrument' => 'Cosa vedi sullo strumento',
  'Menu entries'                => 'Voci di menu',
  'Previous'                    => 'Precedente',
  'Next'                        => 'Successiva',
  'Overview'                    => 'Panoramica',
);
# Display, Service and ModBUS are the same word in both languages.

sub tr_ { my $s = shift; return exists $M{$s} ? $M{$s} : $s; }

my @files;
sub walk { my ($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h) { next if $e =~ /^\./; my $p="$d/$e";
    if (-d $p) { walk($p) } elsif ($e =~ /\.html$/) { push @files,$p } }
  closedir $h; }
walk('it');

my $n = 0;
for my $f (@files) {
  open my $fh,'<:encoding(UTF-8)',$f or next; local $/; my $h=<$fh>; close $fh;
  my $orig = $h;

  # <title>Alarms — OxyTrend — ADEV</title>  (each part on its own)
  $h =~ s{<title>([^<]*)</title>}{
      '<title>' . join(' — ', map { tr_($_) } split / — /, $1) . '</title>'
  }e;

  # breadcrumbs: link text and the trailing plain-text leaf
  $h =~ s{(<div class="crumbs">)(.*?)(</div>)}{
      my ($a,$mid,$b) = ($1,$2,$3);
      $mid =~ s{>([^<>]+)<}{'>' . tr_($1) . '<'}ge;
      $mid =~ s{(</a><i>/</i>)([^<]+)$}{$1 . tr_($2)}e;
      "$a$mid$b"
  }se;

  $h =~ s{<div class="eyebrow">([^<]*)</div>}{'<div class="eyebrow">' . tr_($1) . '</div>'}ge;
  $h =~ s{<h1>([^<]*)</h1>}{'<h1>' . tr_($1) . '</h1>'}ge;
  $h =~ s{<h2>([^<]*)</h2>}{'<h2>' . tr_($1) . '</h2>'}ge;
  $h =~ s{<h3>([^<]*)</h3>}{'<h3>' . tr_($1) . '</h3>'}ge;

  # previous / next strip
  $h =~ s{(<div class="seq">)(.*?)(</div>\s*\n)}{
      my ($a,$mid,$b) = ($1,$2,$3);
      $mid =~ s{<div class="d">([^<]*)</div>}{'<div class="d">' . tr_($1) . '</div>'}ge;
      $mid =~ s{<div class="t">([^<]*)</div>}{'<div class="t">' . tr_($1) . '</div>'}ge;
      "$a$mid$b"
  }se;

  # footer
  $h =~ s{<span>ADEV srl — gas analysis instrumentation</span>}
         {<span>ADEV srl — strumentazione per l’analisi dei gas</span>};
  $h =~ s{<span>Technical support: }{<span>Assistenza tecnica: };
  $h =~ s{Based on user manual mnOxyTrend rel\. 2\.4\. These pages do not replace the official manual\.}
         {Basato sul manuale utente mnOxyTrend rel. 2.4. Queste pagine non sostituiscono il manuale ufficiale.};

  # figure captions that credit the manual
  $h =~ s{Display and menus reproduced from user manual mnOxyTrend rel\. 2\.4}
         {Display e menu riprodotti dal manuale utente mnOxyTrend rel. 2.4}g;
  $h =~ s{Reproduced from user manual mnOxyTrend rel\. 2\.4}
         {Riprodotto dal manuale utente mnOxyTrend rel. 2.4}g;

  next if $h eq $orig;
  open my $o,'>:encoding(UTF-8)',$f or next; print $o $h; close $o; $n++;
}
print "shell translated on $n pages\n";
