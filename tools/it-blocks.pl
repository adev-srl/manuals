#!/usr/bin/perl
# Translates whole text blocks in the Italian tree. A block is replaced only
# when its text matches a key exactly, so a term that must stay English -- a
# ModBus register name, a label the instrument writes -- is left alone simply
# by not appearing in the map.
#
# Re-runnable: a block already translated no longer matches its key.
use strict; use warnings;
use utf8;
use Encode qw(encode_utf8 decode_utf8);
binmode STDOUT, ':encoding(UTF-8)';

my %B = (
# --- table headers and generic labels -------------------------------------
'Mode'=>'ModalitÃ ', 'Modes'=>'ModalitÃ ', 'Type'=>'Tipo', 'Value'=>'Valore',
'Values'=>'Valori', 'Meaning'=>'Significato', 'Purpose'=>'Funzione',
'Code'=>'Codice', 'Name'=>'Nome', 'Notes'=>'Note', 'Note'=>'Nota',
'Option'=>'Opzione', 'Parameter'=>'Parametro', 'Reading'=>'Lettura',
'Setting'=>'Impostazione', 'Symbol'=>'Simbolo', 'Threshold'=>'Soglia',
'Condition'=>'Condizione', 'Effect'=>'Effetto', 'Behaviour'=>'Comportamento',
'Contact'=>'Contatto', 'Connections'=>'Collegamenti', 'Wires'=>'Fili',
'Terminals'=>'Morsetti', 'Block'=>'Morsettiera', 'Entry'=>'Voce',
'Family'=>'Famiglia', 'Cell'=>'Cella', 'Application'=>'Applicazione',
'Expected life'=>'Vita attesa', 'Temp. rating'=>'Campo di temperatura',
'Accessory'=>'Accessorio', 'Register'=>'Registro', 'Resolution'=>'Risoluzione',
'Function'=>'Funzione', 'Bit'=>'Bit', 'Words'=>'Word', 'Rows'=>'Righe',
'Screen'=>'Schermata', 'Key'=>'Tasto', 'Mark'=>'Indicazione',
'Shown in'=>'Mostrato in', 'Measured at'=>'Misurato a',
'Upper limit'=>'Limite superiore', 'Lower limit'=>'Limite inferiore',
'Hardware limit'=>'Limite hardware', 'Factory'=>'Di fabbrica',
'Factory value'=>'Valore di fabbrica', 'Factory setting'=>'Impostazione di fabbrica',
'Default'=>'Predefinito', 'Range'=>'Range', 'Supply'=>'Alimentazione',
'Multiplier'=>'Moltiplicatore', 'Integer'=>'Intero', 'Float input'=>'Input float',
'Float, 2 words'=>'Float, 2 word', 'Holding'=>'Holding', 'Input'=>'Input',
'Coil'=>'Coil', 'Baud'=>'Baud', 'Baud rate'=>'VelocitÃ ', 'Parity'=>'ParitÃ ',
'Address'=>'Indirizzo', 'Addr'=>'Indir.', 'Even'=>'Pari', 'Odd'=>'Dispari',
'Space'=>'Space', 'any'=>'qualsiasi', 'None'=>'Nessuna', 'Disabled'=>'Disabilitato',
'disabled'=>'disabilitato', 'Reserved'=>'Riservato', 'Timeout'=>'Timeout',
'Observation'=>'Osservazione', 'Conclusion'=>'Conclusione', 'Storage'=>'Stoccaggio',
'Percent'=>'Percento', 'percent'=>'percento', 'Purity'=>'Purezza',
'Hybrid'=>'Ibrida', 'Trace (ppm)'=>'Tracce (ppm)', 'Trace ppm'=>'Tracce ppm',
'Percent O<sub>2</sub>'=>'Percento O<sub>2</sub>',
'Oxygen purity'=>'Purezza di ossigeno',
'Communication'=>'Comunicazione', 'Interface registers'=>'Registri di interfaccia',
'Exceptions'=>'Eccezioni', 'Invalid data'=>'Dati non validi',
'Control register'=>'Registro di controllo', 'Setting registers'=>'Registri di impostazione',
'Line settings'=>'Impostazioni di linea', 'ModBus value'=>'Valore ModBus',
'Above range'=>'Sopra range', 'Below range'=>'Sotto range',
'Alarm R'=>'Allarme R', 'Alarm types'=>'Tipi di allarme',
'Real alarms'=>'Allarmi veri', 'Alarms cumulative'=>'Allarmi cumulativi',
'warning triangle'=>'triangolo di avviso', 'Status error'=>'Errore di stato',
'Temperature high'=>'Temperatura alta', 'Temperature low'=>'Temperatura bassa',
'Supply voltage high'=>'Tensione di alimentazione alta',
'Supply voltage low'=>'Tensione di alimentazione bassa',
'Supply overvoltage'=>'Sovratensione di alimentazione',
'Supply undervoltage'=>'Sottotensione di alimentazione',
'High oxygen concentration'=>'Alta concentrazione di ossigeno',
'Low oxygen concentration'=>'Bassa concentrazione di ossigeno',
'Input overload'=>'Sovraccarico in ingresso',
'Input overrange'=>'Fuori range in ingresso',
'RS485 communication problem'=>'Problema di comunicazione RS485',
'Attack'=>'Attacco', 'Release'=>'Rilascio', 'Hysteresis'=>'Isteresi',
'Range contact'=>'Contatto di range', 'DW input'=>'Ingresso DW',
'Digital input #1'=>'Ingresso digitale #1', 'Digital input #2'=>'Ingresso digitale #2',
'Digital input #3'=>'Ingresso digitale #3', 'Digital input #4'=>'Ingresso digitale #4',
'Bypass circuit'=>'Circuito di bypass', 'Sample pressure'=>'Pressione campione',
'Recovery time'=>'Tempo di recupero', 'Display resolution'=>'Risoluzione display',
'Display contrast'=>'Contrasto display', 'Temperature unit'=>'UnitÃ  di temperatura',
'Custom range'=>'Range personalizzato', 'Output routing'=>'Instradamento uscita',
'Output behaviour'=>'Comportamento dellâuscita',
'Output current bands'=>'Bande di corrente in uscita',
'Terminal layout'=>'Disposizione dei morsetti',
'Maximum loop resistance'=>'Resistenza massima dellâanello',
'Maximum 16 at a time'=>'Massimo 16 alla volta',
'1-based addressing'=>'Indirizzamento a partire da 1',
'Supported function codes'=>'Codici funzione supportati',
'Write coil (single)'=>'Scrittura coil (singolo)',
'Write holding register (single)'=>'Scrittura registro di mantenimento (singolo)',
'Bit array, see below'=>'Array di bit, vedi sotto',
'By design'=>'Per come Ã¨ fatto', 'Driving them'=>'Come si pilotano',
'Doing it'=>'Come si fa', 'Opening it'=>'Come si apre',
'Changing it'=>'Come si cambia', 'Adjusting it'=>'Come si regola',
'Activating it'=>'Come si attiva', 'Setting an alarm'=>'Impostare un allarme',
'Selecting a range'=>'Selezionare un range',
'Choosing a value'=>'Scegliere un valore', 'Choosing cable'=>'Scegliere il cavo',
'Getting started'=>'Per cominciare', 'Go slowly'=>'Vai piano',
'Worth checking'=>'Vale la pena controllare', 'Common mistake'=>'Errore frequente',
'Knock-on effects'=>'Effetti a catena', 'Example assignment'=>'Esempio di assegnazione',
'Available languages'=>'Lingue disponibili',
'Factory settings at a glance'=>'Impostazioni di fabbrica a colpo dâocchio',
'Display symbols at a glance'=>'Simboli del display a colpo dâocchio',
'Using it as a diagnostic'=>'Usarlo come diagnostica',
'Using it to separate causes'=>'Usarlo per separare le cause',
'Why it matters at ppm'=>'PerchÃ© conta a livello di ppm',
'Control system disagrees'=>'Il sistema di controllo non concorda',
'Reading looks wrong'=>'La lettura sembra sbagliata',
'Remote beats local'=>'Il remoto batte il locale',
'AutoRange wins by ignoring them'=>'AutoRange vince ignorandoli',
'Damping value'=>'Valore di smorzamento',
'Damping hides excursions as well as noise'=>'Lo smorzamento nasconde le escursioni oltre al rumore',
'Temperature limits apply to storage as well as operation'=>'I limiti di temperatura valgono per lo stoccaggio oltre che per il funzionamento',
'In percent, a trace reading disappears'=>'In percento, una lettura in tracce sparisce',
'An asterisk beside a value marks an abnormal condition'=>'Un asterisco accanto a un valore segnala una condizione anomala',
'Do I need a termination resistor?'=>'Serve una resistenza di terminazione?',
'Do I need to do a zero calibration?'=>'Devo fare una calibrazione di zero?',
'Can it be installed outdoors?'=>'Si puÃ² installare allâaperto?',
'a value well below 20 mA'=>'un valore ben sotto i 20 mA',
'Gain factor.'=>'Fattore di guadagno.',
'Calibrate.'=>'Calibra.',
);

