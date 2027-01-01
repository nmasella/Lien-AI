# Lien · ALPHA

> [!WARNING]
> **Lien è in versione ALPHA. L’uso in produzione è sconsigliato.**
> **Non garantiamo la compatibilità tra versioni fino al rilascio della 1.0.** API, configurazione e sessioni salvate possono cambiare. Usa dati di prova e conserva una copia della configurazione prima di aggiornare.

Lien permette a un’app che usa le API OpenAI o Anthropic di parlare con un agente di programmazione installato sul tuo Mac. Lien espone un server locale e inoltra le richieste all’agente tramite ACP. Non include modelli, abbonamenti o credenziali.

## Installa su macOS

Su **Apple Silicon e Intel**, con [Homebrew](https://brew.sh/):

```sh
brew install nmasella/lien/lien
lien --version
```

Homebrew scarica il binario universale e ne verifica l’integrità. Non devi installare Rust o compilare nulla. Per scaricarlo a mano, scegli l’archivio `lien-…-macos-universal.tar.gz` nelle [release](https://github.com/nmasella/homebrew-lien/releases), non gli archivi automatici del tap.

## Prima prova

1. Installa e autentica un agente compatibile con ACP, per esempio OpenCode. Controlla che funzioni dal terminale.
2. Esegui `lien scan` per vedere quali agenti sono disponibili.
3. Segui la **[guida utente](docs/USER_GUIDE.md)** per configurare un ambiente di prova separato, creare il token e inviare la prima richiesta.

## Aggiorna

Ferma il server con `Ctrl+C`, poi esegui:

```sh
brew update
brew upgrade nmasella/lien/lien
lien --version
```

Valida la configurazione con `lien config validate` e riavvia il server. Se il comando mostra una versione inattesa, controlla `type -a lien`: potrebbe esserci un’altra installazione nel percorso di ricerca.

## Segnala un problema

Apri una [segnalazione](https://github.com/nmasella/homebrew-lien/issues) indicando versione di Lien, macOS, architettura, agente e passaggi minimi per riprodurre il problema. **Le segnalazioni sono pubbliche:** non allegare token, chiavi, percorsi personali, messaggi privati o file di configurazione completi.

Questo repository distribuisce la formula Homebrew e la documentazione. Gli eseguibili e le relative licenze sono nelle release. Non contiene i sorgenti di Lien.
