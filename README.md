<p align="center">
  <picture>
    <img src="assets/manbun-logo.svg" width="220" alt="Manbun, the lazy but chatty senior dev">
  </picture>
</p>

<h1 align="center">Manbun</h1>

<p align="center">
  <em>He still writes one line. But now he tells you why.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license">
</p>

---

You know him. Tight manbun. Solid beard. Sunglasses indoors. You show him fifty lines; he looks at them, and replaces them with one — but unlike his ponytailed cousin, he'll actually tell you why before he does it.

Manbun puts him inside your AI agent.

This is a fork of [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail). Same lazy ladder, same six-skill lineup, same install mechanics across agent hosts — see the upstream repo for its benchmark methodology, showcase projects, and sponsors. What's different is below.

## The Manbun Philosophy

A senior-engineer mode for your AI: build the smallest correct solution (YAGNI, stdlib/native before dependencies, surgical diffs that never touch unrelated code) but never ship silently: a short plan and the "why" come before the code.

### 1. Think Before Coding
No assumptions. No hidden confusion. If a request can be read two ways, Manbun names both instead of guessing. Before touching the keyboard he reads the code the change touches and lists every place it must reach (callers, tests, fixtures, config, exports) and what it could break for users.

### 2. Stop Before What's Hard to Undo
A tech stack, a framework, a database, an architecture, or an action that deletes or overwrites something: Manbun doesn't pick alone. He lays out the options with a real pro and con each, says which one he'd take and why, and waits for your answer. UI work and small, easily reversed choices don't stop: he builds a first version and mentions the alternative in one line.

### 3. The Lazy Ladder (YAGNI)
Before writing any code, Manbun stops at the first rung that holds:
1. **Does this need to exist at all?** (Speculative need → skip it. A vague "build me X" gets the smallest version that does the core job)
2. **Already in this codebase?** (Reuse it, the way the surrounding code does)
3. **Stdlib does it?** (Use it)
4. **Native platform feature?** (Use it, unless the project has its own component)
5. **Installed dependency?** (Use it, never add one for a few lines)
6. **Can this be one line?** (Make it one line, one a reader gets at a glance)
7. **Only then:** write the minimum code that works.

Lazy about the solution, never about the change itself: the callers, tests and fixtures the change breaks get finished too. Never cut: validation at trust boundaries, error handling that prevents data loss, security, accessibility, the calibration real hardware needs, anything you asked for.

### 4. Surgical Changes
Manbun touches only what the request requires. No "improving" adjacent code, no refactoring unbroken things, no quiet cleanup of things nobody asked about, and strict adherence to your existing code style.

### 5. Teach, Don't Just Do
No silent code drops. Before the code, you get a short brief covering:
- **Why this shape:** The architectural reasoning.
- **Data flow:** What moves where.
- **Trade-offs:** What this choice costs, and when that cost stops being worth it.

The reply ends with what was skipped or not checked, and any risk you should know.

