const { chromium } = require((process.env.HOME + '/.cache/leesspel/playwright'));
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 2360, height: 880 }, deviceScaleFactor: 3 });
  await p.goto('file://' + __dirname + '/richtingen.html');
  await p.waitForTimeout(500);
  for (let i = 1; i <= 6; i++) await p.locator('#r' + i).screenshot({ path: `${__dirname}/r${i}.png` });
  const q = await b.newPage({ viewport: { width: 2360, height: 880 }, deviceScaleFactor: 1 });
  await q.goto('file://' + __dirname + '/richtingen.html'); await q.waitForTimeout(500);
  await q.screenshot({ path: __dirname + '/overzicht.png' });
  await b.close();
})();
