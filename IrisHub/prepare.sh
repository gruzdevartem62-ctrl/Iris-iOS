#!/bin/bash
set -euo pipefail
case "$1" in
Swiftgram) repo=Swiftgram/Telegram-iOS; revision=b460f1d8948e725331b34981cc2a563aeeae97fd ;;
LiveContainer) repo=LiveContainer/LiveContainer; revision=5e25b29094b47cce3112de078d5cf63ac363bb8d ;;
*) exit 2 ;;
esac
git init -q "$1"
cd "$1"
git remote add origin "https://github.com/$repo.git"
git fetch --depth 1 origin "$revision"
git checkout --detach FETCH_HEAD
test "$(git rev-parse HEAD)" = "$revision"
git apply --check "../IrisHub/$1.patch"
git apply "../IrisHub/$1.patch"
git diff --check
git diff --name-only -z -- '*.swift' | xargs -0 -n1 xcrun swiftc -frontend -parse
git submodule update --init --recursive --depth 1 --jobs 4
