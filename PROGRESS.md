# fb-bike-game — punto di ripresa del 21 dicembre 2026

## Stato corrente

Branch `main`, allineato a `origin/main` e pulito prima di questo aggiornamento. Ultimo codice verificato `c532a82` (finiture), preceduto da `2d071fc` (Negozio e Officina) e `fe3c61e` (ciclista e fluidità Linux). La versione è giocabile. Restano aperti il collaudo su hardware reale e il bilanciamento. Nessun caricamento esterno del gioco.

## Come riprendere

1. Leggere AGENTS.md e ROADMAP.md, poi controllare `git status -sb` e `git log -5 --oneline`. Non sovrascrivere eventuali modifiche successive. Il registro sotto indica il commit del gioco, non quello del documento.
2. Su questa macchina Godot 4.7 e template sono in .localdev, esclusa da Git. Da clone pulito seguire [la guida tecnica](docs/DEVELOPMENT.md) e fare il primo import. Non cancellare .localdev/data, contiene i progressi nativi.
3. Avviare `./tools/run.sh`. Verificare con `./tools/test.sh` (profilo isolato) e `./tools/package-web.sh`. Avviare `./tools/serve-web.sh` e aprire http://127.0.0.1:8080/web/. Il server non è richiesto dai test Playwright.
4. Eseguire `node tests/browser.cjs` per la corsa e `node tests/browser.cjs --workshop` per il percorso touch. Controllare le immagini generate in /tmp. Per le prestazioni native usare `./tools/capture.sh --bench`. Senza opzione lo script rigenera anche le immagini in promo.
5. Affrontare P0 in [ROADMAP.md](ROADMAP.md). A ogni traguardo aggiornare questi documenti, eseguire le verifiche, controllare il diff e l'identità noreply, poi Conventional Commit e push sul branch corrente. Mai force push, merge automatici o pubblicazione esterna. Non inserire dati personali, guide di piattaforme, cache, ZIP o profili in Git.

## Funzionalità implementate

- Godot 4.7 Compatibility, GDScript, WebGL 2 single-thread. Scena scenes/main.tscn, coordinamento UI, input e camera in scripts/main.gd. Italiano e inglese in data/text.json. Cruscotto con velocità massima, record, contachilometri, saldo, monete totali e ultima corsa.
- scripts/race.gd e world.gd gestiscono tre corsie, partenza a 40 km/h, salti, posizione aerodinamica, energia, pendenze, traffico iniziale garantito, buche e dossi. Il dosso toglie il 28% della velocità. In discesa da chinati l'accelerazione positiva aumenta dello 0,01%. Cinque bonus, tutorial, pausa e riavvio.
- Ciclista e bici procedurali, shader in scripts/kit, 14 segmenti riciclati, fondali originali e audio sintetico. Conservare ambiente e bici approvati dall'utente.
- Negozio con prezzi, anteprima 3D, confronto, acquisto e montaggio. Usare il nome **Officina**. 10 bici, 5 ruote, 6 scarpe, 5 caschi e 20 divise con sei tagli. Le prestazioni in data/rules.gd sono indipendenti dalle finiture.
- scripts/profile.gd salva user://profile.json v3. La v1 ricostruisce le monete raccolte, la v2 introduce il cruscotto, la v3 salva la finitura per articolo. Il colore RGBA costa 25 FB, la grafica 50 FB, insieme 75 FB. Anteprima gratuita, conferma esplicita, tre motivi e griglia 8×8. Anche tornare all'originale costa se modifica la finitura. L'alpha controlla la copertura della vernice.

## Verifiche su c532a82

- Godot headless, 20.502 asserzioni e zero fallimenti. Sono inclusi controlli ripetuti su 10.003 ondate, acquisti e salvataggi, editor RGBA, addebiti, disegno in corsa e riavvio. Simulazione di 600 s a passo fisso, 9.946,16 m, zero collisioni seguendo le monete, tre esaurimenti, picco di 49 elementi.
- Chromium SwiftShader da sottocartella. Percorso touch più recente a 960×540 con selezione divisa, cambio tinta, motivo, disegno e annullamento. Verifiche precedenti di corsa, pausa e ridimensionamento anche a 1280×720 e 1040×730. Pagamento verificato in Godot headless. Sul desktop Intel UHD la prova nativa con le finiture ha misurato 601 frame in 10,015 s a 1280×720.
- builds/fb-bike-game.zip locale con dieci file, 13.106.802 byte compressi e 42.877.792 estratti. Dettagli e limiti in [docs/QA.md](docs/QA.md).

## Problemi noti e lavoro in corso

- Rendering software Chromium molto lento, circa 1,84 callback/s in una prova precedente. Sotto 4 FPS la simulazione rallenta perché il recupero è limitato a 250 ms. Non estrapolare questo risultato ai browser con GPU. Su Linux VSync disabilitato e limite 60 FPS dopo uno stallo senza focus.
- Il sandbox può bloccare i socket dell'editor e dei test. L'export è riuscito comunque. Verificare sempre esito e ZIP. Il driver NVIDIA non si è inizializzato nelle prove native, eseguite su Intel.
- La persistenza delle personalizzazioni alla riapertura del browser, gli errori di scrittura, il consumo di memoria 3D prolungato e i dispositivi fisici richiedono altre prove. La v1 non conserva le monete dell'ultima corsa. I modelli restano stilizzati.
- Nessuna modifica di gameplay incompleta al checkpoint. Prossimo lavoro sulla sicurezza degli acquisti in caso di salvataggio non disponibile, poi test persistenti del browser. Lo stato aggiornato delle priorità è in ROADMAP.md.

## 2026-12-22 — Catalogo e modelli 3D

