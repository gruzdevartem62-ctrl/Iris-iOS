#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
rev=4334a025cfdfcbf10ed5d98d5f07914797e7c19f
git clone --filter=blob:none --no-checkout https://github.com/TelegramMessenger/Telegram-iOS.git Iris-iOS
cd Iris-iOS
git checkout -b iris "$rev"
git apply --check ../Iris.patch
git apply ../Iris.patch
git submodule update --init --recursive
git diff --check
echo "Configure signing and API credentials using README.md before building."
