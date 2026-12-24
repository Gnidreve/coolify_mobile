# README video

Renders the 24 second loop at the top of the README. The app in it is the real one, filmed against a
made-up Coolify, so after a change to the design one command brings the video up to date:

```bash
bash tool/promo/video/make.sh            # films the app, then renders
bash tool/promo/video/make.sh --no-film  # only the texts or the animation changed
```

It replaces `.github/assets/coolify-mobile.webp` and leaves an MP4 and a poster in
`build/promo/video/out/`. Look at the result before you commit it. Every new version adds about 6 MB
to the Git history for good, so commit it only when the video is really out of date.

Needs Flutter, ffmpeg with libwebp and libx264, Node.js, python3 with NumPy and Pillow, and Chromium:
run `npx playwright-core install chromium` in this folder, or set `CHROMIUM` to a browser you have.

| File | What it decides |
|---|---|
| `../demo_coolify.dart` | the made-up projects, servers and logs |
| `../record.dart` | what is tapped in the app, one clip per scene |
| `build-screen.sh` | which part of each clip is used, and how fast |
| `index.html` | texts, layout and animation (GSAP timeline) |
| `render.cjs`, `encode.sh` | frames, then WebP, MP4 and poster |

The times in `build-screen.sh` and `index.html` belong to the clips. When a scene in `record.dart`
gets longer or shorter, or a tap moves, both have to follow.

Only made-up data may appear in the video. It must not promise what a released Coolify or this app
cannot do.
