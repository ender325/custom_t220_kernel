#!/bin/bash
# looks for a new version of one part and writes it in the versions folder
# use: ./update.sh finasu | susfs | nomount
cd "$(dirname "$0")" || exit 1
old=$(cat "versions/$1") || exit 1
new=$old
tmp=$(mktemp -d)

case $1 in
finasu)
    # newest release tag
    git clone -q --bare https://github.com/LyraVoid/FinaSU "$tmp/r" || exit 1
    new=$(git -C "$tmp/r" tag | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | cat - versions/finasu | sort -V | tail -1)
    ;;
susfs)
    # only counts if the 4.19 patch changed
    git clone -q --bare https://github.com/XiaoMoDian/Susfs_and_Nomount-patch "$tmp/r" || exit 1
    if ! git -C "$tmp/r" diff --quiet "$old" HEAD -- 4.19/kernel-4.19.patch; then
        new=$(git -C "$tmp/r" rev-parse HEAD)
    fi
    ;;
nomount)
    # newest release tag, but only if it is newer than what we have
    git clone -q --bare https://github.com/maxsteeel/nomount "$tmp/r" || exit 1
    tag=$(git -C "$tmp/r" tag | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
    commit=$(git -C "$tmp/r" rev-parse "$tag^{commit}")
    if ! git -C "$tmp/r" merge-base --is-ancestor "$commit" "$old"; then
        new=$commit
    fi
    ;;
*)
    echo "use: ./update.sh finasu | susfs | nomount"
    exit 1
    ;;
esac

rm -rf "$tmp"
echo "$new" > "versions/$1"
if [ "$new" = "$old" ]; then
    echo "$1 is up to date ($old)"
else
    echo "$1: $old -> $new"
fi
