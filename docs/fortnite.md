# Atomik OS — Fortnite su PureGaming (beta)

> 🧪 **Beta.** Fortnite su Linux è in beta per Epic, e su Atomik è stato provato su **una sola macchina AMD**. Questa pagina dice cosa funziona, cosa abbiamo verificato e cosa no. Non è un supporto garantito.

## Cosa dice Epic

Dal 2 dicembre 2026 Epic offre Fortnite su Linux in beta: la versione Windows del gioco gira con Proton, protetta da **Easy Anti-Cheat (EAC) Linux v2**, e si installa dall'Epic Games Launcher. Epic dichiara di averlo provato su Bazzite, CachyOS, Fedora, Omarchy e Ubuntu. Annuncio di Epic: [Easy Anti-Cheat Linux v2](https://onlineservices.epicgames.com/news/introducing-easy-anti-cheat-linux-v2).

EAC Linux v2 non installa un modulo kernel: usa funzioni di sicurezza del kernel, programmi eBPF di Epic e un servizio systemd che resta attivo solo mentre il gioco è in esecuzione. Per questo pretende un sistema configurato in modo più restrittivo del normale (vedi sotto).

Limiti dichiarati da Epic: Steam Deck e Steam Machine sono esclusi (mancano le funzioni Secure Boot richieste) e i tornei non sono supportati su Linux.

## Su quali varianti

- **`atomik-puregaming` (AMD/Intel)**: provata, vedi la sezione "Provato su".
- **`atomik-puregaming-nvidia` e `atomik-desktop-nvidia`: non supportate.** Il driver NVIDIA delle nostre immagini non è firmato con una chiave riconosciuta da Epic, e il controllo richiede che kernel e moduli siano firmati. Le ricette `ujust eac-*` ci sono anche lì, ma spiegano il motivo e `eac-enable` si rifiuta di partire.
- **`atomik-bigscreen`** (beta, derivata da puregaming): include le stesse ricette, così il launcher si può installare anche sul centro multimediale. Non è ancora stata provata su quella variante, vedi "Non verificato".
- Le altre varianti (`atomik-desktop`, `atomik-hypervisor`, `atomik-server`) non includono queste ricette.

## Cosa serve

Epic richiede otto condizioni. Nella colonna a destra, a chi spetta ciascuna su Atomik:

| Requisito | Come si soddisfa |
|---|---|
| Kernel e moduli firmati con chiavi riconosciute | Atomik usa il kernel di Fedora Kinoite senza modifiche e le immagini AMD/Intel non aggiungono moduli esterni |
| TPM 2.0 | Firmware (fTPM/PTT) |
| Secure Boot con chiavi fidate | Firmware: Epic accetta solo chiavi riconosciute, quindi servono le **chiavi di fabbrica** (senza chiavi personalizzate) |
| Measured Boot | Firmware e bootloader; nel test il registro delle misure era presente |
| IOMMU attivo, senza passthrough | Firmware, più gli argomenti kernel `iommu.passthrough=0` e `intel_iommu=on` |
| Kernel lockdown in modalità integrity | Argomento kernel `lockdown=integrity` |
| kexec disattivato | Argomento kernel `sysctl.kernel.kexec_load_disabled=1` |
| BPF LSM attivo | Già attivo di serie nel kernel |

Il gioco controlla la **presenza letterale** di `iommu.passthrough=0` e `intel_iommu=on` nella riga di comando del kernel, anche su CPU AMD. Se mancano si ferma con questo messaggio: *"This game requires iommu.passthrough=0 and intel_iommu=on at boot. Make sure they're on the kernel cmdline."* Su una CPU AMD `intel_iommu=on` non ha alcun effetto reale: serve solo a superare il controllo.

## Come si prepara

**1. Dal firmware** (non si può fare dal sistema operativo): attiva Secure Boot con le chiavi di fabbrica, abilita TPM 2.0 e IOMMU.

**2. Controlla lo stato** (sola lettura):

```bash
ujust eac-check
```

Mostra ogni requisito con il valore letto dal sistema: "ok", "da sistemare" o "non verificabile". Il controllo definitivo lo fa comunque il gioco all'avvio.

**3. Aggiungi gli argomenti kernel**, se mancano:

```bash
ujust eac-enable
```

Elenca cosa verrà aggiunto, chiede conferma e usa `rpm-ostree kargs`. Poi riavvia e ripeti `ujust eac-check`.

**4. Installa il launcher.** Scarica l'AppImage per Linux (Fedora) da [launcher.epicgames.com](https://launcher.epicgames.com) e lancia la ricetta, che la integra con Gear Lever:

```bash
ujust epic-launcher-install
```

