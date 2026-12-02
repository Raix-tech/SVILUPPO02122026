# Free AI Hub — Installazione Locale, Backup Totale e Company Brain

Hub multi-provider modulare per API key, modelli AI gratuiti, agenti AI
personalizzabili, Smart Router AUTO, Copilot Pro e accesso controllato al PC.

Data documentazione: 2026-12-02.

---

## 1. Il pacchetto finale è l'unica sorgente

Il file installabile è:

```
free-ai-hub-complete-2026-12-02.zip
```

Contenuto:

- **196 file** elencati in `BACKUP_MANIFEST.json`, di cui 2 dati utente;
- **2 file di controllo**: `BACKUP_MANIFEST.json` e `BACKUP_CHECKSUMS.sha256`;
- **198 voci totali**;
- il perimetro puo' avere ambito cartella, condivisione, disco intero o PC
  intero, locale o remoto, solo dopo autorizzazione esplicita; il selettore
  **Esplora PC** compila cartella o disco locale in sola lettura;
- non contiene se stesso;
- non contiene il vecchio archivio `free-ai-hub-source-2026-11-26.zip`;
- non contiene `node_modules`, `dist`, `dev-dist`, `.git`, `.cache`,
  `.turbo`, `tmp`, `.env` ne' la cartella locale `test/`. Questi vengono
  generati dall'installer o restano fuori dal pacchetto.

Lo ZIP contiene: codice `src/` e `server/`, asset `public/`, script,
documentazione, configurazioni, `.env.example`, `.free-ai-hub-data/`,
`COMPANY_BRAIN/` e `PUNTO DELLA SITUAZIONE/`, inclusa la cartella `tasks/` con
sette task, il contratto Team e il piano operativo `PROSSIMI_PASSI.md`.

Il progetto viene usato su due PC: portatile di casa con utente `utente` e PC di
lavoro con utente `utente`. I percorsi nei documenti e nei task restano
relativi alla radice del progetto: nessun percorso assoluto e' canonico.

---

## 2. Struttura prima e dopo l'installazione

Prima dell'installazione la cartella di progetto contiene solo:

```
free-ai-hub-complete-2026-11-27.zip
.free-ai-hub-data/
COMPANY_BRAIN/
PUNTO DELLA SITUAZIONE/
scripts/
```

Dopo l'installazione vengono ricreati anche:

```
src/, server/, public/
package.json, bun.lock, server.ts, vite.config.ts, tsconfig.json
README.md, DOCUMENTAZIONE_PORTALE.md, LEGGIMI_LOCALE.md
index.html, favicon.ico, metadata.json, capacitor.config.ts
.env (generato), node_modules/ (generato), dist/ (generato)
BACKUP_MANIFEST.json, BACKUP_CHECKSUMS.sha256
```

Le quattro cartelle iniziali non vengono mai sovrascritte nei file già
presenti: vengono solo ripristinati i file mancanti.

---

## 3. Installazione su Windows

1. Copia lo ZIP finale in una cartella di lavoro, ad esempio
   `C:\FreeAIHub`.
2. Entra in `scripts` e fai doppio clic su **`_Installa_Locale.bat`**.

Equivalente da PowerShell:

```
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\FreeAIHub\scripts\Installa_Locale.ps1" -NoPrompt
```

Opzioni disponibili:

| Opzione | Effetto |
| --- | --- |
| `-ZipPath "percorso\file.zip"` | Usa un pacchetto specifico. |
| `-KeepData` | Non tocca affatto `.free-ai-hub-data`. |
| `-NoPrompt` | Nessuna conferma se esiste già un'installazione. |
| `-StartNow` | Avvia il portale subito dopo l'installazione. |
| `-DryRun` | Mostra le azioni senza scrivere nulla. |

Cosa fa l'installer, in ordine:

1. Cerca `free-ai-hub-complete-*.zip` nella cartella di progetto.
2. Estrae il pacchetto in una cartella temporanea creata dall'installer.
3. Verifica l'integrità con `scripts/verify-backup.mjs`: **148/148 file
   di codice**, con 2 file dati esclusi dalla verifica.
