#!/bin/bash

if [ ! -d cores-extra ]; then
  mkdir cores-extra
fi

pushd cores-extra

if [ -d 'blastem-highscore' ]; then
  echo 'Building BlastEm...'
  pushd blastem-highscore/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'bsnes-jg' ]; then
  echo 'Building bsnes JG...'
  pushd bsnes-jg/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'desmume' ]; then
  echo 'Building DeSmuME...'
  pushd desmume/desmume/src/frontend/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'Gearsystem' ]; then
  echo 'Building Gearsystem...'
  pushd Gearsystem/platforms/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'Kronos' ]; then
  echo 'Building Kronos...'
  pushd Kronos/yabause/src/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

popd
