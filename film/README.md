# The film

One minute, no sound: "How small can a ripple be?" It shows the mass gap problem to someone who does no math. It is on the front page, and its page is `content/gallery/how-small-can-a-ripple-be.md`.

It is a cartoon. The height of a ripple stands for its energy. Nothing in it is simulated, and the height of the gap was picked to look clear.

| File | What it does |
|---|---|
| `film.js` | Every scene, drawn with three.js. The words and their times are in `WORDS` near the top |
| `film.html` | Shows it in a browser |
| `render.mjs` | Saves it as a video |

## Change it

```
npm ci                          # in the main folder, then again in film/
node render.mjs 3 12.5 40       # stills at these seconds, in out/
node render.mjs                 # the whole film, in a few minutes. Needs ffmpeg
```

Then copy `out/small.mp4` and `out/film.jpg` over the ones in `content/videos/` and `content/images/`, and change the words on its page to match.

Keep it honest. The gap is believed, not proven, and the film must say so. If the gap is ever proved, or shown to be missing, the last three scenes are wrong.

three.js is under the MIT license and the Geist font under the SIL Open Font License. Neither is copied into this repo.
