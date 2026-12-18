## Why

Start defaults to the first Git repository. The next ticket can inherit an unrelated choice, and reopening the panel loses the selection.

## What changes

Remember the Git project picked for each Plane project. If several repositories are available and none matches a saved choice, ask the user to choose. Keep the existing confirmation and agent picker.

## Capabilities

### New capabilities

None.

### Modified capabilities

- `plane-work-items` remembers the Start project across panel reloads.

## Impact

Only the panel changes. The worker, Plane API and permissions stay the same. Matching by repository name and changing how agents launch are outside this change.
