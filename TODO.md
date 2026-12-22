# FB Bike — Gameplay 2.0

## Funzionalità completate
- [x] Analisi di Race, Profile, HUD, statistiche e traguardi.
- [x] Fase 1. Sei missioni configurate con progresso persistente e traduzioni IT/EN.

## Funzionalità in corso
- [ ] Fase 2. Interfaccia, riscossione e notifiche.

## Prossime attività prioritarie
- [ ] Fase 2. Integrare Missioni in Statistiche, riscossione manuale e notifiche.
- [ ] Fase 3. Eventi temporanei dopo 500 m, opportunità ogni 300–500 m con pausa, senza sovrapposizioni. Verificare ripristino e percorribilità.

## Funzionalità future
- [ ] Ambientazioni per pianura, collina, montagna, neve, campagna, foresta e notte. Valutare transizioni per distanza con terreno, vegetazione, sfondo, luce, palette, decorazioni, ostacoli ed eventi dedicati.
- [ ] Altri eventi da valutare dopo la prima versione — traffico, lavori, temporale, nebbia, discesa veloce, tratti ricchi di monete ed eventi ambientali.

## Bug e problemi conosciuti
- [ ] I profili precedenti conservano soltanto le monete dell’ultima corsa. Non è possibile ricostruire il massimo storico esatto.

## Note tecniche e decisioni architetturali
- [x] Usare Profile.finish per consolidare i risultati. La valuta spendibile è coins, le sole raccolte su strada sono collected. Tenere separati i traguardi automatici awards.
- [x] La demo usa un profilo temporaneo. Verificare la persistenza nella build normale.

## File principali modificati
- [x] data/rules.gd per obiettivi e premi, scripts/profile.gd per persistenza, tests/check.gd per regressioni.

## Test effettuati e verifiche ancora necessarie
- [x] Fase 1. 21.102 controlli Godot e pacchetto Web verificati. Coperti profilo v3, cumulo, singola corsa e ricarica.
- [ ] Eseguire tools/test.sh e tools/package-web.sh per ogni fase.
