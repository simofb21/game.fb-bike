# fb-bike-game — roadmap di sviluppo

Base verificata il 21 dicembre 2026 su main, codice c532a82. Leggere [PROGRESS.md](PROGRESS.md) per ripartire e [docs/QA.md](docs/QA.md) per le misure complete.

## Milestone

| Milestone | Stato | Risultato verificabile |
| --- | --- | --- |
| 1. Fondamenta | Completata | Godot 4.7, Compatibility, export statico e strumenti locali |
| 2. Corsa | Completata | Movimento, tre corsie, salto, abbassamento, collisioni e riavvio |
| 3. Simulazione | Implementata, taratura aperta | Partenza a 40 km/h, energia, pendenze, traffico e dossi |
| 4. Bonus | Implementata, taratura aperta | Cinque effetti, scadenze e protezione temporanea |
| 5. Grafica | Implementata, ottimizzazione aperta | Modello articolato, fondali, veicoli, strada riciclata e tre livelli di qualità |
| 6. Progressione | Implementata, persistenza Web da approfondire | Economia, nove traguardi, salvataggi v3 e migrazione |
| 7. Negozio e Officina | Completata per le funzioni richieste | 46 articoli, confronto e anteprime, RGBA e disegni a pagamento |
| 8. Esperienza utente | Implementata, prova fisica aperta | Cruscotto, tutorial, audio, IT/EN, tastiera e touch |
| 9. QA | In corso | 20.502 asserzioni superate, 600 s simulati, desktop circa 60 FPS, touch emulato |
| 10. Consegna locale | Disponibile | Sorgenti, ZIP Web verificato, immagini e guide. Pubblicazione gestita dall'utente |

## Prossime operazioni in ordine

- [ ] **P0. Transazioni e recupero errori.** Riprodurre una scrittura fallita in un profilo isolato. Verificare che saldo, inventario, equipaggiamento e finitura restino invariati. Verificare un secondo tentativo dopo il ripristino e che un profilo di versione futura venga preservato. Correggere gli eventuali difetti e aggiungere test di regressione.
- [ ] **P0. Salvataggi Web.** In un contesto Chromium temporaneo, mantenere la stessa origine e riaprire la pagina. Verificare almeno lingua, impostazioni, progressi ed equipaggiamento. Distinguere il semplice reload dal riavvio del browser. Non usare dati personali.
- [ ] **P1. Prestazioni reali.** Il rendering software è insufficiente. Misurare su WebGL con GPU e telefoni Android/iOS, in tre qualità. Obiettivi 60 FPS desktop e 30 mobile. Controllare memoria e conteggio nodi durante almeno 30 minuti di gioco, riavvii e cambi articolo. Il test di logica di 600 s non copre il renderer.
- [ ] **P1. Input e leggibilità.** Provare su schermo touch fisico la griglia, gli slider, la rotazione e gli swipe. Verificare pausa per perdita del focus, orientamento, audio dopo il primo gesto ed entrambe le lingue.
- [ ] **P2. Bilanciamento.** Raccogliere riscontri reali su prime ondate, energia, frequenza bonus e tempi di acquisto. Modificare data/rules.gd solo in base ai risultati. Mantenere separati vantaggi della divisa e colore.
- [ ] **P2. Verifica prima di ogni consegna.** Rieseguire test, export, validazione ZIP e controlli browser. Aggiornare rapporto e immagini se cambia l'aspetto. Controllare privacy, identità noreply, commit e push. Nessuna pubblicazione esterna.
