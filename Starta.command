#!/bin/zsh
set -e
cd "${0:A:h}"
./Bygg.command
open "Operation Midnatt.app"