- Elenco scorrevole in negozio e officina. Cinque varianti di occhiali in Ciclista con primo piano e salvataggio locale. I profili con sette parametri estetici conservano le scelte e ricevono Oceano.
- Rivisti trasmissione, freni, cavi, guanti, viso, casco e scarpe. Buche con cinque fasce di profondità simulata, bordi spezzati e crepe ramificate. Nuovi dettagli su coni, barriere, tronchi e bonus.
- Il limite di 40 km/h riguarda il tachimetro in corsa. Velocità reale, distanza e record restano invariati. La buca resta una superficie sopra la strada e le collisioni sono invariate.
- Godot 4.7 Compatibility, tools/test.sh con 20.516 controlli e zero errori. tools/package-web.sh completato senza errori al secondo passaggio con socket locale disponibile. Chromium con touch emulato e rotellina, tests/browser.cjs --workshop completato. Verificate visivamente la selezione Da Crono 10/10 e le lenti Ambra. Nessuna misura su telefono fisico o verifica visiva di ogni ostacolo.

## 2026-12-22 — Confronto grafico e prove di gara

- Tre passaggi con tools/test.sh e tools/capture.sh --review. Sei viste temporanee a 1280×720 per confrontare negozio, buche e bonus senza modificare le immagini promozionali.
- Migliorati cambio posteriore, catena, borraccia, marchio su entrambi i lati, cinturini e tallone delle scarpe e cinghie del casco. Fondo della buca più scuro, ombra sul bordo e ammiraglia centrata nel bonus. Collisioni invariate.
- Godot 4.7 Compatibility. Due passaggi da 20.516 controlli e uno da 20.518, zero errori. Aggiunti test di migrazione dell'aspetto e rallentamento sotto i 40 km/h. Pacchetto Web verificato con tools/package-web.sh.
- Test di gara Chromium completato senza errori rilevati dallo script. Solo 1,38 callback RAF/s a 960×540 con rendering software. Benchmark nativo a 1280×720 con qualità media, 508 frame in 10,014 s (50,7 fps). Prove diverse, non rappresentative di un telefono fisico.

## 2026-12-22 — Strada, paesaggio e traffico

- Materiale continuo per asfalto, tracce, vernice e ghiaia. Coordinate ancorate al percorso, texture di rumore locale con mipmap. Eliminati sei blocchi per tratto di cinque metri.
- Chiome irregolari con rami e fogliame, erba, filari, casali, guardrail e segnaletica. Carrozzeria della berlina a sezioni, fanali, portelloni, dettagli moto, rocce e tronchi. Regolata la luce.
- Quattro passaggi di tools/test.sh con 20.518 controlli superati per passaggio. Esaminate anche le due nuove inquadrature di traffico e ostacoli in tools/capture.sh --review. Il test dispone gli ostacoli per confronto e non rappresenta una sequenza di gioco. Prova nativa media a 1280×720 con 584 frame in 10,006 s. Paesaggio lontano ancora su fondale, profondità delle buche simulata.
- tools/package-web.sh completato, archivio locale verificato. Nessuna risorsa remota aggiunta.

## 2026-12-22 — Modelli del ciclista e della bici

- Ricostruiti tubi, forcella, manubrio, corona e pignoni dentati, raggi, sella e pedali. Volto scolpito, visiera riflettente su fondali locali, calotte ventilate, tessuti e suole. Nuove forme per borraccia, gel e monete.
- In Chromium software la prima scena aggiornata ha completato la prova senza errori ma a soli 0,67 callback RAF/s. Ridotte le geometrie della vegetazione distante. Il benchmark nativo medio ha poi registrato 585 frame in 10,018 s a 1280×720. Misure in ambienti diversi.
- Risolto un errore di compilazione dello shader della vernice individuato durante il controllo grafico. Verificate le anteprime delle cinque categorie, del viso, della finitura personalizzata e degli oggetti stradali. tools/test.sh con 20.518 controlli superati, tools/package-web.sh completato. Grafica ancora stilizzata in parte, soprattutto mani e veicoli commerciali.

## 2026-12-22 — Potenza e velocità

- Profilo sintetico con pendenze aggregate su campioni di 100 m. Nessuna coordinata, traccia o informazione personale nel repository. Il GPX non conteneva tempi o misurazioni di potenza.
- Unico valore di velocità per HUD, avanzamento e record. Watt ai pedali simulati, ruota libera e cadenza coerenti, barra della riserva separata. Invariati i record storici. Risultati a regime con bici base in aria ferma.
- In piano 41,6 km/h e 330 W. Al +6,54% 22,0 km/h e 394 W. Al −6,37% 60,3 km/h e 56 W. Al −8,64% 68,5 km/h e 0 W. Circuito sintetico senza bonus con riserva piena a 38,3 km/h medi e 56,5 km/h di punta. Stime di gioco, senza vento, frenate per curve o scia reale.
- Confronto di massima con le medie delle tappe 10 e 14 del Tour 2024 e la discesa del Monginevro nella tappa 4. tools/test.sh completato con 20.539 controlli, tools/package-web.sh completato.

## 2026-12-22 — Tre inquadrature di riferimento

- Vista laterale della bici da sola in Negozio, Aero bianca con piantone scuro, foderi ribassati e cerchi profilati. Vista anteriore a tre quarti in Officina, presa sulle leve, casco ventilato color menta, visiera e scarpe. Il pulsante 3D permette di ruotare il modello ingrandito. In gara la camera segue la tangente dietro il ciclista, spostata a sinistra.
- Controllate le immagini locali delle tre corsie, del salto, del traffico, dei bonus e della configurazione. Il campione in officina usa elementi equipaggiati soltanto nel test. Nessuna fotografia di riferimento aggiunta al progetto. Il rendering resta una ricostruzione 3D, con fondali di officina e orizzonte bidimensionali.
- Godot 4.7 Compatibility. tools/test.sh con 20.594 controlli superati, inclusi 16 angoli di rotazione. tools/package-web.sh completato. Benchmark nativo a qualità media, 570 frame in 10,005 s a 1280×720.
- Due tentativi Chromium interrotti durante la cattura. La diagnostica ha rilevato rallentamenti in lettura delle immagini. Ultimi test di gara e officina in Chromium completati senza errori rilevati dallo script. Controllato il ritorno dal 3D alla decima bici. Timeout delle catture portato a 90 s.
- In Web a qualità media, sei frame consecutivi sopra 95 ms riducono temporaneamente risoluzione 3D, ombre e vegetazione in gara. Al rientro nel menu si ripristina la qualità selezionata. Chromium software a 960×540 da 0,85 a 1,58 callback RAF/s, ancora insufficiente. Mancano misure su telefono e browser con accelerazione hardware.

