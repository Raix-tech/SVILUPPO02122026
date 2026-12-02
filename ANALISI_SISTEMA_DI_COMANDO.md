---
title: Analisi del sistema di comando multi-agente
type: analysis
created: 2026-11-29
status: bozza
scope: Buzz + Company Brain + scheda Team multi-agente (DOCUMENTAZIONE 3.13)
---

# Analisi del sistema di comando multi-agente

Domanda: il sistema scelto per gestire gli agenti in sessione multi e' il piu'
efficiente, considerando il buzz, l'esperienza di altri utenti e come lavorano
davvero le aziende.

Risposta breve: **no, non e' un sistema di comando.** E' una buona superficie
di collaborazione con un modello di identita' migliore della concorrenza, e un
piano (sezione 3.13) che e' ancora solo un piano. Il pezzo che manca - chi
decide cosa, in che ordine, con quali permessi e con quale prova di successo -
e' esattamente il pezzo che costa soldi quando manca.

---

## 0. Verdetto in una pagina

| Aspetto | Buzz come scelta | Giudizio |
|---|---|---|
| Dove far vivere gli agenti (stanza e contesto condivisi) | Direzione corretta, allineata al mercato enterprise | 8/10 |
| Identita' e tracciabilita' di chi ha fatto cosa | Migliore della categoria, firmata e verificabile | 9/10 |
| Modello di permessi | Grossolano: l'appartenenza al canale e' l'unico cancello | 4/10 |
| Controllo del flusso (stato, ordine, dipendenze, stop) | Non esiste: e' chat, non schedulatore | 2/10 |
| Controllo dei costi | Nessun budget per agente, overhead enorme misurato | 3/10 |
| Affidabilita' di consegna | Pre-1.0, bug reali di delivery, agente muto | 4/10 |
| Memoria condivisa | Buzz non la risolve; la vostra Company Brain si' | 8/10 (merito vostro) |
| Maturita' del prodotto | v0.5.x, ~1.700 issue aperte, nessun LTS | 4/10 |

Sintesi: avete scelto bene **la stanza**, non avete ancora scelto **il comando**.
Nelle aziende che mandano agenti in produzione il comando non e' una chat: e'
un registro di lavoro con regole deterministiche, e la chat e' l'interfaccia
sopra. Chi inverte i due livelli paga tre volte: token, rifacimenti, audit.

La buona notizia: la correzione costa poco, perche' gli ingredienti giusti li
avete gia' scritti (prompt contract, gardener, gate `ESITO: OK`, scrittura
controllata per zone). Mancano il registro dei task e il dispatcher.

---

## 1. Cosa avete scelto davvero

Tre componenti distinti, spesso confusi in uno:

1. **Superficie di collaborazione = Buzz.** Workspace stile Slack dove umani e
   agenti sono membri con chiavi proprie. Fonte: `[BE]` trascrizione Buzz;
   `STRUTTURA_POST_COMPANY_BRAIN.md` sezione 10.
2. **Memoria condivisa = Company Brain.** Markdown, indici, wikilink, gardener
   in sola lettura, scrittura a zone per agente. Fonte: `COMPANY_BRAIN/llms.txt`,
   `PUNTO_DELLA_SITUAZIONE.md` sezioni 20.6-20.20.
3. **Control plane = non pervenuto.** La scheda Team multi-agente della
   `DOCUMENTAZIONE_PORTALE.md` 3.13 e' dichiarata "non implementata" e
   "subordinata al completamento del portale" (`STRUTTURA_POST_COMPANY_BRAIN.md`
   sezione 10; `PUNTO_DELLA_SITUAZIONE.md` 20.8).

Il punto 3 e' il nodo. Buzz decide *dove* gli agenti parlano. Non decide *chi
parte, quando, con quale mandato, con quale budget, con quale prova di
successo, e chi ha il diritto di scrivere su un artefatto*. In un sistema a un
solo agente queste decisioni le prende l'umano turno per turno. In un sistema
multi-agente diventano il costo dominante.

Va detto con precisione, perche' il rischio e' di leggere questa analisi come
"Buzz e' sbagliato": **Buzz non e' sbagliato, e' incompleto rispetto al problema
che state ponendo.** Come superficie ha scelte migliori di Slack (identita' per
agente, audit firmato, model-agnostic). Come motore di comando non e' nemmeno
candidato: non e' quello che promette di essere.

---

## 2. Buzz: stato reale al 29/11/2026

Fatti verificabili, non comunicato stampa.