4. Copia i file nel progetto. Per `.free-ai-hub-data`, `COMPANY_BRAIN` e
   `PUNTO DELLA SITUAZIONE` copia solo i file mancanti; tutto il resto
   viene aggiornato alla versione dello ZIP.
5. Non ricopia alcun file `.zip` dall'archivio.
6. Crea `.env` da `.env.example` solo se `.env` non esiste.
7. Esegue `npm install --legacy-peer-deps`.
8. Esegue `npm run build` e genera `dist/`.
9. Crea il collegamento Desktop **Free AI Hub**, che punta a
   `scripts\_Avvia_Locale.bat`.
10. Esegue la verifica finale sul codice installato.
11. Rimuove la cartella temporanea di estrazione.

Lo script usa Node portatile da
`%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64` se presente, altrimenti
quello dal PATH di sistema.

---

## 4. Avvio e utilizzo

Per avviare il portale: doppio clic su **`scripts\_Avvia_Locale.bat`**.

- Legge la porta da `.env` (predefinito `3000`).
- Avvia `npm run dev`.
- Avvia un job che controlla `/api/bootstrap` e apre Chrome su
  `http://localhost:3000` quando il server risponde.
- Se `node_modules` manca, richiama automaticamente l'installer.
- Con `-Prod` esegue la build se necessario e poi `npm start`.

La console va lasciata aperta finché il portale è in uso.

Avvio automatico al login di Windows: **`scripts\_AutoAvvia_Locale.bat`**.
Opzioni `-Enable`, `-Disable`, `-Status`. Crea o rimuove solo una
scorciatoia nella cartella Startup; non avvia Chrome e non tocca i file.

---

## 5. Disinstallazione

Doppio clic su **`scripts\_Disinstalla_Locale.bat`**.

Opzioni: `-Yes`, `-KeepData`, `-NoBackup`, `-DryRun`.

Cosa rimuove:

- processi Node del portale avviati da questa cartella;
- collegamenti Desktop riconducibili a questa installazione;
- `node_modules`, `dist`, `dev-dist`, `.env`, `package-lock.json`;
- i file del portale presenti nel manifest.

Prima di rimuovere i dati crea un backup su Desktop, salvo `-KeepData`
o `-NoBackup`. Restano sempre: lo ZIP finale, `LEGGIMI_LOCALE.md`,
i quattro wrapper `.bat`, gli script `.ps1`, `COMPANY_BRAIN`,
`PUNTO DELLA SITUAZIONE` e `.free-ai-hub-data`.

---

## 6. Linux e macOS

Lo ZIP contiene anche `install.sh` e `start-local.sh`.

```
chmod +x install.sh start-local.sh
./install.sh
./start-local.sh
./start-local.sh --prod
```

`install.sh` prepara la cartella dati, crea `.env`, verifica i checksum,
installa le dipendenze ed esegue la build. `start-local.sh` avvia il
server e apre il browser quando `/api/bootstrap` risponde.

---

## 7. Backup totale e verifica

Da **Sidebar → Backup codice locale** oppure
**Impostazioni → Backup Locale Totale del Portale** viene generato uno
ZIP completo, con:

- `src/`, `server/`, `scripts/`, `public/`, configurazioni e documentazione;
- `.env*` e l'intera `.free-ai-hub-data/`;
- `BACKUP_MANIFEST.json` e `BACKUP_CHECKSUMS.sha256`;
- intestazione `X-Backup-Aggregate-Sha256` sull'archivio.

Per verificare l'integrità:

```
npm run verify:backup
```

Il verifier esclude `.free-ai-hub-data/`: sono dati utente mutabili e
vengono aggiornati dal portale in fase di esecuzione. L'esito atteso è:

```
[OK] Verifica integrita bit-per-bit completata: 194/194 file di codice identici al 100%.
[INFO] Dati utente esclusi: 2 file in .free-ai-hub-data/.
```

