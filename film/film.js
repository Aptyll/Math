// The film "How small can a ripple be?". draw(t) paints the picture at t seconds, the same way every time,
// so render.mjs can save it frame by frame. Opened in a browser, it simply plays.
// It is a cartoon. The height of a ripple stands for its energy. No physics is simulated here.
import * as THREE from 'three';

export const LENGTH = 61;
const SIZE = 1080;
const BRIGHT = '#f2f3f5', SOFT = '#b4bac4', GLOW = '#5b6068', BG = '#111214';

// ---------- Timing ----------
const clamp = x => Math.min(1, Math.max(0, x));
const ease = x => { x = clamp(x); return x * x * x * (x * (6 * x - 15) + 10); };
const mix = (a, b, x) => a + (b - a) * x;
const ramp = (t, a, b) => ease((t - a) / (b - a));
const during = (t, a, b, fade = .5) => ramp(t, a, a + fade) * (1 - ramp(t, b - fade, b));

// The words: from, to, lines. Few and large, so they can be read on a phone.
const WORDS = [
  [-1, 4.6, 'How small can', 'a ripple be?'],
  [5.0, 8.9, 'A ripple of light can be', 'as faint as you like.'],
  [9.2, 13.0, 'There is no', 'smallest one.'],
  [13.5, 16.5, 'Now look inside', 'an atom.'],
  [16.8, 20.3, 'A strong force', 'holds its middle together.'],
  [20.9, 24.7, 'Its ripples seem to', 'follow another rule.'],
  [25.0, 28.6, 'There seems to be', 'a smallest one.'],
  [28.9, 32.1, 'Try to go smaller,', 'and there is no ripple.'],
  [32.4, 35.8, 'Physicists call this', 'the mass gap.'],
  [36.3, 40.3, 'Computers see it too,', 'on a grid of squares.'],
  [40.6, 44.6, 'Use smaller squares,', 'and it is still there.'],
  [45.0, 48.6, 'But the real question', 'has no squares at all.'],
  [48.9, 52.9, 'Does the gap stay,', 'or shrink to nothing?'],
  [53.2, 56.4, 'Experts think it stays.', 'Nobody has proved it.'],
];
// The small line under the picture: what are we looking at?
const TAGS = [[5.0, 13.0, 'Light'], [20.9, 35.8, 'The force inside atoms'], [36.3, 44.6, 'The same force, on a computer'], [45.0, 56.4, 'The same force, in smooth space']];

// ---------- The ripple ----------
const GAP = 1.15; // height of the smallest ripple. A choice for the picture, not a measured number
const TALL = 2.4; // height of a big ripple
const WIDE = 10, DEEP = 9;
const doubt = t => Math.exp(-Math.pow((t - 50.9) / .95, 4)); // the gap sinks, then comes back
const gapAt = t => GAP * (1 - .93 * doubt(t));
function height(t) {
  if (t < 17) return TALL * Math.pow(.012, clamp((t - 5.6) / 6.4)); // light: down and down, smoothly
  if (t < 28.9) { // glue: down to the gap, then two tries that get no lower
    const push = 1 + .16 * during(t, 25.2, 26.0, .4) + .16 * during(t, 26.5, 27.3, .4);
    return mix(TALL, GAP, ramp(t, 22.2, 25.0)) * push;
  }
  if (t < 34) return GAP * (1 - ramp(t, 29.3, 29.75) + ramp(t, 31.6, 32.2)); // smallest, or nothing
  return gapAt(t);
}

// ---------- The slab of space ----------
// One set of rules for the smooth sheet and for the blocks, so that they line up.
const rules = `
  uniform float time, high, cell, from, to; uniform vec2 slab;
  // A wave from 0 to 1. A block takes the highest point it covers, so its top is as high as the ripple.
  float wave(float x, float z){
    float p = 1.85 * x + .32 * sin(z * .55) - 2.1 * time;
    p = abs(mod(p + 3.14159265, 6.2831853) - 3.14159265);
    p = max(0., p - .925 * cell);
    return .5 + .5 * cos(p);
  }`;