**Cos'e'.** Workspace di collaborazione open source (Apache-2.0) costruito su
Nostr, annunciato da Block il 21 luglio 2026, disponibile su buzz.xyz e su
`github.com/block/buzz`. Canali, thread, DM, voce, media, repository git,
workflow YAML, ricerca unica su tutto. Ogni partecipante - umano o agente - ha
una coppia di chiavi secp256k1 e ogni evento (messaggio, reazione, step di
workflow, review, evento git) e' un evento firmato nello stesso log.

**Punti architetturalmente forti** (documentati e verificati da terzi):
- identita' crittografica per agente, con firma secondaria che lo lega al
  proprietario umano: nasce un passaporto verificabile;
- un solo modello di eventi per chat, patch, CI, approvazioni: si cerca una
  volta e si trova tutto;
- agente come membro, non come bot token: lo si aggiunge a un canale come una
  persona;
- bring-your-own-agent: ogni persona puo' portare il proprio agente, con il
  proprio abbonamento, senza un token bot condiviso;
- self-hosting reale (relay Rust, PostgreSQL, Redis, S3/MinIO), non promessa.

**Limiti dichiarati o misurati:**
- pre-1.0. Al lancio v0.4.21/0.4.22; a settembre 0.5.23; nessun ramo LTS.
  La security policy lo scrive esplicitamente.
- mobile e approval gate dei workflow erano incompiuti al lancio.
- ~1.694 issue aperte a fine ottobre 2026, su un progetto nato a marzo 2026.
- l'appartenenza al canale e' l'unico controllo d'accesso: chi e' dentro legge
  e scrive tutto il canale. Nessuna separazione lettura/scrittura, nessun
  per-campo, nessun budget per agente.
- nessuna cifratura end-to-end sul servizio ospitato; i messaggi sono in chiaro
  lato server (condizione tecnica della ricerca unica).
- **collisione di sigle da conoscere**: Buzz collega gli harness via **Agent
  Client Protocol** (Zed, agosto 2025), che standardizza editor<->agente. Non e'
  il **Agent Communication Protocol** di IBM (confluito in A2A) e non e' **A2A**.
  Conseguenza pratica: la comunicazione agente<->agente dentro Buzz passa dal
  relay Nostr, **non** da A2A. Interoperabile dentro Buzz, non fuori.

**Adozione.** ~15.000 stelle la prima settimana, ~33.000 a settembre, ~37.000 a
fine ottobre, ~500.000 download in meno di tre mesi secondo il case study
Flutter di Block. Numeri veri, ma di *interesse*, non di produzione.

---

## 3. Cosa dicono gli utenti (non i comunicati)

Esperienze dirette, con i numeri che contano.

**Costo token.** Un reviewer ha misurato un semplice saluto a **~31.000 token in
Buzz contro ~4.000 in Claude Code da solo**. Non e' un dettaglio: e' la
conseguenza diretta di mettere in stanza agenti che si vedono, si citano e si
rispondono. Il gruppo di ricerca di Anthropic misura ~4x token per un agente
rispetto a una chat, e ~15x per un sistema multi-agente.

**Stalli silenziosi.** Il report piu' onesto, "A Week With Buzz" (devtoolsdaily):
l'agente dice "ci penso", silenzio per 15 minuti, poi il risultato. Quando
funziona sembra aver delegato a una persona; quando non funziona lo stesso
silenzio puo' essere compilatore morto, OOM, credenziale scaduta o nessun lavoro
svolto. In un paio di casi l'agente continuava a scrivere "sto lavorando"
mentre i log mostravano che non aveva mai fatto commit. La richiesta dell'autore
e' una sola: **stato e catena di pensiero per agente**.

**Fallimenti muti.** Recensione LinkedIn di Sunil Parekh: se l'agente punta a un
modello non coperto dal piano, resta "online", accetta la menzione e non risponde
mai. Nulla lo segnala. E' facilissimo diagnosticarlo come "gli agenti non
funzionano". Regola che ne ricava: fissare i modelli e guardare i log in pilota.

**"Shared workspace does not mean shared memory."** Sempre Parekh: la risposta
utile che l'agente ha prodotto martedi' e' sparita giovedi'. Nella maggior parte
di questi prodotti la memoria e' per-agente e volatile. **Questa e' l'unica
critica che il vostro setup ha gia' risolto** con la Company Brain, ed e' un
vantaggio competitivo reale rispetto a chi compra solo Buzz.

**Permessi e accesso.** Auto-recensione su artificiallyintimidating.com, tre
giorni di self-hosting e quattordici bug documentati: nessuna cifratura E2E,
nessun controllo per-canale granulare, invito accettato ma nessun canale
assegnato (i membri atterravano nel vuoto), automazioni che fallivano in
silenzio con la schermata degli errori vuota.

