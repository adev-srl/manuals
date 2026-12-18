#!/usr/bin/perl
# Inserts the "Watch it first" section, with its animation, at the top of
# <main> on a page that has none. One record per page below.
#
#   perl tools/add-clip.pl          the English pages
#   perl tools/add-clip.pl it       the same pages under /it/
#
# Re-running is safe: a page that already carries the figure is skipped.
use strict; use warnings;

my $IT = (@ARGV && $ARGV[0] eq 'it') ? 1 : 0;

# page (below oxytrend/) => [ gif stem, manual section, English alt,
#                             English caption lead, Italian alt, Italian caption lead ]
my @P = (
 ['calibration/frozen.html','cal-frozen','6.5.4',
  'Animation showing Frozen Output in CAL being set to two minutes on the OxyTrend.',
  'Freezing the output for the length of a calibration.',
  'Animazione che mostra Uscita Bloccata in CAL impostata a due minuti sull\'OxyTrend.',
  'Bloccare l\'uscita per la durata di una calibrazione.'],
 ['calibration/life.html','cal-life','6.5.3',
  'Animation showing the Sensor Life counter on the OxyTrend being read and then reset.',
  'Reading the counter, then zeroing it after a cell change.',
  'Animazione che mostra il contatore Vita Sensore dell\'OxyTrend letto e poi azzerato.',
  'Leggere il contatore, poi azzerarlo dopo un cambio cella.'],
 ['display/mode.html','display-mode','6.6.1',
  'Animation showing Display Mode on the OxyTrend being switched from value to trend.',
  'Switching the measurement page from the value to the trend.',
  'Animazione che mostra Modo Display dell\'OxyTrend passare da valore a trend.',
  'Passare la pagina di misura dal valore al trend.'],
 ['display/temp.html','display-temp','6.6.3',
  'Animation showing the temperature unit on the OxyTrend being changed from Celsius to Fahrenheit.',
  'Changing the temperature unit shown on the measurement page.',
  'Animazione che mostra l\'unit&agrave; di temperatura dell\'OxyTrend passare da Celsius a Fahrenheit.',
  'Cambiare l\'unit&agrave; di temperatura mostrata sulla pagina di misura.'],
 ['display/contrast.html','display-contrast','6.6.4',
  'Animation showing the contrast bar on the OxyTrend being adjusted.',
  'Adjusting the contrast, and the floor at 25% of the bar.',
  'Animazione che mostra la barra del contrasto dell\'OxyTrend mentre viene regolata.',
  'Regolare il contrasto, e il limite inferiore al 25% della barra.'],
 ['ma-output/output-error.html','ma-output-error','6.7.2',
  'Animation showing the five mA Output Error options on the OxyTrend.',
  'The five options, and why the factory one is NAMUR NE43.',
  'Animazione che mostra le cinque opzioni di Errore Uscita mA sull\'OxyTrend.',
  'Le cinque opzioni, e perch&eacute; quella di fabbrica &egrave; NAMUR NE43.'],
 ['ma-output/automatic-output.html','ma-automatic','6.7.4',
  'Animation showing the OxyTrend being put back from manual output to automatic output.',
  'Putting the output back under the measurement, and OUT LOCK clearing.',
  'Animazione che mostra l\'OxyTrend riportato da uscita manuale a uscita automatica.',
  'Riportare l\'uscita sotto la misura, e OUT LOCK che sparisce.'],
 ['service/force-output.html','service-force-output','6.9.3',
  'Animation showing Force Output on the OxyTrend set to 20 mA and then returned to Normal Mode.',
  'Forcing 20 mA to test the loop, then putting it back.',
  'Animazione che mostra Forza Uscita dell\'OxyTrend portata a 20 mA e poi rimessa in Modo Normale.',
  'Forzare 20 mA per provare l\'anello, poi rimetterla a posto.'],
 ['service/defaults.html','service-defaults','6.9.4',
  'Animation showing the factory settings being restored on the OxyTrend.',
  'Restoring the factory settings, with the confirmation it asks for.',
  'Animazione che mostra il ripristino delle impostazioni di fabbrica sull\'OxyTrend.',
  'Ripristinare le impostazioni di fabbrica, con la conferma che chiede.'],
 ['service/hw-info.html','service-hw-info','6.9.5',
  'Animation showing the read-only HW Info pages on the OxyTrend.',
  'The read-only pages, and the figures to quote to ADEV.',
  'Animazione che mostra le pagine di sola lettura Info Hardware sull\'OxyTrend.',
  'Le pagine di sola lettura, e i dati da citare ad ADEV.'],
 ['settings/damping.html','settings-damping','6.8.3',
  'Animation showing the damping coefficient on the OxyTrend being lowered from 30 to 10.',
  'Lowering the coefficient from the factory 30 to 10.',
  'Animazione che mostra il coefficiente di smorzamento dell\'OxyTrend abbassato da 30 a 10.',
  'Abbassare il coefficiente dai 30 di fabbrica a 10.'],
 ['settings/language.html','settings-language','6.8.2',
  'Animation showing the OxyTrend menu language being changed from English to Italian.',
  'Changing the language, navigating by position rather than by reading.',
  'Animazione che mostra la lingua dei menu dell\'OxyTrend passare da inglese a italiano.',
  'Cambiare lingua, muovendosi per posizione invece che leggendo.'],
);

my $done = 0;
for my $p (@P) {
  my ($page,$stem,$sect,$altEn,$capEn,$altIt,$capIt) = @$p;
  my $f = ($IT ? 'it/' : '') . 'oxytrend/' . $page;
  open my $h,'<:raw',$f or do { warn "assente: $f\n"; next };
  my $html = do { local $/; <$h> }; close $h;
  if ($html =~ /oxytrend-\Q$stem\E\.gif/) { print "gia' presente  $f\n"; next }

  # Only asset paths differ between the two trees: the Italian copy sits
  # one level deeper below the site root.
  my $up  = $IT ? '../../../' : '../../';
  my $alt = $IT ? $altIt : $altEn;
  my $cap = $IT ? $capIt : $capEn;
  my $h2   = $IT ? 'Prima guardala'  : 'Watch it first';
  my $src  = $IT ? 'Display e menu riprodotti dal manuale utente mnOxyTrend rel. 2.4, sezione'
                 : 'Display and menus reproduced from user manual mnOxyTrend rel. 2.4, section';
  my $dl   = $IT ? '<a href="'.$up.'assets/media/oxytrend-'.$stem.'.gif" download>Scarica questa animazione</a> da allegare a una mail.'
                 : '<a href="'.$up.'assets/media/oxytrend-'.$stem.'.gif" download>Download this animation</a> to attach it to an email.';

  my $block = <<"HTML";
        <section id="watch">
          <h2>$h2</h2>
          <figure class="clip">
            <img src="${up}assets/media/oxytrend-$stem.gif"
                 alt="$alt"
                 width="640" height="560" loading="lazy">
            <figcaption><b>$cap</b> $src $sect.</figcaption>
          </figure>
          <p class="getclip">$dl</p>
        </section>

HTML

  $html =~ s{(<main>\s*\n)}{$1$block} or do { warn "nessun <main> in $f\n"; next };
  open my $o,'>:raw',$f or die $!; print $o $html; close $o;
  print "inserita       $f\n"; $done++;
}
print "\n$done pagine aggiornate\n";
