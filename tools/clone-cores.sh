#!/bin/bash

# Clones all of the cores, adding the upstream repository as 'upstream' remote where appropriate

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ ! -d 'bsnes' ]; then
  echo 'Cloning bsnes...'
  git clone https://github.com/highscore-emu/bsnes
  pushd bsnes
  git remote add upstream https://github.com/bsnes-emu/bsnes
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

if [ ! -d 'Genesis-Plus-GX' ]; then
  echo 'Cloning Genesis Plus GX...'
  git clone https://github.com/highscore-emu/Genesis-Plus-GX
  pushd Genesis-Plus-GX
  git remote add upstream github.com/ekeeke/Genesis-Plus-GX
  git fetch upstream
  popd
fi

if [ ! -d 'mednafen-highscore' ]; then
  echo 'Cloning Mednafen...'
  git clone https://github.com/highscore-emu/mednafen-highscore
fi

if [ ! -d 'melonDS' ]; then
  echo 'Cloning melonDS...'
  git clone https://github.com/highscore-emu/melonDS
  pushd desmume
  git remote add upstream https://github.com/melonDS-emu/melonDS
  git fetch upstream
  popd
fi

if [ ! -d 'mgba' ]; then
  echo 'Cloning mGBA...'
  git clone https://github.com/highscore-emu/mgba
  pushd mgba
  git remote add upstream https://github.com/mgba-emu/mgba
  git fetch upstream
  popd
fi

if [ ! -d 'mupen64plus-highscore' ]; then
  echo 'Cloning Mupen64Plus...'
  git clone https://github.com/highscore-emu/mupen64plus-highscore
  pushd mupen64plus-highscore
  ./clone-deps.sh
  popd
fi

if [ ! -d 'nestopia' ]; then
  echo 'Cloning Nestopia JG...'
  git clone https://gitlab.com/highscore-emu/nestopia.git
  pushd nestopia
  git remote add upstream https://gitlab.com/jgemu/nestopia.git
  git fetch upstream
  popd
fi

if [ ! -d 'picodrive' ]; then
  echo 'Cloning PicoDrive...'
  git clone https://gitlab.com/highscore-emu/picodrive.git
  pushd picodrive
  git remote add upstream https://github.com/irixxxx/picodrive.git
  git fetch upstream
  popd
fi

if [ ! -d 'prosystem' ]; then
  echo 'Cloning ProSystem JG...'
  git clone https://gitlab.com/highscore-emu/prosystem.git
  pushd prosystem
  git remote add upstream https://gitlab.com/jgemu/prosystem.git
  git fetch upstream
  popd
fi

if [ ! -d 'SameBoy' ]; then
  echo 'Cloning SameBoy...'
  git clone https://github.com/highscore-emu/SameBoy
  pushd SameBoy
  git remote add upstream https://github.com/LIJI32/SameBoy
  git fetch upstream
  popd
fi

if [ ! -d 'stella' ]; then
  echo 'Cloning Stella...'
  git clone https://github.com/highscore-emu/stella
  pushd stella
  git remote add upstream https://github.com/stella-emu/stella
  git fetch upstream
  popd
fi

popd
