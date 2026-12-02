# Free AI Hub — Documentazione Tecnica Completa e Guida Passo-Passo

> **File unico ufficiale di documentazione del portale (`DOCUMENTAZIONE_PORTALE.md`)**  
> Questo documento descrive in modo completo, preciso e verificabile **tutte le funzionalità di Free AI Hub**, l'architettura software file per file, il modello di sicurezza, tutte le API REST/SSE e la **cronologia passo-passo di progettazione, migrazione e implementazione**.

---

## Indice dei Contenuti

1. [Panoramica del Portale e Stack Tecnologico](#1-panoramica-del-portale-e-stack-tecnologico)
2. [Architettura del Progetto e Struttura dei File](#2-architettura-del-progetto-e-struttura-dei-file)
3. [Tutte le Funzionalità del Portale (Sezione per Sezione)](#3-tutte-le-funzionalità-del-portale-sezione-per-sezione)
4. [Sicurezza, Crittografia e Controllo Permessi](#4-sicurezza-crittografia-e-controllo-permessi)
5. [Cronologia Passo-Passo: Come è Stato Creato e Implementato](#5-cronologia-passo-passo-come-è-stato-creato-e-implementato)
6. [Riferimento Completo Endpoint Backend (API REST, SSE & Gateway /v1)](#6-riferimento-completo-endpoint-backend-api-rest-sse--gateway-v1)
7. [Variabili d'Ambiente, Persistenza Dati e Comandi Operativi](#7-variabili-dambiente-persistenza-dati-e-comandi-operativi)

---

## 1. Panoramica del Portale e Stack Tecnologico

**Free AI Hub** è un workspace AI multi-provider modulare, progettato per centralizzare in un'unica interfaccia web e desktop (PWA) l'accesso a modelli AI gratuiti e professionali, agenti specializzati, routing intelligente con fallback automatico, esecuzione controllata su PC locale, integrazione Microsoft 365 / GitHub Copilot aziendale e API Gateway compatibile OpenAI per IDE esterni come VS Code (Kilo Code / Cline).

### Stack Tecnologico Principale

| Livello | Tecnologie e Librerie Utilizzate | Scopo |
|---|---|---|
| **Frontend UI** | React `19.0.1`, TypeScript `7.0.2`, Tailwind CSS `4.3.3` (`@tailwindcss/vite`), `lucide-react` `0.546.0`, `motion` `12.23.24` | Interfaccia SPA reattiva, dark/light mode, icone, animazioni |
| **Build & PWA** | Vite `8.3.0`, `vite-plugin-pwa` `2.0.0`, Workbox | Bundle produzione `dist/`, Service Worker offline, manifest PWA installabile |
| **Backend Server** | Node.js `>= 20` (sviluppato su `v24.x`), Express `4.21.2`, `tsx` `4.21.0`, `dotenv` `17.2.3` | Server unificato porta `3000` (API + Gateway `/v1/*` + static/Vite middleware) |
| **SDK AI Nativi** | `@google/genai` `2.4.0` + client HTTP `fetch` nativo Node.js | Chiamate dirette a Google Gemini e a tutti gli endpoint OpenAI-compatibili |
| **Crittografia & Sync** | `node:crypto` (AES-256-GCM + `scrypt`, SHA-256, `timingSafeEqual`) + WebCrypto / IndexedDB | Vault cifrato su disco (`vault.enc.json`) + replica sicura lato browser |
| **Mobile Wrapper** | `capacitor.config.ts` | Predisposizione pacchetto Android/iOS tramite Capacitor |

### Tipografia e Design System
- Font caricati in `index.html`: **Bricolage Grotesque** (titoli/display), **Plus Jakarta Sans** (testo UI) e **JetBrains Mono** (modelli, latenza, token, log e codice).
- Tema chiaro/scuro sincronizzato su `document.documentElement` con classe `.dark` e persistito in `state.json`.
- Layout adattivo con sidebar fissa su desktop (`w-64`), header compatto con drawer laterale su mobile, indicatore di connettività offline (`OfflineIndicator`) e pulsante di installazione PWA (`PWAInstallButton`).

---

## 2. Architettura del Progetto e Struttura dei File

Il portale utilizza un'architettura **full-stack unificata su singola porta (`3000`)**:
- In **sviluppo (`npm run dev` / `tsx server.ts`)**, Express espone tutte le rotte `/api/*` e `/v1/*` e monta `vite.middlewares` in `middlewareMode`.
- In **produzione (`NODE_ENV=production node server.ts`)**, Express serve i file statici compilati in `dist/` gestendo il fallback SPA verso `dist/index.html`.

### Struttura Completa della Directory

```text
/
├── server.ts                         # Entry point Express + Vite middleware + tutte le rotte API e Gateway /v1
├── package.json                      # Dipendenze e script npm (dev, build, start, lint, verify:backup)
├── vite.config.ts                    # Configurazione Vite 8, Tailwind v4, VitePWA, server 0.0.0.0:3000
├── tsconfig.json                     # Configurazione TypeScript (target client/server, esclude dist e capacitor.config.ts)
├── metadata.json                     # Metadati applicativi Free AI Hub
├── index.html                        # Entry HTML SPA, meta SEO/PWA e font Google
├── .env.example                      # Template variabili d'ambiente (PORT, DISABLE_HMR, FREE_AI_HUB_DATA_DIR, VAULT_SECRET, Copilot)
├── capacitor.config.ts               # Configurazione opzionale wrapper mobile Capacitor
├── README.md                         # Panoramica rapida e guida avvio/backup/installazione locale
├── DOCUMENTAZIONE_PORTALE.md         # File unico di documentazione tecnica completa (questo documento)
│
├── free-ai-hub-complete-2026-12-02.zip  # Unico artifact finale: 196 file + 2 di controllo
├── BACKUP_MANIFEST.json / BACKUP_CHECKSUMS.sha256  # File di controllo, dentro lo ZIP
├── LEGGIMI_LOCALE.md                 # Guida operativa del pacchetto finale
├── install.sh  / start-local.sh      # Installer e launcher Linux / macOS (Bash)
│
├── .free-ai-hub-data/                # Dati utente (protetti in installazione, esclusi dal verifier)
├── COMPANY_BRAIN/                    # Memoria del progetto: 38 note + llms.txt (protetta)
├── PUNTO DELLA SITUAZIONE/           # Registro, regole e documentazione operativa (protetto)
│
├── scripts/
│   ├── _Installa_Locale.bat          # Wrapper Windows dell'installer da ZIP finale
│   ├── _Avvia_Locale.bat             # Wrapper Windows di avvio con Chrome
│   ├── _Disinstalla_Locale.bat       # Wrapper Windows di disinstallazione
│   ├── _AutoAvvia_Locale.bat         # Wrapper Windows dell'avvio al login
│   ├── Installa_Locale.ps1           # Estrae e verifica lo ZIP, copia, .env, npm, build, Desktop
│   ├── Avvia_Locale.ps1              # Avvio del server e attesa su /api/bootstrap
│   ├── Avvia_Chrome_Locale.ps1       # Apre Google Chrome sul portale
│   ├── Disinstalla_Locale.ps1        # Rimuove portale conservando ZIP, brain e dati
│   ├── AutoAvvia_Locale.ps1          # Gestisce la scorciatoia Startup
│   ├── install-local.ps1             # Installer storico di generazione pacchetti (legacy)
│   ├── start-local.ps1               # Launcher storico (legacy)
│   ├── brain-init.mjs                # Crea solo le directory mancanti della brain
│   ├── brain-check.mjs               # Gate brain + gardener --gardener, ESITO OK / FAIL
│   └── verify-backup.mjs             # Verifica 194 file di codice; esclude .free-ai-hub-data/
│
├── server/
│   ├── dataDir.ts                    # Risoluzione directory persistente dati (.free-ai-hub-data)
│   ├── store.ts                      # Persistenza JSON atomica (state.json, providers-catalog.json) + 12 provider built-in
│   ├── vault.ts                      # Vault cifrato AES-256-GCM + multi-chiave API + token Gateway + token Copilot
│   ├── ssrfGuard.ts                  # Validazione URL outbound anti-SSRF con blocco IP privati e DNS lookup
│   ├── router.ts                     # Smart Router AUTO, scoring modelli/task, fallback automatico e telemetria usage
│   ├── catalogUpdater.ts             # Sync catalogo remoto models.dev + probing modelli live con revisione utente
│   ├── copilotService.ts             # Integrazione Microsoft 365 Copilot (Entra ID) e GitHub Copilot Enterprise/Pro
│   ├── pcToolsService.ts             # Discovery tool PC (PATH/Desktop/Office/IDE) ed esecuzione controllata
│   ├── sourceBackup.ts               # Generatore archivio ZIP 100% bit-per-bit + BACKUP_MANIFEST.json + SHA-256
│   ├── localInstallService.ts        # Rilevamento runtime cloud/locale, verifica integrità, pipeline SSE e spec IA
│   └── adapters/
│       ├── types.ts                  # Interfacce unificate ProviderAdapter, NormalizedChatRequest/Response
│       ├── registry.ts               # Registro adapter per providerId + costruzione contesto segreti
│       ├── geminiAdapter.ts          # Adapter nativo Google Gemini (@google/genai) con multimodale e streaming
│       ├── openaiCompatible.ts       # Adapter standard OpenAI (/chat/completions, /models) + gestione Cloudflare AI
│       └── errorNormalizer.ts        # Normalizzazione errori HTTP/rete in codici AIErrorCode e flag retry/fallback
│
├── public/                           # Icone PWA (192x192, 512x512, maskable, apple-touch-icon, favicon.ico, icon.svg)
│
└── src/
    ├── main.tsx                      # Mount React Root + registrazione Service Worker PWA
    ├── index.css                     # Import Tailwind CSS v4 + utility tipografiche e scrollbars
    ├── App.tsx                       # Stato globale, bootstrap, modali catalogo/backup, routing sezioni e sync PWA
    ├── types/ai.ts                   # Tutte le definizioni TypeScript condivise client/server
    ├── hooks/usePWAInstall.ts        # Hook beforeinstallprompt per installazione PWA nativa
    ├── services/
    │   ├── apiClient.ts              # Client tipizzato per tutte le API REST/SSE del backend
    │   ├── localWorkspace.ts         # Accesso sicuro a cartelle locali tramite File System Access API
    │   ├── pwaVaultSync.ts           # Snapshot cifrato in IndexedDB (WebCrypto) per persistenza PWA
    │   └── sourceBackupClient.ts     # Salvataggio ZIP locale (File System Access API / Save Picker / Download)
    ├── utils/
    │   ├── agents.ts                 # 9 agenti built-in, prompt di efficienza/perimetro e sanitizzazione profili
    │   ├── agentPermissions.ts       # Risoluzione permessi ereditati per agente e auto-promozione da chat
    │   ├── autoApprove.ts            # 5 profili e 9 categorie granulari di auto-approvazione con analisi rischio
    │   ├── markdown.tsx              # Renderer Markdown sicuro per risposte chat e documenti
    │   ├── pcActions.ts              # Parser/validatore blocchi azione `aihub-pc-exec` (con pulizia marcatori ---END---)
    │   └── workspaceActions.ts       # Parser blocchi `aihub-connect`, `aihub-read`, `aihub-write`
    ├── components/
    │   ├── Sidebar.tsx               # Menu laterale desktop/mobile, contatore provider, aggiornamenti, backup e tema
    │   ├── ProviderIcon.tsx          # Icone/badge per ciascun provider AI
    │   ├── StatusBadge.tsx           # Badge stato connessione (online, rate_limited, error, not_configured, disabled)
    │   ├── WorkspaceActionCard.tsx   # Scheda interattiva approvazione lettura/scrittura file nel workspace locale
    │   ├── PcActionCard.tsx          # Scheda interattiva approvazione ed esecuzione comandi/script su PC
    │   ├── AgentPermissionsPanel.tsx # Pannello perimetro PC e auto-approve integrato nei profili agente
    │   ├── AutoApproveSection.tsx    # Configuratore completo profili e permessi granulari con filtri di rischio
    │   ├── CatalogUpdateModal.tsx    # Modale di conferma selettiva aggiornamenti provider/modelli
    │   ├── SourceBackupModal.tsx     # Modale riepilogo e download Backup Totale 100% Bit-per-Bit
    │   ├── PWAInstallButton.tsx      # Pulsante installazione app PWA
    │   └── OfflineIndicator.tsx      # Banner stato offline / sincronizzazione
    └── pages/
        ├── DashboardPage.tsx         # Panoramica stato sistema, KPI provider/modelli, test e refresh rapidi
        ├── ChatPage.tsx              # Chat universale SSE, Smart Router AUTO, allegati, workspace e azioni PC
        ├── AgentsPage.tsx            # Gestione dei 9 agenti built-in e creazione/modifica agenti custom
        ├── CopilotProPage.tsx        # Workspace dedicato Microsoft 365 Copilot & GitHub Copilot Pro/Enterprise
        ├── ProvidersPage.tsx         # Configurazione 12+ provider, gestione multi-chiave, test e custom provider
        ├── ModelsPage.tsx            # Catalogo ricercabile modelli con filtro provider/tier/capacità e uso diretto
        ├── UsagePage.tsx             # Analisi richieste, token input/output, latenze, fallback ed errori
        ├── LocalInstallPage.tsx      # Sezione installazione locale automatica, script bootstrapper e Kit IA
        ├── DocumentationPage.tsx     # Consultazione interattiva del file unico di documentazione (questa pagina)
        └── SettingsPage.tsx          # Impostazioni generali, Smart Router, Accesso PC, Auto-Approve, Gateway e Backup
```

### Persistenza Dati (`.free-ai-hub-data/`)
Il modulo `server/dataDir.ts` determina la cartella di persistenza nel seguente ordine di priorità (verificando che sia scrivibile):
1. Variabile d'ambiente `FREE_AI_HUB_DATA_DIR` (se impostata)
2. `<PROJECT_ROOT>/.free-ai-hub-data` (predefinita in locale e inclusa automaticamente nei backup ZIP)
3. `<HOME_DIR>/.free-ai-hub-data` (fallback se la cartella di progetto fosse read-only)
4. `<CWD>/.free-ai-hub-data`

All'interno di `.free-ai-hub-data/` risiedono 5 file chiave:
- `state.json`: impostazioni app, smart router, agenti personalizzati/built-in, accessi PC, auto-approve, cronologia chat (fino a 50 sessioni), lista modelli sincronizzati e ultimi 500 record di utilizzo (`usageLogs`).
- `providers-catalog.json`: schema del catalogo provider e elenco `dismissedProviderIds` ignorati negli aggiornamenti.
- `copilot.json`: configurazione tenant/clientId Microsoft 365 & GitHub Copilot, stato licenza e sessioni Copilot Pro.
- `vault.enc.json`: archivio cifrato AES-256-GCM contenente tutte le API key multi-chiave dei provider, custom headers, Gateway token (`__hub_gateway__`) e token OAuth Copilot (`__copilot_m365__`, `__copilot_github__`).
- `vault.key`: chiave master locale generata casualmente a 256 bit (`chmod 600`), usata automaticamente se `VAULT_SECRET` non è specificata in `.env`.

---

## 3. Tutte le Funzionalità del Portale (Sezione per Sezione)

### 3.1 Dashboard (`DashboardPage.tsx`)
- Mostra lo stato sintetico dei **provider configurati e attivi** rispetto al catalogo totale, il numero di **modelli indicizzati** (con distinzione tra gratuiti/free tier e altri) e la modalità attiva (**Smart Router AUTO** vs **Provider/Modello fisso**).
- Permette di eseguire con un clic il **test di connessione live** per un provider o il **refresh globale di tutti i modelli** (`POST /api/models/refresh-all`).
- Offre collegamenti diretti alle sezioni operative principali.

### 3.2 Providers & Vault Multi-Chiave (`ProvidersPage.tsx`, `server/vault.ts`, `server/adapters/*`)
Il portale include **12 provider nativi preconfigurati** senza necessità di moduli esterni aggiuntivi:
1. **OpenRouter** (`openrouter`) — Modelli gratuiti `:free` e catalogo unificato.
2. **Google Gemini** (`gemini`) — Adapter nativo `@google/genai` per Gemini Flash/Pro e multimodale.
3. **Groq** (`groq`) — Inferenza LPU ad altissima velocità (Llama, Qwen, Gemma, Kimi).
4. **SambaNova Cloud** (`sambanova`) — Inferenza RDU gratuita ad alte prestazioni.
5. **Mistral AI** (`mistral`) — Piano Experiment gratuito (Mistral, Codestral, Pixtral).
6. **Cohere** (`cohere`) — API Trial OpenAI-compatibile per modelli Command R/A.
7. **NVIDIA NIM** (`nvidia`) — Oltre 100 modelli open-weight (Llama, Nemotron, DeepSeek).
8. **Cloudflare Workers AI** (`cloudflare`) — 10.000 Neurons/giorno gratuiti; richiede API Token + `Account ID`.
9. **Kilo Gateway** (`kilo`) — Modelli `:free` a rotazione; supporta anche **modalità anonima senza chiave**.
10. **SiliconFlow** (`siliconflow`) — Modelli open-weight gratuiti (Qwen, DeepSeek, GLM).
11. **Z.ai / Zhipu AI** (`zai`) — Modelli GLM Flash gratuiti (`glm-4.7-flash`, `glm-4.5-flash`).
12. **Pollinations AI** (`pollinations`) — API OpenAI-compatibile con API key o **modalità anonima**.

Funzionalità avanzate della pagina **Providers**:
- **Custom Provider OpenAI-compatibili**: aggiunta di qualsiasi endpoint remoto (`POST /api/providers/custom`) con nome, `baseUrl`, percorso chat (`/chat/completions`), percorso modelli (`/models`), modello predefinito e **custom headers** HTTP. Tutte le URL passano attraverso `validateOutboundUrl` (SSRF Guard).
- **Gestione Multi-Chiave per Provider**: per ogni provider è possibile salvare più chiavi API distinte con etichetta personalizzata (`Chiave 1`, `Backup`, ecc.), scegliere istantaneamente la chiave attiva, modificarne etichetta/valore, copiarla in modo sicuro (`POST /api/providers/:id/reveal-key` con `Cache-Control: no-store`), oppure eliminarne una singola o tutte.
- **Test e Diagnostica Reale**: ogni test (`POST /api/providers/:id/test`) registra latenza reale in ms, stato (`online`, `rate_limited`, `error`, `not_configured`, `disabled`) ed eventuale errore normalizzato (`AIErrorCode`).

### 3.3 Catalogo Modelli & Aggiornamento Automatico (`ModelsPage.tsx`, `CatalogUpdateModal.tsx`, `server/catalogUpdater.ts`)
- Aggrega tutti i modelli scaricati dai provider configurati e ne mostra nome, provider, finestra di contesto, capacità (`text`, `coding`, `reasoning`, `multimodal`), tier di prezzo (`free`, `free_tier`, `paid`, `unknown`) e supporto al tool calling.
- Permette ricerca testuale, filtro per provider/tier/capacità e pulsante **Usa in Chat** (imposta automaticamente il provider/modello scelto disabilitando la modalità AUTO).
- **Sincronizzazione Catalogo**: verifica la fonte remota `https://models.dev/api.json` e interroga i provider attivi per scoprire nuovi provider compatibili OpenAI o aggiornamenti ai modelli esistenti.
- Se `autoUpdateCatalogOnLogin` è attivo, esegue il controllo automatico all'avvio e apre la modale **CatalogUpdateModal** consentendo di applicare selettivamente solo i provider desiderati o ignorarli persistentemente (`dismissedProviderIds`).

### 3.4 Chat Universale, Smart Router AUTO & Azioni Locali (`ChatPage.tsx`, `server/router.ts`)
- **Streaming SSE in tempo reale** (`/api/chat` con eventi `meta`, `fallback`, `delta`, `done`, `error`) e interruzione immediata della generazione tramite `AbortController`.
- **Smart Router AUTO**:
  - Seleziona automaticamente il provider e il modello migliori in base alla categoria di lavoro scelta (**General**, **Coding**, **Reasoning**, **Fast**, **Vision**).
  - Applica un algoritmo di scoring (`scoreModelForTask`) che premia i modelli gratuiti quando `preferFree = true`, filtra/premia i modelli multimodali se sono presenti allegati immagine, favorisce Groq/SambaNova per `fast`, modelli `coder/codestral/deepseek` per `coding` e `r1/thinking/pro` per `reasoning`.
  - Ordina i provider secondo stato di salute (`online` > `not_configured` > `rate_limited` > `error`) e lista di priorità personalizzabile (`providerPriority`).
- **Fallback Automatico Resiliente**: se un provider restituisce errore recuperabile (`TIMEOUT`, `NETWORK_ERROR`, `HTTP_429`, `QUOTA_EXHAUSTED`, `HTTP_5XX`, `MODEL_UNAVAILABLE`) **prima di aver emesso token (`!emittedAnyDelta`)**, il router passa automaticamente al candidato successivo registrando la catena completa `fallbackChain` visibile all'utente (mentre blocca il fallback su errori non aggirabili come `SAFETY_REFUSAL` o `MISSING_API_KEY`).
- **Allegati & Multimodale**: supporto caricamento file/immagini codificati Base64 in chat.
- **Workspace Locale & Esecuzione PC direttamente dalla Chat**:
  - Se l'AI propone un blocco `aihub-connect`, `aihub-read` o `aihub-write`, appare la scheda `WorkspaceActionCard` che legge o scrive nella cartella autorizzata dal browser via **File System Access API** (`localWorkspace.ts`).
  - Se l'AI propone un blocco `aihub-pc-exec`, appare la scheda `PcActionCard` che verifica disponibilità dello strumento su PC, permessi PC Access + profilo Auto-Approve, rimuove eventuali marcatori residui (`---END---`), chiede password/segreti in memoria volatile se rileva comandi interattivi, ed esegue il comando sul server locale tramite `POST /api/pc/execute` mostrando `stdout`, `stderr`, exit code e durata in ms.

### 3.5 Sistema Agenti AI Specializzati (`AgentsPage.tsx`, `src/utils/agents.ts`, `src/utils/agentPermissions.ts`)
Il portale include **9 agenti built-in specializzati** (tutti personalizzabili o duplicabili come agenti custom):
1. **Script, Dev & Verifica Remota** (`script-dev-remote`, predefinito) — Scripting PowerShell, Python, Bash, Node.js, Batch e verifiche SSH/WinRM sicure.
2. **Creatore Immagini & Visual** (`image-creator`) — Prompt ad alta precisione e asset grafici SVG/Canvas locali.
3. **Analista di Testi & Documenti** (`text-analyst`, *Sola Lettura*) — Sintesi esecutiva, verifica incongruenze, report ed email.
4. **Ricercatore Online & Fonti** (`web-researcher`) — Strutturazione ricerche, storico riprendibile, fact-checking e citazioni verificabili.
5. **Automazione Office & Dati** (`office-data-automation`) — Excel, Word, PowerPoint, formule, CSV/JSON.
6. **SysAdmin & Diagnostica PC/Rete** (`sysadmin-diagnostics`) — Analisi processi, servizi, rete e log di sistema non distruttivi.
7. **Auditor Sicurezza & Hardening** (`security-auditor`, *Sola Lettura*) — Audit vulnerabilità, gestione segreti, SSRF, SQLi/Command Injection.
8. **Redattore & Traduttore Tecnico** (`technical-translator-writer`) — Traduzioni fedeli e documentazione tecnica.
9. **Architetto Database, SQL & API** (`sql-api-architect`) — Schemi relazionali, query parametrizzate e contratti REST.

Ogni agente possiede:
- **Principio di Massima Efficienza Operativa** (`enforceEfficiencyPrinciple`) e **Perimetro Operativo & Sicurezza Credenziali** (`enforcePerimeterAndCredentials`) iniettabili automaticamente nel system prompt.
- **Ruolo, Lingua, Stile di risposta** (`conciso`, `bilanciato`, `dettagliato`), **Categoria Smart Router preferita**, **Modus Operandi**, **Regole ferree**, **Formato Output** e flag **Sola Lettura** (`readOnlyMode`).
- **Ereditarietà Permessi (`AgentPermissionsPanel.tsx`)**: un agente può avere permessi propri (`pcAccessOverride` + `autoApproveOverride`) che si applicano automaticamente in ogni chat in cui viene selezionato; inoltre, i permessi concessi dall'utente durante una chat ("Consenti sempre in chat") vengono promossi automaticamente nel profilo dell'agente (`mergePermissionsIntoAgent`).

### 3.6 Copilot Pro Aziendale (`CopilotProPage.tsx`, `server/copilotService.ts`)
Sezione separata dedicata alle utenze aziendali con due modalità indipendenti:
- **Microsoft 365 Copilot (Entra ID)**:
  - Autenticazione tramite **OAuth 2.0 PKCE Popup**, **Device Code Flow** oppure **Credenziali aziendali dirette** (`/api/copilot/m365/login-credentials`).
  - Controllo reale delle licenze assegnate tramite Microsoft Graph API (`refreshCopilotLicenseStatus`) e verifica idoneità per modalità **Chat** e **Cowork**.
- **GitHub Copilot Enterprise / Pro**:
  - Autenticazione via **GitHub OAuth Popup** o **Device Flow** (compatibile anche con URL GitHub Enterprise Server personalizzato).
  - Refresh catalogo modelli GitHub Copilot e streaming chat dedicato (`/api/copilot/chat`).
- Tutte le sessioni Copilot Pro sono separate dalle chat gratuite e persistite in `copilot.json`, mentre access/refresh token restano cifrati nel Vault.

### 3.7 Statistiche d'Uso (`UsagePage.tsx`)
- Registra cronologia fino a 500 chiamate AI (`state.usageLogs`) provenienti sia dalla Chat interna sia dal Gateway `/v1/*`.
- Visualizza tasso di successo, latenza media, token consumati (`inputTokens`, `outputTokens`, `totalTokens`), ripartizione per provider/modello, catene di fallback e codici errore, con possibilità di azzeramento (`DELETE /api/usage`).

### 3.8 Impostazioni, Accesso al PC, Auto-Approve & API Gateway (`SettingsPage.tsx`)
Organizzata in schede tematiche (**Generale**, **Accesso al PC**, **Auto-Approve**, **Integrazioni**):
- **Impostazioni Generali & Smart Router**: tema Dark/Light, Prompt di sistema globale, ordinamento manuale priorità provider per Smart Router AUTO, preferenza modelli gratuiti, attivazione fallback automatico.
- **Accesso al PC (`server/pcToolsService.ts`)**:
  - Scansiona automaticamente il sistema rilevando **tool built-in** (`powershell`, `cmd`, `windows-terminal`, `bash`, `python`, `node`, `npm`, `npx`, `git`, `vscode`, `ms-word`, `ms-excel`, `ms-powerpoint`, `ms-outlook`, `ms-access`, `ms-edge`, `chrome`, `firefox`), **strumenti prioritari nel `PATH`** (oltre 60 utility tra cui `docker`, `kubectl`, `gh`, `pip`, `ffmpeg`, `sqlite3`, `ssh`, `winget`, `brew`, ecc.), **programmi sul Desktop / Start** e **strumenti personalizzati** aggiunti dall'utente (`/api/pc/custom-tool`).
  - 4 modalità di accesso: **Nessun accesso** (`none`), **Accesso limitato** (`limited`), **Accesso personalizzato** (`custom` per gruppi e singoli tool) e **Accesso completo** (`full`).
  - **Cartella di lavoro PC predefinita (`defaultWorkingDirectory`)**: percorso assoluto configurabile per mappare in sicurezza i percorsi relativi e mostrare in `PcActionCard` l'anteprima della `Directory effettiva` prima dell'esecuzione. Accanto al campo è disponibile **Esplora PC**, un selettore locale in sola lettura che elenca unità e sottocartelle e compila il percorso.
- **Auto-Approve Granulare (`AutoApproveSection.tsx`, `src/utils/autoApprove.ts`)**:
  - 5 profili rapidi: **Sicuro**, **Sviluppo**, **Automazione**, **Completo** e **Personalizzato**.
  - **9 categorie** granulari configurabili singolarmente: `filesAndFolders`, `terminalAndCommands`, `applications`, `webAndBrowser`, `softwareAndPackages`, `processesAndSystem`, `clipboardAndDesktop`, `gitAndDev`, `network`.
  - Evidenziazione chiara e blocco prudenziale per **6 gruppi ad alto rischio**: eliminazione di file/branch, modifica di sistema (Registro Windows, servizi, PATH, rete, spegnimento), privilegi amministrativi, upload di dati/push remoti, gestione account/login automatico, installazione/disinstallazione software di sistema.
- **OpenAI-Compatible Gateway (`/v1/models` e `/v1/chat/completions`)**:
  - Generazione, copia protetta e revoca del **Gateway Token** (`faih-...`).
  - Permette a **VS Code (Kilo Code / Cline)** o a qualsiasi client OpenAI SDK di usare Free AI Hub con modello `auto`, `auto:coding`, `auto:reasoning`, `auto:fast`, `auto:vision` o `<provider>/<modelId>`.
- **Export / Import Configurazione & Sincronizzazione PWA IndexedDB**:
  - Export JSON di impostazioni e provider in chiaro o **cifrato con password (AES-256-GCM)** per includere anche tutte le API key (`POST /api/backup/export` e `/api/backup/import`).
  - **PWA Vault Sync (`pwaVaultSync.ts`)**: salva automaticamente uno snapshot cifrato lato browser in **IndexedDB** usando una chiave AES-GCM non esportabile generata con WebCrypto API; all'avvio, se il server è vuoto o ripristinato da zero, propone/esegue il ripristino automatico da IndexedDB (`POST /api/pwa-sync/restore`).

### 3.9 Backup Totale 100% Bit-per-Bit (`SourceBackupModal.tsx`, `server/sourceBackup.ts`)
Progettato per non perdere mai neanche un byte del progetto né delle configurazioni:
- Scansiona l'intero albero di progetto escludendo esclusivamente le directory rigenerabili (`node_modules`, `dist`, `dev-dist`, `.git`, `.aistudio`, `.cache`, `.turbo`, `tmp`) e la cartella locale di lavoro `test/`.
- **Include forzatamente il 100% di**: codice sorgente (`src/`, `server/`), `scripts/`, file `.env*`, configurazioni, icone `public/`, documentazione, e **l'intera cartella `.free-ai-hub-data/`** (`state.json`, `providers-catalog.json`, `copilot.json`, `vault.enc.json`, `vault.key`), anche qualora `FREE_AI_HUB_DATA_DIR` puntasse esternamente alla root.
- Genera all'interno dello ZIP:
  - `BACKUP_MANIFEST.json` con elenco file, byte esatti e metadati
  - `BACKUP_CHECKSUMS.sha256` con impronta SHA-256 individuale per ogni singolo file
  - Intestazione HTTP `X-Backup-Aggregate-Sha256` sull'archivio compresso.
- Nell'artifact definitivo `free-ai-hub-complete-2026-12-02.zip` il manifest
  elenca 196 file e i 2 file di controllo stanno nello ZIP senza essere
  manifestati. Il verifier controlla 194 file di codice ed esclude i 2 file
  mutabili di `.free-ai-hub-data/`; esito atteso `194/194`, uscita 0.
- Supporta salvataggio automatico periodico configurabile (`sourceBackup.autoEnabled`, `intervalHours`) e scelta cartella locale persistente tramite File System Access API (`sourceBackupClient.ts`).

### 3.10 Installa in Locale & Kit Generazione Pacchetti (`LocalInstallPage.tsx`, `server/localInstallService.ts`)
Sezione completa dedicata all'installazione sul PC reale dell'utente:
- **Rilevamento Ambiente Cloud vs PC Locale** (`GET /api/local-install/info`): distingue automaticamente se il server è in esecuzione in un container remoto (es. Cloud Run / AI Studio) oppure localmente sul computer dell'utente.
- **Installazione Automatica Diretta in 1 Clic (`POST /api/local-install/run`)**: quando eseguito sul PC locale, lancia via SSE la pipeline completa (`.env`, `.free-ai-hub-data`, verifica SHA-256, `npm install`, `npm run build`, creazione collegamento Desktop su Windows) mostrando avanzamento e log terminale in diretta.
- **Flusso Cloud -> PC Automatico**:
  - Download 1-clic del Pacchetto Completo ZIP 100% bit-per-bit;
  - Download diretto di script bootstrapper auto-estrattivi (`FreeAIHub-AutoInstall.bat` per Windows e `free-ai-hub-autoinstall.sh` per Linux/macOS);
  - Comandi rapidi copiabili in una riga (PowerShell / Bash) con cartella destinazione personalizzabile;
  - Verifica integrità live SHA-256 (`POST /api/local-install/verify` / `scripts/verify-backup.mjs`).
- **Kit per Generazione Pacchetto d'Installazione con l'IA**:
  - Generatore di specifiche tecniche (`aiSpecMarkdown` dinamico estratto da `package.json`, `.env.example`, Node runtime e dati reali) e prompt specializzati per 4 target (**Windows `Setup.exe` Inno Setup**, **App Desktop Electron**, **Servizio Windows in Background + PWA**, **Docker & Docker Compose**), con pulsante diretto **"Invia all'IA in Chat"** verso l'agente `script-dev-remote`.
- **Nota sul percorso definitivo**: i comandi generati da questa pagina
  citano i launcher storici `install.bat` e `start-local.bat`. Per
  installare il pacchetto completo di oggi usare invece
  `scripts\_Installa_Locale.bat` e `scripts\_Avvia_Locale.bat`, come
  descritto nella sezione 3.12 e in `LEGGIMI_LOCALE.md`. La brain non e'
  collegata a questa pagina: resta memoria locale protetta.

### 3.11 Documentazione Integrata (`DocumentationPage.tsx`, `DOCUMENTAZIONE_PORTALE.md`)
- Espone direttamente all'interno del portale il contenuto del **file unico ufficiale `DOCUMENTAZIONE_PORTALE.md`** servito via `GET /api/documentation`, con indice interattivo, ricerca interna, vista formattata / sorgente grezzo Markdown, copia negli appunti e download diretto del file `.md`.

### 3.12 Pacchetto Finale, Installer Locale e Company Brain

Questa sezione descrive l'artifact definitivo e sostituisce il flusso che usava
`free-ai-hub-source-2026-11-26.zip`. Le sezioni 3.9 e 3.10 restano la
descrizione delle funzionalità storiche del portale, non la procedura
definitiva di installazione.

**Artifact.** `free-ai-hub-complete-2026-12-02.zip` contiene 196 file nel
manifest più 2 file di controllo, per 198 voci totali. Non contiene se
stesso, non contiene il vecchio ZIP sorgente, non contiene `node_modules`,
`dist`, `dev-dist`, `.git`, `.cache`, `.turbo`, `tmp`, `.env` o `test/`.
Questi ultimi vengono generati dall'installer o restano fuori dal pacchetto.
Include invece `COMPANY_BRAIN/` (39 file: 38 note e `llms.txt`),
`PUNTO DELLA SITUAZIONE/` (18 file, di cui 7 task, contratto Team e piano
operativo `PROSSIMI_PASSI.md`),
`.free-ai-hub-data/` (2 file),
script, codice, asset, documentazione e `.env.example`.

**Installer Windows.** `scripts\_Installa_Locale.bat` richiama
`scripts/Installa_Locale.ps1`. Opzioni: `-ZipPath`, `-KeepData`,
`-NoPrompt`, `-StartNow`, `-DryRun`. Il flusso è: ricerca
`free-ai-hub-complete-*.zip`, estrazione in temporanea fuori progetto,
verifica checksum, copia selettiva, creazione di `.env` solo se assente,
`npm install --legacy-peer-deps`, `npm run build`, collegamento Desktop a
`scripts\_Avvia_Locale.bat`, verifica finale, pulizia della temporanea.
Nessun file `.zip` dell'archivio viene ricopiato nell'installazione.

**Cartelle protette.** `.free-ai-hub-data/`, `COMPANY_BRAIN/` e
`PUNTO DELLA SITUAZIONE/` sono protette file per file: i file esistenti non
vengono mai sovrascritti, quelli mancanti vengono ripristinati dallo ZIP.
Cancellare una cartella intera quindi la ricrea dallo snapshot; cancellare
singoli file ripristina solo quelli. Tutto il resto del progetto viene
aggiornato alla versione dello ZIP.

**Verifica.** `scripts/verify-backup.mjs` controlla 194 file di codice ed
esclude i 2 file mutabili di `.free-ai-hub-data/`, che il portale aggiorna
a runtime. Esito atteso: `194/194 file di codice identici al 100%` con
`[INFO] Dati utente esclusi: 2 file`. Se mancano i file di controllo stampa
un `INFO` ed esce 0. `scripts/brain-check.mjs` verifica 35 note Markdown su
frontmatter, limite 300 righe, minimo 3 wikilink, link rotti, orfani e
connettività: deve dare `ESITO: OK` e uscita 0.

Con `--gardener`, oppure `npm run gardener`, lo stesso script esegue un audit
in sola lettura in tre passate: contenuto grezzo senza contesto, regole e
coerenza, sicurezza e perimetro. Il report è
`percorso | motivo | azione consigliata | stato` e non modifica note, indici,
ZIP o root. Le segnalazioni sono consulenziali e l'esito resta `ESITO: OK`.
La passata 2 riporta `contract OK` e `control plane OK` quando contratto e
guida operativa sono presenti.

Le regole di `llms.txt` usano `[always]`, `[never]` e `[when]`: il gardener
verifica che le tre etichette e la convenzione `supersede` siano presenti.
Una nota superata resta in cronologia; la sostitutiva e' datata, indica
`supersede: <percorso>` nel frontmatter e collega la nota vecchia con un
wikilink. Nessuna cancellazione automatica. Un supersede valido, con target e
wikilink verificati, chiude la segnalazione `superato` del gardener.

La convenzione sui wrapper in `scripts/` con prefisso `_` resta una scelta di
ordine, non una regola di audit: i file `.bat` possono esistere in radice o in
`scripts/`, con o senza prefisso, e il gardener non li segnala.

Ogni nuova estensione e ogni task multi-agente richiede un contratto prompt con
quattro campi: obiettivo misurabile, vincoli, formato di risposta e condizione di
fallimento. Il contratto copre task, permessi, VPS e agenti 7-9; il gardener ne
verifica la presenza e riporta `contract OK` e `control plane OK`. Nessuna
estensione viene attuata senza approvazione umana. I dettagli sono in
`concepts/prompt_contract_estensioni.md` e `concepts/control_plane_multi_agente.md`.

**Accesso agenti alla brain.** Tutti i sei agenti built-in ricevono il blocco
`[COMPANY BRAIN - LETTURA E SCRITTURA CONTROLLATA]`. Leggono con `aihub-read`
su `COMPANY_BRAIN/...`, senza collegare la cartella come workspace. L'endpoint
`GET /api/brain/read?path=...` accetta solo file `.md`/`.txt` interni alla brain
e verifica il percorso reale. Ogni `aihub-pc-exec` che punta alla brain viene
bloccato lato client.

**Scrittura controllata (agenti 1-6).** `POST /api/brain/write` accetta solo
`script-dev-remote`, `sysadmin-diagnostics`, `text-analyst`, `security-auditor`,
`sql-api-architect` e `web-researcher`, solo dopo approvazione umana tramite
card: non usa Auto-Approve ne consenso di sessione. Le zone comuni sono:

- `workspace/sessioni/AAAA-MM-DD-<slug>.md`: note nuove per gli agenti 1-5;
- `workspace/ricerche/AAAA-MM-DD-<slug>.md`: note nuove per l'agente 6, con
  obiettivo, query, fonti, risultati, stato e prossimo passo;
- `outputs/*.md`: report, con conservazione della versione precedente.

Lo storico `workspace/ricerche/_index.md` elenca le ricerche: il prompt
dell'agente 6 impone di leggerlo prima di cercare e di riprendere le note con
`stato: in corso`. Le proposte di diff sono salvate in `outputs/proposte/` e non
applicate al file target. L'agente 1 propone su `code/...` (anche `.mjs`/`.ts`)
e `areas/gestione_imaging_medico.md`; l'agente 2 propone su `entities/...`,
`data/...`, `areas/manutenzione_remota.md` e
`areas/inventario_e_plaza.md`. L'agente 3 propone su `concepts/...`,
`projects/...` e `areas/portale.md`. L'agente 4 propone solo su
`areas/sicurezza.md` e `concepts/sicurezza_*.md`. L'agente 5 propone solo su
`areas/api_dati.md` e `concepts/api_*.md`. L'agente 6 propone solo su
`areas/ricerca_web.md` e `concepts/fonti_*.md`. Per l'agente 2 il contenuto e
controllato: credenziali, chiavi private, indirizzi IP e pattern di token
vengono rifiutati. L'agente 4 rifiuta comandi distruttivi o eseguibili;
l'agente 5 rifiuta stringhe di connessione e operazioni DDL distruttive;
l'agente 6 rifiuta URL con credenziali e percorsi locali.

Restano intoccabili `sources/CANON.md`, `sources/PANORAMICA_OPERATIVA.md`,
`llms.txt`, tutti i file `_index.md`, `docs/` e `workspace/daily/`. Ogni nota
deve avere frontmatter con `generated_by: agent`, `generation_kind` coerente,
almeno tre wikilink validi e al massimo 300 righe; la richiesta deve indicare
motivo, fonte `[BE]` o `[UT]` e data. Le scritture identiche non generano
duplicati; i report sovrascritti lasciano una copia in `.brain-snapshots/`.
Le note generate sono esenti solo dalla regola dell'orfano: i link in entrata
vengono segnalati dal gardener, che è in sola lettura; l'aggiunta resta manuale.
Dopo ogni scrittura serve il gate `ESITO: OK`.
Il flusso e attivo in `ChatPage.tsx` e `CopilotProPage.tsx`.

**Competenze integrate.** Il registro delle competenze dei nove agenti è in
`src/utils/agentCompetencies.ts` e viene iniettato in ogni prompt. L'agente
richiede una competenza con il blocco:

````
```aihub-competence
AGENT: sysadmin-diagnostics
REASON: leggere i log di rete con metodo diagnostico
```
````

La card mostra *Solo questo caso*, *Tutta la chat* e *Rifiuta*. Le competenze
si sommano a quella dell'agente attivo: non cambiano identità, stile,
permessi PC, `readOnlyMode` né livello di accesso alla brain. In caso di
conflitto prevalgono le regole dell'agente attivo e il prompt globale. Il
numero massimo è tre; `revoca competenze` azzera tutto. Lo stato è solo in
memoria e si azzera al cambio sessione. La risposta deve dichiarare la
competenza usata e il passo a cui è stata applicata. Il flusso è attivo sia
in Chat sia nella pagina Copilot Pro.

**Avvio e rimozione.** `scripts\_Avvia_Locale.bat` avvia il server e apre
Chrome su `http://localhost:3000`; `-Prod` usa la build compilata.
`scripts\_AutoAvvia_Locale.bat` gestisce il lancio al login con `-Enable`,
`-Disable`, `-Status`. `scripts\_Disinstalla_Locale.bat` rimuove processi,
collegamento, file generati e file del manifest, creando un backup dei dati
su Desktop salvo `-KeepData` o `-NoBackup`. I quattro wrapper hanno il
prefisso `_` per comparire in cima alla cartella `scripts/`.

**Esiti verificati il 2026-11-27.** Estrazione pulita 123/123, brain gate
24 note e 106 link validi, installazione reale da cartella vuota con exit 0,
610 pacchetti npm, build Vite completata, `/api/bootstrap` HTTP 200,
collegamento Desktop corretto. Dopo la reinstallazione dell'utente:
verifica 123/123 e brain gate OK. Queste cifre sono cronologia.

**Stato aggiornato al 2026-12-01.** Estrazione pulita 171/171, brain gate
35 note e 207 link validi, gardener con `contract OK` e `control plane OK`
e una sola segnalazione nota. Il piano 3.13 e' stato rivisto come control plane
multi-agente; il registro contiene 7 task in
`PUNTO DELLA SITUAZIONE/tasks/`, il contratto della scheda Team e il piano
operativo `PROSSIMI_PASSI.md`. Nessun permesso e' stato esteso senza
autorizzazione esplicita; i quattro ambiti del perimetro sono attuati.
Dopo la Fase J resta un solo launcher approvato, quello del pacchetto finale;
la pagina `Installa in locale` e' deprecata e non avvia installazioni.
L'esperienza operativa del lavoro svolto e' ora in due note della brain:
`sources/esperienza_operativa_2026-11-29.md` con 10 casi concreti e
`concepts/metodo_script_operativi.md` con 24 regole tecniche. Nessun riferimento
a cartelle storiche resta nella documentazione. Qualsiasi cartella di qualsiasi
postazione, locale o remota, e' utilizzabile dopo autorizzazione esplicita.

Il perimetro ha quattro ambiti selezionabili:

| Ambito | Effetto |
| --- | --- |
| `folder` | cartella singola, comportamento storico |
| `share` | condivisione di rete intera |
| `drive` | disco intero, locale o admin share remota |
| `pc` | PC intero, locale se l'host e' vuoto, remoto se l'host e' indicato |

L'ambito e' salvato in `AuthorizedNetworkFolder.scope`; le voci senza campo
restano `folder`. L'autorizzazione resta sempre esplicita e non ereditabile.

### 3.13 Piano ibrido: scheda Team multi-agente (futura, rivista il 29/11/2026)

Fonte: `[BE]` + `[UT]` + `[AN]`. La bozza del 27/11 resta in cronologia:
voce `team`, canale condiviso, coordinatore, reviewer avversariale, Inbox e
delegazione con card `aihub-delegate` (`TO`, `TASK`, `CONTEXT`). Nessuna parte
e' nel codice attuale e nessun permesso implicito viene esteso da quella
bozza. L'unica estensione successiva e' il campo `scope` del perimetro,
autorizzata esplicitamente il 30/11 e descritta nella sezione 3.12.

**Principio aggiornato.** La stanza non e' il comando. Il control plane e' il
registro dei task su filesystem locale, con un solo owner, append-only e
fuori dal portale e dalla chat/OpenCode. Il portale resta la superficie
operativa; Buzz e' solo lo spunto concettuale della trascrizione `[BE]`,
non un servizio installato ne' un canale attivo.

**Sei pezzi del control plane.**

1. Registro task: file per task con stato, contratto e prova compilata a fine.
2. Dispatcher deterministico: rifiuta conflitti, task senza criterio e prova
   vuota; registra chi, cosa, quando e exit code in log append-only.
3. Inbox: chat/OpenCode e portale servono a discutere e approvare, non a
   eseguire il ciclo.
4. Scrittore unico: un agente alla volta per file, documento, output e host.
5. Reviewer a contesto pulito: solo specifica, output e definizione di
   successo; esiti `Obiezione / Evidenza / Correzione minima`; non approva e
   non scrive.
6. Gate umano: lista chiusa di azioni irreversibili con `approvato_da` e data.

**Contratto del task.** Obbligatori `id`, `stato`, `owner`, `revisore`,
`scrive`, `legge`, `claim_artefatti`, `claim_host`, `vincoli`, `budget`,
`criterio_successo`, `condizione_fallimento`, `approvato_da` e `prova`.
Stati: `proposto`,
`approvato`, `in_corso`, `bloccato`, `verificato`, `annullato`. Formato di
risposta: `id | stato | esito | exit_code | verifica_indipendente`.

**Mappatura OpenCode V2.** Subagent con contesto fresco come owner del task;
permessi `allow/ask/deny` su `legge`/`scrive` e regole always/never/when;
approvazioni `once/always/reject` come `approvato_da`; policy `deny` per le
azioni irreversibili; `session list/export/import` per snapshot e ripristino.

**Fasi con accettazione.**

- Fase A: completata. `PUNTO DELLA SITUAZIONE/tasks/` contiene 7 task reali
  con contratto e prova; accettazione verificata: 7 task verificati, gate OK,
  nessuna nota di brain toccata.
- Fase B: completata. `node scripts/brain-check.mjs --tasks` valida sette task
  con zero errori; `--tasks-selftest` copre conflitto di artefatto, conflitto
  di host e criterio mancante. Accettazione: rifiuti espliciti, `ESITO: OK`,
  uscita 0.
- Fase C: completata. `--review` valida sette revisioni reali a contesto
  pulito; `--review-selftest` copre sette casi, inclusi obiezione e budget
  superato. Accettazione: "nessun difetto" motivato su tutti e sette i task,
  oppure obiezione con evidenza e correzione minima; il superamento del budget
  numerico blocca il task. `ESITO: OK`, uscita 0.
- Fase D: completata. `--inbox` valida 7 task consecutivi con approvazione
  persistente (`approvato_da` e data), canale usato solo per approvare ed
  esecuzione nel registro; `--inbox-selftest` copre cinque casi, inclusi
  approvazione mancante, canale di esecuzione e `ferma tutti`. La semantica di
  `ferma tutti` blocca i task `in_corso` con `motivo_blocco: ferma tutti`, senza
  cancellazioni ne' azioni irreversibili; la ripresa richiede nuova
  approvazione esplicita. Buzz resta solo lo spunto concettuale `[BE]`, non
  servizio installato ne' canale attivo. `ESITO: OK`, uscita 0.
- Fase E: completata per autenticazione, audit e criteri verificabili della
  scheda `team`. `TEAM_CONTRATTO.md` fissa `approvato_da` e data, identita'
  verificata, nessun segreto e log append-only con chi, cosa, quando ed esito.
  `--team` valida 7 task consecutivi e il contratto, 0 errori;
  `--team-selftest` copre sei casi, incluso il rifiuto del VPS attivo.
  Il pulsante `ferma tutti` usa la semantica della Fase D e produce una voce di
  audit. Il VPS resta sospeso: nessun upload, git o servizio attivo. `ESITO: OK`,
  uscita 0. L'accettazione storica "verifica del servizio sempre acceso" resta
  sospesa con il VPS. Stato e condizioni per riaprire in
  `COMPANY_BRAIN/sources/vps_sospeso_2026-11-30.md`.

**Piano operativo dopo la Fase E.** `PUNTO DELLA SITUAZIONE/PROSSIMI_PASSI.md`
fa parte del pacchetto e del manifest. Il primitivo di esecuzione remota e'
presente e R3 ha validato il canale Scheduler RPC su un host autorizzato;
l'adapter reale e' implementato e collegato all'endpoint, mentre la prova
end-to-end e' stata differita su richiesta `[UT]` e G3/M3 resta aperto. Le priorita' residue
sono P1 residui del portale e P2 igiene del pacchetto. Il piano dopo la Fase E:
fasi F-L in 20.34 e Fase N in 20.39 con schede dettagliate, regola 23 sulle proposte.
F e G chiuse; Fase H in 20.37 con R3 canale validato, adapter implementato e prova
end-to-end differita; I e J chiuse, K e L proposte, Fase N N0-N5 approvate.
VPS sospeso.

**Due ambienti di lavoro.** Il progetto viene usato su due PC: il portatile di
casa con utente `utente` e il PC di lavoro con utente `utente`. Le radici
assolute cambiano: documenti, task e script usano percorsi relativi alla radice
del progetto. Il percorso del PC attuale non e' canonico e non va fissato nei
contratti dei task.

Tempo realistico: una settimana di lavoro diluita, senza toccare il codice del
portale ne' la scrittura controllata della brain.

**Vincoli.** Un solo modello risponde per turno finche' non e' attiva la
scheda team; nessun segreto nei documenti; nessun abbonamento o provider
imposto; i link promozionali della trascrizione non sono fonti di progetto.
Nessun framework multi-agente completo, nessun dibattito come default, nessuna
memoria aziendale nel contesto dell'agente e nessun verdetto dal tono del report.

Dettagli in `COMPANY_BRAIN/concepts/control_plane_multi_agente.md` e
`COMPANY_BRAIN/sources/analisi_sistema_comando_2026-11-29.md`.

### 3.14 Fase N - chat multi-agente stile Buzz, N0-N5 approvate

Fonte: `[UT]` del 01/12/2026 e documento esterno
`IDEE_PORTALE_MULTI_AGENTE_STILE_BUZZ.md`. La scheda Team diventera' una chat
orchestrata: **moderatore → coordinatore → agenti**. La categoria "aiutanti"
e' eliminata; revisore e scrittore della brain sono funzioni agentiche con
permessi specifici.

L'utente seleziona agenti e modello per ogni chat. Gli agenti possono chiedere
l'intervento di altri agenti solo tramite `richiesta_invito` approvata
dall'umano. Turni, timeline append-only, claim `scrive`/`legge`, limiti di loop,
costi, deduplication e reviewer a contesto pulito evitano conflitti e ridondanze.
Ogni risultato approvato confluisce nella brain; la chat non e' fonte di verita'.

Le fasi N0-N5 sono in 20.39 del registro e nella sezione 10 di
`PROSSIMI_PASSI.md`. N0-N5 sono approvate il 01/12/2026; l'installazione
locale e' verificata e M6 resta aperto per G3/M3. Nessun endpoint, task reale,
host remoto, VPS o servizio viene attivato dalla chat.

### 3.15 Fase N1 - schema dati e gate della stanza

N1 introduce `src/types/room.ts`, `server/roomService.ts` e il registro
`PUNTO DELLA SITUAZIONE/ROOM_AGENTI_MODELLI.md`. Ogni stanza dichiara
`scrive`, `legge`, claim con scadenza, budget, `brain_destino`, ruolo e
modello ammesso. Il gate `npm run verify:room` riproduce dodici casi di
rifiuto con `ESITO: OK` e uscita 0.

Nessun file UI, endpoint o task reale e' stato aggiunto. I conteggi del
pacchetto passano a 161 file manifest, 163 voci ZIP e 159 file verificati;
la brain resta a 35 note e 207 link.

### 3.16 Fase N2 - chat operativa della stanza

N2 collega al portale `RoomPrototype.tsx`, la fixture `roomFixture.ts` e il
servizio `server/roomPortalService.ts`: stato stanza, gruppo di agenti
selezionabile, chat con turni, inviti approvati, piano N4 e ricevuta N5.
Gli endpoint `/api/room/portal` sono locali; la brain non viene scritta e
nessun task reale viene avviato. Il gate `npm run verify:room-ui` verifica
dieci casi di collegamento operativo con `ESITO: OK` e uscita 0; lint e build
restano a exit 0.

I conteggi del pacchetto passano a 164 file manifest, 166 voci ZIP e 162 file
verificati; la brain resta a 35 note e 207 link. All'epoca N3-N5 non erano avviate.

### 3.17 Fase N3 - turni, timeline e limiti

N3 introduce `server/roomTurnService.ts` e la policy
`PUNTO DELLA SITUAZIONE/ROOM_TURNI_POLICY.md`. La sessione ammette un solo
turno attivo, eventi congelati con `seq` consecutivo, inviti che diventano
efficaci solo con `approvato_da` umano e sospensione esplicita quando token,
minuti o loop superano il limite. Il costo e' calcolato dalla tariffa del
modello della stanza. Il gate `npm run verify:room-turn` riproduce 15 casi con
`ESITO: OK` e uscita 0; lint e build restano a exit 0.

I conteggi del pacchetto passano a 167 file manifest, 169 voci ZIP e 165 file
verificati; la brain resta a 35 note e 207 link. All'epoca N4-N5 non erano avviate.

### 3.18 Fase N4 - revisione e piano di scrittura brain

N4 introduce `server/roomBrainService.ts` e la policy
`PUNTO DELLA SITUAZIONE/ROOM_BRAIN_WRITE_POLICY.md`. Il revisore lavora solo
su specifica, output e definizione di successo; un'obiezione blocca il piano.
La deduplicazione avviene prima del controllo conflitti. Lo scrittore brain
deve essere unico, registrato e approvato. Il piano e' immutabile, contiene
frontmatter e tre wikilink validi, ma N4 non scrive alcuna nota: la brain
resta a 35 note e 207 link. Il gate `npm run verify:room-brain` riproduce 17
casi con `ESITO: OK` e uscita 0; lint e build restano a exit 0.

I conteggi del pacchetto passano a 170 file manifest, 172 voci ZIP e 168 file
verificati; la brain resta a 35 note e 207 link. All'epoca N5 non era avviata.

### 3.19 Fase N5 - adapter task e policy ask/deny

N5 introduce `server/roomTaskAdapter.ts` e la policy
`PUNTO DELLA SITUAZIONE/ROOM_TASK_POLICY.md`. Il piano N4 viene collegato al
registro task in sola lettura: solo decisioni `ask/deny`, task noto e
`verificato`, approvazione umana coincidente, nessun campo remoto e azioni
vietate respinte. Ogni richiesta produce audit e una ricevuta con
`eseguito: false`. Il gate `npm run verify:room-tasks` riproduce 16 casi con
`ESITO: OK` e uscita 0; lint e build restano a exit 0.

I conteggi del pacchetto passano a 191 file manifest, 193 voci ZIP e 189 file
verificati; la brain resta a 35 note e 207 link. La chat della stanza e'
operativa nel portale; M6 resta aperto per G3/M3.

### 3.20 Fase N6 - seconda chat multi-agente conversazionale

N6 collega alla scheda Team la chat conversazionale gia' matura presente
nell'installazione: `src/components/room/RoomChat.tsx`,
`src/hooks/useRoomConversation.ts` e `src/types/roomChat.ts`, con i motori
`server/roomConversation.ts`, `server/roomOrchestrator.ts`,
`server/roomPrompts.ts`, `server/roomProposals.ts` e
`server/roomSessionStore.ts`, `server/roomWorkspace.ts` e
`server/roomExecutor.ts`. Il server espone `/api/room/registry`,
`/api/room/session`, `/api/room/session/:id/message`,
`/api/room/session/:id/close`,
`/api/room/session/:id/proposal/:proposalId`,
`/api/room/sessions`, `GET` e `DELETE /api/room/session/:id` e
`POST /api/room/session/:id/reopen`; lo streaming SSE emette
`session`, `plan`, `step_start`, `step_delta`, `step_done`, `step_error`,
`proposal`, `reply` e `turn_done`. Il registro locale risponde con 9 agenti e
44 modelli; input non valido restituisce 400 e sessioni inesistenti 404.

La stanza eredita da Impostazioni -> Accesso al PC la cartella di lavoro
predefinita e il perimetro autorizzato (`defaultWorkingDirectory`,
`folderPathMap` e `authorizedNetworkFolders`). Il contesto operativo viene
iniettato in ogni prompt della stanza (`server/roomWorkspace.ts`) con le
regole per non inventare percorsi, e l'executor usa la cartella configurata
come punto di partenza quando la proposta non ne indica una, segnalando
chiaramente se una cartella proposta non esiste. Le impostazioni generali
del portale (Accesso al PC, perimetro di rete e Auto-Approve) restano
vincolanti.

Le sessioni stanza sono persistite su disco nel data dir del portale
(`server/roomSessionStore.ts`) con load/save atomico, limite di sessioni,
elenco leggero, dettaglio completo, eliminazione e riapertura delle stanze
chiuse, cosi' la conversazione e' consultabile e riprendibile senza
ripartire da zero. La persistenza delle stanze e' disattivata nei selftest,
che non scrivono su disco.

L'approvazione viene eseguita dal server tramite `server/roomExecutor.ts`:
la nota passa da `/api/brain/write`, il comando locale da
`executeAuthorizedPcTool` e l'installazione remota da `executeRemoteInstall`.
Restano vincolanti le impostazioni generali del portale (Accesso al PC,
perimetro di rete e Auto-Approve). Se manca una capacita' dell'agente, la
proposta non si interrompe: passa a `richiede_autorizzazione` e la card mostra
agente, azione e motivo con il pulsante "Autorizza per questa chat". Il
consenso registra uno sblocco valido solo per quella stanza e l'esecuzione
riparte subito; i gate globali e le zone protette della brain restano attivi.
Una proposta incompleta resta `non_eseguibile` con il motivo, senza falso
successo. Per `comando_locale` la stanza seleziona lo strumento indicato nella
proposta (`powershell` su Windows) e adatta solo le forme POSIX non ambigue,
come `mkdir -p`, `touch` e `&&` fuori dagli apici. Il gate
`npm run verify:room-conversation` riproduce 34 casi con `ESITO: OK` e uscita
0; `verify:room-ui` verifica 10 casi della UI collegata.
La chat singola mostra nella sidebar, per ogni sessione salvata, la data di
aggiornamento e il numero di messaggi.
I conteggi correnti sono 196 file manifest, 198 voci ZIP, 194 file di codice
verificati e 38 note con 216 link validi nella Company Brain.

---

## 4. Sicurezza, Crittografia e Controllo Permessi

1. **Cifratura Vault (`server/vault.ts`)**:
   - Algoritmo simmetrico autenticato **AES-256-GCM** con salt casuale a 16 byte, IV a 12 byte, auth tag a 16 byte e derivazione chiave **scrypt**.
   - Chiave master conservata in `.free-ai-hub-data/vault.key` con permessi `0o600` (oppure `VAULT_SECRET` via ambiente), con migrazione automatica trasparente da eventuali chiavi legacy basate su hostname/cwd.
2. **Protezione SSRF (`server/ssrfGuard.ts`)**:
   - Ogni URL di custom provider, baseUrl modificata o catalogo remoto è validata con parsing `URL` (`http:`/`https:` soltanto), blocco di `localhost`, `.local`, `metadata.google.internal`, verifica IP privati/loopback/CGNAT/link-local/multicast (IPv4 e IPv6) e risoluzione DNS preventiva (`dns.lookup(..., { all: true })`).
3. **Autenticazione Gateway & Segreti in Transito**:
   - Verifica del token Gateway con `crypto.timingSafeEqual` (resistente a timing attack).
   - Header HTTP `Cache-Control: no-store` su tutti gli endpoint che restituiscono token, segreti, stato Copilot o manifest sensibili.
   - Nessuna API key in chiaro è mai inclusa nei payload `PublicProviderConfig` inviati normalmente al frontend (solo versioni mascherate `maskApiKey`).
4. **Scritture Atomiche & Isolamento Filesystem**:
   - Ogni scrittura di stato (`state.json`, `vault.enc.json`, `vault.key`, `copilot.json`, `providers-catalog.json`) avviene scrivendo su un file temporaneo `<target>.tmp-<pid>` con modalità `0o600` seguito da `fs.renameSync` atomico.
   - L'archivio ZIP impedisce path traversal verificando `fs.realpathSync` all'interno della directory consentita.
5. **Esecuzione Comandi su PC (`server/pcToolsService.ts`)**:
   - Doppia barriera obbligatoria (`PcAccessSettings` + `AutoApproveSettings`), verifica `confirmedByUser` o regola esplicita Auto-Approve, nessuna persistenza su disco per segreti effimeri inseriti in prompt interattivi, rimozione automatica dei file script temporanei al termine dell'esecuzione e timeout rigido (`30s` standard / `120s` console interattiva) con output troncato a `512 KB`.

---

## 5. Cronologia Passo-Passo: Come è Stato Creato e Implementato

Di seguito la sequenza esatta delle fasi tecniche eseguite per trasformare, completare e rendere installabile in locale l'intero portale **Free AI Hub**:

### Fase 1 — Migrazione Iniziale del Repository e Configurazione Ambiente
1. Importazione della codebase sorgente dal repository `Raix-tech/AI_SUPER` (stack React 19 + Vite 8 + Express `server.ts` + Tailwind v4 + PWA).
2. Rimozione del lockfile incompatibile `bun.lock` per uniformare il progetto su `npm` / Node.js.
3. Creazione di `.env.example` con le variabili di base (`PORT=3000`, `NODE_ENV`, `FREE_AI_HUB_DATA_DIR`, `VAULT_SECRET`) prive di segreti reali.
4. Aggiornamento di `tsconfig.json` per escludere `dist` e `capacitor.config.ts` (evitando falsi errori di compilazione sul modulo opzionale `@capacitor/cli`).
5. Configurazione di `vite.config.ts` su `host: '0.0.0.0'`, `port: 3000`, `allowedHosts: true as const` e controllo `DISABLE_HMR` per compatibilità sia locale sia cloud/reverse-proxy.

### Fase 2 — Consolidamento Architettura Backend, Provider Adapter, Router & Sicurezza
1. Centralizzazione del percorso dati in `server/dataDir.ts` (`getDataDir()`, fallback multi-livello e creazione automatica con `0o700`).
2. Costruzione del motore di persistenza `server/store.ts` con i 12 provider nativi e sanitizzazione automatica di impostazioni, agenti, permessi PC e Auto-Approve.
3. Implementazione di `server/vault.ts` con cifratura AES-256-GCM + `scrypt`, supporto multi-chiave API per provider (`apiKeys[]`), mascheramento sicuro, gestione token Gateway (`faih-...`) e token OAuth Copilot.
4. Aggiunta di `server/ssrfGuard.ts` per validare ogni endpoint configurato dall'utente ed evitare accessi non autorizzati verso reti locali o metadati cloud.
5. Implementazione degli adapter `GeminiAdapter` (`@google/genai`), `OpenAICompatibleAdapter` e `errorNormalizer.ts` per normalizzare streaming SSE, multimodale e gestione errori tra provider eterogenei.
6. Realizzazione dello Smart Router (`server/router.ts`) con scoring per categoria (`general`, `coding`, `reasoning`, `fast`, `vision`), priorità configurabile, fallback automatico pre-delta e telemetria uso (`usageLogs`).
7. Esposizione di `server.ts` con tutte le rotte `/api/*`, Gateway OpenAI `/v1/models` e `/v1/chat/completions`, gestione Copilot Pro (`/api/copilot/*`) e catalogo remoto (`server/catalogUpdater.ts`).

### Fase 3 — Implementazione Frontend Completo, Agenti, Workspace & PWA Vault
1. Realizzazione dell'app React 19 (`src/App.tsx`, `Sidebar.tsx`) con navigazione multi-sezione, tema Dark/Light, toast informativi e bootstrap centralizzato.
2. Creazione delle pagine operative: `DashboardPage`, `ChatPage` (streaming SSE, allegati, workspace e PC action cards), `AgentsPage` (9 agenti built-in + custom + `AgentPermissionsPanel`), `CopilotProPage` (M365 Entra ID + GitHub Enterprise), `ProvidersPage`, `ModelsPage`, `UsagePage` e `SettingsPage` (Accesso PC, `AutoApproveSection` con 9 categorie e 5 profili, Gateway e Export/Import cifrato).
3. Implementazione di `pwaVaultSync.ts` con WebCrypto + IndexedDB per sincronizzare e ripristinare automaticamente la configurazione del vault dal browser.

### Fase 4 — Pulizia Script PC e Trasformazione in Backup Totale 100% Bit-per-Bit
1. Correzione in `src/utils/pcActions.ts` per ripulire automaticamente eventuali marcatori di chiusura `---END---` emessi dai modelli all'interno dei blocchi script `aihub-pc-exec` (evitando errori di sintassi in PowerShell/Bash).
2. Aggiornamento completo di `server/sourceBackup.ts`, `src/types/ai.ts`, `src/components/SourceBackupModal.tsx` e `src/pages/SettingsPage.tsx`:
   - Rimozione di qualsiasi esclusione di file sorgente o di configurazione;
   - Inclusione garantita al 100% dell'intero progetto, dei file `.env*` e di tutti i file persistenti di `.free-ai-hub-data/` (`state.json`, `providers-catalog.json`, `copilot.json`, `vault.enc.json`, `vault.key`), anche quando collocati fuori dalla root;
   - Generazione automatica all'interno dello ZIP di `BACKUP_MANIFEST.json`, `BACKUP_CHECKSUMS.sha256` e header `X-Backup-Aggregate-Sha256`.
3. Creazione dello script indipendente `scripts/verify-backup.mjs` e aggiunta dello script `verify:backup` in `package.json`, validato end-to-end con test di estrazione e verifica SHA-256 al 100%.

### Fase 5 — Script Completi di Installazione e Avvio Automatico Multipiattaforma
1. Creazione per **Windows** di `install.bat`, `start-local.bat`, `scripts/install-local.ps1` e `scripts/start-local.ps1`:
   - Al lancio, `install.bat` rileva se Node.js e' installato e quale versione ha.
   - Se Node.js manca o e' inferiore alla 20 LTS, lo script chiede esplicitamente autorizzazione all'utente, indicando la versione rilevata (se presente) e la versione che verra' installata (Node.js LTS ultima disponibile, scaricata con verifica SHA-256 ufficiale da nodejs.org o via `winget`).
   - Solo dopo consenso dell'utente procede all'installazione automatica; senza consenso esce con errore chiaro.
   - Verifica integrita `BACKUP_CHECKSUMS.sha256`;
   - Inizializzazione non distruttiva di `.env` e `.free-ai-hub-data/`;
   - Esecuzione `npm install` (con fallback `--legacy-peer-deps`) e `npm run build`;
   - Creazione automatica del collegamento **Free AI Hub** sul Desktop e avvio con attesa su `http://127.0.0.1:3000`.
2. Creazione per **Linux / macOS** di `install.sh` e `start-local.sh` con installazione Node.js via Homebrew/apt, verifica integrità, installazione dipendenze, build e supporto modalità `--prod`.
3. Aggiornamento di `README.md` con le istruzioni operative locali.

### Fase 6 — Sezione Dedicata "Installa in locale" e Kit Generazione Pacchetti IA
1. Creazione del servizio backend `server/localInstallService.ts` con rilevamento automatico container cloud vs PC locale (`detectCloudEnvironment`), generazione dinamica delle specifiche tecniche `aiSpecMarkdown`, verifica integrità live (`runLocalBackupVerification`) ed esecuzione pipeline locale via SSE (`runLocalInstallPipeline`).
2. Aggiunta delle rotte `GET /api/local-install/info`, `POST /api/local-install/verify` e `POST /api/local-install/run` (con guardia HTTP `409` per impedire installazioni locali fuorvianti dentro container cloud remoti).
3. Creazione della pagina `src/pages/LocalInstallPage.tsx` e collegamento in `Sidebar.tsx`, `ChatPage.tsx` e `App.tsx`:
   - Avvio diretto in 1 clic su PC locale;
   - Pacchetto ZIP 100%, script bootstrapper scaricabili (`FreeAIHub-AutoInstall.bat` / `free-ai-hub-autoinstall.sh`) e comandi in 1 riga su cloud;
   - Kit IA per generare `Setup.exe` Inno Setup, Electron, Servizio Windows o Docker con invio diretto in Chat.

### Fase 7 — Sezione "Documentazione" con File Unico Completo
1. Redazione del file unico ufficiale `/DOCUMENTAZIONE_PORTALE.md` con censimento completo delle funzionalità, architettura, sicurezza, API e cronologia passo-passo.
2. Aggiunta dell'endpoint `GET /api/documentation` in `server.ts` per leggere in tempo reale il file dal filesystem calcolando byte, numero di righe, hash SHA-256 e timestamp di modifica.
3. Creazione della pagina `src/pages/DocumentationPage.tsx` e integrazione in `Sidebar.tsx` (`Documentazione`), `apiClient.ts` (`fetchDocumentation`) e `App.tsx` con indice navigabile, ricerca interna, vista formattata/sorgente e download diretto del file `.md`.

### Fase 8 — Autoinstallante Windows Portatile & Robustezza `aihub-write` / `aihub-pc-exec`
1. Aggiornamento di `scripts/install-local.ps1`, `scripts/start-local.ps1` e dei bootstrapper `FreeAIHub-AutoInstall.bat` / `free-ai-hub-autoinstall.sh` per scaricare automaticamente **Node.js LTS ultima disponibile (v24.x)** con verifica SHA-256 ufficiale da nodejs.org, senza dipendere da `winget.exe`. L'installazione richiede il consenso esplicito dell'utente (viene mostrata la versione rilevata e quella che verra' installata); senza consenso lo script esce con errore. Il supporto a `winget` resta come fallback.
2. Rimozione automatica di delimitatori finali spuri (`---` e `---END---`) sia in `aihub-write` (`src/utils/workspaceActions.ts`) sia in `aihub-pc-exec` (`src/utils/pcActions.ts`).
3. Introduzione di `defaultWorkingDirectory` e `folderPathMap` in `PcAccessSettings` (`SettingsPage.tsx`, `server/pcToolsService.ts`, `resolvePcWorkingDirectory`, `agentPermissions.ts`), esposizione sicura di `homeDir` e `desktopDir` in `PcDiscoverySnapshot` (senza esporre `serverCwd` al prompt), anteprima `Directory effettiva` in `PcActionCard.tsx`, regole prompt esplicite su CWD assoluto / stop su errore, blocco automatico di `aihub-pc-exec` se una `aihub-write` precedente nello stesso turno fallisce o viene negata e prosecuzione automatica con feedback HTTP 400 (`ChatPage.tsx`).
4. Ereditarietà automatica della cartella autorizzata in chat (`aihub-connect` / pulsanti cartella PC): `WorkspaceActionCard.tsx` mostra in anteprima il campo modificabile **Percorso assoluto PC** e la **Directory effettiva che verrà salvata** prima della conferma; alla conferma, `POST /api/pc/resolve-workspace-path` (`resolveWorkspaceFolderPath` con disambiguazione su `sampleFiles` e cache `folderPathMap`) risolve il percorso reale su disco e aggiorna automaticamente `pcAccess.defaultWorkingDirectory` senza interventi manuali in Impostazioni.
5. **Perimetro cartelle remote / PC di rete (`authorizedNetworkFolders`)**: supporto completo in `src/utils/networkPerimeter.ts`, `SettingsPage.tsx` (sezione *Perimetro cartelle remote / PC di rete autorizzati*), `ChatPage.tsx` (popover *Perimetro Rete* in intestazione e routing UNC per lettura/scrittura), `WorkspaceActionCard.tsx` (tab *Cartella di rete / PC remoto* in `aihub-connect` e supporto card `aihub-read`/`aihub-write` su share UNC autorizzate), `server/pcToolsService.ts` (verifica raggiungibilità, creazione/scrittura/lettura strettamente confinata al perimetro di rete, risoluzione CWD UNC/WinRM/SSH e wrapper `pushd` per `cmd.exe`) e `autoApprove.ts` (richiesta permesso `network.netLocalNetworkAccess`). Ogni voce
puo' scegliere l'ambito `folder`, `share`, `drive` o `pc`; il PC intero e locale
se l'host e' vuoto, remoto se viene indicato un host autorizzato. Sia il campo
CWD sia il perimetro offrono **Esplora PC**: un selettore locale in sola lettura
che elenca unità e sottocartelle, compila il percorso e non apre file né accetta
percorsi UNC (per quelli resta l'inserimento manuale).

### Fase 9 — Company Brain, pacchetto finale e installer locale

1. Creazione della Company Brain: 22 note Markdown con frontmatter, hub
   centrale, tre hub di area, indici, `llms.txt`, fonti CANON, journal di
   sessione e daily. Fonti: `[PS]`, `[RE]`, `[DO]`, `[ST]`, `[BE]`, `[TR1]`.
2. Gate `scripts/brain-check.mjs`: 22 note, 96 link validi, 0 rotti,
   0 orfani, `ESITO: OK`. `scripts/brain-init.mjs` crea solo le directory.
3. Regola finale di completezza in `PUNTO DELLA SITUAZIONE/REGOLA_PACCHETTO_FINALE.md`:
   l'artifact deve contenere portale, progetto e memoria, senza passi manuali.
4. Costruzione di `free-ai-hub-complete-2026-11-27.zip`: 123 file del
   manifest + 2 file di controllo = 125 voci; esclusi autoriferimento e
   vecchio ZIP sorgente; inclusa la brain.
5. Adattamento di `Installa_Locale.ps1` e `Disinstalla_Locale.ps1` dal
   modello osservato in `LOCALE`: pattern del ZIP finale, cartelle protette
   file per file, nessuna ricopia di file `.zip`, link Desktop corretto.
6. Rinomino dei quattro wrapper `.bat` in `scripts/` con prefisso `_` e
   aggiornamento di tutti i riferimenti nei `.ps1` e nei documenti.
7. Correzione di `verify-backup.mjs`: esclusione di `.free-ai-hub-data/`
   dal controllo di integrità, conteggio 123 file di codice.
8. Verifiche: estrazione pulita 121/121, installazione reale da cartella
   vuota exit 0 con build Vite e HTTP 200, brain gate OK, reinstallazione
   dell'utente con verifica 121/121 e gate OK.

Nota: i conteggi della Fase 9 sono storici; lo stato corrente e' nella
sezione 3.12 e nel punto 20.1 di `PUNTO_DELLA_SITUAZIONE.md`.

---

## 6. Riferimento Completo Endpoint Backend (API REST, SSE & Gateway /v1)

### Sistema, Bootstrap & Impostazioni
| Metodo & Percorso | Descrizione |
|---|---|
| `GET /api/bootstrap` | Stato iniziale completo: `providers`, `settings`, `models`, `usageLogs`, `chatSessions`, `gateway`, `catalog` |
| `PUT /api/settings` | Aggiorna tema, modello attivo, Smart Router, agenti, PC Access, Auto-Approve e parametri sourceBackup |
| `GET /api/documentation` | Restituisce il contenuto live del file unico `DOCUMENTAZIONE_PORTALE.md` con metadati e SHA-256 |
| `GET /api/brain/read?path=...` | Legge un file `.md`/`.txt` interno a `COMPANY_BRAIN/` con verifica del percorso reale |
| `POST /api/brain/write` | Scrittura controllata dopo approvazione umana: nuove note datate, report con snapshot e proposte non applicate |

### Provider, Multi-Chiave & Modelli
| Metodo & Percorso | Descrizione |
|---|---|
| `POST /api/providers/custom` | Crea un nuovo provider personalizzato OpenAI-compatibile (con SSRF check) |
| `DELETE /api/providers/custom/:id` | Elimina un provider custom e ne rimuove i segreti dal Vault |
| `POST /api/providers/:id/config` | Aggiorna URL, endpoint, modello predefinito, anonimo, accountId, header o chiave API |
| `POST /api/providers/:id/keys` | Aggiunge una nuova chiave API etichettata al provider |
| `POST /api/providers/:id/keys/:keyId/activate` | Imposta la chiave attiva per il provider e ne verifica la connessione |
| `PATCH /api/providers/:id/keys/:keyId` | Aggiorna etichetta o valore di una chiave esistente |
| `DELETE /api/providers/:id/keys/:keyId` | Rimuove una specifica chiave API dal Vault del provider |
| `DELETE /api/providers/:id/key` | Rimuove tutte le chiavi del provider |
| `POST /api/providers/:id/reveal-key` | Restituisce temporaneamente la chiave in chiaro per la copia (`no-store`) |
| `POST /api/providers/:id/test` | Esegue test connessione live registrando latenza ed eventuale errore normalizzato |
| `POST /api/providers/:id/models/refresh` | Scarica e aggiorna la lista modelli di un singolo provider |
| `POST /api/models/refresh-all` | Aggiorna in parallelo i modelli di tutti i provider abilitati e configurati |
| `POST /api/catalog/check` | Verifica aggiornamenti remoti su `models.dev` e probing provider (`manual` / `auto`) |
| `POST /api/catalog/apply` | Applica selettivamente aggiornamenti catalogo e modelli approvati dall'utente |

### Chat, Cronologia & Utilizzo
| Metodo & Percorso | Descrizione |
|---|---|
| `POST /api/chat` | Chat universale SSE (`stream: true`) o JSON con Smart Router AUTO e fallback automatico |
| `PUT /api/chats` | Crea o aggiorna una sessione chat persistente (max 50 sessioni) |
| `DELETE /api/chats/:id` | Elimina una sessione chat |
| `GET /api/usage` | Restituisce lo storico chiamate e token consumati (`usageLogs`) |
| `DELETE /api/usage` | Azzera lo storico delle statistiche |

### Backup, Export/Import & Sincronizzazione PWA
| Metodo & Percorso | Descrizione |
|---|---|
| `POST /api/backup/export` | Esporta bundle JSON configurazioni (cifrato AES-256-GCM se `includeSecrets: true`) |
| `POST /api/backup/import` | Ripristina configurazioni e segreti da file JSON esportato |
| `GET /api/pwa-sync/snapshot` | Genera snapshot completo di configurazioni, provider, segreti, modelli e chat per IndexedDB |
| `POST /api/pwa-sync/restore` | Ripristina lo stato server da uno snapshot IndexedDB salvato sul client |
| `GET /api/backup/source-manifest` | Scansiona i file del progetto e restituisce manifest + SHA-256 aggregato |
| `GET /api/backup/source-archive` | Genera e scarica il pacchetto ZIP 100% bit-per-bit con manifest e checksum |

### Installazione Locale & Verifica Integrità
| Metodo & Percorso | Descrizione |
|---|---|
| `GET /api/local-install/info` | Rileva OS, Node/npm, ambiente cloud/locale, stato file/script e genera `aiSpecMarkdown` |
| `POST /api/local-install/verify` | Esegue verifica SHA-256 su `BACKUP_CHECKSUMS.sha256` o scansione live del progetto |
| `POST /api/local-install/run` | Avvia installazione locale automatica via SSE (protetto con HTTP 409 in ambiente cloud) |

### Accesso PC, Gateway OpenAI & Copilot Pro
| Metodo & Percorso | Descrizione |
|---|---|
| `GET /api/pc/tools` | Scansiona tool locali disponibili su sistema, PATH, Desktop e custom |
| `POST /api/pc/custom-tool` / `DELETE /api/pc/custom-tool/:id` | Registra o rimuove un eseguibile/programma personalizzato |
| `POST /api/pc/resolve-workspace-path` | Risolve e verifica su disco il percorso assoluto di una cartella autorizzata via File System Access API |
| `POST /api/pc/network-folders/check` | Verifica raggiungibilità/creabilità di una cartella di rete UNC o percorso remoto nel perimetro |
| `POST /api/pc/network-write` | Crea cartelle e scrive file dentro una share UNC autorizzata in `authorizedNetworkFolders` (con conferma o Auto-Approve) |
| `POST /api/pc/network-read` | Legge file da una share UNC autorizzata in `authorizedNetworkFolders` (con conferma o Auto-Approve) |
| `POST /api/pc/execute` | Esegue un tool/script autorizzato dalle policy PC Access e Auto-Approve |
| `POST /api/gateway/token/generate` / `reveal` / `DELETE` | Gestisce il Bearer token (`faih-...`) per client esterni |
| `GET /v1/models` | Elenca `auto`, `auto:*` e tutti i modelli `<provider>/<model>` attivi (formato OpenAI) |
| `POST /v1/chat/completions` | Endpoint OpenAI-compatibile (streaming e non-streaming) con supporto multimodale e routing |
| `GET /api/copilot/status` / `PUT /api/copilot/config` / `POST /api/copilot/disconnect` | Stato, configurazione e disconnessione Copilot Pro |
| `POST /api/copilot/m365/*` e `/api/copilot/github/*` | Flussi OAuth PKCE, Device Code, login credenziali, refresh modelli e verifica licenza |
| `POST /api/copilot/chat` / `PUT/DELETE /api/copilot/chats` | Chat SSE e sessioni dedicate per Microsoft 365 Copilot & GitHub Copilot |

---

## 7. Variabili d'Ambiente, Persistenza Dati e Comandi Operativi

### Variabili d'Ambiente Supportate (`.env`)
| Variabile | Predefinita | Descrizione |
|---|---|---|
| `PORT` | `3000` | Porta HTTP su cui ascolta Express |
| `NODE_ENV` | `development` | `production` per servire la build compilata `dist/` |
| `DISABLE_HMR` | non impostata | Se `true`, disabilita HMR/file watching di Vite (usato in container cloud) |
| `FREE_AI_HUB_DATA_DIR` | `.free-ai-hub-data` | Override percorso cartella dati persistenti |
| `VAULT_SECRET` | chiave in `vault.key` | Passphrase master opzionale per cifrare `vault.enc.json` |
| `APP_URL` | derivata da richiesta | URL base pubblico usato per callback OAuth Copilot |
| `M365_COPILOT_TENANT_ID` | `organizations` | Tenant Entra ID per Microsoft 365 Copilot |
| `M365_COPILOT_CLIENT_ID` / `SECRET` | opzionali | App Registration Entra ID per M365 Copilot |
| `GITHUB_COPILOT_CLIENT_ID` / `SECRET` | opzionali | OAuth App GitHub per GitHub Copilot Enterprise/Pro |

### Comandi Principali
```bash
# Sviluppo locale (Express + Vite HMR su http://localhost:3000)
npm run dev

# Controllo tipi TypeScript (zero errori)
npm run lint

# Compilazione bundle frontend + PWA in dist/
npm run build

# Avvio produzione locale (dopo npm run build)
NODE_ENV=production npm start

# Verifica integrità bit-per-bit di un pacchetto ripristinato da backup
npm run verify:backup

# Installazione definitiva da ZIP finale su Windows
scripts\_Installa_Locale.bat -NoPrompt
scripts\_Installa_Locale.bat -DryRun
scripts\_Installa_Locale.bat -StartNow

# Avvio quotidiano e avvio automatico al login
scripts\_Avvia_Locale.bat
scripts\_Avvia_Locale.bat -Prod
scripts\_AutoAvvia_Locale.bat -Enable

# Disinstallazione con backup dei dati
scripts\_Disinstalla_Locale.bat -Yes

# Gate della Company Brain, audit gardener e verifica del codice installato
node scripts\brain-check.mjs
node scripts\brain-check.mjs --gardener
node scripts\verify-backup.mjs

# Installazione e avvio su Linux / macOS (percorso storico)
chmod +x install.sh start-local.sh && ./install.sh
./start-local.sh
./start-local.sh --prod
```
