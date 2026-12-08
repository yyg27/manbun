#!/usr/bin/env bash
# Merge upstream ponytail into manbun without losing manbun's own files.
# Every code change manbun makes is a rename (ponytail -> manbun, DietrichGebert -> yyg27),
# so the merge takes upstream's tree, renames it, drops what manbun doesn't ship and
# puts manbun's own hand-written files back. The result is left staged for review.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

UPSTREAM_URL=https://github.com/DietrichGebert/ponytail.git
# Hand-written in manbun: always kept as they are on our side.
OURS=(
  AGENTS.md README.md LICENSE .github/FUNDING.yml .github/copilot-instructions.md
  .agents/rules/manbun.md .clinerules/manbun.md .cursor/rules/manbun.mdc
  .kiro/steering/manbun.md .qoder/rules/manbun.md .windsurf/rules/manbun.md
  skills/manbun/SKILL.md assets/manbun-logo.svg assets/social-preview-manbun.png
  assets/codex-icon.png assets/logo.png
  scripts/sync-upstream.sh scripts/brand.js
)
# Upstream parts manbun doesn't ship (removed in "chore: remove bloat").
DROP=(benchmarks examples tests i18n assets README.es.md README.ko.md .env.example .github/workflows)

git diff --quiet && git diff --cached --quiet || { echo "Commit or stash your changes first." >&2; exit 1; }
git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UPSTREAM_URL"
git fetch -q upstream
ours=$(git rev-parse HEAD)

# Record the merge (MERGE_HEAD), then rebuild the tree from upstream's.
git merge -q --no-commit --no-ff -s ours upstream/main
git read-tree --reset -u upstream/main

mapfile -t renamed < <(git ls-files | grep -i ponytail || true)
for f in "${renamed[@]}"; do
  n=$(sed 's/ponytail/manbun/g; s/Ponytail/Manbun/g' <<<"$f")
  mkdir -p "$(dirname "$n")"
  git mv -f "$f" "$n"
done
# git mv leaves the old folders behind empty; the plugins would list them as skills.
find . -depth -type d -empty -iname '*ponytail*' -not -path './.git/*' -delete
git ls-files -z | xargs -0 grep -IlZ -i -e ponytail -e dietrichgebert 2>/dev/null \
  | xargs -0 -r sed -i 's/Ponytail/Manbun/g; s/ponytail/manbun/g; s/PONYTAIL/MANBUN/g; s/DietrichGebert/yyg27/g; s/dietrichgebert/yyg27/g'

# Upstream's own tests, renamed, before they are dropped: catches a rename that broke the code.
log=$(mktemp)
if [ -d tests ] && node --test tests/*.test.js >"$log" 2>&1; then
  echo "Upstream tests pass after the rename."
else
  # The csv pandas case also fails on upstream itself when pandas isn't installed.
  echo "WARNING: upstream tests after the rename: $(grep -hE '^ℹ (pass|fail)' "$log" | tr '\n' ' ')see $log" >&2
fi

git add -A
git rm -rqf --ignore-unmatch -- "${DROP[@]}"
git checkout "$ours" -- "${OURS[@]}"
# Manbun's tagline in place of upstream's, then the OpenClaw copy rebuilt from our rules.
node scripts/brand.js || echo "WARNING: see above, then run node scripts/brand.js again." >&2
node scripts/build-openclaw-skills.js >/dev/null
node scripts/check-rule-copies.js || echo "WARNING: rule copies drifted, fix AGENTS.md / SKILL.md before committing." >&2
# Upstream's test script runs tests/, which manbun doesn't ship.
sed -i 's|"test": "node --test tests/\*.test.js \&\& |"test": "node scripts/check-rule-copies.js \&\& |' package.json
git add -A
# The OpenClaw skill is built from our SKILL.md, so it quotes the same lines.
left=$(git grep -il -e ponytail -e dietrichgebert -- "${OURS[@]/#/:!}" ':!.openclaw/skills/manbun/SKILL.md' || true)
[ -z "$left" ] || { echo "Still mentions upstream:" >&2; echo "$left" >&2; }
echo "Merge staged. Review with 'git diff --cached $ours', then 'git commit'."
