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
  'Temp. Meas. Unit'        => 'UnitÃÂ  Misura Temperatura',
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
  'Relay outputs'           => 'Uscite relÃÂ¨',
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
  # headings that recur across pages
  'The procedure'               => 'La procedura',
  'What the instrument answers' => 'Cosa risponde lo strumento',
  'Before you start'            => 'Prima di cominciare',
  'The output while you work'   => 'Lâuscita mentre lavori',
  'Over ModBus'                 => 'Via ModBus',
  'Setting it'                  => 'Come si imposta',
  'What to send with a support request' => 'Cosa allegare a una richiesta di assistenza',
  'Matching the control system' => 'Farla combaciare con il sistema di controllo',
  'It does not touch the output'=> 'Non tocca lâuscita',
  'What it shows'               => 'Cosa mostra',
  'What it does'                => 'Cosa fa',
  'Afterwards'                  => 'Dopo',
  'Preparation'                 => 'Preparazione',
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

  # <title>Alarms Ã¢ÂÂ OxyTrend Ã¢ÂÂ ADEV</title>  (each part on its own)
  $h =~ s{<title>([^<]*)</title>}{
      '<title>' . join(' Ã¢ÂÂ ', map { tr_($_) } split / Ã¢ÂÂ /, $1) . '</title>'
  }e;

  $h =~ s{<meta property="og:title" content="([^"]*)">}{
      '<meta property="og:title" content="' . join(" Ã¢ÂÂ ", map { tr_($_) } split / Ã¢ÂÂ /, $1) . '">'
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

  # key names: the Italian manual says DESTRO, SINISTRO, SU, GIU
  $h =~ s{<kbd>DOWN</kbd>}{<kbd>GIÃÂ</kbd>}g;
  $h =~ s{<kbd>UP</kbd>}{<kbd>SU</kbd>}g;
  $h =~ s{<kbd>LEFT</kbd>}{<kbd>SINISTRO</kbd>}g;
  $h =~ s{<kbd>RIGHT</kbd>}{<kbd>DESTRO</kbd>}g;
  $h =~ s{<kbd>ESC</kbd>}{<kbd>ESC</kbd>}g;

  $h =~ s{<div class="d">Up</div>}{<div class="d">Su</div>}g;
  $h =~ s{>Download this animation</a> to attach it to an email.}
         {>Scarica questa animazione</a> da allegare a una mail.}g;
  $h =~ s{rel\. 2\.4, section }{rel. 2.4, sezione }g;
  $h =~ s{<b>Download</b>}{<b>Scarica</b>}g;

  $h =~ s{</kbd> and <kbd>}{</kbd> e <kbd>}g;
  $h =~ s{From the measurement page press }{Dalla pagina di misura premi }g;
  $h =~ s{Open <b>Calibration</b>, then }{Apri <b>Calibrazione</b>, poi }g;
  $h =~ s{Open <b>Settings</b>, then }{Apri <b>Impostazioni</b>, poi }g;
  $h =~ s{Open <b>Display</b>, then }{Apri <b>Display</b>, poi }g;
  $h =~ s{Open <b>Service</b>, then }{Apri <b>Service</b>, poi }g;
  $h =~ s{Open <b>mA Output</b>, then }{Apri <b>Uscita mA</b>, poi }g;
  $h =~ s{Open <b>mA output</b> with <kbd>DESTRO</kbd>\.}{Apri <b>Uscita mA</b> con <kbd>DESTRO</kbd>.}g;
  $h =~ s{Open <b>mA output</b>, then }{Apri <b>Uscita mA</b>, poi }g;
  $h =~ s{Press <kbd>SINISTRO</kbd> twice to return to the measurement page\.}{Premi due volte <kbd>SINISTRO</kbd> per tornare alla pagina di misura.}g;
  $h =~ s{<h2>The factory setting</h2>}{<h2>L’impostazione di fabbrica</h2>}g;
  $h =~ s{<h2>What it means</h2>}{<h2>Cosa significa</h2>}g;
  $h =~ s{<h2>Read this first</h2>}{<h2>Leggi prima questo</h2>}g;
  $h =~ s{<h2>The problem it solves</h2>}{<h2>Il problema che risolve</h2>}g;
  $h =~ s{<th>What it points to</th>}{<th>Cosa indica</th>}g;
  $h =~ s{<kbd>SINISTRO</kbd> leaves without changing anything\.}{<kbd>SINISTRO</kbd> esce senza cambiare niente.}g;
  $h =~ s{<div class="tag">Before you start</div>}{<div class="tag">Prima di cominciare</div>}g;
  $h =~ s{<div class="d">Back to</div>}{<div class="d">Torna a</div>}g;
  $h =~ s{<div class="t">OxyTrend overview</div>}{<div class="t">Panoramica OxyTrend</div>}g;
  # footer
  $h =~ s{<span>ADEV srl Ã¢ÂÂ gas analysis instrumentation</span>}
         {<span>ADEV srl Ã¢ÂÂ strumentazione per lÃ¢ÂÂanalisi dei gas</span>};
  $h =~ s{<span>Technical support: }{<span>Assistenza tecnica: };
  $h =~ s{Based on user manual mnOxyTrend rel\. 2\.4\. These pages do not replace the official manual\.}
         {Basato sul manuale utente mnOxyTrend rel. 2.4. Queste pagine non sostituiscono il manuale ufficiale.};

  # --- masthead, tags and the home page shell -------------------------
  $h =~ s{<span class="sub">Instruction manuals</span>}{<span class="sub">Manuali di istruzioni</span>}g;
  $h =~ s{<span class="nm">([^<]*)</span>}{'<span class="nm">' . tr_($1) . '</span>'}ge;
  $h =~ s{<span class="tag ready">Available</span>}{<span class="tag ready">Disponibile</span>}g;
  $h =~ s{<div class="crumbs">ADEV instruction manuals</div>}{<div class="crumbs">Manuali di istruzioni ADEV</div>};
  $h =~ s{content="ADEV instruction manuals"}{content="Manuali di istruzioni ADEV"}g;
  $h =~ s{<title>ADEV Ã¢ÂÂ Instruction manuals</title>}{<title>ADEV Ã¢ÂÂ Manuali di istruzioni</title>};
  $h =~ s{content="ADEV Ã¢ÂÂ Instruction manuals"}{content="ADEV Ã¢ÂÂ Manuali di istruzioni"};
  $h =~ s{These pages summarise the official user manuals and do not replace them.}
         {Queste pagine riassumono i manuali utente ufficiali e non li sostituiscono.};

  # --- the five menu index pages --------------------------------------
  $h =~ s{Exactly the entries you see on the instrument, in the same order.}
         {Esattamente le voci che vedi sullo strumento, nello stesso ordine.}g;
  $h =~ s{The (.+?) menu as it appears on the instrument.}
         {"Il menu " . tr_($1) . " come appare sullo strumento."}ge;
  $h =~ s{alt="The (.+?) menu on the OxyTrend display, showing every entry."}
         {"alt=\"Il menu " . tr_($1) . " sul display dell'OxyTrend, con tutte le voci.\""}ge;

  # figure captions that credit the manual
  $h =~ s{Display and menus reproduced from user manual mnOxyTrend rel\. 2\.4}
         {Display e menu riprodotti dal manuale utente mnOxyTrend rel. 2.4}g;
  $h =~ s{Reproduced from user manual mnOxyTrend rel\. 2\.4}
         {Riprodotto dal manuale utente mnOxyTrend rel. 2.4}g;

  next if $h eq $orig;
  open my $o,'>:encoding(UTF-8)',$f or next; print $o $h; close $o; $n++;
}
print "shell translated on $n pages\n";