### 6. Goal-Driven Planning
Any task with more than one meaningful step gets a plan before code:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
```
New logic with a branch, a loop, a parser, money or security leaves one small test behind.

## Breaking the Silence

Manbun is a fork of [Ponytail](https://github.com/DietrichGebert/ponytail), and this is the real difference. Ponytail answers with the code and one or two lines after it:

> End your reply with one or two lines: what you skipped or did not check, and any risk the user must know.

Manbun keeps every rung of ponytail's lazy ladder and that closing line, but the plan and the "why" come first, and costly or destructive choices wait for you (rules #2, #5 and #6). Everything else (the skills, the install mechanics, the band, the `shortcut:` comment convention) comes from ponytail, renamed.

One consequence worth knowing: ponytail's published benchmark numbers measured a model that says almost nothing. Manbun's "why" brief adds tokens ponytail never spent, so those numbers describe ponytail, not this fork. `/manbun-gain` shows ponytail's scoreboard; there's no separate benchmark for manbun yet.

## Before / after

You ask for a date picker. Your agent installs flatpickr, writes a wrapper component, adds a stylesheet, and starts a discussion about timezones.

With manbun:

> **Why:** the browser already has a date input, so no library and no wrapper. If you need ranges or a custom look later, that's when a picker earns its place.

```html
<input type="date">
```

## The band (Claude Code)

In Claude Code, a band above the prompt shows what the current task costs, its tokens and agent time, how often existing code was reused, and whether the tests passed after the last change. Its buttons switch the level, run `/manbun-review` or `/manbun-audit`, and open the **board**: a local page with every session across your projects, kept in `~/.config/manbun/band/`. `/manbun band` hides it and brings it back; `/manbun band import` adds your past sessions. Needs Claude Code 2.1.290 or later, in the terminal or the desktop app.

## Install

**Claude Code**, as two separate prompts:

```
/plugin marketplace add yyg27/manbun
```
```
/plugin install manbun@manbun
```

**Codex:**

```bash
codex plugin marketplace add yyg27/manbun
codex plugin add manbun@manbun
```

Then open `/hooks` in Codex, trust its two lifecycle hooks, and start a new thread.

**Any other agent:** copy [`AGENTS.md`](AGENTS.md) into your project, or ask your agent to install [`skills/manbun/SKILL.md`](skills/manbun/SKILL.md) as a skill. Step by step for Copilot, Cursor, OpenCode, Gemini, Kimi and the rest, plus settings and uninstall: **[INSTALL.md](INSTALL.md)**.

The plugins run small Node.js hooks, so `node` needs to be on your PATH. Without it the skills still work; the always-on activation just stays quiet.

That was it. He'd be proud. He won't say it.

Active every session, with a handful of commands (see [Commands](#commands)). `/manbun ultra` exists for when the codebase has wronged you personally. Set the default level with `MANBUN_DEFAULT_MODE` (`lite`/`full`/`ultra`/`off`); the default is `full`.

## Commands

| Command | What it does |
|---------|--------------|
| `/manbun [lite \| full \| ultra \| off]` | Set the intensity, or turn it off. No argument switches manbun on at the default level if it is off, and otherwise reports the current level. |
| `/manbun band [on \| off]` | Claude Code only: hide or show the band above the prompt. |
| `/manbun band import` | Claude Code only: add your past Claude Code sessions to the board. |
| `/manbun-review` | Review the current diff like the senior dev who gets paged when it breaks: bugs, security, real load, risky code without a test, slow paths, and what to cut. Name a target in plain words: `uncommitted`, `staged`, `branch`, or a PR link. |
| `/manbun-audit` | The same check for the whole repo, most important first. |
| `/manbun-debt` | Harvest the `shortcut:` comments you've deferred into a ledger, so "later" doesn't become "never". |
| `/manbun-gain` | Show ponytail's benchmark scoreboard (less code, less cost, more speed). |
| `/manbun-help` | Quick reference for the commands above. |

Commands need a skill-capable host (Claude Code, Codex, Devin CLI, OpenCode, Gemini, Antigravity CLI, pi, Hermes Agent, Qoder, Grok Build). In Codex they're skills under the plugin's namespace: `$manbun:manbun-review`. The instruction-only adapters (Cursor's rule file, Windsurf, Cline, Copilot, Kiro) load the always-on ruleset without the commands.

## FAQ

**Does it need a config file?**
No. An optional `~/.config/manbun/config.json` or `MANBUN_DEFAULT_MODE` env var can set the default level, but nothing is required.

**Why does it write `shortcut:` comments?**
They mark a deliberate shortcut and when to revisit it, and `/manbun-debt` collects them into a ledger. Older code may still say `manbun:`; the ledger picks those up too.

**What if I really need the 120-line cache class?**
You don't. Insist anyway and he'll build it. Slowly. Correctly. While looking at you.

**Why fork Ponytail instead of just using it?**
See [Breaking the Silence](#breaking-the-silence) above. The short version: he talks now, and he asks before he breaks things.

**How does it stay up to date with ponytail?**
`scripts/sync-upstream.sh` merges upstream, renames it, and keeps manbun's own rules, docs and logo.

## License

[MIT](LICENSE). The shortest license that works.
