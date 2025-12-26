#!/bin/bash

# Clones additional cores (WIP or unstable)

if [ ! -d cores-extra ]; then
  mkdir cores-extra
fi

pushd cores-extra

if [ ! -d 'blastem-highscore' ]; then
  echo 'Cloning BlastEm...'
  git clone https://github.com/highscore-emu/blastem-highscore
  pushd blastem-highscore
  git remote add upstream hg::https://www.retrodev.com/repos/blastem
  git fetch upstream
  git gc --aggressive
  popd
fi

if [ ! -d 'bsnes-jg' ]; then
  echo 'Cloning bsnes JG...'
  git clone https://gitlab.com/highscore-emu/bsnes.git bsnes-jg
  pushd bsnes-jg
  git remote add upstream https://gitlab.com/jgemu/bsnes.git
  git fetch upstream
  popd
fi

if [ ! -d 'desmume' ]; then
  echo 'Cloning DeSmuME...'
  git clone https://github.com/highscore-emu/desmume
  pushd desmume
  git remote add upstream https://github.com/TASEmulators/desmume
  git fetch upstream
  popd
fi

if [ ! -d 'Gearsystem' ]; then
  echo 'Cloning Gearsystem...'
  git clone https://github.com/highscore-emu/Gearsystem
  pushd Gearsystem
  git remote add upstream https://github.com/drhelius/Gearsystem
  git fetch upstream
  popd
fi

if [ ! -d 'Kronos' ]; then
  echo 'Cloning Kronos...'
  git clone https://github.com/highscore-emu/Kronos
  pushd Kronos
  git remote add upstream https://github.com/FCare/Kronos
  git fetch upstream
  popd
fi

popd
