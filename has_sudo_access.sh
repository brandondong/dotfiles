#!/bin/sh
set -e

if prompt=$(sudo -nv 2>&1); then
  exit 0
fi

echo "${prompt}" | rg -q "^sudo:"