Se non ci sono file di controllo, il verifier stampa solo un `INFO` ed
esce con codice 0.

---

## 8. Company Brain

`COMPANY_BRAIN/` è la memoria del progetto: 39 file, dei quali 38 Markdown
con frontmatter, indici e wikilink, più `llms.txt`.

- Punto d'ingresso per un agente: `COMPANY_BRAIN/llms.txt`, poi
  `COMPANY_BRAIN/self/_index.md`.
- Fonti: `[PS]`, `[RE]`, `[DO]`, `[ST]`, `[BE]`, `[TR1]`, `[AN]`.
- Journal: `workspace/sessioni/` e `workspace/daily/`.
- Su questo PC `node` non e' nel PATH: usare
  `%LOCALAPPDATA%\FreeAIHub\RuntimeNode24-x64\node.exe` per i comandi a mano.
- Gate: `node scripts/brain-check.mjs`, deve dare `ESITO: OK`.
- Gardener: `node scripts/brain-check.mjs --gardener` oppure
  `npm run gardener`. Audit in sola lettura in tre passate: contenuto grezzo
  senza contesto, regole e coerenza, sicurezza e perimetro. Stampa
  `percorso | motivo | azione consigliata | stato`; non scrive nulla e riporta
  `contract OK` e `control plane OK`.
- Validatore task: `node scripts/brain-check.mjs --tasks` controlla i campi
  obbligatori e i conflitti fra task `in_corso`; `--tasks-selftest` riproduce
  i quattro casi di accettazione senza scrivere file.
- Revisore e budget: `node scripts/brain-check.mjs --review` valida le sette
  revisioni a contesto pulito; `--review-selftest` riproduce sette casi senza
  scrivere file. Il superamento del budget numerico impone stato `bloccato`.
- Inbox Fase D: `--inbox` valida sette task consecutivi con approvazione
  persistente; `--inbox-selftest` riproduce cinque casi, incluso `ferma tutti`.
- Scheda Team Fase E: `--team` valida autenticazione e audit sui sette task;
  `--team-selftest` riproduce sei casi, incluso il rifiuto del VPS attivo.
  Il VPS resta sospeso; stato e condizioni in
  `COMPANY_BRAIN/sources/vps_sospeso_2026-11-30.md`.
- Schema stanza Fase N1: `npm run verify:room` verifica ruoli, modelli,
  permessi, claim con scadenza e brain_destino; dodici casi senza endpoint.
- Chat stanza Fase N2: `npm run verify:room-ui` verifica dieci casi di
  collegamento operativo; turni, inviti, piano e ricevuta nel portale.
- Chat conversazionale N6: `npm run verify:room-conversation` verifica 22 casi
  su registro, streaming, proposte e approvazione eseguita da `roomExecutor.ts`
  nel rispetto di Accesso al PC, perimetro e Auto-Approve. Se manca una
  capacita' dell'agente, la card chiede "Autorizza per questa chat" e riprende
  subito dopo il consenso, senza interrompere il lavoro. I comandi locali
  scelgono lo strumento (`powershell` su Windows) e adattano le forme POSIX
  non ambigue, evitando l'errore "strumento sconosciuto".
- Turni stanza Fase N3: `npm run verify:room-turn` verifica 15 casi su turno
  unico, timeline immutabile, inviti approvati, limiti e costi.
- Piano brain Fase N4: `npm run verify:room-brain` verifica 17 casi su revisione
  pulita, deduplicazione, conflitti e wikilink; nessuna nota viene scritta.
- Adapter task Fase N5: `npm run verify:room-tasks` verifica 16 casi su policy
  `ask/deny`, audit e ricevute senza esecuzione; registro task invariato.
