# Atomik OS — Easy Anti-Cheat Linux v2 e Epic Games Launcher (beta)
# Caricato solo su puregaming / puregaming-nvidia (via entrypoint-puregaming.just).
# La logica sta in /usr/bin/atomik-eac. Dettagli e limiti: docs/fortnite.md

# ─────────────────────────────────────────────────────────────────────────────
# Fortnite (beta) — requisiti dell'anti-cheat
# ─────────────────────────────────────────────────────────────────────────────

# [Gaming] Controlla i requisiti di Easy Anti-Cheat Linux v2 per Fortnite (sola lettura)
eac-check:
    #!/usr/bin/env bash
    /usr/bin/atomik-eac check || true

# [Gaming] Aggiunge gli argomenti kernel richiesti da Easy Anti-Cheat v2 (facoltativo, chiede conferma)
eac-enable:
    #!/usr/bin/env bash
    exec /usr/bin/atomik-eac enable

# [Gaming] Toglie gli argomenti kernel aggiunti da eac-enable (chiede conferma)
eac-disable:
    #!/usr/bin/env bash
    exec /usr/bin/atomik-eac disable

# ─────────────────────────────────────────────────────────────────────────────
# Epic Games Launcher
# ─────────────────────────────────────────────────────────────────────────────

# [Gaming] Installa l'Epic Games Launcher da un'AppImage già scaricata (la cerca da sola; integrazione con Gear Lever)
epic-launcher-install APPIMAGE="":
    #!/usr/bin/env bash
    set -euo pipefail
    APPIMAGE={{quote(APPIMAGE)}}
    if [ -z "$APPIMAGE" ]; then
        # Nessun argomento: cerca l'AppImage nelle cartelle dove di solito finisce.
        shopt -s nullglob nocaseglob
        declare -A SEEN=()
        FOUND=()
        DIRS=()
        for KIND in DOWNLOAD DESKTOP; do
            if command -v xdg-user-dir >/dev/null 2>&1; then DIRS+=("$(xdg-user-dir "$KIND")"); fi
        done
        DIRS+=("$HOME/Downloads" "$HOME/Scaricati" "$HOME/Desktop" "$HOME/Scrivania" "$HOME/Applications" "$HOME")
        for D in "${DIRS[@]}"; do
            [ -d "$D" ] || continue
            for F in "$D"/*epic*launcher*.appimage; do
                [ -f "$F" ] || continue
                R="$(realpath "$F")"
                if [ -z "${SEEN[$R]:-}" ]; then SEEN[$R]=1; FOUND+=("$R"); fi
            done
        done
        shopt -u nocaseglob
        case "${#FOUND[@]}" in
            0)
                echo "Non ho trovato l'AppImage del launcher nelle cartelle solite."
                echo "Scaricala per Linux (Fedora) da https://launcher.epicgames.com"
                echo "(Atomik non scarica il launcher al posto tuo)."
                echo ""
                read -e -r -p "Percorso del file (Tab completa, invio per annullare): " APPIMAGE || APPIMAGE=""
                APPIMAGE="${APPIMAGE/#\~/$HOME}"
                if [ -z "$APPIMAGE" ]; then echo "Annullato."; exit 1; fi
                ;;
            1)
                echo "Trovato: ${FOUND[0]}"
                read -r -p "Usare questo file? [S/n] " ANS || { echo ""; echo "Annullato."; exit 0; }
                case "$ANS" in
                    ""|s|S|si|SI|sì|y|Y) APPIMAGE="${FOUND[0]}" ;;
                    *) echo "Annullato."; exit 0 ;;
                esac
                ;;
            *)
                echo "Ho trovato più file:"
                I=1
                for F in "${FOUND[@]}"; do echo "  $I) $F"; I=$((I + 1)); done
                read -r -p "Quale usare? (numero, invio per annullare) " ANS || ANS=""
                if [[ "$ANS" =~ ^[0-9]+$ ]] && [ "$ANS" -ge 1 ] && [ "$ANS" -le "${#FOUND[@]}" ]; then
                    APPIMAGE="${FOUND[$((ANS - 1))]}"
                else
                    echo "Annullato."
                    exit 0
                fi
                ;;
        esac
    fi
    if [ ! -f "$APPIMAGE" ]; then
        echo "✗ File non trovato: $APPIMAGE"
        exit 1
    fi
    FILE="$(realpath "$APPIMAGE")"
    case "${FILE,,}" in
        *.appimage) ;;
        *)
            echo "✗ Il file non ha estensione .AppImage: $FILE"
            exit 1
            ;;
    esac
    case "$FILE" in
        "$HOME"/*) ;;
        *)
            echo "✗ Sposta il file sotto la tua cartella personale (Gear Lever non legge altrove): $FILE"
            exit 1
            ;;
    esac
    if ! flatpak info it.mijorus.gearlever >/dev/null 2>&1; then
        echo "✗ Gear Lever non è installato (di solito è tra le app Flatpak di base)."
        exit 1
    fi

    echo "→ Controllo dei requisiti per Fortnite..."
    echo ""
    PROCEED=1
    if ! /usr/bin/atomik-eac check; then PROCEED=0; fi
    if /usr/bin/atomik-eac is-nvidia; then PROCEED=0; fi
    echo ""
    if [ "$PROCEED" -eq 0 ]; then
        echo "Non tutti i requisiti per Fortnite sono soddisfatti (il launcher funziona"
        echo "comunque per altri giochi Epic)."
        read -rp "Installare comunque il launcher? [y/N] " ANS || ANS=""
        case "$ANS" in
            y|Y|s|S|si|SI|sì) ;;
            *) echo "Annullato."; exit 0 ;;
        esac
    fi

    chmod +x "$FILE"
    echo "→ Integrazione con Gear Lever (ti chiederà una conferma)..."
    flatpak run it.mijorus.gearlever --integrate "$FILE" || true
    echo ""
    INSTALLED="$(flatpak run it.mijorus.gearlever --list-installed 2>/dev/null || true)"
    if grep -qi 'epic games launcher' <<< "$INSTALLED"; then
        echo "✓ Epic Games Launcher integrato: lo trovi nel menu delle applicazioni e in Gear Lever."
        echo "  Gear Lever sposta il file in ~/AppImages: la copia scaricata non c'è più."
        echo "  Per Fortnite: ujust eac-check, poi ujust eac-enable se manca qualcosa."
    else
        echo "✗ Il launcher non risulta tra le app di Gear Lever: l'integrazione non è riuscita"
        echo "  (o l'hai annullata). Il file è ancora dove l'avevi messo: $FILE"
        exit 1
    fi
