#!/usr/bin/perl
# Writes the Italian scene files from the English ones.
#
# The instrument itself speaks Italian when it is set to Italian, and the
# Italian manual's own screenshots are Italian, so the Italian pages get
# their own animations rather than the English ones.
#
# Screen labels (%S) come from the manual, not from translating by ear.
# Captions (%C) are prose and are translated as prose.
use strict; use warnings;
use utf8;                       # the maps below contain accented literals
use open ":std", ":encoding(UTF-8)";
use Encode qw(encode_utf8);

# ---- what the instrument writes on its own screen -------------------------
my %S = (
  'MAIN MENU'            => 'MENU PRINCIPALE',
  'CALIBRATION'          => 'CALIBRAZIONE',
  'DISPLAY'              => 'DISPLAY',
  'mA OUTPUT'            => 'USCITA mA',
  'SETTINGS'             => 'IMPOSTAZIONI',
  'SERVICE'              => 'SERVICE',
  'ALARMS'               => 'ALLARMI',
  'ALARM 2'              => 'ALLARME 2',
  'DIAGNOSTIC'           => 'DIAGNOSTICA',
  'SENSOR TYPE'          => 'TIPO SENSORE',
  'Zero Calibration'     => 'Calibrazione Zero',
  'Span Calibration'     => 'Calibrazione Span',
  'Sensor Life'          => 'Vita Sensore',
  'Frozen Out in CAL'    => 'Uscita Bloc. in CAL',
  'Display Mode'         => 'Modo Display',
  'O2 Range Display'     => 'Vis. Range O2',
  'Temp. Meas. Unit'     => 'Unità Mis. Temp.',
  'Adjust Contrast'      => 'Reg. Contrasto',
  'mA Output Range'      => 'Range Uscita mA',
  'mA Output Error'      => 'Errore Uscita mA',
  'Custom Range'         => 'Range Personaliz.',
  'Language'             => 'Lingua',
  'Lingua'               => 'Lingua',
  'Damping'              => 'Smorzamento',
  'ModBUS'               => 'ModBUS',
  'Force Output'         => 'Forza Uscita',
  'Load Factory Def.'    => 'Carica Imp. Fabbrica',
  'HW Info'              => 'Info Hardware',
);

# ---- rows, cell by cell ---------------------------------------------------
my %R = (
  'Calibration'       => 'Calibrazione',
  'Display'           => 'Display',
  'mA output'         => 'Uscita mA',
  'Settings'          => 'Impostazioni',
  'Service'           => 'Service',
  'Zero Calibration'  => 'Calibrazione Zero',
  'Span Calibration'  => 'Calibrazione Span',
  'Sensor Life'       => 'Vita Sensore',
  'Frozen Output in CAL' => 'Uscita Bloccata in CAL',
  'Display Mode'      => 'Modo Display',
  'O2 Range Display'  => 'Vis. Range O2',
  'Temp. Meas. Unit'  => 'Unità Mis. Temp.',
  'Adjust Contrast'   => 'Reg. Contrasto',
  'mA Output Range'   => 'Range Uscita mA',
  'mA Output Error'   => 'Errore Uscita mA',
  'Custom Range'      => 'Range Personalizzato',
  'Manual Output'     => 'Uscita Manuale',
  'Automatic Output'  => 'Uscita Automatica',
  'Alarms'            => 'Allarmi',
  'Language'          => 'Lingua',
  'Damping'           => 'Smorzamento',
  'Diagnostic'        => 'Diagnostica',
  'Sensor Type'       => 'Tipo Sensore',
  'Force Output'      => 'Forza Uscita',
  'Load Factory Def.' => 'Carica Imp. Fabbrica',
  'Load Factory Defaults' => 'Carica Imp. di Fabbrica',
  'HW Info'           => 'Info Hardware',
  'VALUE display'     => 'Vis. VALORE',
  'TREND display'     => 'Vis. TREND',
  'Celsius'           => 'Celsius',
  'Fahrenheit'        => 'Fahrenheit',
  'None'              => 'Nessuno',
  'Normal Mode'       => 'Modo Normale',
  'Force 4 mA'        => 'Forza 4 mA',
  'Force 20 mA'       => 'Forza 20 mA',
  'ModBUS Off'        => 'ModBUS Off',
  'ModBUS Slave'      => 'ModBUS Slave',
  'ModBUS Master'     => 'ModBUS Master',
  'Only ppm'          => 'Solo ppm',
  'Only %'            => 'Solo %',
  'Auto ppm/%'        => 'Auto ppm/%',
  'no'                => 'no',
  'AutoRange (user)'  => 'AutoRange (utente)',
  'Custom'            => 'Custom',
);
# label:value rows -- only the label is translated
my %L = (
  'Range BEGIN' => 'Range INIZIO', 'Range END' => 'Range FINE',
  'Meas. unit'  => 'Unità misura',
  'Alarm 1'=>'Allarme 1','Alarm 2'=>'Allarme 2','Alarm 3'=>'Allarme 3',
  'Alarm 4'=>'Allarme 4','Alarm 5'=>'Allarme 5',
  'Type'=>'Tipo','Threshold'=>'Soglia','Hysteresis'=>'Isteresi',
  'Attack'=>'Attacco','Release'=>'Rilascio',
  'Gain'=>'Guadagno','O2 Sensor'=>'Sensore O2','Supply Voltage'=>'Tens. Alim.',
  'ModBUS Link'=>'Link ModBUS','CALIB State'=>'Stato CALIB',
  'O2 uA'=>'O2 uA','Out uA'=>'Usc. uA','Out ppm'=>'Usc. ppm',
  'Temp C'=>'Temp C','Temp res.ohm'=>'Res.temp.ohm',
  'Model'=>'Modello','FW ver.'=>'Ver. FW','HW ver.'=>'Ver. HW',
  'Serial'=>'Matricola','Built'=>'Prodotto',
);
my %V = ('Disabled'=>'Disabilit.','OFF'=>'OFF','ON'=>'ON','OK'=>'OK','Off'=>'Off');