## 2026-12-22 — Ripristino della visuale posteriore e gamma dopo Aero

- Ripristinati posizione, inseguimento, orientamento e campo visivo di gara del commit 2cac609. Confermati allineamento centrale e altezza con test e immagine di gara.
- Conservate le proporzioni della Aero. Sei geometrie derivate con foderi ribassati, raccordi e sezioni diversi. Da Crono con posteriore lenticolare, trama in carbonio, forcella rossa, prolunghe e appoggi per gli avambracci. Il disco resta sulla Crono cambiando cerchio. Prezzi e statistiche invariati.
- tools/capture.sh --models per confronti temporanei di profili e caschi. tools/test.sh con 20.606 controlli superati, tools/package-web.sh completato. I riferimenti fotografici restano fuori dal progetto.

### Caschi 3D
- Calotte distinte, aperture sagomate e inserto interno per Aero e Ventilato. Crono con coda rastremata, copertura delle orecchie e visiera integrata.
- Godot 4.7 Compatibility, 20 616 controlli superati, pacchetto web generato. Verificate catture laterali, posteriori e in posizione da crono. Le aperture sono ritagli dello shader e le forme sono ricostruzioni procedurali.

### Manubrio 3D
- Piega stradale continua, leve, coprileve e nastro procedurale. La Crono conserva le prolunghe. Vista Manubrio in 3D con rotazione indipendente e ritorno alla vista intera.
- Corretto il taglio della leva nella cattura iniziale. Verificate immagini native con e senza ciclista e inquadratura della piega stradale su 16 angoli. Godot 4.7 Compatibility, tools/test.sh con 20.716 controlli superati, tools/package-web.sh con ZIP verificato. Socket dell'editor bloccato nella sandbox durante l'export. Nessuna prova della nuova vista su browser o telefono.

### Compatibilità richiesta
- Destinazione principale Web su Windows, macOS, Linux e Android. Build Web e avvio locale da Linux e Windows. Documentata la procedura PowerShell da collaudare. Il solo preset disponibile è Web.
- La validazione su Linux non copre gli altri sistemi. Restano da verificare avvio, input, salvataggi e prestazioni nei browser sui dispositivi di destinazione.
- Su Linux tools/test.sh ha superato 20.716 controlli e tools/package-web.sh ha generato e verificato lo ZIP.

### README su GitHub
- Indice, avvio locale, comandi e vista Manubrio. Verificati in locale i riferimenti ai file, le ancore e cinque immagini PNG. Nessun nuovo collaudo multipiattaforma.
- tools/test.sh con 20.716 controlli superati e tools/package-web.sh con ZIP verificato.

### Demo sviluppatore Web
- `./build.sh --dev-demo --run` genera WebDemo e avvia il server locale. Preset, cartella e ZIP distinti dalla versione normale. Profilo in memoria con 46 articoli, Da Crono equipaggiata e 99.999 FB. I record e i traguardi partono da zero.
- Godot 4.7 Compatibility, tools/test.sh con 20.766 controlli superati, inclusi selezione dell’intero catalogo, verniciatura e integrità del salvataggio normale dopo una gara demo. Verificati entrambi gli ZIP con tools/package-web.sh. Avvisi sui socket dell’editor in sandbox durante l’export.
- Chromium locale con node tests/browser.cjs --dev-demo, verificati menu e Officina. Non provati Windows, macOS e Android. Il test Chromium usa un server temporaneo dedicato.

### Home e tipografia
- Ubuntu Sans variabile locale per titoli, valori e comandi della home. Quadrante con ghiera, contachilometri incassato e tacche graduate. Inquadratura a tre quarti, luce calda e ombre di contatto sulle ruote. Lo sfondo resta bidimensionale e il ciclista è un modello procedurale.
- Controllate catture native IT/EN a 960×540 e aggiornata promo/home.png a 1600×900. Chromium demo a 960×540, verificate home e apertura Officina. Nessun dispositivo mobile fisico provato.
- Godot 4.7 Compatibility, tools/test.sh con 20.854 controlli superati. tools/package-web.sh e build demo completati, licenza verificata in entrambi gli ZIP. Avvisi sui socket dell’editor in sandbox.

### Avvio locale della build
- Su Linux --run verifica i prerequisiti locali, avvia il server e tenta di aprire il browser sulla versione scelta. Il server segnala la porta occupata e disabilita la cache HTTP. Verificato il messaggio al secondo avvio.
- tools/test.sh con 20.854 controlli e tools/package-web.sh completati. Chromium ha caricato entrambe le versioni dal server locale. Dopo la modifica, ./build.sh --run ha aperto il browser con risposte HTTP 200 per HTML, JS, WASM e PCK. Nella sandbox la creazione del socket è negata, test di avvio eseguito fuori dalla sandbox. Causa del problema originario sul dispositivo del giocatore non confermata.

### Riavvio con porta occupata
- Fermato il server lasciato attivo nella prova precedente. Il comando Linux riutilizza il server della stessa cartella builds, altrimenti cerca una porta libera da 8080 a 8099. Una porta diversa implica un’origine diversa per i salvataggi del browser.
- tests/server.py superato con gioco e demo sulla stessa porta, prima su 8080 e poi su 8081 con un altro server su 8080. I processi di prova sono stati chiusi. tools/test.sh con 20.854 controlli superati, tools/package-web.sh e build demo con ZIP verificati. Prove locali su Linux.

### Occhiali del ciclista
- Cinque modelli procedurali ispirati ai riferimenti forniti, tinta originale e cinque alternative. Prezzi iniziali in FB scelti secondo l’ordine richiesto. Da vista incluso, Deka 100, Sutor 200, Icons 350, K 500. Le immagini di riferimento restano fuori dal repository.
- Anteprima ruotabile e acquisto da Ciclista. Il casco Crono blocca le modifiche e mostra la visiera integrata. Modello e tinta tornano cambiando casco. Articoli disponibili in demo dopo il cambio del casco.
- Godot 4.7 Compatibility, tools/test.sh con 20.894 controlli superati, tools/package-web.sh e build demo verificate. Controllate le sei catture native e il percorso touch emulato fino a Icons in Chromium. Nessuna prova fisica su telefono. Forme e riflessi sono approssimazioni grafiche.