Senza argomenti la ricetta cerca da sola un file `EpicGamesLauncher*.appimage` nelle cartelle Download e Scrivania (anche con il nome localizzato, per esempio `~/Scaricati`), in `~/Applications` e nella cartella personale. Se ne trova uno chiede conferma, se ne trova più di uno ti fa scegliere dall'elenco, se non ne trova chiede il percorso (Tab completa i nomi). Si può anche passare il percorso come argomento. Atomik non scarica il launcher al posto tuo. La ricetta mostra prima i requisiti; se non sono tutti soddisfatti chiede conferma (il launcher serve anche per altri giochi Epic). Poi Gear Lever chiede una sua conferma e **sposta** il file in `~/AppImages`, creando la voce nel menu delle applicazioni; la ricetta controlla che il launcher compaia nell'elenco di Gear Lever e, se non c'è, lo segnala.

**5. Avvia il launcher**, accedi e installa Fortnite (nel test circa 32 GB su disco, 29 GB da scaricare secondo il launcher). Secondo Epic, al primo avvio il gioco chiede di installare il servizio anti-cheat, e per farlo serve la password.

## Cosa cambia con `ujust eac-enable`

Gli argomenti sono **facoltativi** e non fanno parte dell'immagine: chi non gioca non li ha.

| Argomento | Effetto |
|---|---|
| `lockdown=integrity` | Il kernel rifiuta i moduli non firmati e alcuni accessi diretti all'hardware, anche a root (per esempio `/dev/mem` e `/dev/port`) |
| `sysctl.kernel.kexec_load_disabled=1` | Disattiva kexec (caricare un altro kernel senza riavviare) |
| `iommu.passthrough=0` | Il traffico DMA dei dispositivi passa dalla traduzione dell'IOMMU |
| `intel_iommu=on` | Su CPU Intel attiva l'IOMMU; su CPU AMD non ha effetto |

Si tolgono con `ujust eac-disable`. Gli argomenti **restano anche se cambi variante**: prima di passare a una variante NVIDIA esegui `ujust eac-disable`, perché con `lockdown=integrity` il driver NVIDIA non firmato potrebbe non caricarsi (è una conseguenza attesa dal funzionamento del lockdown, non l'abbiamo provata).

## Come è installato l'anti-cheat (osservato nel test)

Il launcher installa il servizio come **estensione di sistema** (`systemd-sysext`) chiamata `easyanticheat_eos`:

- il file è `/var/lib/extensions/easyanticheat_eos.raw` (circa 16 MiB), quindi sta in `/var` e **non fa parte dell'immagine di Atomik**, che resta immutabile;
- contiene `easyanticheat_eos.service` e `easyanticheat_eos.socket` in `/usr/lib/systemd/system` e il programma in `/usr/local/bin`;
- il file di unità spiega che il servizio parte tramite il socket quando si avvia un gioco che lo usa e si ferma quando il gioco esce;
- il servizio è un servizio di sistema e il suo file di unità non indica un utente diverso da root: gira quindi con i privilegi di root mentre il gioco è in esecuzione;
- l'estensione dichiara `ID=_any` (compatibile con qualunque versione del sistema) e dopo il riavvio è stata ricaricata automaticamente;
- si vede con `systemd-sysext status`.

L'anti-cheat è software proprietario di Epic. Atomik non lo include e non ne verifica il contenuto.

## Provato su

Una sola macchina, a dicembre 2026:

| | |
|---|---|
| Macchina | mini PC con APU AMD e grafica integrata Radeon 780M |
| Immagine | `atomik-puregaming` del 20 dicembre 2026 (kernel 7.3.9, fc45) |
| Firmware | Secure Boot attivato senza modificare le chiavi del firmware, TPM 2.0, IOMMU attivo |
| Launcher | Epic Games Launcher 0.139.0 (AppImage), avviato direttamente |
| Argomenti kernel | tutti e quattro quelli elencati sopra |

Risultato: il controllo del gioco passa, il gioco si avvia e sono state giocate un paio di partite senza problemi osservati. Non abbiamo misurato le prestazioni.

## Non verificato

- Il comportamento dopo un aggiornamento dell'immagine (`ujust update`) con l'estensione e gli argomenti attivi. Gli argomenti kernel dovrebbero restare, perché `rpm-ostree` li porta nella nuova voce di avvio, ma non l'abbiamo ancora visto.
- La rimozione dell'anti-cheat (cancellare il file in `/var/lib/extensions` e rinfrescare le estensioni): non provata, quindi non documentata qui.
- Hardware diverso: GPU AMD più vecchie o più recenti, grafica Intel, altre CPU, portatili.
- Prestazioni e stabilità su sessioni lunghe.
- La variante Bigscreen: le ricette ci sono, ma né l'installazione del launcher né Fortnite sono stati provati lì, né l'uso con il gamepad dalla sessione TV.
- Le altre varianti.

Se lo provi su un altro hardware, i dati utili sono: modello di CPU e GPU, variante, esito di `ujust eac-check`, e cosa funziona o no.
