#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

echo "Building bsnes..."
pushd bsnes/bsnes
make -j 4 target=highscore binary=library build=performance local=false platform=linux
sudo make target=highscore binary=library build=performance libdir=/usr/lib64 install local=false platform=linux
popd
echo

echo "Building Gearsystem..."
pushd Gearsystem/platforms/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building Genesis Plus GX..."
pushd Genesis-Plus-GX/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building Mednafen..."
pushd mednafen-highscore/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building melonDS..."
pushd melonDS
mkdir build
cd build
cmake .. -DBUILD_QT_SDL=OFF -DBUILD_HIGHSCORE=ON -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=RelWithDebInfo -DENABLE_JIT=ON
cmake --build . --parallel
sudo cmake --install .
cd ..
popd

echo "Building mGBA..."
pushd mgba
mkdir build
cd build
cmake .. -DENABLE_DEBUGGERS=OFF -DUSE_EDITLINE=OFF -DENABLE_GDB_STUB=OFF -DUSE_ZLIB=OFF -DUSE_MINIZIP=OFF -DUSE_PNG=OFF -DUSE_LIBZIP=OFF -DUSE_SQLITE3=OFF -DUSE_ELF=OFF -DUSE_LUA=OFF -DUSE_JSON_C=OFF -DUSE_LZMA=OFF -DUSE_DISCORD_RPC=OFF -DENABLE_SCRIPTING=OFF -DBUILD_QT=OFF -DBUILD_SDL=OFF -DBUILD_HIGHSCORE=ON -DSKIP_LIBRARY=ON -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build . --parallel
sudo cmake --install .
cd ..
popd
echo

echo "Building Mupen64Plus..."
pushd mupen64plus-highscore
./build-deps.sh
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building Nestopia JG..."
pushd nestopia/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building PicoDrive..."
pushd picodrive/platform/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building Prosystem JG..."
pushd prosystem/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building SameBoy..."
pushd SameBoy/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd

echo "Building Stella..."
pushd stella/src/os/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd

popd
