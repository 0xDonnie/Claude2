# Claude2

**Due app Claude Desktop sullo stesso PC Windows, ognuna con il suo account.**

[Read in English](README.md)

Claude Desktop tiene aperto un solo account alla volta. Claude2 aggiunge sul desktop una seconda icona, "Claude 2", che apre la stessa app con un accesso separato. L'icona normale di Claude continua a funzionare come prima e le due finestre possono restare aperte insieme.

È uno strumento non ufficiale: non è realizzato, approvato o supportato da Anthropic.

## Installazione

Servono Windows 10 o 11 e [Claude Desktop](https://claude.com/download) già installato. Non servono i permessi di amministratore.

1. Scarica lo ZIP dall'[ultima release](https://github.com/0xDonnie/Claude2/releases/latest) ed estrailo.
2. Fai doppio clic su `Install.cmd`. Windows potrebbe avvisarti perché il file arriva da internet; gli script sono brevi e puoi leggerli prima.
3. Apri **Claude 2** dal desktop e segui la sezione qui sotto.

Dopo puoi cancellare la cartella estratta.

## Un terzo Claude, o più

Fai doppio clic su `Install-Claude3.cmd` per aggiungere l'icona "Claude 3" con il suo account. Usa cartelle sue, quindi Claude e Claude 2 restano come sono. Per averne altri, fino a 9, esegui dalla cartella estratta questo comando con il numero che vuoi:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Number 4
```

Il resto della pagina parla di "Claude 2". Per un altro, cambia il 2 nei nomi di cartelle e file con il suo numero e aggiungi `-Number 3` (o il tuo numero) ai comandi.

## Primo accesso

Si fa una volta sola per ogni PC e per ogni Claude in più. Lascia in attesa del codice solo la finestra in cui stai entrando. Il link di accesso di solito si apre nella prima finestra di Claude e può far uscire il primo account, quindi va aperto altrove.

1. Nella finestra di **Claude 2** scrivi l'email del secondo account e continua con l'email. Evita il pulsante Google, che potrebbe rimandarti alla prima app.
2. Nell'email che ricevi non cliccare il pulsante di accesso. Fai clic destro e copia l'indirizzo del link.
3. Apri una finestra in incognito (Ctrl+Shift+N in Chrome o Edge) e incolla il link. Se il browser chiede di aprire Claude, premi **Annulla**.
4. Scrivi nella finestra di **Claude 2** il codice a 6 cifre che compare.

Non condividere mai quel link o quel codice: danno accesso al tuo account.

## Come funziona

Claude Desktop è un'app Electron, quindi accetta l'opzione `--user-data-dir` di Chromium. Una cartella dati diversa significa un accesso diverso e un'istanza separata. Il launcher trova l'app installata e la avvia con quell'opzione. Imposta anche `CLAUDE_CONFIG_DIR` solo per quella finestra, così impostazioni e cronologia di Claude Code non si mescolano tra i due account.

| | Claude | Claude 2 |
|---|---|---|
| Dati dell'app e accesso | cartella predefinita | `%APPDATA%\Claude-Account2` |
| Claude Code | `%USERPROFILE%\.claude` | `%USERPROFILE%\.claude-account2` |

L'app non viene copiata né modificata. Il suo percorso contiene il numero di versione, quindi il launcher lo cerca a ogni avvio e continua a funzionare quando Claude si aggiorna.

## Da sapere

Claude 2 parte vuoto, quindi vanno ricollegati lì le cartelle e gli MCP locali. I file `CLAUDE.md` dentro i progetti vengono letti da entrambi gli account. Evita di far modificare la stessa cartella ai due account nello stesso momento.

Apri il secondo account sempre dall'icona **Claude 2**. Se fissi la sua finestra alla barra delle applicazioni, quell'icona potrebbe aprire il primo account.

Altri utenti segnalano che [Cowork può girare in un solo profilo per volta](https://github.com/vodongha/claude-desktop-clone). Non l'ho provato.

Non copiare le due cartelle dell'account su un altro PC, perché contengono l'accesso. Installa Claude2 anche lì ed entra di nuovo.

## Se qualcosa non va

Se un account butta fuori l'altro, probabilmente le due finestre usano la stessa cartella dati. Con Claude 2 aperto, esegui in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\ClaudeAccount2\Start-Claude2.ps1" -Check
```

`SEPARATE` significa che Claude 2 gira per conto suo. `NOT RUNNING` significa che le finestre che vedi sono tutte del primo account: apri Claude 2 dalla sua icona e ricontrolla.

## Disinstallazione

Dalla cartella estratta esegui:

```powershell
powershell -ExecutionPolicy Bypass -File .\Uninstall.ps1
```

Rimuove l'icona e il launcher ma conserva i dati del secondo account. Per eliminare anche quelli, chiudi Claude 2 e cancella le due cartelle "Claude 2" della tabella qui sopra. Il primo account non viene toccato.

## Cosa è stato provato

Il metodo di avvio è stato usato su un vero PC Windows con Claude Desktop 20.3155.1.0 (installazione MSIX) e due account. Gli script di questo repository vengono provati in automatico su Windows con un programma che fa le veci di Claude, in Windows PowerShell 5.1 e PowerShell 7. Un futuro aggiornamento di Claude potrebbe comunque far smettere di funzionare il metodo.

## Crediti e licenza

La tecnica `--user-data-dir` era già nota: vedi [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone), che gestisce più di due profili. Claude2 è distribuito con [licenza MIT](LICENSE).
