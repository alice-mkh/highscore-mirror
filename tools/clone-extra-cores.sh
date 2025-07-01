#!/bin/bash

# Clones additional cores (WIP or unstable)

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ ! -d 'blastem-highscore' ]; then
  git clone https://github.com/highscore-emu/blastem-highscore
  cd blastem-highscore
  git remote add upstream hg::https://www.retrodev.com/repos/blastem
  git fetch upstream
  git gc --aggressive
  cd ..
fi

if [ ! -d 'bsnes-old' ]; then
  git clone https://github.com/highscore-emu/bsnes bsnes-old
  cd bsnes-old
  git remote add upstream https://github.com/bsnes-emu/bsnes
  git fetch upstream
  cd ..
fi

if [ ! -d 'desmume' ]; then
  git clone https://github.com/highscore-emu/desmume
  cd desmume
  git remote add upstream https://github.com/TASEmulators/desmume
  git fetch upstream
  cd ..
fi

if [ ! -d 'Kronos' ]; then
  git clone https://github.com/highscore-emu/Kronos
  cd Kronos
  git remote add upstream https://github.com/FCare/Kronos
  git fetch upstream
  cd ..
fi

popd
