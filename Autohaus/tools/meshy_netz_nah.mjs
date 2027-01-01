// AP171 (V89): je Anfragepunkt der naechste Punkt des Originals mit passender Normale (Hash-Gitter), fuer
// tools/baue_meshy_netz.py. Ohne Pakete. Aufruf: node meshy_netz_nah.mjs <Arbeitsordner>
import fs from 'fs';
const d = process.argv[2] + '/';
const lies = (n) => { const b = fs.readFileSync(d + n); return new Float32Array(b.buffer, b.byteOffset, b.length / 4); };
const hp = lies('hpos.bin'), hn = lies('hnrm.bin'), q = lies('qpos.bin'), qn = lies('qnrm.bin');
const C = 0.006, key = (x, y, z) => ((x + 512) * 1024 + (y + 512)) * 1024 + (z + 512);
const N = hp.length / 3, schl = new Float64Array(N), zahl = new Map(), start = new Map();
for (let i = 0; i < N; i++) {
  schl[i] = key(Math.floor(hp[3 * i] / C), Math.floor(hp[3 * i + 1] / C), Math.floor(hp[3 * i + 2] / C));
  zahl.set(schl[i], (zahl.get(schl[i]) || 0) + 1);
}
let s = 0;
for (const [k, z] of zahl) { start.set(k, s); s += z; }
const fuell = new Map(start), ord = new Uint32Array(N);
for (let i = 0; i < N; i++) { const p = fuell.get(schl[i]); ord[p] = i; fuell.set(schl[i], p + 1); }
const M = q.length / 3, aus = new Uint32Array(M);
let ohne = 0;
for (let j = 0; j < M; j++) {
  const x = q[3 * j], y = q[3 * j + 1], z = q[3 * j + 2];
  const cx = Math.floor(x / C), cy = Math.floor(y / C), cz = Math.floor(z / C);
  let best = Infinity, wer = -1;
  for (const r of [1, 3, 8]) {  // erst die Nachbarzellen, nur bei Bedarf weiter
    for (let a = -r; a <= r; a++) for (let b = -r; b <= r; b++) for (let c = -r; c <= r; c++) {
      const k = key(cx + a, cy + b, cz + c), st = start.get(k);
      if (st === undefined) continue;
      for (let t = st, e = st + zahl.get(k); t < e; t++) {
        const i = ord[t], dx = hp[3 * i] - x, dy = hp[3 * i + 1] - y, dz = hp[3 * i + 2] - z;
        const dot = hn[3 * i] * qn[3 * j] + hn[3 * i + 1] * qn[3 * j + 1] + hn[3 * i + 2] * qn[3 * j + 2];
        if (dot < 0.2) continue;  // Rueckseite oder Innenflaeche
        const ab = (dx * dx + dy * dy + dz * dz) * (1 + 2 * (1 - dot));
        if (ab < best) { best = ab; wer = i; }
      }
    }
    if (wer >= 0) break;
  }
  if (wer < 0) ohne++;
  aus[j] = wer < 0 ? 0 : wer;
}
if (ohne) console.log('ohne Treffer:', ohne, 'von', M);
fs.writeFileSync(d + 'qnah.bin', Buffer.from(aus.buffer));
