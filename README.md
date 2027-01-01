# FB-BIKE

**Quanto lontano riesci a pedalare con una sola riserva di energia?** In questo gioco di ciclismo 3D per PC e browser parti a 40 km/h su una strada a tre corsie. Schiva il traffico, sfrutta le discese e scegli quando rischiare un cambio di corsia per una borraccia o una fila di monete.

[Sito e download](https://gamefb-bike-ten.vercel.app/) · [Gioco locale](#avvio-locale) · [Online](#giocare-online) · [Da sorgente](#giocare-da-sorgente) · [Demo sviluppatore](#demo-sviluppatore) · [Comandi](#comandi) · [Missioni](#missioni) · [Eventi](#eventi-in-corsa) · [Bonus](#cinque-bonus-da-riconoscere-al-volo) · [Bici e officina](#costruisci-la-tua-bici) · [Guida per sviluppatori](docs/DEVELOPMENT.md)

![Corsa in terza persona sulle strade di FB-BIKE](promo/ride.png)

## Avvio locale

1. Apri la [pagina dei download](https://gamefb-bike-ten.vercel.app/#download) e scegli il pacchetto per il tuo PC a 64 bit.
2. Estrai **tutto lo ZIP**. Lascia il file `FB-Bike.pck` accanto al programma. Non serve installare Godot.
3. Su **Windows x64** apri `FB-Bike.exe`. Il programma non è firmato digitalmente. Su **Linux x86_64** apri il terminale nella cartella estratta ed esegui `chmod +x FB-Bike.x86_64`, quindi `./FB-Bike.x86_64`.
4. Premi **Gioca** e segui il tutorial. Usa **A/D** per cambiare corsia, **W** per saltare, **S** per abbassarti ed **Esc** per la pausa. Dopo il download puoi giocare offline.

## Giocare online

Il pulsante **Gioca online** sul [sito](https://gamefb-bike-ten.vercel.app/) è in preparazione. Quando sarà attivo, aprilo con un browser che supporti WebAssembly e WebGL 2, attendi il caricamento e premi **Avventura**. Se il gioco rallenta, prova a ridurre la qualità nelle impostazioni.

Su **Android** tieni il telefono in verticale. Scorri a destra o sinistra per cambiare corsia, in alto per saltare e in basso per abbassarti. Puoi [generare l’APK firmato su Linux](docs/DEVELOPMENT.md#android). Il download pubblico rimane disattivato finché non viene configurato un URL. Per installare la tua build, trasferisci `builds/android/FB-Bike.apk` sul telefono ARM64 e aprilo dal gestore file. Su **macOS** puoi avviare il progetto direttamente da Godot.

## Giocare da sorgente

Per provare subito il gioco nel browser locale puoi generare la build Web separatamente dalla pagina dei download.

| Per giocare | Procedura |
| --- | --- |
| Nel browser da Linux | [Prepara Godot 4.7 e i template](docs/DEVELOPMENT.md), poi esegui `./build.sh --run` dalla radice del progetto. |
| Nel browser da Windows | Segui la [procedura PowerShell](docs/DEVELOPMENT.md#build-web-e-avvio-locale-su-windows-e-linux) per esportare il gioco e avviare il server. La procedura è da collaudare. |
| Direttamente da Godot | Importa `project.godot` in Godot 4.7 e premi **F5**. |

Con il server attivo, apri sullo stesso computer il link mostrato nel terminale. Su Linux `--run` riutilizza il server di questo progetto o cerca una porta libera dalla 8080 alla 8099. Se cambia la porta, il browser usa un archivio di salvataggi separato. Per giocare da un telefono, la build deve essere ospitata su un server raggiungibile dal dispositivo.

**Salvataggi** — Non c’è sincronizzazione tra app, browser e domini diversi. I progressi restano nel profilo locale del browser o dell’app. Cancellare i dati del sito può eliminare il salvataggio. Si gioca in singolo, senza account, pubblicità o acquisti con denaro reale.

## Demo sviluppatore

Dopo la [configurazione iniziale](docs/DEVELOPMENT.md), esegui dalla radice del progetto su Linux

```bash
./build.sh --dev-demo --run
```

Il comando tenta di aprire il browser. Se necessario, apri il link indicato nel terminale e cerca **DEV DEMO** nel menu. In Officina trovi tutti i 51 articoli, comprese le divise premio e i cinque modelli di occhiali. Per provarli monta un casco diverso dal Crono, poi apri **Officina → Occhiali**. Parti con la Da Crono, ruote Vertice, scarpe Rotella, casco da cronometro, divisa FB-BIKE Factory Racing e **99.999 FB** per le personalizzazioni.

La demo salta il tutorial e usa un profilo temporaneo. Ricaricando la pagina riparti dalla configurazione iniziale. La carriera normale rimane intatta.

- `./build.sh --dev-demo` genera solo la build e lo ZIP `builds/fb-bike-demo.zip`.
- `Ctrl+C` arresta il server. Con `./build.sh --run` torni alla versione normale anche mentre la demo è aperta.
- Su Windows segui le [istruzioni PowerShell](docs/DEVELOPMENT.md#demo-su-windows).

## Comandi

Nella home, tieni premuto sulla bici e trascina a destra o a sinistra con il dito o il mouse. Puoi ruotarla di 360° e fermarti su qualsiasi angolazione.

| Azione | Tastiera e mouse | Touch |
| --- | --- | --- |
| Avvia Avventura dalla home | Invio, spazio o clic su Avventura | Tocca Avventura |
| Attiva o disattiva lo schermo intero nel browser | F | — |
| Sinistra e destra | A e D oppure ← e → | Scorri di lato |
| Salto | W, ↑ o spazio | Scorri verso l'alto |
| Posizione aerodinamica | S o ↓ | Scorri verso il basso |
| Pausa | Esc | Tocca il pulsante di pausa |
| Ruota la bici in officina | Trascina con il mouse | Trascina sul modello |

In **Impostazioni → Tema** puoi scegliere Chiaro o Scuro. Il gioco ricorda la scelta sul dispositivo. Su PC la scena riempie la finestra e il tasto F alterna la visualizzazione a schermo intero nel browser.

La prima corsa include una guida interattiva. Puoi saltarla o ripeterla dalle impostazioni, dove trovi anche italiano e inglese, tre livelli di qualità grafica, vibrazioni della telecamera e controlli audio.

## Una corsa senza traguardo

Il tachimetro mostra la velocità fisica della bici. A fianco trovi la potenza simulata ai pedali in watt e la pendenza. Con la bici base, a regime, in pianura raggiungi circa 36,3 km/h a 245 W, con la configurazione da crono di riferimento circa 40,9 km/h agli stessi watt. In discesa puoi superare i 50 km/h anche senza pedalare. Sotto il 60% di riserva perdi gradualmente potenza. A zero ti fermi. Nei primi tre minuti lo scorrimento accelera da 1× a 2,75×, entro un limite di sicurezza. Anche dopo il terzo minuto gli ostacoli si avvicinano e aumentano le file con due corsie occupate. Ogni minuto, dal secondo 36, una salita offre 12 secondi di respiro prima della discesa. I comandi e i bonus seguono il tempo reale.

- **Cambia corsia** per superare ciclisti, auto, furgoni e camion.
- **Dossi gialli e neri** — passandoci sopra perdi il 28% della velocità e poi torni ad accelerare. Puoi evitarli o saltarli.
- **Salta** per evitare buche, coni, detriti e tronchi.
- **Abbassati** per passare sotto le barriere sospese e i rimorchi con il passaggio segnalato. Sulla **Da Crono** resti automaticamente piegato senza premere S e puoi comunque saltare. I camion normali vanno evitati. Se ti chini in discesa, acceleri lo 0,01% più rapidamente.
- **Controlla la riserva** mentre raccogli le monete dorate. Una collisione o l'esaurimento dell'energia chiudono la corsa.

Il risultato è la distanza percorsa. Nella schermata finale trovi il tuo record, la velocità massima e le monete guadagnate.

Per passare sotto una sbarra alta o un rimorchio, abbassati prima di entrarci. Il ciclista resta abbassato fino all’uscita e poi può saltare di nuovo. La bici da cronometro mantiene la posizione aerodinamica automaticamente.

## Cinque bonus da riconoscere al volo

I bonus si attivano appena li raccogli. La borraccia ricarica l'energia senza interrompere gli altri effetti. Per gli effetti a tempo, l'HUD mostra quanti secondi restano.

| Bonus | Cosa cambia |
| --- | --- |
| Borraccia | Recuperi 20 punti di riserva su 100. |
| Boccettino | Recuperi 18 punti di riserva. Per 7 secondi aumenti la potenza disponibile di 125 W. Rimani vulnerabile al traffico. |
| Ammiraglia | Segui la scia dell'auto di squadra per 9 secondi. Consumi meno e il percorso viene liberato. |
| Discesa | Per 5 secondi diminuiscono la resistenza aerodinamica in discesa e il consumo della riserva. |
| Ali | Voli per 8 secondi sopra gli ostacoli e puoi cambiare corsia per raccogliere monete in aria. |

## Il cruscotto

La lancetta indica la velocità massima raggiunta. Il contachilometri somma le distanze di tutte le corse. Accanto trovi il record su una singola corsa, le partite disputate e le monete raccolte in carriera e nell’ultima uscita. Il saldo in alto comprende anche i premi e diminuisce con gli acquisti. La barra indica il progresso verso il prossimo traguardo.

![Cruscotto di fb-bike-game](promo/home.png)

## Ambientazioni

Il percorso cambia atmosfera ogni minuto, passando tra pianura, collina, montagna, neve, foresta e notte. Negli ultimi sei secondi di ogni minuto si fondono gradualmente i colori di cielo, foschia, campi e asfalto.

## Eventi in corsa

Dal 500° metro trovi un rombo sulla strada ogni 750 m circa. Passaci sopra per attivarlo, saltalo o cambia corsia per evitarlo. Oro e pericolo si alternano. Gli eventi non si sovrappongono e il conto alla rovescia si ferma durante la pausa di gioco.

| Evento | Durata | Effetto |
| --- | ---: | --- |
| **Febbre dell’oro** | 15 s | Il rombo dorato × moltiplica ogni moneta per 6 nel primo minuto, 12 nel secondo, 18 nel terzo e così via. Il valore cambia anche durante il bonus. |
| **Zona pericolosa** | 15 s | Il rombo rosso ! accelera lo scorrimento del 12%. Due monete aggiuntive per gruppo e un cono fuori dalla corsia delle monete, salvo all’uscita di un passaggio basso. |

La corsia delle monete resta praticabile durante gli eventi.

## A tempo

Dieci percorsi con pendenze legate alla distanza e ostacoli ripetibili. Le file distano 18–21 m. Ogni borraccia blu e ogni gel rosso aggiungono una spinta cumulativa fino al traguardo, avvicinando la velocità a 132 km/h. Segui le monete per la linea sicura oppure resta sulla corsia del gel e rientra appena lo prendi. Arriva sotto il limite per aprire il tracciato successivo. Incidenti, esaurimento e ritiri annullano il tentativo e i relativi guadagni.

Dal secondo tentativo dopo un arrivo valido, il ciclista azzurro ripete la tua miglior traiettoria. Il distacco positivo in metri indica che sei davanti. Il fantasma non può urtarti. La sagoma usa la configurazione attuale.

## Missioni

Apri **Carriera → Missioni**. Le frecce scorrono dieci livelli da sei sfide ciascuno. Puoi completare le 60 missioni in qualsiasi ordine. Se hai premi disponibili si apre la prima pagina con un premio da riscuotere.

| Livello | Esempio | Premio per missione |
| --- | --- | --- |
| Esordienti | Percorri 1 km in una corsa | 25–100 FB |
| Intermedio | Raccogli 50 monete durante Zona pericolosa in più corse | 125–250 FB |
| Esperto | Percorri 4.200 m in una corsa | 350–650 FB |
| Campione | Prendi 40 bonus in una corsa | 850–1.600 FB |
| Leggenda | Percorri 6 km in una corsa o raggiungi 120 km in carriera | 2.100–4.500 FB |
| Costanza, Fondo, Viaggio, Raccolta, Sprint | Completa 10–100 corse, percorri fino a 15 km in una corsa o a 500 km in carriera, raccogli monete in totale o in una corsa | 100–600 FB |

I 60 premi valgono in totale **40.775 FB**. A fine corsa il gioco salva i progressi. Premi **Riscuoti** per aggiungere ciascun premio una sola volta. I premi non contano come monete raccolte in gara. I salvataggi precedenti conservano record, totali e premi riscossi. Il record di bonus per corsa e le monete di Zona pericolosa iniziano da zero se non erano ancora registrati.

## Costruisci la tua bici

Per acquistare le bici successive servono sia le FB Coins sia 1, 3, 6, 10, 15, 22, 32, 45 e 60 km di carriera, in ordine di catalogo. Le bici già acquistate restano disponibili.

Nel **Negozio** scegli una categoria e seleziona un articolo per vedere il prezzo, il dettaglio 3D e il confronto con la tua configurazione. Il pulsante “Acquista e monta” spende le FB Coins e applica il pezzo. Gli articoli con una distanza in km si sbloccano gratis.

![Prezzi e confronto nel Negozio](promo/shop.png)

### Officina

Qui trovi solo gli articoli che possiedi. Puoi montarli liberamente, ruotare il modello e passare dal dettaglio alla vista intera.

![Bicicletta e attrezzatura in Officina](promo/garage.png)

<details>
<summary>Colori, grafiche e prezzi delle personalizzazioni</summary>

Con **Personalizza** scegli il colore di telaio, cerchi, scarpe, casco e divisa. Scegli la tonalità sulla barra del selettore HSV e trascina nel riquadro per regolare saturazione e luminosità. La copertura da 0 a 255 indica quanta vernice si sovrappone al colore di fabbrica. Puoi anche scegliere un inchiostro diverso per le grafiche. Prova fasce, scacchi o zigzag, oppure disegna un motivo su una griglia 8×8. Tocca una casella per accenderla o cancellarla. Trascina per dipingere più caselle.

| Intervento sul singolo articolo | Prezzo |
| --- | ---: |
| Anteprima, annullamento o montaggio | Gratis |
| Cambio colore | 25 FB |
| Aggiunta, modifica o rimozione della grafica | 50 FB |
| Colore e grafica insieme | 75 FB |

Il prezzo è visibile prima della conferma. **Originale** prepara il ripristino in anteprima. Anche il ripristino costa in base a cosa cambia. Ogni articolo conserva la sua personalizzazione quando lo smonti.

![Anteprima di un motivo a scacchi sulla divisa](promo/paint.png)

</details>

### Scegli in base alle prestazioni

Le divise hanno sei tagli, dalla maglia estiva al body da cronometro. Il modello determina vestibilità, aerodinamica ed efficienza. Puoi cambiarne colore e grafica senza alterare questi valori.

La prima bici è la **FB-BIKE Acciaio**. Nel Negozio puoi vedere la bici da sola. L’Officina si apre sulla vista anteriore a tre quarti del ciclista. Il pulsante **3D** ingrandisce il modello, che puoi ruotare con le frecce o trascinando. Nella vista 3D della bici, scegli **Manubrio** per esaminare leve e impugnature. **Vista intera** ripristina l’angolo precedente. Premi Esc o il pulsante in alto a sinistra per tornare alla selezione. In officina puoi ruotare il modello e confrontare peso, aerodinamica, efficienza, accelerazione, agilità e prestazioni in salita e in discesa. La Climb dà il meglio sulle rampe, mentre la Da Crono favorisce la velocità a scapito dell'agilità.

Il catalogo comprende **10 biciclette, 5 set di ruote, 6 paia di scarpe, 5 caschi e 20 divise**. Nel negozio scorri il catalogo con la barra verticale o la rotellina.

### Personalizza il ciclista

In **Ciclista** scegli **Maschio** o **Femmina** e modifica carnagione, viso, capelli, altezza e corporatura. La scelta è gratuita, si salva nel profilo e non modifica le prestazioni.

Trascina per ruotare il primo piano. Casco e occhiali vengono nascosti durante il ritratto. Premi **Vista intera** per rivedere il ciclista sulla bici con tutto l’equipaggiamento.

| Vista frontale | Vista a tre quarti |
| --- | --- |
| ![Ritratto maschile](promo/rider-m.png) | ![Ritratto femminile](promo/rider-f.png) |

### Occhiali

Apri **Officina → Occhiali** (sesta icona), scegli un modello posseduto e trascina sul volto per ruotare l’anteprima. Puoi usare la tinta originale o scegliere Oceano, Ambra, Rubino, Fumo o Giada. Cambiare tinta è gratuito. Solo la conferma applica la scelta e addebita il prezzo di un modello nuovo.

| Modello | Prezzo |
| --- | ---: |
| Da vista | Incluso |
| Deka | 100 FB |
| Sutor | 200 FB |
| Icons | 350 FB |
| K | 500 FB |

![Anteprima degli occhiali Deka nel Negozio](promo/glasses.png)

Per acquistare altri modelli passa a **Negozio → Occhiali**. Trovi le stesse scelte anche in **Ciclista → Occhiali**. Il casco Crono ha la visiera integrata. In Officina e nel Negozio il pulsante **Caschi** apre direttamente i caschi posseduti. Per cambiare occhiali monta un altro casco in **Officina → Caschi**. Ritroverai il modello e la tinta scelti in precedenza. Puoi usare qualsiasi bici, anche la Da Crono.

Le **FB Coins** si guadagnano giocando. La distanza si accumula tra le partite e sblocca nove traguardi, da 1 a 120 km. In ogni corsa guadagni 50 FB ogni 250 m e altre 150 FB a ogni chilometro, per un totale di 350 FB/km. Questi premi restano fissi durante Febbre dell’oro. I primi tre regalano le divise Italian Racing, Golden Edition e FB-BIKE Factory Racing.

## Il progetto

Questa nuova versione riprende il gioco creato per fb-bike.it durante il terzo anno delle superiori. È sviluppata con Godot 4.7 e GDScript per desktop e Web, con l'assistenza di strumenti di intelligenza artificiale.

[Configurazione, esportazione e test](docs/DEVELOPMENT.md) · [Game design](GAME_DESIGN.md) · [Roadmap](ROADMAP.md)

[Rapporto test](docs/QA.md) · [Licenze delle risorse](LICENSES.md) · [Utilizzo dell'AI](AI_CONTENT.md)

### Carriera

Ogni 10 m di carriera valgono 1 XP, anche nei vecchi salvataggi. Ogni bonus vale 5 XP e ogni arrivo a tempo 75 XP in più. Ogni 400 XP si sale di livello, fino a Leggenda al livello 100.

Ogni giorno trovi tre missioni in Carriera → Oggi. Ritira i premi prima della mezzanotte locale. Completando la riscossione ottieni 150 XP extra. Contano le singole monete, senza moltiplicatori.

La serie cresce completando almeno una giornaliera, con un giorno di riposo per serie. I premi da 50 a 500 FB si ripetono ogni sette giorni e restano disponibili in Carriera → Serie.

Nel Giro si apre una tappa al giorno da lunedì. I risultati contano per tutte le tappe già aperte. Recupera entro domenica e chiudi con due cronometro sotto il limite. Ogni tappa vale 75 XP e il Giro completo altri 400 XP.

Carriera → Bacheca raccoglie 12 maglie, incluse Aurora per la serie di sette giorni e quattro edizioni per i primi quattro Giri vinti. La divisa speciale cambia solo la grafica. Usa divisa normale ripristina il disegno originale.

In Avventura le sfide a tempo premiano monete, file senza protezione, velocità, discese pulite e tenuta della corsia in volo. Una serie di successi moltiplica i 20 XP fino a ×5. Se fallisci conservi gli XP già guadagnati.

Dalla home apri Avventura o A tempo, controlla Oggi e Giro oppure entra in Carriera per statistiche, obiettivi e Bacheca. Quando hai premi disponibili, Ritira tutto riscuote insieme missioni permanenti, giornaliere e serie.

In Bacheca → Livree si sbloccano sei combinazioni per telaio, casco e tinta delle lenti ai livelli 5, 10, 20, 40, 50 e 75. Il casco da crono mantiene la visiera integrata. I colori sono visibili in home e in gara. Per mostrare le tue personalizzazioni scegli Colori originali.
