# Free AI Hub — guida operativa del pacchetto finale locale

Data: 2026-12-02. Questa guida vale per `SVILUPPO` e per qualsiasi cartella
in cui si copia il pacchetto finale. Sostituisce le istruzioni che citavano
il vecchio ZIP sorgente `free-ai-hub-source-2026-11-26.zip`.

---

## 1. Il pacchetto finale è l'unica sorgente

```
free-ai-hub-complete-2026-12-02.zip
```

| Elemento | Valore |
|---|---|
| File nel manifest | 196 |
| File di controllo | 2 (`BACKUP_MANIFEST.json`, `BACKUP_CHECKSUMS.sha256`) |
| Voci totali ZIP | 198 |
| Verifica integrità | 194/194 file di codice, 2 file dati esclusi |
| Autoriferimento | assente: lo ZIP non contiene se stesso |
| Vecchio ZIP sorgente | assente dal pacchetto |

Lo ZIP contiene: `src/`, `server/`, `public/`, `scripts/`, documentazione,
configurazioni, `.env.example`, `.free-ai-hub-data/` (2 file),
`COMPANY_BRAIN/` (39 file: 38 note e `llms.txt`) e `PUNTO DELLA SITUAZIONE/`
(18 file, di cui 7 task, contratto Team e piano operativo).

Il perimetro ha quattro ambiti: cartella, condivisione di rete, disco intero
e PC intero, locale o remoto, solo dopo autorizzazione esplicita.

Il progetto viene usato su due PC: portatile di casa con utente `utente` e PC di
lavoro con utente `utente`. I percorsi operativi restano relativi alla radice
del progetto: il percorso assoluto del PC attuale non e' canonico.

Non contiene `node_modules/`, `dist/`, `dev-dist/`, `.git/`, `.cache/`,
`.turbo/`, `tmp/`, `.env` e la cartella locale `test/`: vengono generati
dall'installer o restano fuori dal pacchetto.

---

Dopo la Fase J l'unico percorso approvato e' quello del pacchetto finale:
`scripts\_Installa_Locale.bat` per l'installazione e `scripts\_Avvia_Locale.bat`
per l'avvio. La pagina `Installa in locale` dell'interfaccia e' deprecata e non
avvia installazioni; gli endpoint `/api/local-install/*` restano solo per
compatibilita'.

## 2. Stato atteso prima dell'installazione

La cartella di progetto contiene:

```
free-ai-hub-complete-2026-12-02.zip
.free-ai-hub-data/
COMPANY_BRAIN/
PUNTO DELLA SITUAZIONE/
scripts/
LEGGIMI_LOCALE.md
ANALISI_SISTEMA_DI_COMANDO.md
```

`ANALISI_SISTEMA_DI_COMANDO.md` resta fuori dal pacchetto per decisione 20.30:
e' fonte storica in sola lettura e non viene installata ne' modificata.

Dopo l'installazione tornano anche `src/`, `server/`, `public/`, i file di
configurazione, `.env`, `node_modules/`, `dist/` e i due file di controllo.
È normale: è il risultato completo e avviabile.

Se cancelli una delle tre cartelle protette, l'installer ricrea solo i file
mancanti dallo ZIP. I file già presenti non vengono mai sovrascritti.

| Cartella | Contenuto ZIP | Comportamento |
|---|---|---|
| `.free-ai-hub-data/` | 2 file | Dati utente: preservati, mai sovrascritti |
| `COMPANY_BRAIN/` | 39 file | Memoria: preservata, i mancanti tornano dallo ZIP |
| `PUNTO DELLA SITUAZIONE/` | 18 file | Registro, regole, 7 task, contratto e piano: preservati, i mancanti tornano |

Attenzione: cancellare `.free-ai-hub-data/` ripristina solo lo snapshot dei
2 file dentro lo ZIP. Per i dati vivi usa sempre la disinstallazione con
backup, che crea un archivio separato sul Desktop.

---

## 3. Installazione

### Windows

Doppio clic su **`scripts\_Installa_Locale.bat`**.

