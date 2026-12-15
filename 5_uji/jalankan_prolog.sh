#!/usr/bin/env bash
# Penanggung jawab: Frenaldy Bestabba Hasugian (5025241156)
# Runs one Prolog goal; uses local swipl when installed, otherwise Docker.
cd "$(dirname "$0")/.." || exit 1
if command -v swipl >/dev/null; then swipl -g "$1" -t halt 3_prolog/transit.pl
else docker run --rm -v "$PWD":/fp:ro -w /fp swipl:stable swipl -g "$1" -t halt 3_prolog/transit.pl
fi
