#!/usr/bin/env bash
# Kaldırır; önceki giriş ve açılış ekranların geri gelir.
set -euo pipefail
exec sudo "$(dirname "$(realpath "$0")")/araclar/kaldir"