**Dove Buzz vince comunque.** Gli stessi critici lo dicono: l'identita'
portabile con audit firmato e' "quello che serve prima che qualcuno in un
ambiente regolamentato lasci avvicinare un agente al lavoro vero", ed e'
dolorosissimo da aggiungere dopo. Paperclip (che tratta gli agenti come
organigramma con ruoli, linee di riporto e budget per agente) viene indicato come
piu' vicino a come un'azienda deve governare - ed e' una critica al modello, non
un complimento.

**Consenso della community.** "Worth watching, not worth betting a workflow on."
"Pre-1.0 e si vede." "Non spostateci le comunicazioni critiche del team."
Nessuna recensione seria dice il contrario.

---

## 4. Cosa dicono i laboratori (la regola che conta per voi)

Due post a un giorno di distanza, giugno 2025, letti come una lite. Non lo sono.

- **Cognition (Walden Yan), "Don't Build Multi-Agents"**: condividi il contesto,
  condividi le tracce intere, non i singoli messaggi. E soprattutto: **le azioni
  portano decisioni implicite**. Due agenti che lavorano in parallelo fanno
  scelte invisibili l'uno all'altro; si scopre tutto al merge. Il suo esempio:
  un agente disegna lo sfondo di Flappy Bird stile Super Mario, l'altro disegna
  un uccello che non c'entra; il pezzo finale non si incastra.
- **Anthropic, "How we built our multi-agent research system"**: un lead con
  sub-agenti in parallelo batte il singolo agente del **90,2%** su una eval
  interna, ma a **~15x i token**, e vince per un motivo preciso: i sub-agenti
  *leggono e comprimono*, non scrivono. Lo dice Anthropic stesso: il fattore che
  spiega l'80% della varianza e' la quantita' di token spesa, non l'emergere di
  un'intelligenza collettiva.

La regola operativa che ne esce, e che vale per il vostro lavoro:

> **La lettura si parallelizza. La scrittura resta a thread singolo.**
> Molti agenti possono cercare, leggere, confrontare. **Un solo agente scrive**
> su un dato artefatto.

Nel 2026 Walden Yan torna sull'argomento ("Multi-Agents: What's Actually
Working") e restringe il campo a tre pattern che hanno retto la produzione:
1. **reviewer con contesto pulito** che legge solo il diff - su PR scritte da
   Devin trova ~2 bug per PR, di cui ~58% gravi, proprio perche' non ha il
   contesto sporco del coder;
2. **smart friend**: modello economico che chiama il frontier quando la cosa si
   fa difficile (funziona solo se entrambi sono forti);
3. **manager + figli**: il manager spezza, i figli eseguono, il manager integra.
   **Gli swarm liberi sono stati "una distrazione".**

Nota che cambia le carte: **Claude Code, cioe' uno dei vostri harness, e'
single-threaded per progetto.** Un caso documentato: 16 agenti hanno scritto un
compilatore C in Rust da zero, 100K LOC, ~2.000 sessioni, ~$20K di credito - con
una disciplina feroce, non con un canale in cui si parlan addosso.

---

## 5. Cosa fanno davvero le aziende

Il pattern enterprise al 2026 non e' "chat con gli agenti". E' **governo sopra un
registro**, con la chat come interfaccia.

**Salesforce / MuleSoft Agent Fabric** - control plane multi-vendor. Tre scelte
che la dicono lunga:
- **guided determinism**: un nodo classificatore tipizza la richiesta, un
  **router deterministico** smista senza seconda chiamata LLM, ogni specialista
  ha un prompt isolato e l'istruzione "non rispondere mai di tua iniziativa, usa
  la fonte". Deterministico dove la logica e' fissa, probabilistico **solo** dove
  serve giudizio.
- **zero-trust agente->agente**: nessun trust implicito orchestratore/sub-agente;
  ogni chiamata passa da un proxy che inietta le credenziali. L'orchestratore non
  possiede segreti.
- **approvazione mobile** per le azioni ad alto rischio (movimento di denaro,
  revisione legale), registro agenti con registrazione controllata, governance
  dei costi LLM centralizzata.

Sulla stessa linea l'analisi indipendente di settore: **il 79% dei fallimenti
multi-agente e' un problema di specifica**, non di modello (Forkast, 2026). La
tassonomia accademica MAST (marzo 2025) conta 14 failure mode in tre famiglie -
specifica, coordinazione, esecuzione - e il piu' frequente e' l'agente che
completa con sicurezza il compito sbagliato.

**AWS** - linea guida prescrittiva (aprile 2026): registro agenti/tool/MCP, tre
modelli di governance (centralizzato, federato, ibrido), e un ciclo di vita con
**gate G1/G2/G3**: sandbox con tool finti, poi QA con tool reali dietro
autorizzazione, poi produzione. Nessun agente tocca sistemi veri prima che il
comportamento sia validato. Least privilege a **ogni** salto della catena di
delega, non solo sull'orchestratore, con l'assunzione esplicita che qualunque
agente del grafo possa essere compromesso.

