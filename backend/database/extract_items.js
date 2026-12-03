// One-time helper: parse the Flutter datasource (the OLD single source of
// truth for products) and emit database/seed_items.json. We keep the output
// checked in so seeding never depends on the Flutter project being present.
//
// Usage: node database/extract_items.js [path-to-local_inventory_datasource.dart]

const fs = require('fs');
const path = require('path');

const defaultDart = path.resolve(
  __dirname,
  '../../frontend/lib/data/datasources/local_inventory_datasource.dart'
);

const dartPath = process.argv[2] || defaultDart;
const out = path.resolve(__dirname, 'seed_items.json');

const src = fs.readFileSync(dartPath, 'utf8');

// Grab each Item( ... ) block.
const blocks = src.match(/Item\(([\s\S]*?)\),\s*\n\s*(?:Item\(|\];)/g) || [];

// Simpler: split on "Item(" and take up to the matching close heuristically.
const items = [];
const re = /Item\(\s*([\s\S]*?)\n\s*\)/g;
let m;
while ((m = re.exec(src)) !== null) {
  const body = m[1];
  const field = (name) => {
    // string field: name: 'value' or "value", allowing escaped quotes
    const rx = new RegExp(
      `${name}\\s*:\\s*(?:'((?:[^'\\\\]|\\\\.)*)'|"((?:[^"\\\\]|\\\\.)*)")`,
      'm'
    );
    const r = rx.exec(body);
    if (!r) return undefined;
    const raw = r[1] !== undefined ? r[1] : r[2];
    return raw.replace(/\\'/g, "'").replace(/\\"/g, '"').replace(/\\n/g, '\n');
  };
  const num = (name) => {
    const r = new RegExp(`${name}\\s*:\\s*(\\d+)`, 'm').exec(body);
    return r ? parseInt(r[1], 10) : undefined;
  };
  const nullable = (name) => {
    const r = new RegExp(`${name}\\s*:\\s*(null|'[^']*'|"[^"]*")`, 'm').exec(body);
    if (!r) return null;
    if (r[1] === 'null') return null;
    return r[1].slice(1, -1);
  };

  const id = num('id');
  const name = field('name');
  if (id === undefined || !name) continue; // not a product block

  items.push({
    id,
    name,
    type: field('type') || 'resource',
    label: field('label') || '',
    description: field('desc') || '',
    stock: num('stock') ?? 0,
    price: num('price') ?? 0,
    emoji: field('emoji') || '',
    image_path: nullable('imagePath'),
    rarity: field('rarity') || '3-star',
    category: field('category') || 'RESOURCE',
    event_tag: nullable('eventTag'),
  });
}

// De-dupe by id (keep first occurrence).
const seen = new Set();
const unique = items.filter((it) => {
  if (seen.has(it.id)) return false;
  seen.add(it.id);
  return true;
});

fs.writeFileSync(out, JSON.stringify(unique, null, 2));
console.log(`[extract] wrote ${unique.length} items -> ${out}`);