# A second pass. What is NOT here is deliberate: the ModBus register names
# and the labels the Diagnostic screen writes are English on the instrument
# whatever language the menus are set to, and the Italian manual prints them
# in English too (section 7.3, and the diagnostic table of section 6.9.1).
# The alarm symbols PwrS, Temp, StsERR and the menu name Service are the
# same for the same reason.
my %B2 = (
# --- expected life and cell descriptions ----------------------------------
"12 to 15 months"=>"12/15 mesi", "15 months"=>"15 mesi", "24 months"=>"24 mesi",
"60 months"=>"60 mesi", "120 months"=>"120 mesi",
"30 sec"=>"30 s", "60 sec"=>"60 s",
"O<sub>2</sub> below 1000 ppm, 25 °C, sea level"=>"O<sub>2</sub> sotto 1000 ppm, 25 °C, livello del mare",
"O<sub>2</sub> below 20.9%, 25 °C, sea level"=>"O<sub>2</sub> sotto 20,9%, 25 °C, livello del mare",
"Minimum range 0-10 ppm, acid streams (CO<sub>2</sub> &gt; 0.1%)"=>"Range minimo 0-10 ppm, flussi acidi (CO<sub>2</sub> &gt; 0,1%)",
"Ultra low trace, minimum range 0-1 ppm"=>"Tracce ultra basse, range minimo 0-1 ppm",
"Ultra low trace, minimum range 0-1 ppm, acid streams"=>"Tracce ultra basse, range minimo 0-1 ppm, flussi acidi",
"Ultra low trace, minimum range <b>0-1 ppm</b>"=>"Tracce ultra basse, range minimo <b>0-1 ppm</b>",
"Ultra low trace, minimum range <b>0-1 ppm</b>, acid streams"=>"Tracce ultra basse, range minimo <b>0-1 ppm</b>, flussi acidi",
"General O<sub>2</sub>, detection limit 1000 ppm, long life"=>"Misure generiche di O<sub>2</sub>, limite di rilevabilità 1000 ppm, lunga durata",
"General O<sub>2</sub>, acid streams"=>"Misure generiche di O<sub>2</sub>, flussi acidi",
"High O<sub>2</sub> measurements, 21.0% to 100%"=>"Misure di O<sub>2</sub> elevate, dal 21,0% al 100%",
"A59021 (percent)"=>"A59021 (percento)", "A59022 (percent, acid)"=>"A59022 (percento, acidi)",
"A59023 (hybrid)"=>"A59023 (ibrida)", "A59025 (purity)"=>"A59025 (purezza)",
"A59031 (natural gas, H<sub>2</sub>S)"=>"A59031 (gas naturale, H<sub>2</sub>S)",
"<b>Oxygen purity above 21%:</b> A59025."=>"<b>Purezza di ossigeno sopra il 21%:</b> A59025.",
"Cell holder spares: <b>A42237</b> safe area, <b>A42267</b> ATEX, <b>A42289</b> KF40. Sealing O-rings <b>A36113</b> NBR, <b>A36107</b> Viton, <b>A36106</b> EPDM."=>"Ricambi porta-cella: <b>A42237</b> area sicura, <b>A42267</b> ATEX, <b>A42289</b> KF40. O-ring di tenuta <b>A36113</b> NBR, <b>A36107</b> Viton, <b>A36106</b> EPDM.",
# --- flow, pressure, versions ---------------------------------------------
"Safe area version"=>"Versione per area sicura",
"Ex-Proof (ATEX) version"=>"Versione Ex-Proof (ATEX)",
"Safe area version: <b>500 to 1000 cc/min</b>."=>"Versione per area sicura: <b>da 500 a 1000 cc/min</b>.",
"Ex-Proof (ATEX) version: <b>maximum 500 cc/min</b> recommended."=>"Versione Ex-Proof (ATEX): consigliati <b>massimo 500 cc/min</b>.",
"maximum 500 cc/min recommended"=>"consigliati massimo 500 cc/min",
"500 to 1000 cc/min"=>"da 500 a 1000 cc/min",
"30 to 200 kPa gauge (0.3 to 2 barg)"=>"da 30 a 200 kPa relativi (da 0,3 a 2 barg)",
"Sample pressure 30 to 200 kPa gauge (0.3 to 2 barg), vent free to atmosphere."=>"Pressione del campione da 30 a 200 kPa relativi (da 0,3 a 2 barg), sfiato libero verso l’atmosfera.",
# --- I/O boards ------------------------------------------------------------
"External I/O board"=>"Scheda I/O esterna",
"External I/O board, IP65, safe area"=>"Scheda I/O esterna, IP65, area sicura",
"Ex-Proof I/O board, Zone 1 / 21"=>"Scheda I/O Ex-Proof, Zona 1 / 21",
"DIN-rail I/O module"=>"Modulo I/O da barra DIN",
# --- register value enumerations -------------------------------------------
"0 English, 1 Italian, 2 French, 3 German, 4 Spanish"=>"0 inglese, 1 italiano, 2 francese, 3 tedesco, 4 spagnolo",
"0 disabled, 1 30 s, 2 60 s, 3 2 min, 4 5 min"=>"0 disabilitato, 1 30 s, 2 60 s, 3 2 min, 4 5 min",
"0 disabled, 1 enabled"=>"0 disabilitato, 1 abilitato",
"0 disabled, 1 enabled. Thresholds rising 19000 µA, falling 5000 µA"=>"0 disabilitato, 1 abilitato. Soglie in salita 19000 µA, in discesa 5000 µA",
"0 manual output, 1 automatic output"=>"0 uscita manuale, 1 uscita automatica",
"0 off, 1 Slave, 2 Master"=>"0 off, 1 Slave, 2 Master",
"0 ppm, 1 %, 2 auto ppm/% (switch threshold 5000 ppm)"=>"0 ppm, 1 %, 2 auto ppm/% (soglia di commutazione 5000 ppm)",
"1 none, 2 5%, 3 10%, 4 15%, 5 NAMUR NE43"=>"1 nessuno, 2 5%, 3 10%, 4 15%, 5 NAMUR NE43",
"8 to 24, default 15"=>"da 8 a 24, predefinito 15",
"Output range selector. <b>18</b> selects Custom."=>"Selettore del range di uscita. <b>18</b> seleziona Custom.",
"Output range selector. Write <b>18</b> to select Custom."=>"Selettore del range di uscita. Scrivi <b>18</b> per selezionare Custom.",
"Custom range begin"=>"Inizio del range personalizzato",
"Custom range end"=>"Fine del range personalizzato",
"Supply voltage currently applied."=>"Tensione di alimentazione applicata in questo momento.",
"Off, Slave or Master. See <a href=\"../settings/modbus.html\">ModBUS</a>."=>"Off, Slave o Master. Vedi <a href=\"../settings/modbus.html\">ModBUS</a>.",
"Raw ADC value, 32-bit long"=>"Valore grezzo dell’ADC, long a 32 bit",
"MSB firmware version (&times;0.01), LSB hardware code"=>"MSB versione firmware (&times;0,01), LSB codice hardware",
"LSb zero uncal, LSb+1 span uncal"=>"LSb zero non calibrato, LSb+1 span non calibrato",
"Instrument Status bits, register 2"=>"Bit di Instrument Status, registro 2",
"Optical key detection threshold"=>"Soglia di rilevamento dei tasti ottici",
"Optical key detection hysteresis"=>"Isteresi di rilevamento dei tasti ottici",
"Supply voltage [mV]"=>"Tensione di alimentazione [mV]",
"[hours]"=>"[ore]", "[minutes], battery mode"=>"[minuti], modo a batteria",
"PPM or PERCENT"=>"PPM o PERCENTO",
# --- odds and ends ---------------------------------------------------------
"4-20 mA output"=>"Uscita 4-20 mA",
"4-20 mA current loop transmitter"=>"Trasmettitore su anello di corrente 4-20 mA",
"RS485 ModBus serial output"=>"Uscita seriale RS485 ModBus",
"RS485 serial output"=>"Uscita seriale RS485",
"factory wired"=>"cablata in fabbrica",
"Loop <code>+</code> to <code>+</code>, loop <code>&minus;</code> to <code>&minus;</code>. <code>W&minus;</code> unused."=>"Anello <code>+</code> su <code>+</code>, anello <code>&minus;</code> su <code>&minus;</code>. <code>W&minus;</code> non usato.",
"As Slave (factory)"=>"Come Slave (di fabbrica)",
"As Master, driving an ADEV I/O board"=>"Come Master, pilotando una scheda I/O ADEV",
"English, Italian, French, German, Spanish."=>"Inglese, italiano, francese, tedesco, spagnolo.",
"Electrochemical oxygen transmitter"=>"Trasmettitore di ossigeno elettrochimico",
"Setting alarm 2 to trip at 200 ppm."=>"Impostare l’allarme 2 perché intervenga a 200 ppm.",
"Supply voltage below 16 V or above 30 V"=>"Tensione di alimentazione sotto 16 V o sopra 30 V",
"Technical support: <a href=\"mailto:lorenzo.novati\@adev.it\">lorenzo.novati\@adev.it</a>."=>"Assistenza tecnica: <a href=\"mailto:lorenzo.novati\@adev.it\">lorenzo.novati\@adev.it</a>.",
"ADEV srl, gas analysis instrumentation. Technical support: <a href=\"mailto:lorenzo.novati\@adev.it\">lorenzo.novati\@adev.it</a>."=>"ADEV srl, strumentazione per l’analisi dei gas. Assistenza tecnica: <a href=\"mailto:lorenzo.novati\@adev.it\">lorenzo.novati\@adev.it</a>.",
"<b>30</b> <span style=\"color:#6b7280\">factory</span>"=>"<b>30</b> <span style=\"color:#6b7280\">di fabbrica</span>",
"<b>NAMUR NE43</b> <span style=\"color:#6b7280\">factory</span>"=>"<b>NAMUR NE43</b> <span style=\"color:#6b7280\">di fabbrica</span>",
"<b>Normal Mode</b> <span style=\"color:#6b7280\">factory</span>"=>"<b>Modo Normale</b> <span style=\"color:#6b7280\">di fabbrica</span>",
"<b>Auto ppm/%</b><br><span style=\"color:#6b7280\">factory setting</span>"=>"<b>Auto ppm/%</b><br><span style=\"color:#6b7280\">impostazione di fabbrica</span>",
"<code><b>0x07</b></code> <span style=\"color:#6b7280\">factory</span>"=>"<code><b>0x07</b></code> <span style=\"color:#6b7280\">di fabbrica</span>",
"Force 4 mA"=>"Forza 4 mA", "Force 20 mA"=>"Forza 20 mA",
"<a href=\"service/\"><span class=\"nm\">Service</span><span class=\"ds\">Diagnostics, sensor type, forced output, factory defaults, revisions.</span></a>"=>"<a href=\"service/\"><span class=\"nm\">Service</span><span class=\"ds\">Diagnostica, tipo sensore, uscita forzata, impostazioni di fabbrica, versioni.</span></a>",
);
%B = (%B, %B2);

