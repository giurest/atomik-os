#!/bin/bash
set -ouex pipefail

## Variante bigscreen (BETA) — base: atomik-puregaming.
## Aggiunge SOLO Plasma Bigscreen, dai repository Fedora 45 (nessun COPR).
## Pacchetti verificati con `dnf install --assumeno plasma-bigscreen` sull'immagine
## puregaming: plasma-bigscreen, plasma-bigscreen-wayland (voce di sessione di login),
## plasma-nano e libcec (supporto software HDMI-CEC). ~6 MiB installati.
##
## Niente --skip-unavailable: se un pacchetto sparisce dai repo la build DEVE
## fallire, non produrre un'immagine senza la sessione TV.
dnf -y install \
    plasma-bigscreen \
    plasma-bigscreen-wayland

## Controlli di sanita': l'immagine non deve uscire senza la sessione TV.
test -x /usr/bin/plasma-bigscreen-wayland
test -f /usr/share/wayland-sessions/plasma-bigscreen-wayland.desktop
test -x /usr/bin/plasma-bigscreen-swap-session

## Pulizia
dnf clean all
