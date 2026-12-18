#!/usr/bin/env bash
# Never execute upstream files in this job. CI runs separately with read-only access.
set -euo pipefail

upstream=decadance-dance/orca-plane
tag=$(gh api "repos/$upstream/releases/latest" --jq .tag_name)
[[ $tag =~ ^v?[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Unexpected release tag" >&2; exit 1; }
version=${tag#v}
current=$(jq -er .version orca-plugin.json)
if [[ $version == "$current" || $(printf '%s\n' "$current" "$version" | sort -V | tail -1) != "$version" ]]; then
  echo "Already current at $current."
  exit 0
fi

branch="upstream/$version"
# A closed PR is a deliberate skip. Never reopen it or overwrite a branch.
existing=$(gh pr list --base develop --head "$branch" --state all --json number --jq '.[0].number // empty')
if [[ -n $existing ]]; then
  echo "Already proposed in #$existing."
  exit 0
fi

git fetch --no-tags "https://github.com/$upstream.git" "refs/tags/$tag"
release=$(git rev-parse 'FETCH_HEAD^{commit}')
git config user.name 'github-actions[bot]'
git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
git switch -c "$branch"
git merge --no-ff --no-commit "$release"
if ! git diff --cached --quiet -- .github/workflows; then
  echo "::error::Upstream changed GitHub workflows. Review these changes manually."
  exit 1
fi
jq -e --arg version "$version" '.id == "plane" and .version == $version and .repository == "https://github.com/ykorovko/orca-plane"' orca-plugin.json
grep -Fq 'Start remembers each Plane project across reloads' src/panel.test.tsx
grep -Fq 'a removed repository requires a replacement' src/panel.test.tsx
if git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
  # Retry a failed dispatch or PR creation only for the exact same candidate.
  [[ $(git rev-parse "origin/$branch^{tree}") == "$(git write-tree)" ]]
  [[ $(git show -s --format=%P "origin/$branch") == "$(git rev-parse HEAD) $release" ]]
else
  git commit -m "Merge upstream Plane $version ($release) for review"
  git push origin "HEAD:refs/heads/$branch"
fi

# A bot-created PR can require a second click to run pull_request workflows.
# Dispatch the same read-only suite explicitly on the candidate commit.
gh workflow run ci.yml --ref "$branch"
gh pr create --base develop --head "$branch" --label enhancement \
  --title "Update Plane to $version" \
  --body "Review [upstream $version](https://github.com/$upstream/releases/tag/$tag) at $release together with the saved project picker.

Check the [dispatched CI run](https://github.com/$GH_REPO/actions/workflows/ci.yml?query=branch%3Aupstream%2F$version) before merging. A merge by ykorovko authorizes the personal catalog to publish after CI passes on develop. Closing this PR skips this version."
