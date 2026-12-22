# FB Bike — Gameplay 2.0

## Funzionalità completate
- [x] Analisi di Race, Profile, HUD, statistiche e traguardi.
- [x] Fase 1. Sei missioni configurate con progresso persistente e traduzioni IT/EN.
- [x] Fase 2. Statistiche e Obiettivi aprono Missioni. Premi manuali da 25 a 100 FB, coda di avvisi di 2,6 s e riepilogo a fine corsa.

- [x] Fase 3. Febbre dell’oro e Zona pericolosa con conto alla rovescia separato dagli avvisi missione.

## Funzionalità in corso
- [x] Nessuna implementazione parziale al termine della sessione.

## Prossime attività prioritarie
- [ ] Verificare su browser con profilo normale che il saldo aggiornato da Riscuoti sopravviva alla riapertura dello stesso indirizzo.
- [ ] Valutare in corse reali la frequenza e il guadagno medio dei due eventi prima di ritoccare R.RIDE_EVENTS.

## Funzionalità future
- [x] Fasce ambientali ogni 2 km con dissolvenza cromatica di cielo, foschia, terreno e asfalto. I modelli stradali e gli ostacoli esistenti vengono riutilizzati.
- [ ] Altri eventi da valutare dopo la prima versione — traffico, lavori, temporale, nebbia, discesa veloce, tratti ricchi di monete ed eventi ambientali.

## Bug e problemi conosciuti
- [ ] I profili precedenti conservano soltanto le monete dell’ultima corsa. Non è possibile ricostruire il massimo storico esatto.

## Note tecniche e decisioni architetturali
- [x] Usare Profile.finish per consolidare i risultati. La valuta spendibile è coins, le sole raccolte su strada sono collected. Tenere separati i traguardi automatici awards.
- [x] La demo usa un profilo temporaneo. Verificare la persistenza nella build normale.
- [x] ID stabili in R.MISSIONS, progresso da Profile.mission_progress, pagamento con commit_change. Non cambiare gli ID traduzione usati come chiavi dei premi.

- [x] Race.update_event usa metri per il sorteggio (75% da 500 m, poi ogni 300–500 m) e secondi reali di corsa per durata e pausa minima di 12 s. Race.stop_event rimuove solo gli elementi temporary. La prima moneta memorizza la corsia secondaria per aggiungere coni senza bloccare la traiettoria.

## File principali modificati
- [x] scripts/race.gd per generazione e scadenza, data/rules.gd per parametri, scripts/main.gd per conto alla rovescia.
- [x] scripts/main.gd, data/text.json per profilo, notifiche e traduzioni. tests/capture.gd --review genera una schermata di controllo. README.md spiega la riscossione.
- [x] data/rules.gd per obiettivi e premi, scripts/profile.gd per persistenza, tests/check.gd per regressioni.

## Test effettuati e verifiche ancora necessarie
- [x] Fase 1. 21.102 controlli Godot e pacchetto Web verificati. Coperti profilo v3, cumulo, singola corsa e ricarica.
- [x] Fase 2. 21.131 controlli, pacchetto Web e verifica grafica a 1280×720. Provate riscossione dopo riavvio, profilo bloccato, avvisi contemporanei e pausa.
- [ ] Verificare le transizioni ambientali su telefono e valutare differenze più marcate tra i biomi.
- [x] Fase 3. 21.152 controlli Godot, inclusi intervallo, esclusione, durata, pausa, fine manuale, incidente e ripristino. In 600 s con seme fisso, 9.269 m senza incidenti né esaurimento. Pacchetti Web e demo verificati.
- [x] Ambientazioni. 21.152 controlli, shader e pacchetto Web verificati. Cattura grafica non riuscita perché il runner locale non dispone di display Wayland.
