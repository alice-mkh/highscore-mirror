#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

if [ -d 'bsnes' ]; then
  echo 'Building bsnes...'
  pushd bsnes/bsnes
  make -j 4 \
      target=highscore \
      binary=library \
      build=performance \
      local=false \
      platform=linux
  sudo make -j 4 \
      target=highscore \
      binary=library \
      build=performance \
      libdir=/usr/lib64 \
      install \
      local=false \
      platform=linux
  popd
  echo
fi

if [ -d 'Genesis-Plus-GX' ]; then
  echo 'Building Genesis Plus GX...'
  pushd Genesis-Plus-GX/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'mednafen-highscore' ]; then
  echo 'Building Mednafen...'
  pushd mednafen-highscore/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'melonDS' ]; then
  echo 'Building melonDS...'
  pushd melonDS
  mkdir -p build
  pushd build
  cmake .. -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=/usr \
      -DCMAKE_INSTALL_LIBDIR=/usr/lib64 \
      -DBUILD_QT_SDL=OFF \
      -DENABLE_GDBSTUB=OFF \
      -DBUILD_HIGHSCORE=ON \
      -DENABLE_JIT=ON
  cmake --build . --parallel
  sudo cmake --install .
  popd
  popd
fi

if [ -d 'mgba' ]; then
  echo 'Building mGBA...'
  pushd mgba
  mkdir -p build
  pushd build
  cmake .. -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_INSTALL_PREFIX=/usr \
      -DENABLE_DEBUGGERS=OFF \
      -DUSE_EDITLINE=OFF \
      -DENABLE_GDB_STUB=OFF \
      -DUSE_ZLIB=OFF \
      -DUSE_MINIZIP=OFF \
      -DUSE_PNG=OFF \
      -DUSE_LIBZIP=OFF \
      -DUSE_SQLITE3=OFF \
      -DUSE_ELF=OFF \
      -DUSE_LUA=OFF \
      -DUSE_JSON_C=OFF \
      -DUSE_LZMA=OFF \
      -DUSE_DISCORD_RPC=OFF \
      -DENABLE_SCRIPTING=OFF \
      -DBUILD_QT=OFF \
      -DBUILD_SDL=OFF \
      -DBUILD_HIGHSCORE=ON \
      -DSKIP_LIBRARY=ON \
      -DM_CORE_GB=OFF
  cmake --build . --parallel
  sudo cmake --install .
  popd
  popd
  echo
fi

if [ -d 'mupen64plus-highscore' ]; then
  echo 'Building Mupen64Plus...'
  pushd mupen64plus-highscore
  ./build-deps.sh
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'nestopia' ]; then
  echo 'Building Nestopia JG...'
  pushd nestopia/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'picodrive' ]; then
  echo 'Building PicoDrive...'
  pushd picodrive/platform/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'prosystem' ]; then
  echo 'Building ProSystem JG...'
  pushd prosystem/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
  echo
fi

if [ -d 'SameBoy' ]; then
  echo 'Building SameBoy...'
  pushd SameBoy/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
fi

if [ -d 'stella' ]; then
  echo 'Building Stella...'
  pushd stella/src/os/highscore
  meson setup build --prefix=/usr --optimization=2
  meson compile -C build
  sudo meson install -C build
  popd
fi

popd
