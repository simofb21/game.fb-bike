## fb-bike-game · Godot 4.7

Su questa macchina usa `./tools/run.sh` oppure `./tools/serve-web.sh` e apri http://127.0.0.1:8080/web/ dopo la build. A/D oppure frecce per le corsie, W o spazio per saltare, S per abbassarti, Esc per la pausa. Su touch scorri nelle quattro direzioni.

Per un clone pulito su Ubuntu x86_64 scarica [Godot 4.7 stabile](https://github.com/godotengine/godot-builds/releases/tag/4.7-stable) e i template della stessa release. Crea .localdev, copia nella cartella l'eseguibile rinominato godot e il file templates/web_nothreads_release.zip estratto dal TPZ. Servono Bash, Python 3 e flock (util-linux). Gli script isolano dati e cache in .localdev. La sottocartella data conserva anche i progressi nativi. Nel browser i salvataggi dipendono da origine e memoria locale.

- `./tools/test.sh` esegue la suite Godot in un profilo isolato.
- `./tools/build-web.sh` esporta in builds/web.
- `./tools/package-web.sh` esporta, comprime e valida builds/fb-bike-game.zip.
- `./tools/capture.sh` rigenera i PNG promozionali e misura la corsa su desktop.
- Per i test Web installa Playwright in .localdev con `npm install --prefix .localdev playwright` e `.localdev/node_modules/.bin/playwright install chromium`. Poi esegui `node tests/browser.cjs`. Il server temporaneo usa una sottocartella. Le schermate in /tmp richiedono ispezione visiva.

## Sito Vercel e download per PC

`vercel.json` usa `bash tools/vercel-build.sh` e pubblica solo `builds/site`. Il sito mostra i download senza avviare il motore. Mantieni il preset Other e rimuovi eventuali override che puntano a `builds/web`. La pipeline scarica Godot 4.7 e i template ufficiali, genera gli eseguibili Windows e Linux x64 e verifica gli ZIP con dati e licenze.

Per modificare i pulsanti apri [site/links.json](../site/links.json). Imposta `online_url` sull’indirizzo HTTPS pubblico del gioco quando disponibile. Usa `android_url` per un APK firmato quando sarà pronto. Una stringa vuota lascia il relativo pulsante disabilitato. Non inserire URL privati o token. Rigenera il sito dopo ogni modifica.

Per provare il sito su Linux, oltre all’eseguibile Godot salva l’archivio completo dei template 4.7 come `.localdev/templates.zip` oppure imposta `TEMPLATE_ARCHIVE` al percorso del TPZ. Con unzip e Python 3 installati esegui

```bash
tools/build-site.sh
python3 -m http.server 8080 --bind 127.0.0.1 --directory builds/site
```

Apri http://127.0.0.1:8080/ e prova i download. Il sito usa le immagini di promo e il font locale. Non aggiungere le esportazioni a Git.

## Gioco Web separato

Su Linux `./build.sh --run` ricrea la cache ignorata `assets/web-audio.bin`, genera l’archivio Web e avvia il server locale. Puoi rieseguire il comando anche dopo una build interrotta. Per il futuro hosting del gioco usa il contenuto di `builds/web` con `index.html` alla radice e il tipo MIME `application/wasm` per il motore. Verifica prima il gioco sul nuovo URL, poi imposta `online_url`. I progressi del browser non migrano tra origini.

## Build Web e avvio locale su Windows e Linux

Su Linux esegui `./tools/package-web.sh` e poi `./tools/serve-web.sh` con i prerequisiti indicati sopra.

Su Windows usa Godot 4.7 e Python 3. Copia `web_nothreads_release.zip` nella cartella `.localdev` come su Linux. Dalla radice del progetto esegui in PowerShell, adattando il percorso dell’eseguibile console di Godot. Procedi solo se il comando precedente è riuscito.

```powershell
$godot = ".\.localdev\Godot_v4.7-stable_win64_console.exe"
New-Item -ItemType Directory -Force builds/web
New-Item -ItemType File -Force builds/.gdignore
& $godot --headless --import
& $godot --headless --export-release Web builds/web/index.html
& $godot --headless -s tools/credits.gd
py -3 tools/package.py
py -3 -m http.server 8080 --bind 127.0.0.1 --directory builds
```

Apri http://127.0.0.1:8080/web/ sul computer che esegue il server. Per Android occorre un server raggiungibile dal telefono. Il server locale indicato sopra accetta solo connessioni dallo stesso computer. La procedura PowerShell resta da verificare su Windows.

## Demo su Windows

Con gli stessi prerequisiti e la variabile `$godot` della procedura precedente, usa questi comandi PowerShell per il preset separato `WebDemo` con la funzionalità `dev_demo`.

```powershell
New-Item -ItemType Directory -Force builds/demo
New-Item -ItemType File -Force builds/.gdignore
& $godot --headless --import
& $godot --headless --export-release WebDemo builds/demo/index.html
& $godot --headless -s tools/credits.gd -- demo
py -3 tools/package.py --dev-demo
py -3 -m http.server 8080 --bind 127.0.0.1 --directory builds
```

Apri http://127.0.0.1:8080/demo/. La procedura Windows è da collaudare.

## Provenienza

Il README iniziale descriveva il gioco originale per fb-bike.it e la riscrittura assistita dall'AI. La nuova pagina principale presenta le meccaniche e le modalità di gioco. Il progetto usa la versione ufficiale Godot 4.7. Dopo il clone esegui il primo import con `./tools/run.sh --headless --import` prima dei test. Non sono inclusi gli eseguibili.

## Architettura

La scena GranFondo avvia scripts/main.gd, che coordina UI, camera, input e cambio di stato. Race è la simulazione indipendente da rendering e audio. Divide il tempo in passi non superiori a 1/90 s durante il gioco e limita il recupero a 250 ms per frame. Quando il rendering scende sotto 4 FPS il tempo di gioco rallenta.

World riutilizza quattordici segmenti da venti metri, ricostruendo la trasformazione di quattro sezioni per segmento dal profilo altimetrico analitico. Il ciclista resta vicino all'origine e le coordinate relative mantengono vicini anche gli oggetti visibili. Le ondate condividono la distanza di arrivo tra le corsie. La velocità relativa degli ostacoli mobili varia nella zona di avvicinamento. Ogni gruppo lascia una corsia indicata dalle monete. Le chiome e gli altri elementi statici sono raggruppati in MultiMesh. Lo sfondo è disegnato dietro la geometria con un quad e un materiale dedicato.

Art e Rider costruiscono i componenti 3D e sincronizzano ruote, pedali, ginocchia e braccia. Studio gestisce ambiente, illuminazione e ombra del garage. Sound sintetizza PCM in memoria dopo il caricamento e inizia la riproduzione dopo un gesto dell'utente. Il catalogo è in data/rules.gd. Ogni voce di data/text.json ha versione italiana e inglese.

Profile usa user://profile.json, versione 3, con scrittura temporanea e rinomina. Lo schema futuro blocca la sovrascrittura automatica. Il reset richiede conferma. I progressi del browser non vengono sincronizzati con quelli dell'eseguibile nativo.

Per un rilascio riproducibile usare un albero di export vuoto. Il pacchetto contiene i file del template più engine-notices.txt generato in locale. Non pubblicare il repository come build.

## Cruscotto e modello del ciclista

Il totale delle monete raccolte esclude i premi chilometrici. Per i salvataggi v1 viene ricostruito dal saldo più il costo degli acquisti meno i premi già assegnati. La v1 non memorizzava le monete dell'ultima corsa. Il contatore parte da zero e si aggiorna alla prima partita conclusa.

Il materiale racer.gdshader segue anca, ginocchio e piede oppure spalla, gomito e polso. Il profilo si curva vicino alle articolazioni. jersey.gdshader disegna i pannelli della divisa.

Su Linux il client usa un limite di 60 FPS senza sincronizzazione verticale. Il browser gestisce il proprio ciclo di rendering. Per misurare dieci secondi di corsa senza rigenerare le immagini usare `./tools/capture.sh --bench`. Solo lo script di misura evita la pausa automatica quando la finestra perde il focus.

## Finiture e catalogo

Il file data/rules.gd contiene prezzi, tariffe per colore e grafica, tagli delle divise e coefficienti. Il profilo v3 associa una finitura a ciascuna coppia categoria e articolo. Le versioni precedenti partono con i colori di fabbrica. La finitura comprende due valori esadecimali RGBA, indice del motivo e 64 bit memorizzati come stringa per il disegno. I materiali del ciclista sono separati da quelli del traffico. L'anteprima aggiorna i parametri degli shader senza ricostruire il modello a ogni movimento del cursore.

Il preventivo confronta la bozza con la configurazione salvata. La conferma ricontrolla proprietà, saldo e validità del disegno. Se la scrittura fallisce vengono ripristinati dati e saldo in memoria. Gli acquisti e le personalizzazioni non alterano il totale delle monete raccolte.

Con Playwright installato, `node tests/browser.cjs --workshop` riproduce un percorso touch dal negozio alla griglia di disegno e all'annullamento. Le immagini di verifica in /tmp richiedono controllo visivo.

## Comandi di esportazione su Linux

Esegui i comandi dalla radice con Godot 4.7 e l’archivio completo dei template indicato sopra.

| Comando | Risultato |
| --- | --- |
| `./build.sh --linux` | `builds/site/fb-bike-linux-x64.zip` |
| `./build.sh --windows` | `builds/site/fb-bike-windows-x64.zip` |
| `./build.sh --android` | `builds/android/FB-Bike.apk` |
| `./build.sh --run` | Browser locale e ZIP Web |
| `./build.sh --all` | Sito, Windows, Linux, Android firmato e Web |

## Android

La versione 1.0.0 usa il pacchetto `it.fbbike.game`, ARM64, orientamento verticale e rendering Compatibility. Servono Java 17, Android SDK con platform-tools e build-tools, Python 3 e unzip. Imposta `JAVA_HOME` e `ANDROID_HOME` secondo la [guida Godot 4.7](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html). Puoi definire le variabili in `.localdev/android-env`, uno script Bash locale escluso da Git.

1. Per aggiornare un’app già firmata ripristina la cartella di firma privata. Solo per un’app nuova, esegui una volta `tools/build-android.sh --init-key`.
2. Conserva una copia cifrata e separata di `.localdev/android-signing/`, con il keystore PKCS12 e il file della password. La password locale è in chiaro e va protetta come la chiave. Per usare un’altra cartella imposta `FB_BIKE_KEYS` con un percorso assoluto. Non inviare queste credenziali a Git, Vercel o agli utenti.
3. Esegui `./build.sh --android`. Lo script esporta un APK intermedio, controlla l’allineamento, firma con apksigner e verifica firma e manifest. Distribuisci soltanto `builds/android/FB-Bike.apk`.
4. Prova il file sul telefono oppure usa `adb install -r builds/android/FB-Bike.apk` su un dispositivo di prova autorizzato. Controlla il tutorial, gli swipe e il caricamento del profilo.
5. Per ogni aggiornamento incrementa `version/code` e adegua `version/name` nel preset Android. Mantieni lo stesso identificativo e la stessa firma. Dopo la distribuzione manuale dell’APK imposta `android_url` in `site/links.json`. La pipeline Vercel non riceve la chiave né genera APK.
