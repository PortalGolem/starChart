#!/usr/bin/env bash

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

mkdir -p $SCRIPT_DIR/build
odin build $SCRIPT_DIR/src -out:$SCRIPT_DIR/build/starChart.exe
cp $SCRIPT_DIR/lib/raylib.dll $SCRIPT_DIR/build
