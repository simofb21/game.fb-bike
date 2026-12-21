# Pubblicazione su Combo

[Guida ufficiale consultata](https://combo.onionrings.dev/publishing.md?lang=en). Nessun caricamento effettuato.

| Campo | Valore |
| --- | --- |
| Titolo | fb-bike-game |
| Engine | Godot |
| Width × Height | 1280 × 720 |
| Aspect ratio | 16:9 |
| Adattamento a qualsiasi forma | Disattivato |
| Build locale | builds/fb-bike-game.zip |
| Copertina | promo/cover.png |
| Launch poster | promo/poster.png |
| Screenshot | promo/ride.png, promo/garage.png, promo/home.png |

## Descrizione italiana

Pedala tra le colline, evita il traffico e insegui il tuo record. Scegli una delle tre corsie, salta i dossi e abbassati per passare sotto gli ostacoli sospesi. Tieni d'occhio l'energia, sfrutta la scia dell'ammiraglia e raccogli FB Coins per costruire la tua bici. Dieci telai, venti divise e una strada che non finisce mai.

## English description

Ride through rolling hills, dodge traffic and chase your personal best. Switch lanes, hop over speed bumps and tuck under overhead barriers. Watch your energy, draft behind the team car and collect FB Coins to build your own bike. Choose from ten frames and twenty kits on a road that never ends.

## Controlli prima dell'invio

- [x] Godot Web Compatibility single-thread, PWA disattivata, nessun worker di servizio. Finestra ridimensionabile con proporzioni fisse.
- [x] index.html alla radice, percorsi relativi e due worklet audio. Prova da sottocartella locale.
- [x] Nessun servizio di gioco esterno, account, pubblicità, telemetria, pagamento, pulsante fullscreen o richiesta di permessi hardware nel progetto.
- [x] Nessuna esecuzione dinamica di JS nel codice del gioco. Il template Godot standard include un bridge JavaScript con eval che il gioco non invoca.
- [x] Materiale promozionale separato, in formato 1600 × 900. ZIP Deflate controllato con tools/package.py.
- [ ] Verifica su telefono fisico, browser con GPU e profili browser persistenti.
- [ ] Dichiarare l'uso dell'AI nelle categorie indicate in [AI_CONTENT.md](../AI_CONTENT.md).
- [ ] Eseguire il controllo finale nell'anteprima isolata della piattaforma dopo l'upload manuale.
