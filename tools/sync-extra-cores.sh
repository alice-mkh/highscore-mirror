#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

echo 'Syncing blastem...'
cd blastem-highscore
git checkout master
git pull upstream master
git fetch upstream -t
git checkout highscore
git merge master
cd ..
echo

echo 'Syncing bsnes (old)...'
cd bsnes-old
git checkout master
git pull upstream master
git fetch upstream -t
git checkout highscore
git merge master
cd ..
echo

echo 'Syncing DeSmuME...'
cd desmume
git checkout master
git pull upstream master
git fetch upstream -t
git checkout highscore
git merge master
cd ..
echo

echo 'Syncing Kronos...'
cd kronos
git checkout extui-align
git pull upstream extui-align
git fetch upstream -t
git checkout highscore
git merge extui-align
cd ..
echo

popd