# ---- the fixed bits of furniture -----------------------------------------
my %T2 = (
  Alarms=>q{Allarmi}, q{Automatic Output}=>q{Uscita Automatica},
  Diagnostic=>q{Diagnostica}, q{Frozen Output in CAL}=>q{Uscita Bloccata in CAL},
  q{Getting into the menu}=>q{Accedere ai menu},
  q{Manual and Automatic Output}=>q{Uscita Manuale e Automatica},
  q{Selecting the mA output range}=>q{Selezionare il range di uscita mA},
  q{Sensor Type}=>q{Tipo Sensore},
  q{Setting a 0-5 ppm custom range}=>q{Impostare un range personalizzato 0-5 ppm},
  menus=>q{menu},
);

my %F = (
  'Up/down to change'  => 'Su/giu per cambiare',
  'Up/down to adjust'  => 'Su/giu per regolare',
  'Right to reset'     => 'Destro per azzerare',
  '< Return'           => '< Esci',
  'Set >'              => 'Imposta >',
  'Reset >'            => 'Azzera >',
);
my %M = (
  'CALIBRATION;SAVED'                   => 'CALIBRAZIONE;SALVATA',
  'CONFIRM RESET?;RIGHT = YES'          => 'CONFERMI;AZZERAMENTO?;DESTRO = SÌ',
  'LOAD FACTORY;SETTINGS?;RIGHT = YES'  => 'CARICO IMPOST.;DI FABBRICA?;DESTRO = SÌ',
  'LOADING;DEFAULTS...'                 => 'CARICAMENTO;IMPOSTAZIONI...',
  'OUT LOCK'                            => 'OUT LOCK',
);

