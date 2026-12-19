#!/bin/zsh
set -eu
cd -- "${0:A:h}"
exec ./DiskLens.app/Contents/MacOS/DiskLens --open --refresh