my @f;
sub w { my($d)=@_; opendir(my $h,$d) or return;
  for my $e (sort readdir $h){ next if $e=~/^\./; my $p="$d/$e";
    if(-d $p){ next if $e=~/^(assets|tools|\.git)$/; w($p) } elsif($e=~/\.html$/){ push @f,$p } } closedir $h }
w('./it');

my ($files,$subs) = (0,0);
for my $p (@f) {
  open my $h,'<:encoding(UTF-8)',$p or die $!;
  my $s = do { local $/; <$h> }; close $h;
  my $before = $s;
  my $tags = 'p|li|h1|h2|h3|figcaption|summary|td|th|dt|dd';
  $s =~ s{(<($tags)\b[^>]*>)(.*?)(</\2>)}{
    my ($o,$t,$in,$c) = ($1,$2,$3,$4);
    my $k = $in; $k =~ s/^\s+|\s+$//g;
    if (exists $B{$k}) { $subs++; "$o$B{$k}$c" } else { "$o$in$c" }
  }gse;
  $s =~ s{(<div class="(?:tag|d|t|nm|lede|eyebrow|sub|n)"[^>]*>)([^<]*)(</div>)}{
    my ($o,$in,$c) = ($1,$2,$3);
    my $k = $in; $k =~ s/^\s+|\s+$//g;
    if (exists $B{$k}) { $subs++; "$o$B{$k}$c" } else { "$o$in$c" }
  }ge;
  next if $s eq $before;
  open my $o,'>:raw',$p or die $!; print $o encode_utf8($s); close $o;
  $files++;
}
print "$subs blocchi tradotti in $files file\n";
