# SPDX-License-Identifier: GPL-3.0-or-later
# Wat bij jouw machines hoort en niet in de code: ~/.config/leesspel.env (of LEESSPEL_ENV), een regel per instelling, NAAM=waarde, zonder aanhalingstekens.
# Wat al in de omgeving staat gaat voor; is het bestand er niet, dan gelden de standaardwaarden.   . gereedschap/instellingen.sh     (js: gereedschap/instellingen.js)
#   PLAYWRIGHT_PAD     de map van Playwright (standaard ~/.cache/leesspel/playwright, en anders `playwright` uit node_modules)
#   VER_PLAYWRIGHT     en waar die staat op een machine uit tmp/ver-machines; $HOME is daar die van die machine
#   STEMMEN_MACHINE    ssh-naam van de machine met de grote kaart, voor `maak.sh --ver`
#   STEMMEN_VER        de werkmap daar, een heel pad (standaard $HOME/leesspel-stemmen)      STEMMEN_NODE   node daar (standaard node)
#   STEMMEN_SLOT       een slotbestand dat je met andere rekentaken op die kaart deelt (standaard een eigen slot in de werkmap)
#   MEET_MACHINE       ssh-naam van een MacBook, voor `--mac`      MEET_MAP   een map daar, onder de thuismap (standaard leesspel-meet)
#   MEET_NODE          de map met `node` daar (hoeft niet)         MEET_PLAYWRIGHT   Playwright daar
_env="${LEESSPEL_ENV:-$HOME/.config/leesspel.env}"
if [ -r "$_env" ]; then
  while IFS='=' read -r _n _w || [ -n "$_n" ]; do
    if [[ "$_n" =~ ^[A-Z][A-Z_]*$ ]] && [ -z "${!_n+x}" ]; then export "$_n=$_w"; fi
  done < "$_env"
fi
unset _env _n _w
