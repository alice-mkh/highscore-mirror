#!/bin/bash

# Clones all of the cores, adding the upstream repository as 'upstream' remote where appropriate

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ ! -d 'bsnes' ]; then
  git clone https://gitlab.com/highscore-emu/bsnes.git
  cd bsnes
  git remote add upstream https://gitlab.com/jgemu/bsnes.git
  git fetch upstream
  cd ..
fi

if [ ! -d 'Gearsystem' ]; then
  git clone https://github.com/highscore-emu/Gearsystem
  cd Gearsystem
  git remote add upstream https://github.com/drhelius/Gearsystem
  git fetch upstream
  cd ..
fi

if [ ! -d 'Genesis-Plus-GX' ]; then
  git clone https://github.com/highscore-emu/Genesis-Plus-GX
  cd Genesis-Plus-GX
  git remote add upstream github.com/ekeeke/Genesis-Plus-GX
  git fetch upstream
  cd ..
fi

if [ ! -d 'mednafen-highscore' ]; then
  git clone https://github.com/highscore-emu/mednafen-highscore
fi

if [ ! -d 'melonDS' ]; then
  git clone https://github.com/highscore-emu/melonDS
  cd desmume
  git remote add upstream https://github.com/melonDS-emu/melonDS
  git fetch upstream
  cd ..
fi

if [ ! -d 'mgba' ]; then
  git clone https://github.com/highscore-emu/mgba
  cd mgba
  git remote add upstream https://github.com/mgba-emu/mgba
  git fetch upstream
  cd ..
fi

if [ ! -d 'mupen64plus-highscore' ]; then
  git clone https://github.com/highscore-emu/mupen64plus-highscore
  cd mupen64plus-highscore
  ./clone-deps.sh
  cd ..
fi

if [ ! -d 'nestopia' ]; then
  git clone https://gitlab.com/highscore-emu/nestopia.git
  cd nestopia
  git remote add upstream https://gitlab.com/jgemu/nestopia.git
  git fetch upstream
  cd ..
fi

if [ ! -d 'picodrive' ]; then
  git clone https://gitlab.com/highscore-emu/picodrive.git
  cd picodrive
  git remote add upstream https://github.com/irixxxx/picodrive.git
  git fetch upstream
  cd ..
fi

if [ ! -d 'prosystem' ]; then
  git clone https://gitlab.com/highscore-emu/prosystem.git
  cd prosystem
  git remote add upstream https://gitlab.com/jgemu/prosystem.git
  git fetch upstream
  cd ..
fi

if [ ! -d 'SameBoy' ]; then
  git clone https://github.com/highscore-emu/SameBoy
  cd SameBoy
  git remote add upstream https://github.com/LIJI32/SameBoy
  git fetch upstream
  cd ..
fi

if [ ! -d 'stella' ]; then
  git clone https://github.com/highscore-emu/stella
  cd stella
  git remote add upstream https://github.com/stella-emu/stella
  git fetch upstream
  cd ..
fi

popd

