// SPDX-License-Identifier: GPL-3.0-or-later
// De instellingen van instellingen.sh, voor node: zet ze in process.env (wat er al staat gaat voor) en zegt waar Playwright is.
'use strict';
const fs = require('fs'), os = require('os'), path = require('path');
try {
  for (const r of fs.readFileSync(process.env.LEESSPEL_ENV || path.join(os.homedir(), '.config/leesspel.env'), 'utf8').split('\n')) {
    const m = r.match(/^([A-Z][A-Z_]*)=(.*)$/);
    if (m && process.env[m[1]] === undefined) process.env[m[1]] = m[2];
  }
} catch { /* geen bestand: de standaardwaarden */ }
exports.PLAYWRIGHT = [process.env.PLAYWRIGHT_PAD, path.join(os.homedir(), '.cache/leesspel/playwright')].find((p) => p && fs.existsSync(p)) || 'playwright';