const shade = `
  uniform vec3 bg; uniform float dim;
  float noise(vec2 p){ return fract(52.9829189 * fract(dot(p, vec2(.06711056, .00583715)))); }
  vec3 finish(vec3 c, float z, float y, float x){
    float away = smoothstep(0., 1., -z / slab.y);
    c = mix(c, bg, away);
    c = mix(c, bg, smoothstep(slab.x * .5 - 1.6, slab.x * .5 - .05, abs(x))); // sides melt away, so every crest you see has full height;
    c = mix(c, bg, smoothstep(0., -1.5, y));
    return mix(bg, c, dim) + (noise(gl_FragCoord.xy) - .5) / 200.;
  }
  const vec3 low = vec3(.125, .133, .149), mid = vec3(.357, .376, .408), top = vec3(.706, .729, .769), bright = vec3(.949, .953, .961);`;
const shared = { time: { value: 0 }, high: { value: 0 }, dim: { value: 1 }, bg: { value: new THREE.Color().setStyle(BG, THREE.LinearSRGBColorSpace) }, slab: { value: new THREE.Vector2(WIDE, DEEP) } };
const own = cell => ({ ...shared, cell: { value: cell }, from: { value: -99 }, to: { value: 99 } });

const smooth = new THREE.ShaderMaterial({
  uniforms: own(0), side: THREE.DoubleSide,
  vertexShader: `${rules}
    varying vec3 at; varying vec3 up; varying float front, below;
    void main(){
      at = position; front = uv.y < -.5 ? 1. : 0.; // the front wall is marked with uv.y = -1
      float h = high * wave(at.x, at.z), d = .02;
      up = vec3(-(high * wave(at.x + d, at.z) - high * wave(at.x - d, at.z)) / (2. * d), 1., -(high * wave(at.x, at.z + d) - high * wave(at.x, at.z - d)) / (2. * d));
      below = position.y; at.y = h + position.y * (h + 1.6);
      gl_Position = projectionMatrix * modelViewMatrix * vec4(at, 1.);
    }`,
  fragmentShader: `${rules}${shade}
    varying vec3 at; varying vec3 up; varying float front, below;
    void main(){
      if (at.x < from || at.x > to) discard;
      vec3 n = normalize(up); float lift = at.y / 2.1;
      vec3 c;
      if (front > .5) {
        float down = (high * wave(at.x, 0.) - at.y) * n.y;
        c = mix(low * 1.25, low * .8, clamp(-below * 1.5, 0., 1.));
        c = mix(bright, c, smoothstep(.035, .055, down));
      } else {
        float sun = max(0., dot(n, normalize(vec3(-.65, .62, .3))));
        float shine = pow(max(0., dot(n, normalize(vec3(-.35, .9, .55)))), 24.);
        c = mix(low, mid, clamp(sun * 1.5 - .5 + lift * .45, 0., 1.)) + top * shine * .22 * smoothstep(0., .25, high);
      }
      gl_FragColor = vec4(finish(c, at.z, at.y, at.x), 1.);
    }`,
});
const blocky = cell => new THREE.ShaderMaterial({
  uniforms: own(cell),
  vertexShader: `${rules}
    attribute vec2 spot; varying vec3 at; varying vec3 side; varying float tall, across;
    void main(){
      float on = step(from, spot.x) * step(spot.x, to);
      tall = high * wave(spot.x, spot.y); side = normal; across = position.x;
      at = vec3(spot.x + position.x * cell * .93, mix(-1.6, tall, position.y + .5), spot.y + position.z * cell * .93);
      gl_Position = on * projectionMatrix * modelViewMatrix * vec4(at, 1.);
    }`,
  fragmentShader: `${rules}${shade}
    varying vec3 at; varying vec3 side; varying float tall, across;
    void main(){
      float lift = tall / 2.1; vec3 c;
      if (side.y > .5) c = mix(low * 1.5, mid * 1.15, clamp(lift * 1.9, 0., 1.));
      else if (side.z > .5) {
        c = mix(low * 1.35, low * .8, clamp((tall - at.y) / 1.6, 0., 1.));
        if (at.z > -cell) c = mix(bright, c, smoothstep(.035, .055, tall - at.y));
      } else c = low * .75;
      gl_FragColor = vec4(finish(c, at.z, at.y, at.x), 1.);
    }`,
});