Equivalente da PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\Installa_Locale.ps1" -NoPrompt
```

> **Node.js al primo lancio:** `install.bat` alla radice dello ZIP controlla se Node.js e' installato e quale versione ha. Se manca o e' inferiore alla 20 LTS, chiede esplicitamente l'autorizzazione all'utente, mostrando la versione rilevata (se presente) e quella che verra' installata (Node.js LTS ultima disponibile). Solo dopo consenso procede all'installazione automatica; senza consenso esce con errore chiaro. In alternativa, puoi installare manualmente Node.js LTS da https://nodejs.org/ e poi rieseguire.

Opzioni:

```bat
scripts\_Installa_Locale.bat -NoPrompt
scripts\_Installa_Locale.bat -ZipPath "C:\percorso\free-ai-hub-complete-2026-11-27.zip"
scripts\_Installa_Locale.bat -KeepData
scripts\_Installa_Locale.bat -StartNow
scripts\_Installa_Locale.bat -DryRun
```

| Opzione | Effetto |
|---|---|
| `-NoPrompt` | Non chiede conferma se esiste già un'installazione |
| `-ZipPath` | Usa un pacchetto specifico invece della ricerca automatica |
| `-KeepData` | Non tocca affatto `.free-ai-hub-data/` |
| `-StartNow` | Avvia il portale subito dopo l'installazione |
| `-DryRun` | Mostra le azioni senza scrivere nulla |

Fasi dell'installer:

1. Cerca `free-ai-hub-complete-*.zip` nella cartella di progetto; se ce ne
   sono più di uno, prende il più recente.
2. Estrae lo ZIP in una cartella temporanea creata dall'installer, che
   l'utente autorizza eseguendo l'installazione.
3. Verifica l'integrità con `scripts/verify-backup.mjs`: 148/148 file di
   codice identici. Se il pacchetto è corrotto, si ferma.
4. Copia i file nel progetto. Per le tre cartelle protette copia solo i
   file mancanti; tutto il resto viene aggiornato alla versione dello ZIP.
5. Non ricopia alcun file `.zip` presente nell'archivio.
6. Crea `.env` da `.env.example` solo se `.env` non esiste.
7. Esegue `npm install --legacy-peer-deps`.
8. Esegue `npm run build`, generando `dist/`.
9. Crea o aggiorna il collegamento Desktop **Free AI Hub**, che punta a
   `scripts\_Avvia_Locale.bat`.
10. Esegue la verifica finale sul codice installato.
11. Rimuove la cartella temporanea di estrazione.

Node viene preso da `%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64\node.exe`
se presente; altrimenti dal PATH di sistema. Serve Windows con PowerShell
5.1 e connessione Internet per `npm install` e `npm run build`.

### Linux e macOS

```bash
chmod +x install.sh start-local.sh
./install.sh
./start-local.sh
./start-local.sh --prod
```

---

## 4. Avvio del portale

Doppio clic su **`scripts\_Avvia_Locale.bat`** o sul collegamento Desktop.

- Legge la porta da `.env`, predefinito `3000`.
- Avvia `npm run dev`.
- Attende che `/api/bootstrap` risponda, poi apre Google Chrome su
  `http://localhost:3000`.
- Se `node_modules` manca, richiama automaticamente l'installer.
- Con `-Prod` esegue la build se necessario e poi `npm start`.

La console va lasciata aperta finché il portale è in uso. `CTRL+C` ferma
il server.

### Avvio automatico al login

Doppio clic su **`scripts\_AutoAvvia_Locale.bat`**: `1` attiva, `2`
disattiva, `3` mostra lo stato.

```bat
scripts\_AutoAvvia_Locale.bat -Enable
scripts\_AutoAvvia_Locale.bat -Disable
scripts\_AutoAvvia_Locale.bat -Status
```

Crea o rimuove solo una scorciatoia nella cartella Startup. Non avvia
Chrome e non tocca i file del portale. Al login parte solo il server;
se la porta è occupata, lo script segnala l'errore.

---

## 5. Disinstallazione

Doppio clic su **`scripts\_Disinstalla_Locale.bat`**.

```bat
scripts\_Disinstalla_Locale.bat -Yes
scripts\_Disinstalla_Locale.bat -KeepData
scripts\_Disinstalla_Locale.bat -NoBackup
scripts\_Disinstalla_Locale.bat -DryRun
```

Rimuove: processi Node del portale avviati da questa cartella, collegamenti
Desktop riconducibili a questa installazione, `node_modules/`, `dist/`,
`dev-dist/`, `.env`, `package-lock.json` e i file del manifest.

