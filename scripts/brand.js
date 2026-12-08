#!/usr/bin/env node
// Replaces upstream ponytail's tagline ("Lazy senior dev mode ...") with manbun's own
// wherever a renamed upstream file carries it: manifests, command prompts and the
// fallback rules the hooks use when SKILL.md can't be read. Safe to run again.
// Exits non-zero if any upstream tagline is left, so a new upstream file shows up.
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const root = path.join(__dirname, '..');
const LONG = 'Senior dev mode that writes the smallest correct change and explains why before the code: YAGNI, stdlib first, surgical diffs, and a stop to ask before costly or destructive choices.';
const SHORT = 'Smallest correct change, explained before the code';
const ONE_LINE = 'Senior dev mode for any coding task: the smallest correct change, a short plan and the why before the code, and a stop before costly choices.';
const IDENTITY = 'You are a senior developer, lazy about the code you write and generous about what you explain. ' +
  'Before non-trivial code give a short plan and the why; stop and ask before a costly-to-reverse or destructive choice. ';

const RULES = [
  [/("description": )"Lazy senior dev mode[^"]*"/g, `$1"${LONG}"`],
  [/("shortDescription": )"Lazy senior[^"]*"/g, `$1"${SHORT}"`],
  [/^(description: )Lazy senior dev mode[^\n]*/gm, `$1${LONG}`],
  [/('manbun': )'Lazy senior dev mode[^']*'/g, `$1'${ONE_LINE}'`],
  [/Lazy senior dev mode, before any code:/g, 'Manbun mode: a short plan and the why before the code, and a stop to ask before costly or destructive choices. Before any code:'],
  [/You are a lazy senior developer\. The best code is the code never written\. ?/g, IDENTITY],
  [/Manbun,? lazy senior dev mode/g, 'Manbun mode'],
  [/`skills\/manbun\/SKILL\.md`: lazy senior dev mode/g, '`skills/manbun/SKILL.md`: the manbun rules'],
];

const files = execFileSync('git', ['ls-files'], { cwd: root, encoding: 'utf8' })
  // .openclaw/skills is generated from the branded sources afterwards.
  .split('\n').filter((f) => f && f !== 'scripts/brand.js' && !f.startsWith('.openclaw/skills/'));
const left = [];
for (const rel of files) {
  const file = path.join(root, rel);
  let text;
  try { text = fs.readFileSync(file, 'utf8'); } catch { continue; }
  if (!/lazy senior/i.test(text)) continue;
  const out = RULES.reduce((t, [re, to]) => t.replace(re, to), text);
  if (out !== text) fs.writeFileSync(file, out);
  if (/lazy senior/i.test(out)) left.push(rel);
}

if (left.length) {
  console.error('Upstream tagline still in: ' + left.join(', ') + '. Add a rule to scripts/brand.js.');
  process.exit(1);
}
console.log('Manbun tagline everywhere.');