const space = new THREE.Scene();
space.background = new THREE.Color(BG);
{ // a sheet, and a wall that hangs from its front edge
  const nx = 400, nz = 120, pos = [], uv = [], index = [];
  for (let j = 0; j <= nz; j++) for (let i = 0; i <= nx; i++) { pos.push((i / nx - .5) * WIDE, 0, -DEEP * j / nz); uv.push(0, 0); }
  for (let j = 0; j < nz; j++) for (let i = 0; i < nx; i++) { const a = j * (nx + 1) + i, b = a + nx + 1; index.push(a, a + 1, b, b, a + 1, b + 1); }
  const wall = pos.length / 3, ny = 24;
  for (let j = 0; j <= ny; j++) for (let i = 0; i <= nx; i++) { pos.push((i / nx - .5) * WIDE, -j / ny, 0); uv.push(0, -1); }
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) { const a = wall + j * (nx + 1) + i, b = a + nx + 1; index.push(a, b, a + 1, b, b + 1, a + 1); }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  g.setIndex(index);
  const m = new THREE.Mesh(g, smooth); m.frustumCulled = false; space.add(m);
}
const COARSE = 16; // blocks across the slab. Then 32, 64, and smooth
const grids = [1, 2, 4].map(k => {
  const n = COARSE * k, cell = WIDE / n, deep = Math.round(DEEP / cell), spots = new Float32Array(n * deep * 2);
  for (let i = 0, p = 0; i < n; i++) for (let j = 0; j < deep; j++) { spots[p++] = (i + .5) * cell - WIDE / 2; spots[p++] = -(j + .5) * cell; }
  const g = new THREE.InstancedBufferGeometry().copy(new THREE.BoxGeometry(1, 1, 1));
  g.instanceCount = n * deep;
  g.setAttribute('spot', new THREE.InstancedBufferAttribute(spots, 2));
  const m = new THREE.Mesh(g, blocky(cell)); m.frustumCulled = false; space.add(m);
  return m;
});
// Each change sweeps across from the left, one coarse column at a time, so blocks never get cut.
const looks = [[null, grids[0]], [36.0, grids[0]], [40.5, grids[1]], [42.7, grids[2]], [45.0, null]];
const sweep = (t, at) => -WIDE / 2 + Math.round(COARSE * ramp(t, at, at + 1.7)) * WIDE / COARSE;
function setLooks(t) {
  const edges = [36.0, 40.5, 42.7, 45.0].map(a => sweep(t, a)); // smooth | 16 | 32 | 64 | smooth
  const show = (u, from, to) => { u.from.value = from; u.to.value = to; };
  grids.forEach((g, i) => { show(g.material.uniforms, edges[i + 1], edges[i]); g.visible = edges[i] > edges[i + 1]; });
  if (t < 45) show(smooth.uniforms, edges[0], 99); else show(smooth.uniforms, -99, edges[3]);
}

const eye = new THREE.PerspectiveCamera(30, 1, .1, 100);
function look(t) {
  const a = .1 * Math.sin(t * .16 + .4), far = 23.4;
  const up = .46 + .02 * Math.sin(t * .13);
  eye.position.set(far * Math.sin(a) * Math.cos(up), far * Math.sin(up), far * Math.cos(a) * Math.cos(up));
  eye.lookAt(0, 1.75, -1);
}

