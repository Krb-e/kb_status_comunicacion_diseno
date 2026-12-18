// Compila los templates inyectando los assets base64 y escribe la salida en /dist.
// Netlify corre esto en cada push (ver netlify.toml). Node ya viene disponible.
const fs = require('fs');
const path = require('path');
const read = f => fs.readFileSync(path.join(__dirname, f), 'utf8');
const asset = f => read(f).trim();

const FONT = asset('font_bitroad.b64');
const LOGO = asset('logo.b64');
const CRAB = asset('pixel_crab.b64');
const FAV  = asset('favicon.b64');

const repl = s => s
  .split('{{FAVICON}}').join(FAV)
  .split('{{FONT}}').join(FONT)
  .split('{{LOGO}}').join(LOGO)
  .split('{{CRAB}}').join(CRAB);

const out = path.join(__dirname, 'dist');
fs.mkdirSync(out, { recursive: true });

const map = [
  ['index_template.html',      'index.html'],
  ['equipo_template.html',     'equipo.html'],
  ['manual_pdf_template.html', 'manual.html'],
  ['tiendas_template.html',    'tiendas.html'],
];

for (const [src, dst] of map) {
  const s = repl(read(src));
  if (s.includes('{{')) { console.error('ERROR: placeholder sin reemplazar en ' + dst); process.exit(1); }
  fs.writeFileSync(path.join(out, dst), s);
  console.log('build ok:', dst, s.length, 'chars');
}
console.log('Listo. Publicado desde /dist');