# ---- the captions, as prose ----------------------------------------------
my %C = (
'2.187 ppm shown in percent is 0.0002 percent, and the display carries two decimals. It reads 0.00. The measurement is unchanged, but the operator can no longer see it.'
=> '2,187 ppm espressi in percento fanno 0,0002 percento, e il display ha due decimali. Legge 0,00. La misura non è cambiata, ma l\'operatore non la vede più.',
'A dashboard, not a setting. Nothing here can be changed.'
=> 'Un quadro di controllo, non un\'impostazione. Qui non si può cambiare niente.',
'A read-only page. Nothing here can be changed.'
=> 'Una pagina di sola lettura. Qui non si può cambiare niente.',
'Air on a 0-10% range. With NE43 the output goes to 21 mA and the R alarm appears, so the condition is reported rather than hidden.'
=> 'Aria su un range 0-10%. Con NE43 l\'uscita va a 21 mA e compare l\'allarme R: la condizione viene segnalata invece che nascosta.',
'Alarm 2 reads OFF while oxygen stays below 200 ppm, and switches to ON above it.'
=> 'L\'allarme 2 resta OFF finché l\'ossigeno sta sotto i 200 ppm, e passa a ON sopra quella soglia.',
'Back on the measurement page the bottom line confirms the change. 4 mA is 0 ppm and 20 mA is 5 ppm.'
=> 'Tornati alla pagina di misura, la riga in basso conferma la modifica. 4 mA sono 0 ppm e 20 mA sono 5 ppm.',
'Back on the measurement page the reading now matches the span gas.'
=> 'Tornati alla pagina di misura, la lettura ora coincide con il gas di span.',
'Back to the measurement page.'
=> 'Si torna alla pagina di misura.',
'Before you start: the sensor must have been purged with pure nitrogen for about 24 hours, and the reading must be stable and below 3 ppm.'
=> 'Prima di cominciare: il sensore deve essere stato lavato con azoto puro per circa 24 ore, e la lettura deve essere stabile e sotto i 3 ppm.',
'CALIB State says whether the last zero and span calibrations succeeded. Photograph these two screens before calling support.'
=> 'Stato CALIB dice se le ultime calibrazioni di zero e span sono riuscite. Fotografa queste due schermate prima di chiamare l\'assistenza.',
'Calibration is the first entry. Press RIGHT to open it.'
=> 'Calibrazione è la prima voce. Premi DESTRO per aprirla.',
'Choose a freeze long enough to cover the whole procedure. Two minutes suits a routine span.'
=> 'Scegli un blocco abbastanza lungo da coprire tutta la procedura. Due minuti bastano per uno span di routine.',
'Choose with UP and DOWN, confirm with RIGHT. LEFT leaves it alone.'
=> 'Scegli con SU e GIÙ, conferma con DESTRO. SINISTRO lascia tutto com’è.',
'Custom R19 is the fourth row of the last screen.'
=> 'Custom R19 è la quarta riga dell\'ultima schermata.',
'Decide this before the first calibration on a unit wired into a running plant, not during one.'
=> 'Deciderlo prima della prima calibrazione su un\'unità cablata in un impianto in marcia, non durante.',
'Done. On failure the previous calibration is kept and alarm S appears on the measurement page with a warning triangle.'
=> 'Fatto. In caso di fallimento viene mantenuta la calibrazione precedente e sulla pagina di misura compare l\'allarme S con il triangolo di avviso.',
'Downwards the instrument stops at 25% of the bar and will go no lower, deliberately, so the screen can always be read. Upwards it does reach 100%, where it is almost illegible.'
=> 'Verso il basso lo strumento si ferma al 25% della barra e non scende oltre, di proposito, perché lo schermo resti sempre leggibile. Verso l\'alto arriva al 100%, dove però è quasi illeggibile.',
'Eight alarms over two screens. OFF here means the event has not occurred, or the alarm is not assigned to anything.'
=> 'Otto allarmi su due schermate. OFF qui vuol dire che l\'evento non si è verificato, oppure che l\'allarme non è assegnato a niente.',
'Either way the instrument returns here. Zero calibration is done once, on a new sensor. Span calibration comes next.'
=> 'In entrambi i casi lo strumento torna qui. La calibrazione di zero si fa una volta sola, su un sensore nuovo. Poi viene lo span.',
'Everything configured on site goes back to how the instrument left the factory: range, alarms, damping, language, ModBus address.'
=> 'Tutto quello che è stato configurato in campo torna come lo strumento ha lasciato la fabbrica: range, allarmi, smorzamento, lingua, indirizzo ModBus.',
'Five languages, written in their own language, so the list is readable whichever one the instrument is currently set to.'
=> 'Cinque lingue, scritte ognuna nella propria lingua, così la lista resta leggibile qualunque sia quella impostata adesso.',
'Five options, and the factory setting is the last of them. The asterisk marks the one in force.'
=> 'Cinque opzioni, e quella di fabbrica è l\'ultima. L\'asterisco segna quella in vigore.',
'Five options. The asterisk marks the one in force. The factory setting is no: the output stays live during calibration.'
=> 'Cinque opzioni. L\'asterisco segna quella in vigore. Di fabbrica è no: l\'uscita resta viva durante la calibrazione.',
'Five rows per screen, four screens. The asterisk marks the range in use, today 0-100 ppm on R04.'
=> 'Cinque righe per schermata, quattro schermate. L\'asterisco segna il range in uso, oggi 0-100 ppm su R04.',
'For a process that never exceeds a few ppm, 0-10 ppm on R01 gives sixteen milliamps across the whole working span instead of a fraction of one.'
=> 'Per un processo che non supera mai qualche ppm, 0-10 ppm su R01 distribuisce sedici milliampere su tutto il campo di lavoro invece di una frazione di uno.',
'Force 20 mA pins the output at a fixed 20 mA whatever the oxygen reading is.'
=> 'Forza 20 mA inchioda l\'uscita a 20 mA fissi qualunque sia la lettura di ossigeno.',
'Four entries. Zero Calibration is the first. Press RIGHT.'
=> 'Quattro voci. Calibrazione Zero è la prima. Premi DESTRO.',
'Four parameters. Press RIGHT on Type to start editing it.'
=> 'Quattro parametri. Premi DESTRO su Tipo per cominciare a modificarlo.',
'From the measurement page press DOWN, LEFT, RIGHT.'
=> 'Dalla pagina di misura premi GIÙ, SINISTRO, DESTRO.',
'From the measurement page press DOWN, LEFT, RIGHT. A tick appears for each key.'
=> 'Dalla pagina di misura premi GIÙ, SINISTRO, DESTRO. Per ogni tasto compare un trattino.',
'HIGH and LOW are the only two types that also show on the display.'
=> 'HIGH e LOW sono gli unici due tipi che compaiono anche sul display.',
'Hold DOWN to bring the value to zero. A single tap moves one digit, holding the key moves faster.'
=> 'Tieni premuto GIÙ per portare il valore a zero. Un tocco singolo sposta di una cifra, tenendo premuto va più veloce.',
'Hold DOWN to page through to the last screen.'
=> 'Tieni premuto GIÙ per scorrere fino all\'ultima schermata.',
'Hold UP until the display reads 2000.00 ppm, the value on the bottle certificate.'
=> 'Tieni premuto SU finché il display legge 2000.00 ppm, il valore sul certificato della bombola.',
'LEFT again returns to the measurement page. The instrument also returns on its own after ten minutes without a key press.'
=> 'SINISTRO ancora riporta alla pagina di misura. Lo strumento ci torna comunque da solo dopo dieci minuti senza che si prema un tasto.',
'LEFT goes back one level. LEFT is the escape key.'
=> 'SINISTRO torna indietro di un livello. SINISTRO è il tasto di uscita.',
'LEFT twice returns to the measurement page.'
=> 'SINISTRO due volte riporta alla pagina di misura.',
'Leave it on NAMUR NE43 unless the receiving system genuinely cannot accept a current outside 4-20 mA.'
=> 'Lascialo su NAMUR NE43 a meno che il sistema ricevente davvero non accetti una corrente fuori da 4-20 mA.',
'Look at the last two rows. The asterisk is on Manual Output, so the current leaving the transmitter is a fixed value and is ignoring the measurement.'
=> 'Guarda le ultime due righe. L\'asterisco è su Uscita Manuale, quindi la corrente che esce dal trasmettitore è un valore fisso e ignora la misura.',
'Lower is faster and noisier: 20 gives about 6.38 s, 10 about 3.98 s, 1 about 2.15 s.'
=> 'Più basso vuol dire più veloce e più rumoroso: 20 dà circa 6,38 s, 10 circa 3,98 s, 1 circa 2,15 s.',
'Master is not for a control system. It exists only to drive an ADEV external I/O board, and is the factory setting when one was supplied.'
=> 'Master non serve per un sistema di controllo. Esiste solo per pilotare una scheda I/O esterna ADEV, ed è l\'impostazione di fabbrica quando ne è stata fornita una.',
'Move down to Automatic Output.'
=> 'Scendi su Uscita Automatica.',
'Move down to Span Calibration and press RIGHT.'
=> 'Scendi su Calibrazione Span e premi DESTRO.',
'Move down to mA output and press RIGHT.'
=> 'Scendi su Uscita mA e premi DESTRO.',
'Move it a little at a time. Going too far in one step is the usual way of ending up with a screen you cannot read well enough to correct.'
=> 'Spostalo poco alla volta. Esagerare in un colpo solo è il modo abituale di ritrovarsi con uno schermo troppo illeggibile per correggerlo.',
'Move the cursor down to Automatic Output.'
=> 'Porta il cursore su Uscita Automatica.',
'Move to Display and press RIGHT.'
=> 'Spostati su Display e premi DESTRO.',
'Move up to mA Output Range and press RIGHT.'
=> 'Risali su Range Uscita mA e premi DESTRO.',
'NAMUR NE43 is not symmetrical: 3.6 mA under range, 21 mA over. Both sit outside the 4-20 mA measuring band, which is the whole idea.'
=> 'NAMUR NE43 non è simmetrico: 3,6 mA sotto range, 21 mA sopra. Stanno tutti e due fuori dalla banda di misura 4-20 mA, ed è proprio questo il punto.',
'Nine cell types. The asterisk marks the one the instrument believes is fitted, set at the factory from the order.'
=> 'Nove tipi di cella. L\'asterisco segna quella che lo strumento crede montata, impostata in fabbrica secondo l\'ordine.',
'Now read the current at the control system. If it does not see 20 mA, the fault is in the loop, not in the measurement.'
=> 'Adesso leggi la corrente al sistema di controllo. Se non vede 20 mA, il guasto è nell\'anello, non nella misura.',
'O2 uA is the raw cell current, before any correction. On a ppm cell it should sit between 285 and 590 uA.'
=> 'O2 uA è la corrente grezza della cella, prima di qualsiasi correzione. Su una cella ppm deve stare fra 285 e 590 uA.',
'OUT LOCK is gone. The 4-20 mA output is proportional to the selected range again and follows the measurement.'
=> 'OUT LOCK è sparito. L\'uscita 4-20 mA è di nuovo proporzionale al range selezionato e segue la misura.',
'OUT LOCK on the measurement page means the output is not following the reading. This is how you put it back.'
=> 'OUT LOCK sulla pagina di misura vuol dire che l\'uscita non sta seguendo la lettura. Ecco come rimetterla a posto.',
'Open Calibration, then Frozen Output in CAL.'
=> 'Apri Calibrazione, poi Uscita Bloccata in CAL.',
'Open Calibration, then Sensor Life.'
=> 'Apri Calibrazione, poi Vita Sensore.',
'Open Calibration.'
=> 'Apri Calibrazione.',
'Open Custom Range, the third entry.'
=> 'Apri Range Personalizzato, la terza voce.',
'Open Display, then Adjust Contrast.'
=> 'Apri Display, poi Regola Contrasto.',
'Open Display, then Display Mode.'
=> 'Apri Display, poi Modo Display.',
'Open Display, then Temp. Meas. Unit.'
=> 'Apri Display, poi Unità Misura Temperatura.',
'Open O2 Range Display, the second entry.'
=> 'Apri Visualizzazione Range O2, la seconda voce.',
'Open Service, then Diagnostic.'
=> 'Apri Service, poi Diagnostica.',
'Open Service, then Force Output.'
=> 'Apri Service, poi Forza Uscita.',
'Open Service, then HW Info.'
=> 'Apri Service, poi Info Hardware.',
'Open Service, then Load Factory Def.'
=> 'Apri Service, poi Carica Impostazioni di Fabbrica.',
'Open Service, then Sensor Type.'
=> 'Apri Service, poi Tipo Sensore.',
'Open Settings, then Alarms.'
=> 'Apri Impostazioni, poi Allarmi.',
'Open Settings, then Damping.'
=> 'Apri Impostazioni, poi Smorzamento.',
'Open Settings, then Language. The menu structure is identical in every language, so this path works even when you cannot read the words.'
=> 'Apri Impostazioni, poi Lingua. La struttura del menu è identica in ogni lingua, quindi questo percorso funziona anche se non riesci a leggere le parole.',
'Open Settings, then ModBUS.'
=> 'Apri Impostazioni, poi ModBUS.',
'Open mA output, then mA Output Error.'
=> 'Apri Uscita mA, poi Errore Uscita mA.',
'Open mA output, then mA Output Range.'
=> 'Apri Uscita mA, poi Range Uscita mA.',
'Open mA output.'
=> 'Apri Uscita mA.',
'Open mA output. Manual and Automatic are chosen directly from this menu page.'
=> 'Apri Uscita mA. Manuale e Automatica si scelgono direttamente da questa pagina di menu.',
'Out uA is what the loop is actually carrying, in microamps. 9847 means 9.847 mA.'
=> 'Usc. uA è quello che l\'anello sta davvero portando, in microampere. 9847 vuol dire 9,847 mA.',
'Pick alarm 2 and press RIGHT.'
=> 'Scegli l\'allarme 2 e premi DESTRO.',
'Pick with UP and DOWN, confirm with RIGHT.'
=> 'Scegli con SU e GIÙ, conferma con DESTRO.',
'Press DOWN, LEFT, RIGHT to open the menu.'
=> 'Premi GIÙ, SINISTRO, DESTRO per aprire il menu.',
'Press DOWN. One tick appears in the top left corner, confirming the first key.'
=> 'Premi GIÙ. In alto a sinistra compare un trattino, che conferma il primo tasto.',
'Press LEFT. A second tick appears beside the first.'
=> 'Premi SINISTRO. Accanto al primo compare un secondo trattino.',
'Press RIGHT again to release the field, then move down to Threshold.'
=> 'Premi di nuovo DESTRO per rilasciare il campo, poi scendi su Soglia.',
'Press RIGHT. The asterisk moves onto Automatic Output and the current starts following the measurement again.'
=> 'Premi DESTRO. L\'asterisco si sposta su Uscita Automatica e la corrente ricomincia a seguire la misura.',
'Press RIGHT. The asterisk moves onto Custom, and only now is the new range active.'
=> 'Premi DESTRO. L\'asterisco si sposta su Custom, e solo adesso il nuovo range è attivo.',
'Press RIGHT. The asterisk moves onto the new range, and that is what makes it active.'
=> 'Premi DESTRO. L\'asterisco si sposta sul nuovo range, ed è questo che lo rende attivo.',
'Press RIGHT. The third tick completes the sequence and the main menu opens.'
=> 'Premi DESTRO. Il terzo trattino completa la sequenza e si apre il menu principale.',
'RIGHT again confirms. LEFT at either screen leaves the counter alone.'
=> 'DESTRO di nuovo conferma. SINISTRO, in una qualsiasi delle due schermate, lascia stare il contatore.',
'RIGHT asks for the reset. Do this only when a cell has actually been replaced.'
=> 'DESTRO chiede l\'azzeramento. Fallo solo quando una cella è stata davvero sostituita.',
'RIGHT confirms, LEFT leaves it alone.'
=> 'DESTRO conferma, SINISTRO lascia tutto com’è.',
'RIGHT confirms.'
=> 'DESTRO conferma.',
'RIGHT confirms. If the keys stop changing the figure, you have reached the limit the cell accepts, and the cell is the problem, not the setting.'
=> 'DESTRO conferma. Se i tasti smettono di cambiare la cifra, hai raggiunto il limite che la cella accetta, e il problema è la cella, non l\'impostazione.',
'RIGHT confirms. LEFT leaves at this point and nothing is changed.'
=> 'DESTRO conferma. SINISTRO esce a questo punto e non cambia niente.',
'RIGHT confirms. LEFT leaves it alone.'
=> 'DESTRO conferma. SINISTRO lascia tutto com’è.',
'RIGHT confirms. LEFT leaves the setting alone.'
=> 'DESTRO conferma. SINISTRO lascia stare l\'impostazione.',
'RIGHT confirms. LEFT would leave the calibration unchanged.'
=> 'DESTRO conferma. SINISTRO lascerebbe la calibrazione invariata.',
'RIGHT opens the entry under the cursor. RIGHT is the enter key.'
=> 'DESTRO apre la voce sotto il cursore. DESTRO è il tasto di invio.',
'RIGHT releases the field. LEFT returns to the alarm list.'
=> 'DESTRO rilascia il campo. SINISTRO torna alla lista allarmi.',
'RIGHT stores the value. The highlight clears.'
=> 'DESTRO memorizza il valore. L\'evidenziazione sparisce.',
'Range BEGIN stays at zero. Move to Range END and press RIGHT to edit it.'
=> 'Range INIZIO resta a zero. Spostati su Range FINE e premi DESTRO per modificarlo.',
'Say the cell has been changed from an A59014 to an A59002 for a lower range.'
=> 'Poniamo che la cella sia passata da una A59014 a una A59002 per un range più basso.',
'Scroll to the second screen.'
=> 'Scorri alla seconda schermata.',
'Select the type actually installed and confirm with RIGHT.'
=> 'Seleziona il tipo davvero installato e conferma con DESTRO.',
'Set the threshold to 200 ppm. The unit comes from the Display menu, it is not set here.'
=> 'Imposta la soglia a 200 ppm. L\'unità arriva dal menu Display, non si imposta qui.',
'Setting a high concentration alarm at 200 ppm.'
=> 'Impostare un allarme di alta concentrazione a 200 ppm.',
'Settings is the fourth entry of the main menu, Language the second of Settings.'
=> 'Impostazioni è la quarta voce del menu principale, Lingua la seconda di Impostazioni.',
'Slave is what you select to let a control system read the instrument.'
=> 'Slave è quello che si seleziona per far leggere lo strumento a un sistema di controllo.',
'Span gas is flowing and the reading has settled. In this example the certified bottle is 2000 ppm O2 in nitrogen.'
=> 'Il gas di span sta fluendo e la lettura si è assestata. In questo esempio la bombola certificata è a 2000 ppm di O2 in azoto.',
'Symptom: the display reads correctly but the control system shows a value that does not follow it. Start here.'
=> 'Sintomo: il display legge correttamente ma il sistema di controllo mostra un valore che non lo segue. Si parte da qui.',
'TREND plots the reading against time. Pick it when something is happening that the number will not show you.'
=> 'TREND traccia la lettura nel tempo. Sceglilo quando sta succedendo qualcosa che il numero non ti fa vedere.',
'That temperature comes from the thermistor inside the cell holder, so it is the temperature of the gas at the cell.'
=> 'Quella temperatura arriva dal termistore dentro il porta-cella, quindi è la temperatura del gas sulla cella.',
'The asterisk is back on Normal Mode and OUT LOCK clears from the measurement page.'
=> 'L\'asterisco è di nuovo su Modo Normale e OUT LOCK sparisce dalla pagina di misura.',
'The asterisk is on Manual Output, which is why the output is held.'
=> 'L\'asterisco è su Uscita Manuale, ed è per questo che l\'uscita è tenuta ferma.',
'The asterisk moves onto Only %.'
=> 'L\'asterisco si sposta su Solo %.',
'The asterisk moves to Automatic Output. This is the factory setting and the only correct one for normal operation.'
=> 'L\'asterisco si sposta su Uscita Automatica. È l\'impostazione di fabbrica è l\'unica corretta per il funzionamento normale.',
'The asterisk moves. From now on the output holds the last value read before the calibration, for two minutes.'
=> 'L\'asterisco si sposta. D\'ora in poi l\'uscita tiene l\'ultimo valore letto prima della calibrazione, per due minuti.',
'The asterisk moves. Nothing but the screen changes: the 4-20 mA output and the ModBus values are untouched.'
=> 'L\'asterisco si sposta. Non cambia niente oltre allo schermo: l\'uscita 4-20 mA e i valori ModBus restano intatti.',
'The asterisk moves. Nothing else in the instrument is affected, and the compensation itself is unchanged.'
=> 'L\'asterisco si sposta. Nient\'altro nello strumento ne risente, e la compensazione in sé resta invariata.',
'The asterisk moves. Skip this step after a cell change of a different type and the calibration will be wrong, because the two cells deliver very different currents.'
=> 'L\'asterisco si sposta. Salta questo passo dopo aver cambiato cella con una di tipo diverso e la calibrazione sarà sbagliata, perché le due celle danno correnti molto diverse.',
'The asterisk moves. The instrument now answers a ModBus master at 38400 baud, no parity, address 1.'
=> 'L\'asterisco si sposta. Adesso lo strumento risponde a un master ModBus a 38400 baud, nessuna parità, indirizzo 1.',
'The bottom line confirms the change. Remember to rescale the PLC to the same end points, or every value on the HMI will be wrong.'
=> 'La riga in basso conferma la modifica. Ricordati di riscalare il PLC sugli stessi estremi, altrimenti ogni valore sull\'HMI sarà sbagliato.',
'The bottom line shows the range the 4-20 mA output is scaled on. Here 20 mA means 100 ppm.'
=> 'La riga in basso mostra il range su cui è scalata l\'uscita 4-20 mA. Qui 20 mA vogliono dire 100 ppm.',
'The bottom line shows the range tied to the 4-20 mA output. Here it is 0-100 ppm, far too wide for a 0-5 ppm process.'
=> 'La riga in basso mostra il range legato all\'uscita 4-20 mA. Qui è 0-100 ppm, troppo largo per un processo da 0-5 ppm.',
'The counter starts again from zero. It does not reset itself when a cell is changed, so this step is yours.'
=> 'Il contatore riparte da zero. Non si azzera da solo quando si cambia la cella, quindi questo passo tocca a te.',
'The current reading on zero gas. With pure nitrogen flowing it should already be very close to zero.'
=> 'La lettura attuale sul gas di zero. Con azoto puro che fluisce dovrebbe essere già molto vicina a zero.',
'The factory setting is 30, which gives about 9.74 seconds to reach 63% of a step. It is a low-pass IIR filter on the reading.'
=> 'L\'impostazione di fabbrica è 30, che dà circa 9,74 secondi per raggiungere il 63% di un gradino. È un filtro IIR passa-basso sulla lettura.',
'The factory setting is about 50%, which suits most installations. The screen responds as you move, so you see the result before you commit to it.'
=> 'L\'impostazione di fabbrica è circa il 50%, che va bene per quasi tutte le installazioni. Lo schermo risponde mentre ti muovi, quindi vedi il risultato prima di confermarlo.',
'The filter acts on the displayed reading and on the output together. Raise it if the control system is seeing noise, lower it if a real excursion arrives too late to act on.'
=> 'Il filtro agisce insieme sulla lettura visualizzata e sull\'uscita. Alzalo se il sistema di controllo vede rumore, abbassalo se un\'escursione vera arriva troppo tardi per poterci fare qualcosa.',
'The firmware and hardware version, the serial number and the build date. Your instrument shows its own figures here. These are what to quote when you ask ADEV about a unit, along with the certificate supplied with it.'
=> 'La versione firmware e hardware, il numero di matricola e la data di produzione. Il tuo strumento qui mostra i propri dati. Sono quelli da citare quando chiedi ad ADEV di un\'unità, insieme al certificato fornito con essa.',
'The instrument accepts the correction. If the offset asked for is too large it answers CALIBRATION FAILED and keeps the previous calibration.'
=> 'Lo strumento accetta la correzione. Se lo scostamento richiesto è troppo grande risponde CALIBRATION FAILED e mantiene la calibrazione precedente.',
'The instrument asks a second time, because the counter cannot be put back once it is cleared.'
=> 'Lo strumento chiede una seconda volta, perché il contatore non si può riportare indietro una volta azzerato.',
'The instrument restarts and comes back with the settings it was supplied with.'
=> 'Lo strumento si riavvia e torna con le impostazioni con cui era stato fornito.',
'The label is highlighted while the value is being edited. Hold UP to reach 5.00 ppm.'
=> 'L\'etichetta resta evidenziata mentre si modifica il valore. Tieni premuto SU per arrivare a 5.00 ppm.',
'The label turns blue. Now UP and DOWN change the value.'
=> 'L\'etichetta diventa blu. Adesso SU e GIÙ cambiano il valore.',
'The list runs over four screens of five. The asterisk marks the range in use, today 0-100 ppm.'
=> 'La lista occupa quattro schermate da cinque. L\'asterisco segna il range in uso, oggi 0-100 ppm.',
'The main menu. Five entries, the same five on every OxyTrend.'
=> 'Il menu principale. Cinque voci, le stesse cinque su ogni OxyTrend.',
'The measurement page shows OUT LOCK the whole time the output is forced. Read it as a reminder, not as a fault.'
=> 'La pagina di misura mostra OUT LOCK per tutto il tempo in cui l\'uscita è forzata. Leggilo come un promemoria, non come un guasto.',
'The menus change at once. Nothing else does: the measurement, the output and every stored value are untouched.'
=> 'I menu cambiano subito. Nient\'altro: la misura, l\'uscita e ogni valore memorizzato restano intatti.',
'The number of days the cell has been in service. Read it against the expected life of the cell type before deciding anything.'
=> 'Il numero di giorni da cui la cella è in servizio. Leggilo rispetto alla vita attesa di quel tipo di cella prima di decidere qualsiasi cosa.',
'The percentage options offset the output by that percentage of the endpoint, symmetrically above and below.'
=> 'Le opzioni percentuali scostano l\'uscita di quella percentuale dell\'estremo, simmetricamente sopra e sotto.',
'The reading is 2.187 ppm. This menu decides the unit it is shown in, and nothing else.'
=> 'La lettura è 2,187 ppm. Questo menu decide l\'unità in cui viene mostrata, e nient\'altro.',
'The second screen names the cell type the instrument believes is fitted, and the supply voltage at its terminals.'
=> 'La seconda schermata indica il tipo di cella che lo strumento crede montata, e la tensione di alimentazione ai suoi morsetti.',
'The unit of the temperature in the corner of the measurement page. The factory setting is degrees Celsius.'
=> 'L\'unità della temperatura nell\'angolo della pagina di misura. Di fabbrica è gradi Celsius.',
'The vertical axis is the full scale currently selected. When the period runs out the plot starts again from the left and overwrites the previous trace.'
=> 'L\'asse verticale è il fondo scala selezionato in quel momento. Finito il periodo, il grafico riparte da sinistra e sovrascrive la traccia precedente.',
'This is the measurement page. The menu is reached with three keys pressed in a fixed order, through the glass.'
=> 'Questa è la pagina di misura. Al menu si arriva con tre tasti premuti in un ordine fisso, attraverso il vetro.',
'This is the step most people miss. Defining the range does not select it. Go back and choose it in mA Output Range.'
=> 'Questo è il passo che quasi tutti saltano. Definire il range non lo seleziona. Torna indietro e sceglilo in Range Uscita mA.',
'This is where the asterisk must stay for normal operation. Leave it on Automatic Output.'
=> 'È qui che l\'asterisco deve restare per il funzionamento normale. Lascialo su Uscita Automatica.',
'This is why the factory setting is Auto ppm/%. Leave it there unless you have a specific reason not to.'
=> 'Ecco perché l\'impostazione di fabbrica è Auto ppm/%. Lasciala lì a meno che tu non abbia un motivo preciso per non farlo.',
'Three modes. Normal Mode is the factory setting, where the output follows the measurement.'
=> 'Tre modalità. Modo Normale è l\'impostazione di fabbrica, in cui l\'uscita segue la misura.',
'Three options. The asterisk is on Auto ppm/%, the factory setting: ppm below 5000 ppm O2, percent above it.'
=> 'Tre opzioni. L\'asterisco è su Auto ppm/%, l\'impostazione di fabbrica: ppm sotto i 5000 ppm di O2, percento sopra.',
'Three settings. The asterisk marks the one in force. Off is the factory setting on an instrument supplied without an external I/O board.'
=> 'Tre impostazioni. L\'asterisco segna quella in vigore. Off è l\'impostazione di fabbrica su uno strumento fornito senza scheda I/O esterna.',
'To see what the wrong choice does, move down to Only % and confirm.'
=> 'Per vedere cosa produce la scelta sbagliata, scendi su Solo % e conferma.',
'Two values to set. Range BEGIN is the concentration that gives 4 mA, Range END the one that gives 20 mA.'
=> 'Due valori da impostare. Range INIZIO è la concentrazione che dà 4 mA, Range FINE quella che dà 20 mA.',
'Two ways of reading the same measurement. The factory setting is VALUE, the large figure.'
=> 'Due modi di leggere la stessa misura. L\'impostazione di fabbrica è VALORE, la cifra grande.',
'UP and DOWN move the cursor through the list.'
=> 'SU e GIÙ spostano il cursore lungo la lista.',
'UP and DOWN move the cursor. Past the last row the list pages to the next screen.'
=> 'SU e GIÙ spostano il cursore. Oltre l\'ultima riga la lista passa alla schermata successiva.',
'What the instrument reads now. The job is to make this figure match the certified concentration of the gas.'
=> 'Quello che lo strumento legge adesso. Il lavoro consiste nel far coincidere questa cifra con la concentrazione certificata del gas.',
'When the test is over, go back to Normal Mode. Leave it forced and the control system is reading a number nobody is measuring.'
=> 'Finita la prova, torna in Modo Normale. Lasciala forzata e il sistema di controllo sta leggendo un numero che nessuno sta misurando.',
'While the freeze is running the measurement page shows OUT LOCK. Note that the alarms are inactive for that whole time.'
=> 'Mentre il blocco è attivo la pagina di misura mostra OUT LOCK. Attenzione: per tutto quel tempo gli allarmi sono inattivi.',
'With None the output simply stops at the end of scale. The control system sees the same 20 mA at 10% O2 as it would at 20.9%, and cannot tell the two apart.'
=> 'Con Nessuno l\'uscita si ferma semplicemente al fondo scala. Il sistema di controllo vede gli stessi 20 mA al 10% di O2 che vedrebbe al 20,9%, e non sa distinguerli.',
'Worth doing when an instrument has been configured by several people and nobody is sure what it is set to. Write down what you need to put back first.'
=> 'Vale la pena farlo quando uno strumento è stato configurato da più persone e nessuno sa con certezza com\'e impostato. Annota prima quello che dovrai rimettere.',
);

