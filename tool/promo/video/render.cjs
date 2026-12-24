// render.cjs <work dir> <from> <to>: writes the frames from..to-1 (60 fps) of
// index.html to <work dir>/frames. The page is a GSAP timeline that is moved to
// the time of each frame, so nothing depends on how fast this computer is.
const fs = require('fs');
const http = require('http');
const path = require('path');
const { chromium } = require('playwright-core');

const FPS = 60;
const [dir, from, to] = [process.argv[2], ...process.argv.slice(3).map(Number)];
const types = { '.html': 'text/html', '.js': 'text/javascript', '.svg': 'image/svg+xml' };

(async () => {
  const server = http
    .createServer((request, response) => {
      const file = path.join(dir, request.url);
      if (!fs.existsSync(file)) return response.writeHead(404).end();
      response.setHeader('content-type', types[path.extname(file)] ?? 'application/octet-stream');
      fs.createReadStream(file).pipe(response);
    })
    .listen(0, '127.0.0.1');
  await new Promise((done) => server.once('listening', done));
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || undefined });
  const page = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
  await page.goto(`http://127.0.0.1:${server.address().port}/index.html`);
  await page.evaluate(() => document.fonts.ready);
  for (let frame = from; frame < to; frame++) {
    await page.evaluate(
      async ([time, fps]) => {
        window.__timelines.main.seek(time, false);
        for (const clip of document.querySelectorAll('.clip')) {
          const start = Number(clip.dataset.start);
          const shown = time >= start && time < start + Number(clip.dataset.duration);
          clip.style.visibility = shown ? 'visible' : 'hidden';
          if (clip.id !== 'screen' || !shown) continue;
          const index = Math.round((time - start) * fps);
          clip.src = `screen/${String(index).padStart(5, '0')}.jpg`;
          await clip.decode();
        }
      },
      [frame / FPS, FPS],
    );
    await page.screenshot({
      path: path.join(dir, 'frames', `frame_${String(frame).padStart(6, '0')}.png`),
    });
  }
  await browser.close();
  server.close();
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