**Standard.** MCP (agente->tool) e A2A (agente->agente) sono entrambi sotto
governo neutrale della Linux Foundation: MCP donato da Anthropic all'**AAIF** a
dicembre 2025, con Block e OpenAI come fondatori (e goose dentro AAIF); A2A,
nato in casa Google, con trasferimento ad AAIF annunciato il 20 agosto 2026 - le
fonti non concordano sul sotto-fondazione esatto, concordano sul fatto che
nessun singolo vendor lo controlla. Il messaggio per voi: i protocolli sono
stabilizzati e neutri, **quindi il differenziale non e' piu' il protocollo: e'
il governo.** Chi sceglie una piattaforma chiusa per il control plane paga switch
cost documentati sopra i 315.000 dollari per progetto.

**Il pattern che si ripete in tutti**: registro + policy-as-code + routing
deterministico + gate umano sulle azioni irreversibili + audit ricostruibile.
Buzz copre **identita' e audit**. Non copre registro, policy, routing, gate.

---

## 6. Il concorrente nativo che nessuno cita

Nel frattempo Anthropic ha messo in Claude Code, il vostro stesso harness,
esattamente il primitivo che a Buzz manca: **Agent Teams** (v2.1.32, maggio 2026,
sperimentale):

- **shared task list** con claim di lavoro e stato, non messaggi in un canale;
- **worktree per agente**: ogni istanza scrive su una copia isolata del repo,
  quindi **le scritture non si pestano** per costruzione;
- **mailbox** per messaggi diretti peer-to-peer, con hook (`TeammateIdle`,
  `TaskCreated`, `TaskCompleted`) che permettono di imporre comportamenti a
  livello di codice;
- dashboard `Agent View` per vedere chi e' bloccato e chi ha finito.

Difetti reali e dichiarati: sperimentale, nessuna ripresa sessione, stato dei
task che resta indietro, un solo team per sessione, lead fisso, isolamento
worktree **silenziosamente ignorato** in combinazione con `team_name` (bug con
repro aperto, marzo 2026), costo token lineare nel numero di teammate (regola
empirica: 3 agenti = 2,5-4x token, con wall clock che scende molto).

Traduzione per voi: Meta. Il **controllo del flusso** oggi esiste come primitivo
nativo in un harness; **l'identita' e l'audit** esistono solo in Buzz. Nessuno
dei due ha entrambi, e per il vostro lavoro servono entrambi - motivo in piu' per
tenerli **separati** invece di fonderli in un'unica scommessa.

---

## 7. Pagella sul vostro caso specifico

Il contesto cambia il verdetto: non siete una software house che scrive prodotto,
siete un'**operazione IT su ~30 postazioni** in ambito sanitario (imaging, licenze
Plaza, referti, stampanti, accessi remoti), con agenti che scrivono script e li
eseguono. Qui il determinismo vale piu' della creativita' parallela, e l'audit
non e' un vezzo: e' il motivo per cui un referto sbagliato diventa un problema.

