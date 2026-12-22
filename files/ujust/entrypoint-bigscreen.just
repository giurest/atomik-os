# ═══════════════════════════════════════════════════════════════════════════════
#  Atomik OS — entrypoint bigscreen (BETA)
#  Copiato come /usr/share/atomik/justfile nell'immagine bigscreen.
#  Compone i moduli desktop + gaming + eac (ereditati) + bigscreen.
# ═══════════════════════════════════════════════════════════════════════════════

import 'common.just'
import 'environment.just'
import 'desktop-tools.just'
import 'ollama.just'
import 'gaming.just'
import 'eac.just'
import 'bigscreen.just'

# Mostra l'elenco delle ricette disponibili
_default:
    @just --list --unsorted --justfile {{justfile()}}
