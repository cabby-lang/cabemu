#!/bin/sh
# What Cabemu's tests need, on Arch: Cabby's build (with SDL 3 for gui),
# bash (the shell it runs), less (a full-screen program), and a font.
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 \
	bash less ttf-dejavu procps-ng
