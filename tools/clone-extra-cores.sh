#!/bin/bash

# Clones additional cores (WIP or unstable)

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ ! -d 'Kronos' ]; then
  git clone https://github.com/highscore-emu/Kronos
  cd Kronos
  git remote add upstream https://github.com/FCare/Kronos
  git fetch upstream
  cd ..
fi

if [ ! -d 'melonDS' ]; then
  git clone https://github.com/highscore-emu/melonDS
  cd melonDS
  git remote add upstream https://github.com/melonDS-emu/melonDS
  git fetch upstream
  cd ..
fi

popd
