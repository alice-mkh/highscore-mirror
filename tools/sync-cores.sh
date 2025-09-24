#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ -d 'bsnes' ]; then
  echo 'Syncing bsnes...'
  pushd bsnes
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'Gearsystem' ]; then
  echo 'Syncing Gearsystem...'
  pushd Gearsystem
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'Genesis-Plus-GX' ]; then
  echo 'Syncing Genesis Plus GX...'
  pushd Genesis-Plus-GX
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'mednafen-highscore' ]; then
  echo 'Syncing Mednafen...'
  pushd mednafen-highscore
  MEDNAFEN_LATEST_FILENAME=`curl -s 'https://raw.githubusercontent.com/mednafen/mednafen.github.io/master/releases/files/mednafen-latest.tar.xz'`
  MEDNAFEN_LATEST=`echo $MEDNAFEN_LATEST_FILENAME | grep -Po '(?<=mednafen-).*(?=.tar.[gxb]z2?)'`
  MEDNAFEN_CURRENT=`head -n 1 'ChangeLog' | grep -Po '(?<=-- ).*(?=: --)'`
  if [[ $MEDNAFEN_CURRENT != $MEDNAFEN_LATEST ]]; then
    echo "New version available: $MEDNAFEN_LATEST"
    wget "https://raw.githubusercontent.com/mednafen/mednafen.github.io/master/releases/files/$MEDNAFEN_LATEST_FILENAME"
  else
    echo "Up to date: $MEDNAFEN_CURRENT"
  fi
  popd
  echo
fi

if [ -d 'melonDS' ]; then
  echo 'Syncing melonDS...'
  pushd melonDS
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'mgba' ]; then
  echo 'Syncing mGBA...'
  pushd mgba
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'mupen64plus-highscore' ]; then
  echo 'Syncing Mupen64Plus...'
  pushd mupen64plus-highscore
  ./sync-deps.sh
  popd
  echo
fi

if [ -d 'nestopia' ]; then
  echo 'Syncing Nestopia JG...'
  pushd nestopia
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'picodrive' ]; then
  echo 'Syncing PicoDrive...'
  pushd picodrive
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'prosystem' ]; then
  echo 'Syncing ProSystem JG...'
  pushd prosystem
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'SameBoy' ]; then
  echo 'Syncing SameBoy...'
  pushd SameBoy
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'stella' ]; then
  echo 'Syncing Stella...'
  pushd stella
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
fi

popd
