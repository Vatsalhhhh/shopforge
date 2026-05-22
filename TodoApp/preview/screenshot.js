const { chromium } = require('/opt/node22/lib/node_modules/playwright');
const path = require('path');

(async () => {
  const browser = await chromium.launch();
  const screens = [
    { file: 'home.html',  out: 'screen_home.png'  },
    { file: 'add.html',   out: 'screen_add.png'   },
    { file: 'stats.html', out: 'screen_stats.png' },
  ];

  for (const s of screens) {
    const page = await browser.newPage();
    await page.setViewportSize({ width: 390, height: 844 });
    await page.goto('file://' + path.join(__dirname, s.file));
    await page.waitForTimeout(300);
    await page.screenshot({ path: path.join(__dirname, s.out), fullPage: false });
    console.log('saved', s.out);
    await page.close();
  }

  await browser.close();
})();
