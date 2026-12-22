#!/usr/bin/env bash
# Keeps dist/ a fresh build of src/.
#
#   dist.sh fix    rebuilds dist/ and stages all of it, deletions included
#   dist.sh check  rebuilds dist/ in place and fails when it differs from the
#                  index, untracked files included
set -euo pipefail

mode=${1:?usage: dist.sh check|fix}

# Through mise, which first installs node modules if the lockfile changed
mise run package

case "$mode" in
fix)
	git add --all -- dist
	;;
check)
	untracked=$(git ls-files --others --exclude-standard -- dist)
	if git diff --quiet -- dist && [ -z "$untracked" ]; then
		exit 0
	fi
	git status --short --untracked-files=all -- dist
	echo "dist/ is not a fresh build of src/. Run mise run package and commit it" >&2
	exit 1
	;;
*)
	echo "usage: dist.sh check|fix" >&2
	exit 2
	;;
esac
