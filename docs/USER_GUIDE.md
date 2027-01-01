# Guida utente di Lien

> [!WARNING]
> **Alpha, solo per test.** Uso in produzione sconsigliato. Fino alla 1.0 non è garantita la compatibilità tra versioni.

## 1. Prepara il Mac

Installa [Homebrew](https://brew.sh/) e un agente che supporti ACP (Agent Client Protocol). Questa guida usa **OpenCode**: prima di proseguire, verifica che `opencode --version` funzioni e completa l’accesso al tuo fornitore nell’agente. Il token di Lien non sostituisce questo accesso. Una chiamata al modello può consumare credito.

```sh
brew install nmasella/lien/lien
lien --version
lien --help
```

Per provare solo l’installazione, puoi fermarti qui. Per il test completo apri due terminali. La prova usa la porta `8788` e una configurazione separata da quella abituale di Lien.

## 2. Terminale A: configura e avvia il server

```sh
export LIEN_CONFIG_DIR="$HOME/.config/lien-alpha"
mkdir -p "$LIEN_CONFIG_DIR" "$HOME/lien-prova"
lien scan
lien scan --write
```

`scan` elenca i programmi riconosciuti nel `PATH`. `scan --write` aggiunge a `lien.toml` quelli mancanti, senza sovrascrivere le configurazioni esistenti. **Prima di avviare il server**, apri `"$LIEN_CONFIG_DIR/lien.toml"` e conserva solo gli agenti che intendi provare: `doctor` e il server possono avviare gli agenti configurati.

Per un primo test solo con OpenCode, la sezione può essere questa. Sostituisci il percorso con il risultato di `command -v opencode` e non duplicare una sezione già presente.

```toml
[harnesses.opencode]
command = "/opt/homebrew/bin/opencode"
args = ["acp"]
permissions_mode = "deny"

[harnesses.opencode.model_map]
auto = "auto"
```

`deny` rifiuta le richieste di permesso che l’agente sottopone a Lien. **Non è una sandbox**: l’agente può agire con i permessi del tuo utente. Non usare cartelle con dati sensibili. Se l’agente richiede un modello specifico, sostituisci il valore a destra di `auto` con l’identificativo accettato dal tuo agente. Il nome nel client resta `opencode-auto`.

```sh
lien config validate
lien doctor
lien serve --bind 127.0.0.1:8788
```

Lascia aperto il terminale. Il server è in ascolto solo su questo Mac. Se `doctor` segnala un errore, controlla percorso, accesso al fornitore e supporto ACP prima di proseguire.

## 3. Terminale B: verifica il server e crea un token

```sh
export LIEN_CONFIG_DIR="$HOME/.config/lien-alpha"
BASE=http://127.0.0.1:8788
curl -fsS "$BASE/health"
```

Controlla che nella risposta compaia `opencode`. `/health` è pubblico e non invia messaggi al modello. Ora crea un token limitato a questo agente e alla cartella di prova:

```sh
LIEN_TOKEN="$(lien auth generate --name prova --harness opencode --cwd "$HOME/lien-prova" --expires 1h)"
curl -fsS "$BASE/v1/models" -H "Authorization: Bearer $LIEN_TOKEN"
```

Cerca `opencode-auto` nell’elenco. Il token è restituito una volta sola e in questo esempio rimane nella variabile della shell. Se `prova` esiste già, usa un nome diverso oppure rinnova il token con `LIEN_TOKEN="$(lien auth rotate prova --expires 1h)"`: quello precedente smetterà di funzionare.

## 4. Invia una richiesta

**OpenAI — Chat Completions**

```sh
curl -i "$BASE/v1/chat/completions" \
  -H "Authorization: Bearer $LIEN_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"model":"opencode-auto","messages":[{"role":"user","content":"Rispondi solo con OK. Non usare strumenti."}]}'
```

Attendi `HTTP 200` e leggi `choices[0].message.content`. Per lo streaming aggiungi `"stream":true` al corpo JSON e usa `curl -N`.

**Anthropic — Messages**

```sh
curl -i "$BASE/v1/messages" \
  -H "x-api-key: $LIEN_TOKEN" -H 'anthropic-version: 2023-06-01' \
  -H 'Content-Type: application/json' \
  -d '{"model":"opencode-auto","max_tokens":64,"messages":[{"role":"user","content":"Rispondi solo con OK. Non usare strumenti."}]}'
```

Leggi i blocchi di testo in `content`. Gli input immagine non sono supportati. La disponibilità degli strumenti del client dipende dal supporto MCP HTTP dell’agente.

### Collega un client

| Impostazione | OpenAI | Anthropic |
|---|---|---|
| URL di base per SDK standard | `http://127.0.0.1:8788/v1` | `http://127.0.0.1:8788` |
| API | Chat Completions, non Responses | Messages |
| Chiave | Token di Lien | Token di Lien |
| Modello di esempio | `opencode-auto` | `opencode-auto` |

Se l’app chiede l’URL completo, usa l’indirizzo della chiamata `curl` corrispondente. Se chiede la chiave in un campo grafico su macOS, puoi copiarla con `printf %s "$LIEN_TOKEN" | pbcopy`. Cancella poi gli appunti e non condividere la chiave. Evita di configurare l’agente a valle perché richiami lo stesso endpoint di Lien: creeresti un ciclo.

### Conversazioni e strumenti

- Per continuare una conversazione conserva l’intestazione di risposta `X-ACP-Session-Id` e reinviala nelle richieste successive con lo stesso modello e token. Per ricominciare, omettila. Puoi chiudere una sessione con `DELETE /v1/sessions/{id}` e lo stesso token.
- `X-Lien-Model-Selection: unverified` significa che l’agente non ha confermato il modello scelto. Controlla anche `X-Lien-Active-Model`, se presente.
- Se il client invia `tools`, deve gestire `tool_calls` o `tool_use` e restituire i risultati con gli stessi identificativi e la stessa sessione. Non eseguire automaticamente azioni che non hai autorizzato.

## 5. Risolvi i problemi

| Sintomo | Controllo |
|---|---|
| Connessione rifiutata | Tieni aperto il terminale A e verifica indirizzo e porta. |
| Nessun agente | Controlla `lien scan`, il `PATH`, il file `lien.toml` e `lien doctor`. |
| 401 | Controlla `lien auth list` e la directory di configurazione in entrambi i terminali. Se il codice è `harness_authentication_required`, accedi nell’agente. |
| 403 o modello sconosciuto | Verifica gli agenti autorizzati dal token e usa un nome di `/v1/models`. |
| 429 | Leggi il codice di errore: limite locale, quota del fornitore o budget. Rispetta `Retry-After` quando presente. |
| 501 o 504 | Prova solo testo, senza strumenti. Per un modello lento, imposta `LIEN_PROMPT_TIMEOUT_SECS=120` prima di riavviare il server. |

Usa `lien doctor --json` per la diagnosi locale. Prima di aprire una [segnalazione pubblica](https://github.com/nmasella/homebrew-lien/issues), rimuovi segreti, percorsi privati e contenuti dei messaggi.

## 6. Termina la prova, aggiorna o disinstalla

Nel terminale B esegui `lien auth revoke prova` e `unset LIEN_TOKEN`. Nel terminale A interrompi il server con `Ctrl+C`.

La directory di configurazione predefinita è `~/.config/lien`; per riprendere questa prova reimposta `LIEN_CONFIG_DIR` in ogni nuova shell. `lien.toml` contiene le impostazioni, `credentials.toml` gli hash dei token, `sessions.json` lo stato dei turni sospesi. Tratta l’intera directory, inclusi eventuali file di audit e budget, come privata.

Per aggiornare, salva prima una copia della directory a server fermo, quindi esegui:

```sh
brew update
brew upgrade nmasella/lien/lien
lien --version
lien config validate
```

Riavvia il server per usare la nuova versione. Per disinstallare: `brew uninstall nmasella/lien/lien`, poi, facoltativamente, `brew untap nmasella/lien`. I dati locali di Lien restano sul Mac.