// ---------- The atom ----------
const atom = new THREE.Scene(), lens = new THREE.PerspectiveCamera(30, 1, .05, 100);
atom.background = new THREE.Color(BG);
atom.fog = new THREE.Fog(BG, 1, 40);
const key = new THREE.DirectionalLight('#ffffff', 2.6); key.position.set(-3, 5, 5);
atom.add(key, new THREE.AmbientLight('#ffffff', .55));
const balls = [], strings = [], orbits = [];
{
  const spots = [[0, 0, 0]], n = 12;
  for (let i = 0; i < n; i++) { const y = 1 - 2 * (i + .5) / n, r = Math.sqrt(1 - y * y), a = i * 2.39996; spots.push([r * Math.cos(a), y, r * Math.sin(a)]); }
  const g = new THREE.SphereGeometry(.3, 48, 32);
  spots.forEach(([x, y, z], i) => {
    const m = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ color: i % 2 ? '#8b919b' : '#5b6068', roughness: .5 }));
    m.home = new THREE.Vector3(x, y, z).multiplyScalar(.72); balls.push(m); atom.add(m);
  });
  const glow = new THREE.MeshBasicMaterial({ color: BRIGHT, transparent: true });
  for (let i = 0; i < balls.length; i++) for (let j = i + 1; j < balls.length; j++) if (balls[i].home.distanceTo(balls[j].home) < .85) {
    const m = new THREE.Mesh(new THREE.BufferGeometry(), glow); m.ends = [i, j]; strings.push(m); atom.add(m);
  }
  for (let k = 0; k < 3; k++) {
    const ring = new THREE.Group(), line = new THREE.Mesh(new THREE.TorusGeometry(4.3, .016, 8, 240), new THREE.MeshBasicMaterial({ color: GLOW, transparent: true, fog: false }));
    const dot = new THREE.Mesh(new THREE.SphereGeometry(.13, 24, 16), new THREE.MeshBasicMaterial({ color: BRIGHT, transparent: true, fog: false }));
    ring.add(line, dot); ring.rotation.set(1.22, k * Math.PI / 3 * 1.02 + .5, 0, 'ZYX'); ring.rotation.z = k * Math.PI / 3; ring.dot = dot; ring.line = line; orbits.push(ring); atom.add(ring);
  }
}
function setAtom(t) {
  const s = t - 13, near = ramp(t, 14.6, 18.2), wide = ramp(t, 16.6, 18.6);
  balls.forEach((b, i) => {
    const j = .02 * near;
    b.position.copy(b.home).multiplyScalar(1 + .55 * wide).add(new THREE.Vector3(Math.sin(s * 5 + i * 2), Math.sin(s * 6 + i * 3), Math.sin(s * 4.4 + i * 5)).multiplyScalar(j));
  });
  strings.forEach((m, k) => {
    m.visible = wide > .02; if (!m.visible) return;
    const [a, b] = m.ends.map(i => balls[i].position), along = b.clone().sub(a), side = new THREE.Vector3(along.y, -along.x, .3).normalize(), other = side.clone().cross(along).normalize();
    const pts = Array.from({ length: 15 }, (_, i) => {
      const u = i / 14, w = Math.sin(Math.PI * u) * .075;
      return a.clone().addScaledVector(along, u).addScaledVector(side, w * Math.sin(u * 13 - s * 7 + k)).addScaledVector(other, w * Math.cos(u * 11 + s * 6 + k * 2));
    });
    m.geometry.dispose();
    m.geometry = new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 42, .014, 6);
    m.material.opacity = wide * .95;
  });
  orbits.forEach((o, k) => {
    const a = s * 1.5 + k * 2.1;
    o.dot.position.set(4.3 * Math.cos(a), 4.3 * Math.sin(a), 0);
    o.line.material.opacity = o.dot.material.opacity = 1 - ramp(t, 14.7, 15.9);
  });
  const far = 24 * Math.pow(8.4 / 24, near), a = s * .16;
  atom.fog.near = far - 1; atom.fog.far = far + 3.2 + 30 * (1 - near);
  lens.position.set(far * Math.sin(a), far * .12, far * Math.cos(a));
  lens.lookAt(0, far * .06, 0); // keeps it below the words
}

// ---------- Painting ----------
const gl = new THREE.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
gl.setSize(SIZE, SIZE, false);
const canvas = document.getElementById('film'), pen = canvas.getContext('2d');
const spot = (x, y, z = 0) => { const p = new THREE.Vector3(x, y, z).project(eye); return [(p.x + 1) / 2 * SIZE, (1 - p.y) / 2 * SIZE]; };
const font = (weight, size) => { pen.font = `${weight} ${size}px Geist`; pen.letterSpacing = `${-size * .02}px`; };
function say(text, x, y, color, alpha, align = 'center') {
  pen.globalAlpha = alpha; pen.fillStyle = color; pen.textAlign = align; pen.fillText(text, x, y); pen.globalAlpha = 1;
}
function stroke(points, color, width, alpha, dash = []) {
  pen.globalAlpha = alpha; pen.strokeStyle = color; pen.lineWidth = width; pen.setLineDash(dash); pen.lineCap = 'round';
  pen.beginPath(); points.forEach(([x, y], i) => i ? pen.lineTo(x, y) : pen.moveTo(x, y)); pen.stroke();
  pen.setLineDash([]); pen.globalAlpha = 1;
}