### Pendenze visibili
- Rotazione comune di strada, ciclista, traffico e scenario con risposta progressiva fino a 75° visivi al ±10%. La camera segue parte della rotazione per mantenere visibili corsie e ostacoli. Profilo fisico, potenza e velocità invariati.
- tools/capture.sh --slopes per cinque campioni reali e due estremi simulati. Il circuito attuale va da −8,64% a +8,33%. Controllati il fondale e la posizione del ciclista, inclusi salto e volo nei test automatici.
- Godot 4.7 Compatibility, tools/test.sh con 20.956 controlli superati, tools/package-web.sh e build demo verificate. Verifica visiva nativa, senza dispositivo mobile.

### Occhiali nel Negozio
- Sesta scheda con cinque modelli, anteprima, tinte e acquisto condiviso con Ciclista. Con casco Crono i modelli restano elencati, con avviso e collegamento ai caschi posseduti. Aggiornate le immagini del README.
- tools/test.sh con 20.972 controlli superati, tools/package-web.sh e build demo verificate. Controllate le due varianti native e in Chromium il passaggio da Negozio a Occhiali, Icons e Divise con touch emulato. Non provato su telefono fisico.

### Occhiali in Officina
- Sesta scheda per equipaggiare i modelli posseduti, ruotare l’anteprima e cambiare tinta gratis. Il passaggio tra Negozio e Officina mantiene la categoria. Con la visiera Crono il pulsante Caschi apre la selezione del casco.
- Godot 4.7 Compatibility, tools/test.sh con 20.985 controlli superati, tools/package-web.sh e build demo verificate. In Chromium con touch emulato, passaggio da Crono a Classico e conferma di Icons Oceano dall’Officina a saldo invariato. Nessun telefono fisico provato.

### Volto 3D e scelta del sesso
- In Ciclista si sceglie Maschio o Femmina. Il primo piano ruotabile nasconde gli accessori, Vista intera ripristina casco e occhiali. La scelta gratuita resta nel profilo e non incide sulle prestazioni. I salvataggi precedenti mantengono le personalizzazioni e partono dal modello maschile.
- Nuove geometrie procedurali di testa, orecchie e collo, rilievi facciali e materiali per occhi, pelle, barba e capelli. La statura non deforma il cranio. Il riferimento fotografico è rimasto esterno. La resa è stilizzata, con occhi e peluria disegnati dallo shader.
- Godot 4.7 Compatibility. tools/test.sh con 21.025 controlli superati, tools/package-web.sh e build demo verificate. tools/capture.sh --faces e --glasses per ritratti, profili e accessori. In Chromium con touch emulato provati cambio del sesso, capelli e vista intera. Controllo finale dei cinturini in nativo. Nessuna prova fisica su telefono.

## 2026-12-22 — Ritmo, riserva e traffico
- Verificati 24.802 punti del GPX, circa 259,47 km. I percentili su 100 m confermano il circuito sintetico. Mancano tempi e potenza, quindi i valori sono stime a regime. Con configurazione da crono di riferimento si ottengono 40,9 km/h a 245 W in piano, 19,2 km/h a 319 W al +6,54% e 66 km/h in ruota libera al −6,37%.
- Tempo simulato da 1× a 1,7× entro 2.400 m, comandi e durata dei bonus in secondi reali. Gruppi di ostacoli ogni 34–36 m iniziali fino a 29–31 m. Rifornimenti prima del cambio di corsia. Perdita di potenza sotto il 60% e arresto a zero.
- Godot 4.7 Compatibility, tools/test.sh con 21.032 controlli superati. Senza raccolte la bici si ferma a 0 W e 0 km/h. Seguendo le monete per 600 s con seme fisso, 9.315 m senza incidenti o esaurimento. La simulazione non misura la difficoltà percepita da un giocatore. tools/package-web.sh ha verificato il pacchetto da 10 file.

## 2026-12-22 — Verde chiaro e selettore HSV
- Accento #45d675 per interfaccia, dettagli 3D e inchiostro predefinito. In Officina il ColorPicker HSV di Godot gestisce colore e inchiostro con anteprima immediata. Copertura separata da 0 a 255, formato dei salvataggi invariato.
- tools/test.sh ha superato 21.036 controlli. Verifica visiva con tools/capture.sh --review a 1280×720, inclusa la separazione fra selettore e copertura. Nessuna prova su dispositivo touch fisico.
- tools/package-web.sh ha verificato il pacchetto Web da 10 file.

## 2026-12-22 — Rotazione del ciclista
- La configurazione mantiene l’angolo durante le modifiche, anche passando agli occhiali dal viso. All’ingresso da altri menu si usa ancora l’angolo iniziale. Lo zoom automatico per altezza e corporatura resta attivo.
- tools/test.sh con 21.046 controlli superati, inclusi cambi consecutivi di capelli, viso, corporatura e occhiali dopo la rotazione. tools/package-web.sh ha verificato il pacchetto da 10 file. Verifica automatizzata in Godot, senza prova manuale nel browser.

## 2026-12-22 — Postura della Da Crono
- In corsa la bici Da Crono mantiene la posizione raccolta per animazione, discesa e passaggio sotto barriere e rimorchi con varco. Il salto rimane disponibile. Sulle altre bici la postura si attiva manualmente.
- tools/test.sh con 21.052 controlli superati, inclusi ostacoli dopo la durata normale di S, camion, salto e cambio bici. tools/package-web.sh ha verificato il pacchetto da 10 file. Test automatici in Godot, senza prova manuale nel browser.