| Criterio | Peso per voi | Buzz oggi | Alternativa realistica |
|---|---|---|---|
| Sapere chi ha fatto cosa | Alto (sanitario) | Forte: firma + audit | Team (no) / ledger (si') |
| Impedire scritture concorrenti | Altissimo | Debole: nessun isolamento | Worktree/claim (forte) |
| Fermare un agente fuori budget o in loop | Alto | Assente | Gate + budget (forte) |
| Far ripartire un lavoro interrotto | Alto | Debole: pre-1.0 | Ledger con stato (forte) |
| Contesto condiviso tra agenti | Medio | Parziale (canale != memoria) | Brain (forte) |
| Costo per operazione | Alto | Pessimo (31k su un saluto) | Single-context (buono) |
| Superficie per l'umano (telefono, inbox) | Medio | Ottima | N/A |
| Rischio di abbandono del fornitore | Medio | Apache-2.0, self-host | N/A |

Non c'e' un vincitore assoluto, e chi ve lo vendesse cosi' starebbe vendendo. C'e'
un **assemblaggio giusto**: l'inbox di Buzz, il ledger vostro, il cervello di
Company Brain, gli harness dove sono bravi.

---

## 8. Dove il sistema vi costa, concretamente

1. **Token.** Un saluto a 31k token non e' un aneddoto simpatico: e' la
   struttura. Ogni agente in stanza rilegge il canale. Con abbonamenti
   "generosi" il problema sembra non esistere finche' non esiste. Con le API e'
   immediato.
2. **Permessi.** Canale = tutto o niente. Per un lavoro dove un agente puo'
   lanciare `aihub-pc-exec`, "tutto o niente" e' inaccettabile. Vi serve lettura
   ampia e scrittura ristretta **per host e per artefatto**, che e' esattamente
   il modello a zone che avete gia' in `brainFiles.ts`.
3. **Silenzi.** Il failure mode dominante in Buzz e' l'agente che tace. Il vostro
   `PUNTO_DELLA_SITUAZIONE` documenta lo stesso problema in casa (agente che dice
   "operazione completata" dopo una sola scrittura, sezione 15). Non e' un caso:
   e' **l'assenza di un contratto di verifica**. Regola che avete gia' scritto e
   che va imposta meccanicamente: nessun "fatto" senza exit code, stdout/stderr e
   verifica indipendente.
4. **Stato.** Un canale non sa cosa e' bloccato, cosa dipende da cosa, cosa e'
   scaduto. Claude Code lo sa (task list) e infatti ha lo stesso limite di lag;
   voi non lo sapete ancora.
5. **Memoria.** Qui siete avanti, ma con un avvertimento: la Company Brain e'
   ottima finche' resta piccola e i link li tocca un umano o un gardener in sola
   lettura. Se ci scrivono sei agenti in parallelo diventa un conflitto di merge
   con i wikilink. La regola "un solo scrittore per zona" va estesa a
   `workspace/sessioni` e `outputs`, dove oggi possono convergere tutti.
---

## 9. Il sistema di comando efficiente per voi

Architettura target: **sei pezzi, ognuno con un solo compito**. Non richiede
nuove piattaforme, non richiede un cluster, e riusa quello che avete.

### 9.1 Registro dei task (il pezzo mancante)

Un file per task, non un canale. Formato leggibile a umani e macchine, coerente
col vostro stile: frontmatter + corpo breve.

```
---
id: 2026-11-29-002
stato: in_corso        # proposto | approvato | in_corso | bloccato | verificato | annullato
owner: sysadmin-diagnostics
revisore: security-auditor
scrive: ["outputs/report-plaza-2026-11.md", "host:RADIO-07"]
legge: ["COMPANY_BRAIN/areas/inventario_e_plaza.md"]
vincoli: "solo lettura su host remoti; nessun comando distruttivo"
budget: {token_max: 120000, tempo_max_min: 45}
criterio_successo: "29/31 referti verificati, 2 errori SMB documentati con host"
condizione_fallimento: "exit code != 0 non spiegato, oppure nessun log di verifica"
---

# Verifica referti Plaza - 31 postazioni

## Passi
1. ...

## Prova (compilata solo a fine lavoro)
- esito:
- exit_code:
- verifica_indipendente:
```

Perche' funziona: il criterio di successo esiste **prima** che l'agente cominci,
la lista `scrive` rende impossibile il conflitto (due task non possono
dichiarare lo stesso file o lo stesso host in stato `in_corso`), e la sezione
"prova" rende il "fatto" verificabile invece che dichiarato. E' la stessa
disciplina che avete gia' imposto nella Company Brain, applicata al lavoro invece
che alla memoria.

### 9.2 Dispatcher deterministico

Non un LLM che decide chi lavora. Un piccolo script (Node, come
`brain-check.mjs`) che legge il registro e:
- rifiuta un task con `scrive` in conflitto con un altro `in_corso` (claim lock);
- rifiuta un task senza `criterio_successo` (errore di specifica, come dice il
  dato sul 79%);
- avvia l'agente con il **solo** contesto dichiarato in `legge`, non con il
  canale intero;
- blocca la transizione a `verificato` se la sezione "prova" e' vuota;
- registra in un log append-only: chi, cosa, quando, exit code.

Questo e' "guided determinism" in versione povera, e risolve tre dei cinque
costi della sezione 8 in un colpo: token, conflitti, silenzi.

### 9.3 Stanza Buzz come inbox, non come esecutore

Regola d'ingaggio: **in Buzz si discute e si approva, non si esegue il ciclo**.
Ogni decisione operativa produce o consuma un task del registro. Se un agente in
canale vuole fare qualcosa che scrive, deve aprire un task. Il canale resta il
posto giusto per: l'approvazione umana, l'eccezione, la discussione con l'umano,
l'audit leggibile. La firma Nostr continua a valere per tutto cio' che passa di
la'.

Beneficio collaterale: i 31k token del saluto non si moltiplicano per ogni
esecuzione, perche' l'esecuzione non e' una conversazione.

### 9.4 Un solo scrittore per artefatto

Traduzione della regola dei lab al vostro dominio, dove "artefatto" non e' un
file di codice ma **un host** e **un documento**:
- un agente alla volta puo' agire su una data postazione (lock per hostname);
- un agente alla volta scrive in `workspace/sessioni/` e `outputs/`;
- le note di brain condivise le tocca solo l'umano o il gardener (come oggi).
  Il gardener deve poter rilevare due note con lo stesso giorno e lo stesso host
  e segnalarlo, non correggerlo.

### 9.5 Reviewer a contesto pulito (il moltiplicatore)

Il singolo miglior rapporto valore/costo fra tutti i pattern del 2026: un secondo
agente che riceve solo il diff (o lo script finale), la specifica del task e la
definizione di successo - **non** la conversazione. Nella letteratura coglie ~2
bug per PR, la maggioranza gravi. Nel vostro caso: uno script che verifica i
referti, apparentemente perfetto, in cui l'`exit 0` e' incondizionato, non lo
vede nessuno tranne un revisore senza contesto.

Costo: una chiamata per task. Rendimento: superiore a qualsiasi swarm.

### 9.6 Gate umano sulle azioni irreversibili

Lista chiusa, nel registro, non a discrezione dell'agente: modifiche a
registro/ACL, installazione servizi, task scheduler, modifiche a `%ProgramData%`,
esecuzione su host remoto, invio a clienti, licenze. Tutto il resto procede.
L'approvazione si registra con `approvato_da` e data - l'approvazione verbale in
chat non e' un'approvazione.

---

## 10. Riscrittura della scheda Team (DOCUMENTAZIONE 3.13)

La vostra bozza ha gia' gli elementi giusti: task condiviso, coordinatore,
reviewer avversariale, inbox richieste, delegazione con card esplicita. Le
mancanze sono quattro, tutte aggiungibili senza cambiare l'impianto.

1. **Manca lo stato.** La scheda deve mostrare il registro, non solo la chat:
   `proposto / approvato / in_corso / bloccato / verificato / annullato`, con
   evidenza di chi e' bloccato e da quanto.
2. **Manca il contratto.** Ogni delega deve rifiutare l'invio se manca uno dei
   quattro campi del vostro `concepts/prompt_contract_estensioni.md`: obiettivo
   misurabile, vincoli, formato di risposta, condizione di fallimento. Avete gia'
   scritto il contratto: usatelo come validatore, non come promemoria.
3. **Manca il budget.** Ogni agente deve avere un tetto (`token_max`,
   `tempo_max_min`) e un comportamento definito al superamento: stop e stato
   `bloccato`, altrimenti il loop silenzioso diventa la norma.
4. **Manca il revisore strutturale.** Il revisore avversariale deve ricevere solo
   (a) la specifica, (b) l'output, (c) la definizione di successo. Se riceve il
   contesto produttivo smette di essere avversariale e diventa complice.

Aggiunta che vale da sola il prezzo dell'analisi: un **pulsante "ferma tutti"**.
Non e' burocrazia; e' il corrispettivo in casa dell'emergency stop che AWS mette
tra gli obblighi del ciclo di vita di un agente in produzione.

---

## 11. Controllo costi, in pratica

- **Regola**: nessun agente in canale per lavoro ripetitivo. Il canale serve a
  decidere; l'esecuzione va in task singoli con contesto minimo.
- **Dimensione del team**: il numero che emerge da tutte le fonti e' **3**. Sopra
  i 5 il costo cresce in modo lineare e la coordinazione peggiora. Il 90% del
  beneficio lo danno 2-3 agenti con ruoli netti (uno fa, uno controlla, uno
  ricerca).
- **Modelli**: frontier pagato a prezzo pieno per scrivere e per la review
  critica; modelli rapidi ed economici per triage, classificazione, ricerca
  ripetuta. Il pattern "smart friend" (modello economico che chiama il frontier
  solo quando serve) funziona ogni volta che i due modelli sono entrambi forti.
- **Misura**: una riga per task nel log, con token consumati. Senza misura, il
  "funziona molto meglio" di chiunque, voi compresi, e' un'impressione.

Metriche da guardare ogni settimana, cinque sole:
1. costo mediano per task e p95;
2. tasso di stalli (task fermi > 20 minuti senza output) per 100 task;
3. interventi umani per task chiuso (obiettivo: < 1,5);
4. tasso di rifacimento (task riaperti dopo `verificato`);
5. tempo da proposta a verifica, per tipo di lavoro.

---

## 12. Piano di adozione in quattro fasi

Ogni fase ha criteri misurati, nello spirito dei vostri prompt contract. Nessuna
fase parte prima che la precedente sia chiusa con esito verificato.

**Fase A - registro, senza cambiare nulla di visibile (1-2 giorni).**
Creare `workspace/tasks/` con il formato 9.1 e migrare a mano 3 task reali gia'
fatti (per esempio il test winver locale e la verifica referti).
*Accettazione*: 3 task con prova completa ed exit code riportato; il gate
`brain-check.mjs` resta `ESITO: OK`; nessuna nota di brain toccata.

**Fase B - claim lock e conflitti (1 giorno).**
Script di validazione: rifiuta due `in_corso` sullo stesso artefatto o sullo
stesso host; rifiuta task senza criterio di successo.
*Accettazione*: test con due task in conflitto - il secondo viene rifiutato con
messaggio esplicito; test con task senza criterio - rifiutato.

**Fase C - reviewer a contesto pulito (2-3 giorni).**
Un task puo' richiedere `revisore:`; il revisore riceve solo specifica, output e
definizione di successo.
*Accettazione*: su 3 script reali, il revisore trova almeno un difetto che
l'autore non aveva visto, oppure documenta "nessun difetto" con motivazione
esplicita.

**Fase D - Buzz come inbox (mezzo giorno, quando servira').**
Regola scritta nel canale: nessuna esecuzione senza task. La chat resta per
approvazioni e discussioni.
*Accettazione*: 5 task consecutivi aperti, approvati e chiusi dal registro, con
il canale usato solo per l'approvazione.

Tempo totale realistico: **una settimana di lavoro diluita**, senza toccare il
portale e senza rischiare la scrittura controllata della brain.

---

## 13. Cosa non fare

- **Non adottare un framework multi-agente completo** (LangGraph, CrewAI,
  AutoGen) per questo problema. Aggiungete un control plane, non un secondo
  sistema operativo. CrewAI in particolare, con la sua metafora dei ruoli, spinge
  verso la coordinazione peer-to-peer che i dati mostrano degradare.
- **Non usate i dibattiti fra agenti come default.** Il debate convergente e'
  utile su decisioni strategiche una tantum; su un task operativo e' costo puro.
  La vostra stessa trascrizione lo colloca dopo cinque altre skill, come
  strumento di raffinamento, non di esecuzione.
- **Non mettete la memoria aziendale in un agente.** La brain deve restare
  markdown ispezionabile: se la verita' sta nel contesto di un agente, al primo
  cambio di modello e' persa. Questa e' l'unica decisione della vostra
  architettura che non va ridiscussa.
- **Non misurate la qualita' dal tono del report.** Il difetto piu' documentato in
  casa vostra e' il modello che dice "completato" dopo aver scritto un file. La
  prova e' `exit code` + output + verifica indipendente, sempre.
- **Non spostate comunicazioni critiche su un pre-1.0.** Buzz come stanza va
  bene, come archivio ufficiale di cio' che conta no: quello lo tengono il
  registro e la brain, che sono testuali e vostri.

---

## 14. Rischi residui e domande aperte

1. **Buzz cambia in fretta** (una quindicina di release al mese). Qualsiasi
   integrazione stretta si rompe. Mitigazione: tenere il registro **fuori** da
   Buzz, in file; Buzz e' sostituibile per costruzione.
2. **Il claim lock su file e' debole** su Windows con cartelle di rete. Se il
   registro finisce su una UNC servono scritture atomiche con lock esplicito, non
   un semplice `exists`. Prevederlo prima, non dopo il primo doppio lavoro.
3. **La brain cresce.** Con 24 note il modello a indici regge benissimo; il vostro
   stesso documento dice che sotto le 500 note il RAG non serve. Il numero va
   misurato, non assunto: fissare una soglia (200 note o 150 link per hub) oltre
   la quale si rivaluta.
4. **L'identita' e' forte, la delega no.** Anche A2A v1.0 verifica "chi ha
   pubblicato la card", non "sotto quale mandato sta agendo ora". In un sistema
   dove un agente puo' delegare a un altro, quella differenza e' la vostra
   responsabilita' legale: il registro con `owner` + `approvato_da` la copre, la
   firma di Buzz da sola no.
5. **Domanda ancora aperta**: il portale (Free AI Hub) deve restare il canale
   privilegiato degli agenti o solo uno dei client? Se il registro vive fuori dal
   portale, il portale diventa un client come Buzz - scelta sana, ma da prendere
   consapevolmente prima di scrivere la scheda 3.13, perche' cambia dove vivono i
   permessi.

---

## 15. In una riga

Il sistema scelto **non e' il piu' efficiente come sistema di comando**, ed e' **il
migliore della categoria come stanza**. Tenete Buzz per quello che sa fare
(identita', audit, inbox, voce), aggiungete il pezzo che nessuno vi regala -
registro con stato, criteri di successo scritti prima, un solo scrittore per
artefatto, revisore a contesto pulito, budget e gate - e avrete un assetto che
assomiglia a quello che Salesforce e AWS vendono alle grandi aziende, alla scala
di trenta postazioni e di una persona che li governa.

La domanda giusta non era "e' Buzz il migliore?", ma "dove sta il comando?". Oggi
non e' da nessuna parte: e' per questo che il resto sembra inefficiente.

---

## 16. Fonti

Primarie sul prodotto:
- Block, "Introducing Buzz: where humans and agents work together", block.xyz,
  21 luglio 2026.
- SiliconANGLE, "Block launches Buzz, an open-source workspace for humans and AI
  agents", 21 luglio 2026 (v0.4.22 al lancio, mobile e approval gate non finiti,
  ACP).
- The Register, "Fresh off AI layoffs, Block now wants to whack Slack with
  agent-human collab tool", 22 luglio 2026.
- Hostinger, "What is Buzz" (canali, workflow, permessi, agenti di default, DM
  non E2E).

Recensioni ed esperienze d'uso:
- daily.dev, "Block's Buzz launched and the agents won't respond...", 2026
  (31.000 vs 4.000 token; stalli; nessun E2E; nessun controllo per canale).
- devtoolsdaily, "A Week With Buzz: Coding Agents in a Group Chat", Medium, 2026
  (stato per agente assente; "still working" senza lavoro reale).
- S. Parekh, recensione LinkedIn, 2026 ("shared workspace does not mean shared
  memory"; fallimenti muti; modello non coperto).
- artificiallyintimidating.com, "Everyone Is Calling Buzz a Slack Killer", 2026
  (tre giorni di self-hosting, 14 bug, inviti senza canali, automazioni
  silenziose).
- HILLS Lab, "Block Buzz review", ottobre 2026 (architettura, limiti dichiarati,
  permessi grossolani).
- Harness Hub, scheda Buzz, 29 ottobre 2026 (~37k stelle, ~1.694 issue aperte,
  bug di delivery con buzz-acp).
- Case study Flutter/Block su Buzz (500.000 download, 33.000 stelle in meno di
  tre mesi).

Laboratori e pattern:
- W. Yan (Cognition), "Don't Build Multi-Agents", 12 giugno 2025.
- W. Yan, "Multi-Agents: What's Actually Working", aprile 2026 (reviewer a
  contesto pulito ~2 bug/PR, 58% gravi; smart friend; manager+figli).
- Anthropic, "How we built our multi-agent research system", 13 giugno 2025
  (+90,2%, ~15x token, 80% della varianza spiegata dai token).
- Anthropic, "Building a C compiler with a team of parallel Claudes" (16 agenti,
  100K LOC, ~$20K).

Produzione e governance:
- Salesforce/MuleSoft, Agent Fabric: guided determinism, router deterministico,
  zero-trust agente->agente, approvazione mobile, LLM governance.
- AWS, "Governing and architecting the diversity of Agentic AI at scale", aprile
  2026 (registro, modelli di governance, gate G1-G3).
- CSA, "AWS Bedrock AgentCore as Enterprise Attack Surface", marzo 2026 (least
  privilege a ogni salto di delega).
- Claude Code Docs, "Run agents in parallel" e "Orchestrate teams of Claude Code
  sessions" (task list, worktree, mailbox, hook, limiti); bug report su
  `isolation: worktree` ignorato con `team_name` (#38949 e correlati).

Analisi di settore e tassonomie:
- Forkast, analisi Dreamforce 2026 (79% dei fallimenti multi-agente come problema
  di specifica; trasferimento A2A ad AAIF annunciato il 20 agosto 2026).
- Berkeley MAST, "Why Do Multi-Agent LLM Systems Fail?", marzo 2025 (14 failure
  mode in tre famiglie: specifica, coordinazione, esecuzione).

Standard:
- Linux Foundation / AAIF, formazione dicembre 2025 (MCP, AGENTS.md, goose).
- A2A sotto Linux Foundation, trasferimento ad AAIF annunciato il 20 agosto 2026.
- Tyk e Boldare, panoramiche MCP/A2A/ACP 2026 (ACP IBM confluito in A2A; ACP di
  Zed = editor<->agente, cosa diversa).

---

## Esito

- Artefatto: `AI_Portale/ANALISI_SISTEMA_DI_COMANDO.md`.
- Nessuna scrittura in `COMPANY_BRAIN`: la regola `[when]` sugli agenti abilitati
  richiede approvazione umana, e questa analisi non e' ancora approvata.
- Nessuna modifica a codice, ZIP, portale o script.
- Affermazioni sul prodotto: verificate su fonti datate. Numeri di costo dei
  laboratori e dei reviewer: riportati come misurati da terzi, non ricalcolati.
- Punto aperto da decidere prima della scheda 3.13: se il registro dei task vive
  nel portale o fuori (sezione 14.5).
