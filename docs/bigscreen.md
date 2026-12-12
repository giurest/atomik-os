# Atomik OS — Variante Bigscreen (BETA)

> ⚠️ **Variante sperimentale.** Può cambiare o essere rimossa senza preavviso. Non è nell'installer: si raggiunge con `bootc switch` (vedi sotto). Se un giorno venisse ritirata, chi la usa deve tornare a `atomik-puregaming`.

La variante **bigscreen** estende `atomik-puregaming` con **Plasma Bigscreen**, l'interfaccia KDE pensata per TV e mini PC da salotto (HTPC): un lanciatore a schermo intero da usare a distanza. L'idea è avere un mini PC che faccia da console e da centro multimediale, con la potenza che l'hardware permette.

Tutto ciò che è in `puregaming` (e quindi in `desktop`) è presente anche qui. La sessione TV è **in più**: la sessione Plasma normale resta disponibile.

## Cosa aggiunge (verificato)

Rispetto a `puregaming` l'immagine aggiunge solo pacchetti dai repository Fedora 45 (nessun COPR), circa 6 MiB:

| Pacchetto | A cosa serve |
|---|---|
| `plasma-bigscreen` | La shell e le app di Bigscreen |
| `plasma-bigscreen-wayland` | La voce di sessione "Plasma Bigscreen" nel login |
| `plasma-nano` | Dipendenza della shell |
| `libcec` | Supporto software HDMI-CEC |

Se uno di questi pacchetti sparisse dai repository, la build fallisce: non esce un'immagine senza la sessione TV.

### Regola udev per `/dev/uinput`

Il pacchetto installa `40-uinput.rules`, che assegna a `/dev/uinput` il tag `uaccess`. In pratica l'utente della sessione locale attiva può creare dispositivi di input virtuali: Bigscreen lo usa per simulare tastiera e mouse a partire dal telecomando. Lo stesso permesso vale per qualunque programma lanciato da quell'utente (potrebbe iniettare input). È una modifica di sistema che riguarda solo questa variante.

## Cosa NON fa (per ora)

- **Non cambia kernel, driver o impostazioni di gioco**: sono quelli di `puregaming`.
- **Non avvia Steam direttamente in stile console.** Bigscreen è un lanciatore di app; Steam si apre da lì come ogni altra app.
- **Niente autologin sulla sessione TV**: al login scegli tu la sessione. L'autologin opzionale è in programma.
- **Non è disponibile su NVIDIA**: parte da `puregaming` (AMD/Intel).
- **Le app non sono tutte pensate per la TV.** Molte applicazioni Linux sono fatte per mouse e tastiera e possono essere scomode col telecomando.
- **Telecomando Bluetooth Amazon Fire TV**: nella prova non è stato possibile collegarlo. La causa non è stata indagata, quindi non so se dipenda dal telecomando, da BlueZ o da Bigscreen.

## Come si controlla

Secondo il progetto Plasma Bigscreen: telecomando TV via HDMI-CEC, gamepad, tastiera e mouse, oppure il telefono con KDE Connect.

Nella prova hanno funzionato **tastiera, mouse, gamepad USB e telefono con KDE Connect**. L'HDMI-CEC non è stato provato (vedi sotto) e un telecomando Bluetooth Amazon Fire TV non si è collegato.

### Gamepad dentro Steam e i giochi

Bigscreen usa il gamepad per navigare nella propria interfaccia. Perché **Steam veda il controller**, nella prova è stato necessario disattivare quell'uso: premi il tasto **Home** per aprire la schermata Home di Bigscreen e imposta l'opzione **Controller** su "Acquisizione dei dati spenta". Con l'opzione attiva, il controller resta a Bigscreen. È un'opzione della shell Bigscreen: questa variante non aggiunge nulla per la gestione dei controller.

**HDMI-CEC dipende dall'hardware.** `libcec` è solo la parte software. Molte GPU per PC non espongono il CEC sull'uscita HDMI e di solito serve un adattatore USB dedicato (ad esempio Pulse-Eight). Senza CEC il telecomando della TV non pilota Bigscreen, ma restano gamepad, tastiera/mouse e KDE Connect. Per sapere cosa vede il tuo PC:

```bash
ujust bigscreen-check
```

La ricetta è di sola lettura: controlla che la sessione sia installata, che `/dev/uinput` sia utilizzabile e se c'è un adattatore CEC.

## Come usarla

Due modi, entrambi forniti dal pacchetto Plasma Bigscreen:

1. **Al login**: scegli la sessione **Plasma Bigscreen** nel selettore di sessione.
2. **Da una sessione Plasma già aperta**: `plasma-bigscreen-swap-session` (o la voce di menu omonima) sostituisce la shell con quella di Bigscreen senza fare logout; rilanciato, torna al desktop normale. Per farlo salva l'ambiente in `~/.cache/plasma-bigscreen/saved-env` e avvia il gestore di input di Bigscreen. *Questo comportamento è descritto dal codice dello script e non è stato ancora provato.*

Se hai scelto **Plasma Bigscreen al login**, per tornare al desktop normale si fa **logout** e si sceglie la sessione Plasma (provato).

## Come provarla

```bash
sudo bootc switch ghcr.io/giurest/atomik-bigscreen:latest
systemctl reboot
```

Per tornare indietro:

```bash
ujust rollback        # torna all'immagine precedente
# oppure, per tornare in modo stabile a PureGaming:
sudo bootc switch ghcr.io/giurest/atomik-puregaming:latest
```

I dati in `/home` e `/var` vengono preservati.

## Stato dei test

Questa è una beta: la variante è costruita da pacchetti Fedora verificati e **provata finora su un solo portatile** con CPU AMD Ryzen 5 7530U e GPU integrata AMD (Barcelo, driver `amdgpu`), a dicembre 2026. Non è ancora stata provata su un mini PC collegato a una TV.

**Verificato nella prova**
- l'immagine firmata (cosign, workflow `build-bigscreen.yml`) si installa con `bootc switch`;
- la sessione **Plasma Bigscreen** compare nel selettore di `plasmalogin` e si può entrare sia in Bigscreen sia nel desktop Plasma normale; da Bigscreen si torna al desktop con il logout;
- `ujust bigscreen-check` gira, trova la sessione e `/dev/uinput` scrivibile dall'utente;
- `cec-client` è incluso in `libcec` e gira;
- navigazione con tastiera, mouse, gamepad USB e telefono (KDE Connect);
- Steam compare tra le app (insieme alla voce "Steam VR" ereditata da PureGaming) e i giochi provati si avviano, con l'acquisizione del controller di Bigscreen disattivata (vedi sopra);
- audio sul dispositivo giusto: altoparlanti del portatile, TV (HDMI) e cuffie Bluetooth.

**Non riuscito o non ancora verificato**
- **HDMI-CEC**: sul portatile non è stato rilevato nessun adattatore (atteso: ha solo lo schermo integrato). Serve una prova su un mini PC collegato a una TV, con o senza adattatore USB;
- **telecomando Bluetooth Amazon Fire TV**: non si è collegato, causa non indagata;
- `plasma-bigscreen-swap-session` (passaggio senza logout);
- comportamento delle app Flatpak dentro la sessione TV;
- impostazioni pensate per la TV (blocco schermo e sospensione).

Man mano che i punti vengono provati, questa pagina viene aggiornata con l'esito.
