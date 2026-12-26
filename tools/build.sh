#!/bin/sh
# Builds dist/RuBaForever-<version>.zip from the last commit, ready to unzip into Interface/AddOns.
set -eu
cd "$(dirname "$0")/.."
version=$(sed -n 's/^## Version: *//p' RuBaForever.toc)
mkdir -p dist
git archive --format=zip --prefix=RuBaForever/ -o "dist/RuBaForever-$version.zip" HEAD
echo "dist/RuBaForever-$version.zip"
