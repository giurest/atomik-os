# ═══════════════════════════════════════════════════════════════════════════════
#  Atomik OS — entrypoint puregaming
#  Copiato come /usr/share/atomik/justfile nelle immagini puregaming e
#  puregaming-nvidia. Compone i moduli desktop + gaming + eac (Fortnite, beta).
# ═══════════════════════════════════════════════════════════════════════════════

import 'common.just'
import 'environment.just'
import 'desktop-tools.just'
import 'ollama.just'
import 'gaming.just'
import 'eac.just'

# Mostra l'elenco delle ricette disponibili
_default:
    @just --list --unsorted --justfile {{justfile()}}
