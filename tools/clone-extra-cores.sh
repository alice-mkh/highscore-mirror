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

if [ ! -d 'bsnes-jg' ]; then
  git clone https://gitlab.com/highscore-emu/bsnes.git bsnes-jg
  cd bsnes-jg
  git remote add upstream https://gitlab.com/jgemu/bsnes.git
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