## 2026-12-22 — Ritratto della ciclista
- Nuovo profilo di mandibola, mento, zigomi e naso. Occhi castani, palpebre e labbra rivisti. Ciocche ondulate 3D nelle lunghezze 3 e 4 in primo piano, raccolte con casco. Riferimento fotografico escluso dal progetto.
- Godot 4.7 Compatibility, tools/capture.sh --faces con viste frontale, di tre quarti e laterale a 1280×720. tools/test.sh con 21.054 controlli superati e tools/package-web.sh con 10 file verificati. Resa stilizzata, senza simulazione fisica delle ciocche. Verifica visiva sul desktop.

## 2026-12-22 — Proporzioni dei caschi
- Ridotti larghezza, altezza e sbalzo posteriore dei cinque modelli. Larghezza adattata al viso, profilo Crono accorciato, visiera ridimensionata, cinturini dietro le orecchie e regolazione sulla nuca per i caschi stradali. Testa leggermente sollevata in posizione raccolta, collisioni invariate.
- tools/test.sh con 21.066 controlli superati, inclusi rapporto casco/testa, tre larghezze e ingombro della visiera. tools/package-web.sh ha verificato 10 file. Controllo grafico desktop con tools/capture.sh --models a 1280×720, inclusa la visuale posteriore in gara. Non sono state esaminate visivamente tutte le combinazioni di volto e accessori.

## 2026-12-22 — Ciclista nella demo Web
- Il primo piano costruisce solo busto e testa. Sul Web limita la risoluzione 3D del ritratto, disabilita ombre e MSAA nel primo piano e riduce i ridisegni nel configuratore. L’interfaccia mantiene la propria risoluzione. La qualità scelta viene ripristinata all’uscita.
- Firefox, profilo temporaneo e demo originale con ritardi visibili fra clic ravvicinati. Nessun blocco permanente riprodotto. Demo rigenerata tramite build.sh --dev-demo --run con apertura separata in Firefox. Verificati cambio personaggio, lunghezza capelli, vista intera e menu su finestra ampia. Non verificato il profilo Firefox personale.
- tools/test.sh con 21.067 controlli superati. tools/package-web.sh e pacchetto demo verificati. tests/browser.cjs --faces superato in Chromium con input touch sia normale sia --dev-demo, inclusi controlli sui pixel di selezione e capelli.

## 2026-12-22 — Profilo del mento
- Rimodellata la mandibola dei due volti, con base del mento più larga e arrotondata, passaggio più morbido sotto le labbra e ombra verso il collo. Attenuata la grana della barba e adattati i cinturini.
- tools/test.sh con 21.067 controlli superati. tools/package-web.sh ha verificato il pacchetto Web. Controllo grafico Godot 4.7 Compatibility con tools/capture.sh --faces e --models, viste frontali, laterali e di tre quarti. Resa stilizzata, verificata a 1280×720 su desktop.

## 2026-12-22 — Avvio della demo Web
- Simulando IndexedDB senza risposta in Chromium, la demo precedente attendeva l’apertura del database. La demo impacchettata ora usa solo memoria temporanea e offre un pulsante di ricarica dopo 20 s di attesa. Nessuna modifica alla persistenza della carriera normale.
- Ridotto il carico 3D del menu Web in qualità automatica e della configurazione Ciclista. Firefox con profilo temporaneo ha raggiunto il menu e consentito modifiche anche a finestra grande. In precedenza una prova aveva mostrato il menu fermo. Nessuna conferma della causa sul profilo personale.
- tools/test.sh con 21.067 controlli superati, tools/package-web.sh e build.sh --dev-demo --run verificati. Chromium --faces --dev-demo superato con IndexedDB sospeso dopo la modifica del caricatore. Verifica finale in Firefox su demo rigenerata.

## Gameplay 2.0 — Fase 1
- Sei missioni in configurazione centrale. Progresso dai dati di carriera e dal record di monete per corsa. Profilo v3 esteso con best_coins e claimed. Per i salvataggi precedenti il solo dato recuperabile per il record di monete è last_coins.
- tools/test.sh con 21.102 controlli superati, tools/package-web.sh verificato. Consolidamento alla conclusione della corsa. Riscossione e interfaccia previste nella seconda fase.

## Gameplay 2.0 — Fase 2
- Sezione Missioni in Statistiche e Obiettivi. Sei premi una tantum per 350 FB complessivi, senza incrementare le raccolte su strada. Stato e saldo persistono nella stessa scrittura. Notifiche in coda durante la gara e completamenti finali nel riepilogo.
- tools/test.sh con 21.131 controlli superati, tools/package-web.sh verificato. Controllo grafico tools/capture.sh --review a 1280×720. Nessuna prova su telefono fisico.

## Gameplay 2.0 — Fase 3
- Febbre dell’oro aggiunge tre monete per gruppo per 15 s. Zona pericolosa aggiunge due monete e un cono fuori dalla corsia sicura per 20 s. Sorteggio dal metro 500, pausa minima di 12 s e rimozione degli elementi temporanei a fine evento o corsa.
- tools/test.sh con 21.152 controlli superati. Una simulazione di 600 s ha percorso 9.269 m senza incidenti né esaurimento. Fermate le voci audio alla chiusura del test di riscossione per evitare riferimenti pendenti. Bilanciamento da provare su dispositivo fisico.
- Pacchetti Web e demo verificati. Le prime letture del report Web delle fasi 1 e 2 erano obsolete. Eseguito nuovamente tools/package-web.sh in cartelle isolate dai commit 070f10c e 2c889c9 con esito positivo per entrambe le versioni.

## Build Web su Vercel
- Aggiunto `tools/vercel-build.sh` per installare Godot 4.7 e il template Web senza thread nel job Linux, più `GODOT_BIN` configurabile in `tools/build-web.sh`. Documentati comando e output `builds/web` in `docs/DEVELOPMENT.md`.
- `tools/test.sh`: 21.152 controlli superati. `tools/package-web.sh`: archivio Web verificato, 10 file e 13,6 MB compressi.
- Limite: il packaging locale è passato, ma il download delle release e l’esecuzione nel runtime Vercel non sono stati verificati qui.
- Diagnosi dal log Vercel: gli script usano `.localdev/data` come `XDG_DATA_HOME`, ma il primo installer metteva i template nel percorso standard. Corretto l’installer per installare entrambi i template Web nel percorso effettivamente consultato da Godot.
- Seconda diagnosi dal log Vercel: il preset usa anche il percorso personalizzato `res://.localdev/web_nothreads_release.zip`. L’installer ora copia il template release anche in quel percorso. Test con 21.152 controlli e packaging Web verificato.

