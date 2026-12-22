# FB Bike — Gameplay 2.0

## Funzionalità completate
- [x] Analisi di Race, Profile, HUD, statistiche e traguardi.
- [x] Fase 1. Sei missioni configurate con progresso persistente e traduzioni IT/EN.

- [x] Fase 2. Statistiche e Obiettivi aprono Missioni. Premi manuali da 25 a 100 FB, coda di avvisi di 2,6 s e riepilogo a fine corsa.

## Funzionalità in corso
- [x] Nessuna modifica parziale alle missioni.

## Prossime attività prioritarie
- [ ] Fase 3. Eventi temporanei dopo 500 m, opportunità ogni 300–500 m con pausa, senza sovrapposizioni. Verificare ripristino e percorribilità.

## Funzionalità future
- [ ] Ambientazioni per pianura, collina, montagna, neve, campagna, foresta e notte. Valutare transizioni per distanza con terreno, vegetazione, sfondo, luce, palette, decorazioni, ostacoli ed eventi dedicati.
- [ ] Altri eventi da valutare dopo la prima versione — traffico, lavori, temporale, nebbia, discesa veloce, tratti ricchi di monete ed eventi ambientali.

## Bug e problemi conosciuti
- [ ] I profili precedenti conservano soltanto le monete dell’ultima corsa. Non è possibile ricostruire il massimo storico esatto.

## Note tecniche e decisioni architetturali
- [x] Usare Profile.finish per consolidare i risultati. La valuta spendibile è coins, le sole raccolte su strada sono collected. Tenere separati i traguardi automatici awards.
- [x] La demo usa un profilo temporaneo. Verificare la persistenza nella build normale.

- [x] ID stabili in R.MISSIONS, progresso da Profile.mission_progress, pagamento con commit_change. Non cambiare gli ID traduzione usati come chiavi dei premi.

## File principali modificati
- [x] scripts/main.gd, data/text.json per profilo, notifiche e traduzioni. tests/capture.gd --review genera una schermata di controllo. README.md spiega la riscossione.
- [x] data/rules.gd per obiettivi e premi, scripts/profile.gd per persistenza, tests/check.gd per regressioni.

## Test effettuati e verifiche ancora necessarie
- [x] Fase 1. 21.102 controlli Godot e pacchetto Web verificati. Coperti profilo v3, cumulo, singola corsa e ricarica.
- [x] Fase 2. 21.131 controlli, pacchetto Web e verifica grafica a 1280×720. Provate riscossione dopo riavvio, profilo bloccato, avvisi contemporanei e pausa.
- [ ] Verificare su telefono il pannello e l’avviso in gara. La griglia attuale ospita sei righe, prevedere scorrimento se aumenta il catalogo.
