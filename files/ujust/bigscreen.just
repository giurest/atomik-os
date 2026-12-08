# Atomik OS — ricette specifiche Bigscreen (BETA)
# Importato dall'entrypoint-bigscreen.just; il file esiste solo nell'immagine
# atomik-bigscreen, quindi queste ricette non appaiono sulle altre varianti.

# ─────────────────────────────────────────────────────────────────────────────
# Bigscreen — diagnostica
# ─────────────────────────────────────────────────────────────────────────────

# [Bigscreen] Controlla sessione TV, input virtuale e adattatori HDMI-CEC (sola lettura)
bigscreen-check:
    #!/usr/bin/env bash
    set -uo pipefail
    ok()   { echo "  ✓ $*"; }
    warn() { echo "  ! $*"; }

    echo "── Sessione Plasma Bigscreen ──"
    if [[ -x /usr/bin/plasma-bigscreen-wayland && -f /usr/share/wayland-sessions/plasma-bigscreen-wayland.desktop ]]; then
        ok "sessione 'Plasma Bigscreen' installata"
        echo "    Due modi per usarla:"
        echo "    1) al login, scegli la sessione 'Plasma Bigscreen'"
        echo "    2) da una sessione Plasma aperta: plasma-bigscreen-swap-session"
        echo "       (lanciato di nuovo, torna al desktop normale)"
    else
        warn "sessione Plasma Bigscreen NON trovata: l'immagine non è quella bigscreen?"
    fi

    echo ""
    echo "── Input virtuale (/dev/uinput) ──"
    if [[ -e /dev/uinput ]]; then
        if [[ -w /dev/uinput ]]; then
            ok "/dev/uinput presente e scrivibile dall'utente corrente"
        else
            warn "/dev/uinput presente ma non scrivibile da questa sessione"
        fi
    else
        warn "/dev/uinput assente: il gestore di input di Bigscreen potrebbe non funzionare"
    fi

    echo ""
    echo "── HDMI-CEC (telecomando della TV) ──"
    FOUND=0
    if compgen -G "/dev/cec*" >/dev/null; then
        ok "dispositivo CEC del kernel: $(ls /dev/cec* | tr '\n' ' ')"
        FOUND=1
    fi
    for V in /sys/bus/usb/devices/*/idVendor; do
        [[ -r "$V" ]] || continue
        if [[ "$(cat "$V")" == "2548" ]]; then
            ok "adattatore USB Pulse-Eight rilevato (vendor 2548)"
            FOUND=1
            break
        fi
    done
    if command -v cec-client >/dev/null 2>&1; then
        echo "    cec-client -l:"
        timeout 15 cec-client -l 2>&1 | sed 's/^/      /' || true
    else
        warn "cec-client non trovato: non posso elencare gli adattatori libcec"
    fi
    if [[ "$FOUND" -eq 0 ]]; then
        warn "nessun adattatore CEC rilevato"
        echo "    Senza CEC il telecomando della TV non controlla Bigscreen."
        echo "    Restano utilizzabili gamepad, tastiera/mouse e KDE Connect (telefono)."
        echo "    Molte GPU per PC non espongono il CEC sull'HDMI: di solito serve un"
        echo "    adattatore USB dedicato. Verificalo sul tuo hardware."
    fi