## Web e telefono verticale
- Menu, inquadratura e HUD dedicati agli schermi verticali. Adattati pannelli, pausa, tutorial e swipe. Desktop in 16:9.
- Audio sintetizzato durante la build Web. La prima gara inizializza la strada e può ancora causare una pausa. Geometria riutilizzata tra i cambi di tratto, dettaglio Web ridotto, limite ai pixel del 3D e riduzione automatica del carico in qualità media.
- Godot 4.7 Compatibility. tools/test.sh ha superato 21.160 controlli. tools/package-web.sh ha verificato 10 file e 13,9 MB compressi. Il WASM passa da 39,5 MB grezzi a 10,1 MB con gzip per Vercel. La dimensione trasferita prima su Vercel non è nota.
- Chromium locale a 960×540 con SwiftShader, singola finestra di misura di 5 secondi per build. requestAnimationFrame è passato da 1,55 a 2,26 callback/s. Il rendering software resta lento. Nessuna misura su GPU fisica o telefono, né verifica del deploy o dei tempi reali di rete.
- Chromium con WASM gzip e intestazioni simulate localmente. Verificati menu, gara, cambio corsia e avanzamento tutorial a 390×844, pausa e ridimensionamento a 360×640 senza bande laterali.

## Build locale Linux
- Rimossa la rimozione incondizionata della cache audio. Il generatore la riscrive a ogni build, verifica la scrittura e serializza gli accessi con flock.
- Godot 4.7 Compatibility, tools/test.sh con 21.160 controlli superati, tools/package-web.sh con 10 file e 13,9 MB compressi. Seconda build con ./build.sh --run e cache presente. Pagina locale e WASM raggiungibili via HTTP, MIME application/wasm. Apertura automatica della finestra disattivata per la prova.

## Pagina download Vercel
- builds/site contiene il sito statico e due ZIP x64 con programma, dati e licenze. Windows 41,5 MB e Linux 31,9 MB. Verificati struttura, firme dei formati e integrità ZIP. Avvio Linux headless dopo estrazione. Windows non eseguito né firmato.
- Chromium a 320, 390, 768 e 1440 px, due download e due pulsanti disabilitati. Gioco online e APK Android richiedono URL pubblici in site/links.json. Nessuna risorsa remota necessaria alla pagina.
- tools/build-site.sh, tools/test.sh (21.160 controlli) e tools/package-web.sh completati. La prova locale usa i template Godot 4.7 già scaricati. La pubblicazione dipende dalla pipeline Vercel.

## Android, terreno e missioni
- Godot 4.7 Compatibility. Build locale firmata ARM64 1.0.0, identificativo it.fbbike.game, orientamento verticale e nessun permesso Internet. Verifiche apksigner v2/v3, zipalign e manifest superate. Nessuna pubblicazione dell’APK e nessuna prova su telefono fisico. Chiave privata esclusa dal repository.
- Campi solidali ai tratti riciclati, colori del terreno indipendenti dal cielo. Acquisizioni in piano, salita e discesa. I modelli raggruppano le parti rigide e il livello medio adatta il dettaglio anche su desktop. Benchmark nativo a 1280×720 su grafica integrata, qualità media, circa 10 secondi per prova. Da 26,3 a 36,6 FPS prima delle nuove missioni. Risultato indicativo, nessuna garanzia di 60 FPS.
- 30 missioni in cinque livelli, 30.275 FB complessivi, con i sei premi precedenti invariati. Verificati soglie, riscossione singola, salvataggi e paginazione. Controllo grafico della pagina Leggenda a 390×844 e 1280×720.
- tools/test.sh con 21.615 controlli superati. ./build.sh --all ha generato le build native e completato tools/package-web.sh (13,9 MB). Nessuna esecuzione su Windows.

## Uscita da sbarre e rimorchi
- Zona pericolosa salta il cono a 4 m quando la corsia contiene un passaggio basso. La posizione abbassata rimane valida solo per l’ostacolo già imboccato e il salto torna disponibile all’uscita.
- Test di inserimento evento prima e dopo la generazione, ingresso con velocità iniziale massima e a bassa velocità, salto e collisione successiva. Chiusura delle voci audio dopo l’ultimo clic del test missioni.
- tools/test.sh con 21.630 controlli superati. ./build.sh --all completato, incluso tools/package-web.sh. Controllato lo stesso script di gara compilato nei quattro pacchetti, avvio Linux headless da ZIP e firma Android v2/v3. Restano da provare Windows e telefono fisico.

## Ritmo di gara, eventi facoltativi e carriera

- Scorrimento progressivo in 180 s, gruppi più ravvicinati e seconda corsia occupata più spesso. Salita e discesa seguono il tempo. La fisica di watt e km/h resta separata dal ritmo arcade. Il limite di 35 m/s conserva lo spazio di manovra.
- Rombo oro e pericolo alternati da 500 m, evitabili anche saltando. Durata 15 s, moltiplicatore aggiornato a ogni minuto e pericolo con +12% di ritmo. Premi di distanza pari a 350 FB/km. Missioni e traguardi fino a 120 km, identificativi delle missioni invariati per i salvataggi.
- Godot 4.7 Compatibility, tools/test.sh con 21.631 verifiche superate. Controllati anche cambio minuto, scadenza, evitamento, premi cumulabili e migrazione v1.
- La simulazione segue le monete a terra con input ogni 100 ms. In 120 s ha percorso 1.971 m e guadagnato 3.463 FB. Ripetendo quel ritmo, 120 km richiedono circa 122 minuti. In 600 s senza incidenti ha raggiunto 14.780 m e 307.992 FB. La durata di 2–3 ore è una stima per la carriera. Corse lunghe e raccolta ottimale possono abbreviare molto gli acquisti. Manca una prova completa con giocatori umani.
- tools/package-web.sh completato, archivio verificato con 10 file e 13,9 MB compressi.

