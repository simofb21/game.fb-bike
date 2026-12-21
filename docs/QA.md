# Rapporto QA · fb-bike-game

Build locale per valutazione. Risultati raccolti su Ubuntu con Godot 4.7 stable Compatibility.

## Verifiche eseguite

- **Godot headless** — `./tools/test.sh`, 20.502 asserzioni e zero fallimenti. Il conteggio comprende le verifiche ripetute su ciascuna ondata, non altrettanti casi distinti. Verificati corsie, salto e abbassamento, collisioni sulle 15 categorie fatali, rallentamento e recupero dopo il dosso, consumo, borracce, bonus, scadenze, tutorial, game over e ripartenza.
- **Progressione** — acquisto senza saldo rifiutato, nessun secondo addebito, salvataggio e rilettura di equipaggiamento, monete, aspetto, traguardi, valori malformati. Confrontate le prestazioni di due configurazioni. Provate le anteprime dei 46 oggetti. Verificate le chiavi e la presenza di entrambe le versioni delle 125 voci del catalogo lingue.
- **Percorso** — 10.003 ondate su circa 375 km generati, seed 1234. Ogni gruppo lascia una corsia aperta. Verificato il margine teorico per due cambi di corsia a 87 km/h. È un campionamento, non una dimostrazione per ogni possibile combinazione o velocità.
- **Negozio e Officina** — navigazione tra tutti i modelli, acquisto e montaggio di un telaio, inventario filtrato per proprietà. Per le cinque categorie verificati tariffe, disegni personalizzati, annullamento, acquisto duplicato, fondi insufficienti, persistenza per articolo e invarianza delle statistiche rispetto ai colori. Controllato il materiale applicato in corsa dopo la conferma.
- **Cruscotto** — verificati contachilometri, velocità massima, saldo, monete totali e dell’ultima corsa e avanzamento verso il traguardo. Il test di migrazione verifica il totale storico dopo un acquisto e una nuova lettura.
- **Partenza** — velocità di 40 km/h e distanza di 22,15 m in due secondi con equipaggiamento iniziale.
- **Durata** — 36.000 aggiornamenti a passo 1/60 s, 600 secondi simulati seguendo le monete a terra. 9.946,16 m, tre esaurimenti, zero impatti fatali, massimo 49 elementi attivi. Non misura la memoria del renderer durante sessioni prolungate.
- **Aerodinamica** — rapporto tra incremento di velocità in posizione chinata e normale pari a 1,0001 in discesa, 1,0000 su piano e salita. Il bonus riguarda l'accelerazione positiva.
- **Browser** — Chromium headless tramite Playwright con WebGL 2 software, sottocartella /web/. Il test ha inviato input mouse, swipe touch emulato, tastiera e pausa e ha acquisito immagini a 960 × 540, 1280 × 720 e 1040 × 730. Nessun errore di pagina o richiesta HTTP esterna rilevata. Il controllo visivo ha confermato il passaggio dal primo al secondo passo del tutorial dopo lo swipe. Separatamente, il test touch del negozio a 960 × 540 ha selezionato una divisa, aperto l'Officina, cambiato tinta, scelto un motivo, disegnato sulla griglia e annullato. Il pagamento è stato testato in Godot headless.
- **Desktop** — acquisizioni dal motore a 1600 × 900. Corretto il fondale che copriva la strada, ricontrollato in piano, salita e discesa. I PNG in promo vengono dal gioco. Le viste di test supplementari di traffico e pendenze sono escluse dalla distribuzione.

## Prestazioni osservate

| Configurazione | Misura |
| --- | --- |
| Intel UHD CML GT2, OpenGL, qualità media, 1280 × 720, dopo introduzione dei dossi | 598 frame in 10,008 s, circa 59,8 FPS |
| Stesso desktop, modello anatomico e vegetazione aggiornati, in contemporanea con Chromium | 474 frame in 10,006 s, circa 47,4 FPS |
| Nuovo ciclista, finestra senza focus, sincronizzazione verticale attiva | 10 frame in 10,005 s |
| Stessa scena, sincronizzazione disattivata senza limite di frame | 1.429 frame in 10,003 s |
| Impostazione Linux attuale, limite a 60 FPS e sincronizzazione disattivata | 598 frame in 10,007 s, circa 59,8 FPS |
| Officina con materiali configurabili, prova nativa della corsa 1280 × 720 | 601 frame in 10,015 s, circa 60 FPS |
| Chromium SwiftShader 960 × 540, nuovo cruscotto | circa 1,84 callback requestAnimationFrame al secondo su 5 s |

Il contatore browser misura callback della pagina, non frame reali della GPU. Il percorso software è troppo lento per giocare fluidamente. Il desktop ha ripiegato su Intel dopo il mancato avvio del driver NVIDIA. Le prove native sono finestre di dieci secondi con riavvio in caso di collisione. Non sono benchmark comparabili a parità di carico.

## Pacchetto Web locale

`./tools/package-web.sh` ha verificato CRC, presenza dei file obbligatori e metodi ZIP. 10 file nella radice, 13.106.802 byte compressi, 42.877.792 estratti, file massimo 39.509.339 byte. Deflate, senza link né cifratura. Il sandbox ha bloccato i socket dell'editor durante l'export. Godot ha comunque prodotto l'esportazione release con esito positivo.

## Verifiche ancora aperte

- Browser con accelerazione hardware, smartphone fisico Android/iOS, audio percepito e autoplay, sessione continua con profilo memoria e dati persistenti dopo riapertura del browser.
- Bilanciamento con giocatori umani, leggibilità su schermi piccoli, test linguistici manuali e revisione delle animazioni. I modelli procedurali restano stilizzati. I veicoli usano movimenti relativi alla distanza e le buche simulano la profondità con bordi e superfici stratificate.