export function draw(t) {
  t = Math.min(Math.max(t, 0), LENGTH);
  const inAtom = t > 13.1 && t < 20.6;
  const end = ramp(t, 56.4, 57.4);
  shared.time.value = t; shared.high.value = Math.max(0, height(t));
  shared.dim.value = t < 13.1 ? 1 - ramp(t, 12.6, 13.1) : t < 36 ? ramp(t, 20.6, 21.3) : 1 - .55 * end;
  if (inAtom) { setAtom(t); gl.render(atom, lens); } else { setLooks(t); look(t); eye.updateMatrixWorld(); gl.render(space, eye); }
  pen.drawImage(gl.domElement, 0, 0);
  if (inAtom) {
    pen.globalAlpha = 1 - during(t, 13.1, 20.6, .6); pen.fillStyle = BG; pen.fillRect(0, 0, SIZE, SIZE); pen.globalAlpha = 1;
  } else {
    // A level that rests on top of the ripple. For the glue it stops at the gap.
    const h = height(t), left = -WIDE / 2 - .1, right = WIDE / 2 + .1;
    const light = during(t, 5.2, 12.9), glue = ramp(t, 21.6, 22.4) * (1 - end);
    if (light) stroke([spot(left, h), spot(right, h)], SOFT, 3, light * .9);
    if (glue) {
      const locked = ramp(t, 24.8, 25.3), y = locked ? mix(h, gapAt(t), locked) : h, sure = t < 48.6 ? 0 : during(t, 48.6, 99);
      stroke([spot(left, y), spot(right, y)], locked ? BRIGHT : SOFT, mix(3, 4, locked), glue, sure ? [16, 14] : []);
      // An arrow from the floor to the level, at the left end.
      const named = ramp(t, 32.4, 33.1) * glue, x = -WIDE / 2 + .35, [ax, ay] = spot(x, 0), [bx, by] = spot(x, y), tip = Math.min(13, Math.abs(ay - by) / 2.5);
      if (named && ay - by > 6) {
        stroke([[ax, ay - 4], [bx, by + 6]], BRIGHT, 4, named);
        stroke([[bx - tip, by + 6 + tip], [bx, by + 6], [bx + tip, by + 6 + tip]], BRIGHT, 4, named);
        stroke([[ax - tip, ay - 4 - tip], [ax, ay - 4], [ax + tip, ay - 4 - tip]], BRIGHT, 4, named);
      }
      if (named) {
        font(500, 40);
        const [lx, ly] = spot(left, y);
        say(sure ? 'the gap?' : 'the gap', lx + 6, ly - 22, BRIGHT, named, 'left');
      }
    }
  }
  for (const [a, b, ...lines] of WORDS) {
    const on = during(t, a, b, .45);
    if (!on) continue;
    font(500, 80);
    lines.forEach((l, i) => say(l, SIZE / 2, 150 + i * 94 + 16 * (1 - ramp(t, a, a + .6)), BRIGHT, on));
  }
  font(400, 40);
  for (const [a, b, text] of TAGS) say(text, SIZE / 2, 1010, SOFT, during(t, a, b));
  if (end) {
    font(500, 88);
    say('The Yang-Mills', SIZE / 2, 170, BRIGHT, end); say('mass gap', SIZE / 2, 270, BRIGHT, end);
    const two = ramp(t, 57.3, 58.1), three = ramp(t, 58.0, 58.8);
    font(500, 52); say('Believed. Not proven.', SIZE / 2, 372, SOFT, two);
    font(400, 38); say('A cartoon, not data', SIZE / 2, 950, SOFT, three); say('aptyll.github.io/Math', SIZE / 2, 1006, BRIGHT, three);
  }
}

await Promise.all([document.fonts.load('400 40px Geist'), document.fonts.load('500 40px Geist')]);
window.film = { draw, LENGTH };
if (!location.hash) {
  const start = performance.now();
  const play = now => { draw(((now - start) / 1000) % LENGTH); requestAnimationFrame(play); };
  requestAnimationFrame(play);
}
