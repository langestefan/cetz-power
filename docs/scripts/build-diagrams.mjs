// Compiles every Typst snippet under `snippets/` (recursively, through the
// category sub-folders) to an SVG under `public/diagrams/`. Skips diagrams
// that are newer than both their snippet and the package source.
//
// Run from inside `docs/`:
//   node scripts/build-diagrams.mjs
//
// CI invokes this via `npm run build:diagrams` before `astro build`.

import { spawn } from 'node:child_process';
import { readdirSync, statSync, mkdirSync, existsSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { join, basename, extname, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const docsSite = resolve(__dirname, '..');
const repoRoot = resolve(docsSite, '..');
const snippetsDir = join(docsSite, 'snippets');
const outDir = join(docsSite, 'public', 'diagrams');

mkdirSync(outDir, { recursive: true });

// Snippets live in category sub-folders (symbols/grid/, recipes/, …); walk
// recursively. SVGs are written flat to public/diagrams/<basename>.svg, so
// snippet basenames stay unique across folders (they are — prefixed).
function findSnippets(dir) {
  const out = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) out.push(...findSnippets(full));
    else if (entry.isFile() && extname(entry.name) === '.typ') out.push(full);
  }
  return out;
}

const snippets = findSnippets(snippetsDir).sort();

if (snippets.length === 0) {
  console.error(`No .typ snippets found in ${snippetsDir}`);
  process.exit(1);
}

// A diagram is out of date when its snippet or anything in the package is newer.
const newest = (dir) =>
  Math.max(...findSnippets(dir).map((f) => statSync(f).mtimeMs));
const packageTime = newest(join(repoRoot, 'src'));

const stale = snippets.filter((src) => {
  const dst = target(src);
  return (
    !existsSync(dst) ||
    statSync(dst).mtimeMs <= Math.max(statSync(src).mtimeMs, packageTime)
  );
});

function target(src) {
  return join(outDir, `${basename(src, '.typ')}.svg`);
}

function compile(src) {
  return new Promise((done) => {
    const args = ['compile', '--root', repoRoot, '--format', 'svg'];
    const child = spawn('typst', [...args, src, target(src)], {
      stdio: ['ignore', 'inherit', 'inherit'],
    });
    child.on('error', () => done(false));
    child.on('exit', (code) => done(code === 0));
  });
}

// A few compilers side by side, leaving some cores free.
const queue = [...stale];
let failed = 0;
async function worker() {
  while (queue.length > 0) {
    const src = queue.shift();
    if (!(await compile(src))) {
      console.error(`\n✗ failed to compile ${basename(src)}`);
      failed += 1;
    }
  }
}
const workers = Math.max(1, availableParallelism() - 2);
await Promise.all(Array.from({ length: workers }, worker));

const total = snippets.length;
console.log(
  `\nDiagrams: ${stale.length - failed} built, ${total - stale.length} unchanged, ${failed} failed (of ${total})`,
);
process.exit(failed === 0 ? 0 : 1);