## Schermi verticali e stabilità Android 1.0.1

- Riprodotti a 360×640 il taglio della bici nel negozio e della testa nell’editor. Verificate le nuove anteprime in Godot a 360×640 e 390×844. Il catalogo accorcia l’elenco scorrevole e lascia spazio alla bici. Su Android i controlli tengono conto dell’area sicura verticale.
- APK limitato a 30 FPS. Geometria semplificata, ombre dinamiche, riflessi del cielo e MSAA disattivati su Android. La qualità può scendere anche da alta in caso di rallentamenti. L’avviso di memoria insufficiente libera i modelli inattivi.
- Riciclo dei modelli per identificativo in un passaggio lineare, coda dei suoni svuotata anche quando l’audio è inattivo. Godot 4.7 Compatibility, tools/test.sh con 21.635 verifiche superate. Simulazione verticale headless di 600 s con aggiornamento della scena e del cruscotto a 10 Hz. Modelli attivi e di riserva complessivi pari a 113 dopo 5 minuti e 127 dopo 10. Simulato anche l’avviso di memoria.
- Nessun telefono collegato. Il test non misura memoria GPU, temperature o prestazioni del dispositivo. Restano da verificare sul telefono l’area sicura e il blocco segnalato dopo circa cinque minuti.
- tools/package-web.sh completato e archivio verificato. Build Android ARM64 1.0.1 (codice 2) firmata e verificata con ./build.sh --android.

## Rotazione manuale nella home

- La bici configurata resta ferma. Il trascinamento orizzontale sull’anteprima permette di girarle intorno a 360° con il mouse o il dito. Al rilascio l’angolo rimane invariato. Il gesto esclude le barre dei comandi e ignora eventi duplicati del mouse durante il tocco.
- Godot 4.7 Compatibility, tools/test.sh con 21.644 verifiche superate, inclusi trascinamento in entrambe le direzioni, rilascio e area inattiva. Controllo grafico a 1280×720 e 360×640. Aumentato il margine sotto la ruota nella vista posteriore desktop. Touch simulato, senza prova su telefono fisico.
- tools/package-web.sh completato, APK Android ARM64 1.0.2 (codice 3) firmato e verificato.

## Ritmo di gara, oro e qualità mobile 1.0.3

- Scorrimento fino a 1,875× al minuto e 2,75× a tre minuti, con limite di 35 m/s. Le file continuano ad avvicinarsi verso 26–28 m e richiedono cambi più frequenti. Febbre dell’oro segue i minuti di gara con ×6, ×12, ×18 e così via.
- Android e web hanno limiti di 380 mila, 850 mila e 1,5 milioni di pixel 3D. La qualità media recupera dopo 150 fotogrammi stabili. Alta resta selezionata anche in caso di rallentamenti, salvo avviso di memoria.
- Godot 4.7 Compatibility, tools/test.sh con 21.655 verifiche superate, incluse 10.003 file e curva fino a 20 minuti. tools/package-web.sh completato. APK ARM64 1.0.3 codice 4 firmato e verificato. Socket locali di Godot bloccati nella sandbox durante l’esportazione. Nessuna prova su telefono fisico, restano da misurare fluidità e temperatura e da valutare la difficoltà con giocatori reali.

## Accesso alle bici

- Soglie cumulative da 1 a 60 km. Verificati saldo invariato al rifiuto e proprietà preesistenti. Test collisione isolato dai bonus casuali.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Paesaggi a tempo

- Transizione sincronizzata di sei secondi tra cielo, terreno e montagne procedurali. Verificate metà transizione e neve al terzo minuto.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Dieci cronometro

- 21.701 verifiche. Con assetto da crono e gel tutte le soglie superate, 41,41–128,09 s. Senza gel oltre il limite nelle ultime quattro. Prova a 90 passi al secondo, nessuna ricompensa per ritiri o incidenti.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Fantasma personale

- 21.723 controlli. Dieci campioni al secondo con interpolazione, traccia distinta per percorso. Test di arrivo, riproduzione e ritiro. La sagoma usa la bici attuale e la pedalata è indicativa.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Livelli della carriera

- 100 livelli e otto titoli, XP retroattivi sulla distanza. Controllati passaggio al livello 10 e limite a 100.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Missioni giornaliere

- Tre obiettivi ruotano in base al calendario locale. Testati premi singoli, tris e cambio giorno. La data dipende dal dispositivo offline.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Serie di attività

- Premi conservati anche al reset. Verificati giorno di riposo, secondo salto, completamenti multipli e pagamento unico.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Giro settimanale

- Verificati apertura lunedì, recupero domenicale, premio unico e ripartenza settimanale. Conta la data locale di fine corsa.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Bacheca e divise

- Dodici premi indossabili, incluse quattro edizioni del Giro. Verificati blocchi e ripristino della vernice. Dopo quattro Giri si continua a guadagnare XP e vittorie.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Sfide in corsa

- Cinque sfide in Avventura con combo XP fino a ×5. Controllati incremento e interruzione, simulazione di dieci minuti senza incidenti sulla linea delle monete.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Home e riscossione unica 1.1.0

- 21.757 verifiche, incluse due riscossioni consecutive. Ispezione grafica 960×540 e 360×640 di home, carriera, Giro, serie, giornaliere, bacheca, cronometro e fantasma sintetico.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Verifica panorami e persistenza

- 21.760 controlli. Riaperti i dieci record e i dieci fantasmi dal salvataggio di prova. Rimossa la sagoma al passaggio diretto ad Avventura. Verificati sei panorami verticali con dorsale procedurale, sfondo locale condiviso, neve e luce notturna.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Livree e build 1.1.0

- Sei livree abbinate dal livello 5 al 75. Verifiche su selezione e ripristino, controllo grafico di Magma a 360×640. 21.766 controlli superati, archivio web di 10 file e APK Android ARM64 codice 5 firmato e verificato v2/v3. Nessuna pubblicazione esterna. Restano da valutare giocabilità e fluidità reali.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Cronometro 1.1.1

