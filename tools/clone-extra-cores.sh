#!/bin/bash

# Clones additional cores (WIP or unstable)

mkdir -p cores
pushd cores

if [ ! -d 'kronos' ]; then
  git clone https://github.com/alice-mkh/kronos
  cd kronos
  git remote add upstream https://github.com/FCare/Kronos
  cd ..
fi

if [ ! -d 'melonDS' ]; then
  git clone https://github.com/alice-mkh/melonDS
  cd melonDS
  git remote add upstream https://github.com/melonDS-emu/melonDS
  cd ..
fi

popd
