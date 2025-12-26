#!/bin/bash

if [ ! -d cores-extra ]; then
  mkdir cores-extra
fi

pushd cores-extra

if [ -d 'blastem-highscore' ]; then
  echo 'Syncing BlastEm...'
  pushd blastem-highscore
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'bsnes-jg' ]; then
  echo 'Syncing bsnes JG...'
  pushd bsnes-jg
  git checkout master
  git pull upstream master
  git fetch upstream -t
  git checkout highscore
  git merge master
  popd
  echo
fi

if [ -d 'desmume' ]; then
  echo 'Syncing DeSmuME...'
  pushd desmume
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

if [ -d 'kronos' ]; then
  echo 'Syncing Kronos...'
  pushd kronos
  git checkout extui-align
  git pull upstream extui-align
  git fetch upstream -t
  git checkout highscore
  git merge extui-align
  popd
  echo
fi

popd