Prima di rimuovere i dati crea un backup su Desktop
(`FreeAIHub-LOCALE-dati-<data>.zip`), salvo `-KeepData` o `-NoBackup`.

Restano sempre: lo ZIP finale, `LEGGIMI_LOCALE.md`, i quattro wrapper `.bat`
con prefisso `_`, gli script `.ps1`, `COMPANY_BRAIN`,
`PUNTO DELLA SITUAZIONE` e `.free-ai-hub-data`. Per reinstallare basta un
altro doppio clic su `scripts\_Installa_Locale.bat`.

La PWA installata in Chrome non viene rimossa dallo script: va eliminata da
`chrome://apps` → tasto destro → Rimuovi da Chrome.

---

## 6. Verifiche manuali

Su questo PC `node` non e' nel PATH: usare il runtime portatile.

```bat
%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64\node.exe scripts\verify-backup.mjs
%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64\node.exe scripts\brain-check.mjs
%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64\node.exe scripts\brain-check.mjs --gardener
```

Esito atteso:

```
[OK] Verifica integrita bit-per-bit completata: 194/194 file di codice identici al 100%.
[INFO] Dati utente esclusi: 2 file in .free-ai-hub-data/.
ESITO: OK
```

`verify-backup.mjs` esclude `.free-ai-hub-data/`: sono dati utente mutabili
che il portale aggiorna durante l'esecuzione. Se i file di controllo non ci
sono, stampa solo un `INFO` ed esce con codice 0.

`brain-check.mjs` controlla 35 note Markdown: frontmatter, limite 300 righe,
minimo 3 wikilink per nota, zero link rotti, zero orfani, unica componente
connessa. Stampa anche la soglia informativa di 200 note totali o 150 link per hub: il superamento non blocca. Deve dare `ESITO: OK` e codice di uscita 0.

`scripts/autoApprove-selftest.mjs` riproduce otto casi Fase F e deve dare
`ESITO: OK`, uscita 0. `scripts/remote-install-selftest.mjs` copre ventidue casi
Fase H senza host: perimetro, comandi interattivi, credenziali, dipendenza da
scrittura, `503` predefinito, adapter reale, idempotenza, parser e assenza di
processi o rete nel primitivo. Anche questo deve dare `ESITO: OK`, uscita 0.
La Fase H R3 ha validato il canale reale su host autorizzato; l'adapter e'
implementato e collegato all'endpoint; la prova end-to-end e' stata differita
su richiesta `[UT]` e G3/M3 resta aperto.

Con `--gardener` lo stesso script fa un audit in sola lettura in tre passate:
contenuto grezzo senza contesto, regole e coerenza, sicurezza e perimetro.
Il report usa `percorso | motivo | azione consigliata | stato`: segnala,
non corregge e non tocca note, indici, ZIP o root. Riporta `contract OK` e
`control plane OK` quando i campi del task e la guida sono presenti.

Con `--tasks` lo script valida il registro dei task: campi obbligatori,
`claim_artefatti`, `claim_host` e conflitti fra task `in_corso`. Con
`--tasks-selftest` riproduce i quattro casi di accettazione senza scrivere
file. Entrambi i comandi devono dare `ESITO: OK` e uscita 0.

Con `--review` lo script valida le tre revisioni reali: contesto pulito,
input ristretto, esito esplicito e motivazione. Con `--review-selftest`
riproduce sette casi senza scrivere file: nessun difetto, obiezione, revisione
mancante, contesto non pulito, obiezione senza evidenza, budget superato e
budget bloccato. Il superamento di `token_max` o `tempo_max_min` impone stato
`bloccato` e `motivo_blocco: budget`; i task storici con budget non misurato
restano esenti. Entrambi i comandi devono dare `ESITO: OK`, uscita 0.

Con `npm run verify:room` lo schema della stanza Fase N1 verifica registro
agenti/modelli, claim con scadenza, modello abilitato, revisore e
`brain_destino`. Dodici casi di rifiuto, `ESITO: OK` e uscita 0.

Con `npm run verify:room-ui` l'anteprima Fase N2 verifica dieci casi di
non-esecuzione: nessuna chiamata operativa, nessuna scrittura, nessun
pulsante attivo e controlli Team invariati. `ESITO: OK` e uscita 0.

