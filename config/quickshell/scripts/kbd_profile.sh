#!/usr/bin/env bash
# Stampa il nome del profilo LED corrente per la tastiera.
cat "$HOME/.cache/openrgb_profile" 2>/dev/null || echo "Smooth"