our %missT_g;


# ---- the engine -----------------------------------------------------------
sub head {                      # the name after the dash in TITLE=
  my ($x) = @_;
  for my $m (\%T2, \%S, \%R) { return $m->{$x} if exists $m->{$x} }
  $missT_g{$x} = 1;
  return $x;
}

sub row {                       # one cell of a rows= list
  my ($r) = @_;
  return '' if $r eq '';
  if ($r =~ /^(.*?):(.*)$/) {   # label:value
    my ($l,$v) = ($1,$2);
    $l = $L{$l} // $R{$l} // $l;
    $v = $V{$v} // $v;
    return "$l:$v";
  }
  return $R{$r} // $S{$r} // $r;
}

my @src = glob 'tools/scenes/*.txt';
my ($files,%missC) = (0);

for my $f (@src) {
  (my $name = $f) =~ s{.*/}{};
  open my $h,'<:encoding(UTF-8)',$f or die "$f: $!";
  my @out;
  while (my $line = <$h>) {
    chomp $line;
    if ($line =~ /^TITLE=(.*)$/) {
      my $t = $1;                      # "ADEV OxyTrend  -  Zero Calibration"
      $t =~ s/(-\s+)(.+)$/$1 . head($2)/e;
      push @out, "TITLE=$t"; next;
    }
    if ($line !~ /\|/) { push @out, $line; next }

    my @part = split /\s*\|\s*/, $line;
    for my $i (1..$#part) {
      my ($k,$v) = $part[$i] =~ /^(\w+)=(.*)$/ or next;
      if    ($k eq 'title') { $v = head($v) }
      elsif ($k eq 'rows')  { $v = join ';', map { row($_) } split /;/, $v, -1 }
      elsif ($k eq 'hint' || $k eq 'sl' || $k eq 'sr') { $v = $F{$v} // $v }
      elsif ($k eq 'msg')   { $v = $M{$v} // $v }
      elsif ($k eq 'unit')  { $v = 'giorni' if $v eq 'days' }
      elsif ($k eq 'cap')   { if (exists $C{$v}) { $v = $C{$v} } else { $missC{$v} = 1 } }
      else { next }
      $part[$i] = "$k=$v";
    }
    push @out, join ' | ', @part;
  }
  close $h;
  # A BOM, because the renderer reads the scene with .NET ReadAllLines,
  # which falls back to the ANSI code page when there is none, and the
  # Italian captions would come out as mojibake.
  open my $o,">:raw","tools/scenes/it/$name" or die $!;
  print $o "\x{ef}\x{bb}\x{bf}";
  print $o encode_utf8("$_\n") for @out;
  close $o;
  $files++;
}

print "$files scene tradotte in tools/scenes/it/\n";
for my $t (sort keys %missT_g) { print "  titolo non mappato: $t\n" }
for my $c (sort keys %missC)   { print "  didascalia non mappata: $c\n" }