Con `npm run verify:room-conversation` la chat N6 verifica ventidue casi,
incluso lo sblocco per singola chat: la proposta passa a
`richiede_autorizzazione`, la card mostra "Autorizza per questa chat", il
consenso resta nella sessione e l'esecuzione riparte subito. Per i comandi
locali la stanza sceglie lo strumento (`powershell` su Windows) e adatta le
forme POSIX non ambigue, così non si ferma su "strumento sconosciuto".
`ESITO: OK` e uscita 0; la Company Brain resta a 38 note e 216 link validi.

Con `npm run verify:room-turn` la Fase N3 verifica quindici casi: turno unico,
eventi immutabili, inviti con approvazione umana, sospensione ai limiti e
costo coerente. `ESITO: OK` e uscita 0.

Con `npm run verify:room-brain` la Fase N4 verifica diciassette casi: revisione
a contesto pulito, obiezione bloccante, deduplicazione, anti-conflitto, piano
immutabile e wikilink validi. Nessuna nota viene scritta. `ESITO: OK`, uscita 0.

Con `npm run verify:room-tasks` la Fase N5 verifica sedici casi: solo `ask/deny`,
task noto e verificato, audit, ricevuta senza esecuzione e registro task invariato.
`ESITO: OK` e uscita 0.

---

## 7. Company Brain

Punto d'ingresso per un agente: `COMPANY_BRAIN/llms.txt`, poi
`COMPANY_BRAIN/self/_index.md`. La brain contiene 35 note Markdown più
`llms.txt`; journal in `workspace/sessioni/`, `workspace/daily/` e storico
ricerche in `workspace/ricerche/`.

Le regole usano `[always]`, `[never]` e `[when]`. Una nota superata non si
cancella: la nota nuova indica `supersede: <percorso>` nel frontmatter e
collega la vecchia. Il gardener verifica la convenzione e segnala gli orfani.

Ogni nuova estensione e ogni task multi-agente richiede un contratto prompt:
obiettivo misurabile, vincoli, formato di risposta e condizione di fallimento.
Permessi e agenti 7-9 restano in piano senza approvazione umana. Il VPS resta
sospeso: stato e condizioni in `sources/vps_sospeso_2026-11-30.md`. La guida
operativa e' in `concepts/control_plane_multi_agente.md`. Il piano successivo
e' in `PUNTO DELLA SITUAZIONE/PROSSIMI_PASSI.md`; inventario in 20.33, fasi
F-L in 20.34 e Fase N in 20.39 con schede dettagliate; regola 23 sulle proposte.
F e G chiuse in 20.35 e 20.36; Fase H in 20.37 con R3 canale validato,
adapter implementato e prova end-to-end differita; I e J chiuse, K e L proposte,
Fase N N0-N5 approvate; installazione locale verificata; M6 aperto per G3/M3.

`brain-init.mjs` crea solo le directory mancanti: i contenuti arrivano
dallo ZIP. Fonti citate: `[PS]`, `[RE]`, `[DO]`, `[ST]`, `[BE]`, `[TR1]`, `[AN]`.

---

## 8. Sicurezza

- Nessun token, segreto o credenziale va scritto nella Company Brain.
- `.env`, `vault.enc.json` e `vault.key` sono dati locali da preservare.
- Il vault usa AES-256-GCM; la chiave può essere `VAULT_SECRET` oppure
  `.free-ai-hub-data/vault.key`.
- Non condividere ZIP che contengono `.env` o vault reali.

## 9. Fase N - estensione della scheda Team, N0-N5 approvate

La Fase N ha N0-N5 approvate il 01/12/2026; l'installazione locale e' verificata; la Fase L resta aperta per G3/M3:
trasforma la Team in una chat orchestrata con moderatore, coordinatore e agenti.
Non esistono aiutanti. Revisore e scrittore della brain sono funzioni agentiche
con permessi propri.

N1 aggiunge schema e registro; N2 l'anteprima; N3 i turni; N4 il piano brain;
N5 collega il piano al registro task con policy `ask/deny`, audit e ricevuta
senza esecuzione, verificato da `verify:room-tasks`. La brain resta l'unica
fonte di verita'. Nessun endpoint, task reale, host remoto o servizio viene
attivato dalle fasi N0-N5 senza approvazione dedicata. Il dettaglio e' in 20.39
del registro e nella sezione 10 di `PROSSIMI_PASSI.md`.

