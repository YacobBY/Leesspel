#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Bouwt al het geluid opnieuw uit de bron en meet het na. Alleen een paar geluiden: maak.py <namen>; alleen een paar figuren: taal.py <namen>
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
python3 maak.py && python3 keur.py && python3 taal.py && python3 taalkeur.py
