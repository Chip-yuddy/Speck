// Turns the single-file game (src/speck.html) into the app's web bundle (www/).
//   node scripts/build-www.mjs store  -> App Store build: the hidden testing panel is switched off for good
//   node scripts/build-www.mjs test   -> the same game with the testing panel left in (7 taps on the Day pill)
// Every change is checked, so if the game's HTML changes shape the build stops with a clear message.
import { readFileSync, writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const mode = process.argv[2] || 'store';
const stop = msg => { console.error(`build-www: ${msg}`); process.exit(1); };
let html = readFileSync(join(root, 'src', 'speck.html'), 'utf8');

const flag = 'var STORE=false;/*BUILD:STORE*/';
if (!html.includes(flag)) stop("couldn't find the testing-panel switch (var STORE=false;/*BUILD:STORE*/) in src/speck.html");
if (mode === 'store') html = html.replace(flag, 'var STORE=true;');
else if (mode !== 'test') stop(`unknown mode "${mode}" (use store or test)`);

// the app must work offline: nothing may be loaded from the internet
if (/(src|href)\s*=\s*["']https?:\/\//.test(html) || /url\(\s*["']?https?:/.test(html)) stop('the game is loading something from the internet; the app version must be self-contained');
if (!html.includes('function plug(n)')) stop("couldn't find the native app bridge in src/speck.html");

const www = join(root, 'www');
rmSync(www, { recursive: true, force: true });
mkdirSync(www, { recursive: true });
writeFileSync(join(www, 'index.html'), html);
console.log(`build-www: www/index.html written (${mode} build, ${Math.round(html.length / 1024)} KB)`);
