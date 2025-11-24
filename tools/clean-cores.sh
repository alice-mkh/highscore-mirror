#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ -d 'bsnes' ]; then
  pushd bsnes/bsnes
  make clean
  popd
fi

rm -rf Gearsystem/platforms/highscore/build
rm -rf Genesis-Plus-GX/highscore/build
rm -rf mednafen-highscore/highscore/build
rm -rf melonDS/build
rm -rf mgba/build

if [ -d 'mupen64plus-highscore' ]; then
  pushd mupen64plus-highscore
  rm -rf build
  ./clean-deps.sh
  popd
fi

rm -rf nestopia/highscore/build
rm -rf picodrive/platform/highscore/build
rm -rf prosystem/highscore/build
rm -rf SameBoy/highscore/build
rm -rf stella/src/os/highscore/build

popd
