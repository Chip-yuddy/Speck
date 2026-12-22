// Turns the single-file game (src/speck.html) into the app's web bundle (www/).
//   node scripts/build-www.mjs store  -> App Store build: the hidden testing panel is switched off for good
//   node scripts/build-www.mjs test   -> the same game with the testing panel left in (7 taps on the Day pill)
// It also fills in the AdMob ad units from ads.config.json and keeps Info.plist's AdMob app ID in step with it.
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

// adverts
const ads = JSON.parse(readFileSync(join(root, 'ads.config.json'), 'utf8'));
const swap = (what, from, to) => { if (!html.includes(from)) stop(`couldn't find ${what} in src/speck.html`); html = html.replace(from, to); };
if (!/^ca-app-pub-\d+~\d+$/.test(ads.admobAppId)) stop('ads.config.json: admobAppId should look like ca-app-pub-1234…~5678…');
for (const k of ['bannerAdUnit', 'rewardedAdUnit']) if (!/^ca-app-pub-\d+\/\d+$/.test(ads[k])) stop(`ads.config.json: ${k} should look like ca-app-pub-1234…/5678…`);
const testAds = mode === 'test' || ads.testAds || ads.admobAppId.includes('3940256099942544');
swap('the banner unit placeholder', "'__ADMOB_BANNER__'", JSON.stringify(ads.bannerAdUnit));
swap('the reward unit placeholder', "'__ADMOB_REWARDED__'", JSON.stringify(ads.rewardedAdUnit));
swap('the test-advert placeholder', "'__ADMOB_TESTING__'", JSON.stringify(testAds ? 'true' : 'false'));

// keep Info.plist's AdMob app ID in step with ads.config.json
const plistPath = join(root, 'ios', 'App', 'App', 'Info.plist');
const plist = readFileSync(plistPath, 'utf8');
const re = /(<key>GADApplicationIdentifier<\/key>\s*<string>)[^<]*(<\/string>)/;
if (!re.test(plist)) stop("couldn't find GADApplicationIdentifier in ios/App/App/Info.plist");
writeFileSync(plistPath, plist.replace(re, `$1${ads.admobAppId}$2`));

const www = join(root, 'www');
rmSync(www, { recursive: true, force: true });
mkdirSync(www, { recursive: true });
writeFileSync(join(www, 'index.html'), html);
console.log(`build-www: www/index.html written (${mode} build, ${Math.round(html.length / 1024)} KB)` + (testAds ? ' — TEST adverts' : ' — live adverts'));
if (mode === 'store' && testAds) console.log('  ! For the App Store release, put Speck\'s own AdMob IDs in ads.config.json and set "testAds": false');
