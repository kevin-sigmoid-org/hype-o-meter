#!/bin/sh
# Native local build for Linux/macOS (also works from MSYS2 UCRT64 on Windows).
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$ROOT"
PREFIX=${PREFIX:-"$HOME/.local"}
YES=0
DEPS=1
while [ "$#" -gt 0 ]; do
  case "$1" in
    --yes|-y) YES=1;;
    --no-deps) DEPS=0;;
    --prefix) shift; [ "$#" -gt 0 ] || { echo '--prefix needs a directory' >&2; exit 2; }; PREFIX=$1;;
    --help|-h) echo 'Usage: ./install.sh [--yes] [--no-deps] [--prefix DIR]'; exit 0;;
    *) echo "Unknown option: $1" >&2; exit 2;;
  esac
  shift
done
have() { command -v "$1" >/dev/null 2>&1; }
root() { if [ "$(id -u)" = 0 ]; then "$@"; elif have sudo; then sudo "$@"; else echo 'Root or sudo is required to install compiler packages.' >&2; exit 2; fi; }
find_fc() {
  if have "${FC:-gfortran}"; then FC=${FC:-gfortran}; return 0; fi
  if [ -n "${FC:-}" ]; then return 1; fi
  # Homebrew sometimes provides a version-suffixed compiler only.
  for v in 18 17 16 15 14 13 12 11 10 9 8; do
    if have "gfortran-$v"; then FC=gfortran-$v; return 0; fi
  done
  return 1
}
find_cc() { if have "${CC:-cc}"; then CC=${CC:-cc}; return 0; fi; if [ -z "${CC:-}" ] && have gcc; then CC=gcc; return 0; fi; return 1; }
if ! find_fc || ! find_cc; then
  [ "$DEPS" = 1 ] || { echo 'Install GNU Fortran and a C compiler, or set FC and CC.' >&2; exit 2; }
  echo 'Kevin needs a Fortran and a C compiler. Welcome to 1957.'
  if [ "$YES" = 0 ]; then
    printf 'Install missing compiler packages using your package manager? [y/N] '
    read -r answer || answer=n
    case "$answer" in y|Y|yes|YES) :;; *) exit 2;; esac
  fi
  case $(uname -s) in
    Darwin)
      if ! have brew; then
        echo 'Install Homebrew from https://brew.sh/ first, then rerun this script.' >&2; exit 2
      fi
      brew install gcc
      if ! xcode-select -p >/dev/null 2>&1; then
        echo 'Apple Command Line Tools are required: xcode-select --install' >&2; exit 2
      fi;;
    Linux)
      if have apt-get; then root apt-get update; root apt-get install -y gfortran gcc libc6-dev
      elif have dnf; then root dnf install -y gcc-gfortran gcc glibc-devel
      elif have yum; then root yum install -y gcc-gfortran gcc glibc-devel
      elif have zypper; then root zypper --non-interactive install gcc-fortran gcc glibc-devel
      elif have pacman; then root pacman -S --needed --noconfirm gcc-fortran gcc
      elif have apk; then root apk add gfortran gcc musl-dev
      elif have xbps-install; then root xbps-install -Sy gcc-fortran gcc glibc-devel
      elif have emerge; then
        echo 'Enable the fortran USE flag for sys-devel/gcc, emerge GCC, then rerun.' >&2; exit 2
      else
        echo 'Unknown package manager. Install GNU Fortran and a C compiler, then rerun.' >&2; exit 2
      fi;;
    MINGW*|MSYS*) echo 'Use install.ps1 from Windows or install the UCRT64 compiler packages in MSYS2.' >&2; exit 2;;
    *) echo 'Unsupported automatic toolchain installation; provide GNU Fortran and a C compiler.' >&2; exit 2;;
  esac
fi
find_fc && find_cc || { echo 'Compiler not found; check PATH.' >&2; exit 2; }
export FC CC
./build.sh
case $(uname -s) in MINGW*|MSYS*|CYGWIN*) EXE=.exe;; *) EXE=;; esac
mkdir -p "$PREFIX/bin"
install -m 755 "${BUILD_DIR:-build}/hype-o-meter$EXE" "$PREFIX/bin/hype-o-meter$EXE"
"$PREFIX/bin/hype-o-meter$EXE" --version
printf '\nKevin is installed: %s/bin/hype-o-meter%s\n' "$PREFIX" "$EXE"
case ":$PATH:" in *":$PREFIX/bin:"*) :;; *) printf 'For this shell: export PATH="%s/bin:$PATH"\n' "$PREFIX";; esac
printf 'Try: "%s/bin/hype-o-meter%s" --all --demo\n' "$PREFIX" "$EXE"