- Borracce e gel chiudono ogni volta l’8 per cento del divario residuo verso 132 km/h. File ogni 18–21 m, collisioni più severe. 21.797 controlli, dieci percorsi completati in simulazione con picchi 119,2–131,9 km/h. Un ritardo di 10 passi a 90 Hz dopo il gel causa un urto con 30 raccolte precedenti e lascia passare a bassa velocità. Indicatore verificato a 360×640, APK ARM64 codice 6 firmato v2/v3. Conservati record e limiti precedenti, tempi non direttamente comparabili con la versione 1.1.0.
- Godot 4.7 Compatibility, tools/test.sh superato e tools/package-web.sh verificato. Prove automatiche locali, nessuna misura su telefono.

## Home, obiettivi e visuale di corsa

- Home orizzontale e verticale con bici attiva, accesso ai traguardi e scheda della prima bici da acquistare. Il negozio distingue metri cumulativi e saldo FB mancanti. Prezzi e soglie invariati.
- Impostazioni bidirezionali e scelta salvata della visuale. La dinamica predefinita avvicina la camera e segue le curve. Il ciclista muove spalle e bacino con la pedalata. Rilievi 3D con parallasse e nebbia rivista, panorama distante ancora su immagine locale.
- Godot 4.7 Compatibility, tools/test.sh con 21.852 controlli superati nella copia di lavoro, comprese le modifiche locali preesistenti a salti e test escluse dal commit. tools/package-web.sh ha verificato 10 file (14 MB) pur con avvisi sui socket locali. Catture a 960×540 e 360×640, sei scenari verticali. Nessuna prova su telefono fisico.

## Avvio Web, identità visiva e 60 missioni

- Home bianca e verde #0E9F6E con ciclista 3D e nuovo simbolo condiviso da favicon, schermata iniziale, maglia e sito. Colori delle personalizzazioni conservati. Controllate le icone Web esportate e le catture a 960×540 e 360×640.
- Preparazione progressiva della strada Web, focus del canvas, avvio anche con Invio o spazio. Test browser aggiornato per cliccare Avventura e verificare il passaggio a corsa e pausa. Firefox con profilo temporaneo ha confermato focus, avvio da tastiera e pausa. Chromium ha mostrato cambio di corsia e avanzamento della guida con swipe. Con rendering software Chromium resta lento (circa 2,4 fotogrammi/s nel test). In Firefox si è verificato un blocco intermittente. Eliminata la lettura delle mesh dalla GPU, due prove consecutive con profili temporanei hanno confermato Invio, cambio corsia con D e pausa senza avvisi getBufferSubData. Il primo caricamento può ancora richiedere oltre 20 secondi. Nessun dispositivo mobile fisico.
- 30 nuove missioni in cinque serie, 60 in tutto e 40.775 FB disponibili. Verificati soglie, pagamento singolo e navigazione.
- Godot 4.7 Compatibility, tools/test.sh con 22.049 controlli superati nella copia di lavoro. ./build.sh --run ha eseguito tools/package-web.sh e verificato 10 file (14,1 MB). Le modifiche locali preesistenti ai salti e ai relativi test restano fuori dal commit.

## Schermo PC, temi e traffico

- La scena occupa la finestra orizzontale con comandi centrati e indicatori di gara ancorati ai bordi. In Chromium, tests/browser.cjs --layout ha verificato i quattro bordi a 1040×730 e 1280×540, ingresso e uscita dallo schermo intero con F e attivazione del tema scuro.
- Tema chiaro bianco e verde condiviso da menu, officina e pannelli di gara. Tema scuro opzionale in Impostazioni, salvato nel profilo normale. Le vecchie carriere si aprono in chiaro. Anteprime dei colori personalizzati e segnali di pericolo mantengono colori propri.
- Nuove carrozzerie per furgone e camion, gruppi ottici e dettagli della berlina. Nessuna modifica alle collisioni in questa milestone. tools/capture.sh --themes ha prodotto 24 viste dei menu nei due temi e due viste del traffico, comprese prove verticali simulate a 360×640. Nessun telefono fisico, nessuna misura prestazionale su strada.
- Godot 4.7 Compatibility, tools/test.sh con 22.051 controlli superati nella copia di lavoro, tools/package-web.sh con 10 file verificati (14,1 MB). Le modifiche locali preesistenti ai salti e ai relativi test rimangono escluse dal commit.

## Assetto del ciclista e pedalata

- Reggisella più alto sulle dieci bici, bacino riferito alla sella, busto più inclinato e gomiti flessi. Aggancio della tacchetta separato dalla caviglia, tallone e calza raccordati. Logo integrato nel tessuto della maglia. Geometria del telaio e fisica di gara invariate.
- Godot 4.7 Compatibility. tools/capture.sh --pedal ha prodotto una vista della home e 24 viste laterali su Acciaio, Y e Da Crono. Verifiche geometriche su entrambe le gambe in 72 posizioni per ciascuna bici con corporatura standard. Posa stilizzata, nessuna misurazione biomeccanica o prova su dispositivo fisico.
- tools/test.sh con 27.811 controlli superati nella copia di lavoro, inclusi 5.760 nuovi controlli di pedalata. tools/package-web.sh ha verificato 10 file (14,1 MB). Modifiche preesistenti ai salti e relativi test escluse dal commit.

## Schiena e presa sulle leve

- Raccordato il profilo dorsale in sella tra bacino e spalle, con sezione addominale dedicata. Polsi e palmi hanno punti di appoggio distinti sui comandi da strada. Geometria delle leve, prolunghe da crono, sella e pedalata invariate.
- Godot 4.7 Compatibility. tools/capture.sh --pedal ha prodotto 24 viste laterali e la home. tools/test.sh ha superato 30.691 controlli nella copia di lavoro, inclusi 2.880 nuovi controlli di polsi, lunghezza delle braccia e appoggi da crono. tools/package-web.sh ha verificato 10 file (14,1 MB). Controlli geometrici con corporatura standard, senza prova su telefono. Escluse dal commit le modifiche locali preesistenti ai salti e ai relativi test.