- Piano operativo: `PUNTO DELLA SITUAZIONE/PROSSIMI_PASSI.md`; inventario in 20.33
  e fasi F-L in 20.34, Fase N in 20.39 con schede dettagliate. Regola 23: ogni
  proposta va spiegata prima dell'avvio. F e G chiuse; Fase H parziale in 20.37,
  R3 canale validato, adapter implementato e collegato; prova end-to-end
  differita; I e J chiuse, K e L proposte, Fase N N0-N5 approvate; seconda chat
  multi-agente conversazionale attiva; installazione locale verificata; M6 aperto per G3/M3.
  `remote-install-selftest.mjs` copre 27 casi senza host; il canale reale e'
  stato provato su host autorizzato.
- Regole classificate `[always]`, `[never]`, `[when]`. Una nota superata resta
  in cronologia: la sostituzione usa `supersede: <percorso>` nel frontmatter
  e un wikilink alla nota vecchia; non si cancella nulla.
- Ogni nuova estensione e ogni task multi-agente ha un contratto prompt:
  obiettivo misurabile, vincoli, formato di risposta e condizione di fallimento.
  Vedi `concepts/prompt_contract_estensioni.md` e
  `concepts/control_plane_multi_agente.md`.
- `brain-init.mjs` crea solo le directory, non i contenuti.
- Sei agenti leggono la brain: `script-dev-remote`, `sysadmin-diagnostics`,
  `text-analyst`, `security-auditor`, `sql-api-architect`, `web-researcher`.
- Leggono con `aihub-read` su `COMPANY_BRAIN/...`, anche senza workspace.
- Sei agenti possono scrivere solo dopo approvazione umana: nuove note datate
  e report in `outputs/` con snapshot della versione precedente. Gli agenti 1-5
  usano `workspace/sessioni/`; `web-researcher` usa `workspace/ricerche/` con
  obiettivo, query, fonti, risultati, stato e prossimo passo.
- `script-dev-remote` propone su `code/` e
  `areas/gestione_imaging_medico.md`; `sysadmin-diagnostics` propone su
  `entities/`, `data/`, `areas/manutenzione_remota.md` e
  `areas/inventario_e_plaza.md`; `text-analyst` propone su `concepts/`,
  `projects/` e `areas/portale.md`; `security-auditor` propone su
  `areas/sicurezza.md` e `concepts/sicurezza_*.md`; `sql-api-architect` propone
  su `areas/api_dati.md` e `concepts/api_*.md`; `web-researcher` propone su
  `areas/ricerca_web.md` e `concepts/fonti_*.md`. Le proposte non vengono
  applicate.
- `sysadmin-diagnostics` non puo scrivere credenziali, chiavi, indirizzi IP o
  hostname sensibili. `security-auditor` rifiuta comandi distruttivi;
  `sql-api-architect` rifiuta stringhe di connessione e DDL distruttivi;
  `web-researcher` rifiuta URL con credenziali e percorsi locali.
- Fonti, indici, `docs/` e note esistenti restano intoccabili. Lo storico
  `workspace/ricerche/_index.md` permette di riprendere le ricerche `in corso`.
- Endpoint locali: `GET /api/brain/read?path=...` e `POST /api/brain/write`,
  con percorsi relativi e verifica del percorso reale.

**Competenze integrate.** Ogni prompt contiene il registro delle competenze
dei nove agenti. Un agente può chiederne una con il blocco
`aihub-competence` (`AGENT`, `REASON`); l'utente sceglie **Solo questo caso**,
**Tutta la chat** o **Rifiuta**. La competenza si somma a quella attiva: non
cambia identità, stile, permessi PC, `readOnlyMode` né accesso alla brain.
Massimo tre competenze alla volta; `revoca competenze` le azzera. Lo stato
resta in memoria e si azzera al cambio sessione.

La brain è protetta in installazione: i file esistenti non vengono mai
sovrascritti, quelli mancanti tornano dallo ZIP.

---

## 9. Sicurezza

- Nessun token, segreto o credenziale va scritto nella Company Brain.
- `.env`, `vault.enc.json` e `vault.key` sono dati locali e vanno preservati.
- Il vault usa AES-256-GCM; la chiave master può essere `VAULT_SECRET`
 oppure `.free-ai-hub-data/vault.key`.
- Non condividere gli ZIP che contengono `.env` o vault reali.
