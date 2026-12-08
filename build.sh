#!/bin/sh
# Build locally, no downloads or elevated privileges.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$ROOT"
FC=${FC:-gfortran}
CC=${CC:-cc}
BUILD_DIR=${BUILD_DIR:-build}
mkdir -p "$BUILD_DIR"
case $(uname -s) in
  MINGW*|MSYS*|CYGWIN*) EXE=.exe; LINK_FLAGS=-static;;
  *) EXE=; LINK_FLAGS=;;
esac
# DEBUG=1 enables runtime checking instead of optimization.
if [ "${DEBUG:-0}" = 1 ]; then
  OPT='-O0 -g -fcheck=all -fbacktrace'
  COPT='-O0 -g'
else
  OPT='-O2'
  COPT='-O2'
fi
"$CC" $COPT -std=c99 -Wall -Wextra -c src/platform.c -o "$BUILD_DIR/platform.o"
"$FC" $OPT -Wall -Wextra -std=f2008 -ffree-line-length-none -J"$BUILD_DIR" -I"$BUILD_DIR" \
  src/rules.f90 src/main.f90 "$BUILD_DIR/platform.o" $LINK_FLAGS -o "$BUILD_DIR/hype-o-meter$EXE"
"$BUILD_DIR/hype-o-meter$EXE" --version
