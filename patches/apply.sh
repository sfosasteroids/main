#!/bin/sh
# Applies this port's patches to an Android (hybris-23.2) tree, after
# hybris-patches/apply-patches.sh. Each directory under patches/ is the path
# of a project in the tree. Patches already applied are skipped, so it is
# safe to run again after a repo sync.
#   patches/apply.sh <ANDROID_ROOT>
set -e
[ $# -eq 1 ] || { echo "usage: $0 <ANDROID_ROOT>" >&2; exit 2; }
P=$(cd "$(dirname "$0")" && pwd)
cd "$1"
find "$P" -name '*.patch' | sort | while read -r patch; do
    project=$(dirname "${patch#$P/}")
    if git -C "$project" apply -R --check "$patch" 2>/dev/null; then
        echo "already applied: $project $(basename "$patch")"
    else
        git -C "$project" apply "$patch"
        echo "applied: $project $(basename "$patch")"
    fi
done
