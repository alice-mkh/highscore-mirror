#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

echo "Building bsnes (old)..."
pushd bsnes-old/bsnes
make -j 4 target=highscore binary=library build=performance local=false platform=linux
sudo make target=highscore binary=library build=performance libdir=/usr/lib64 install local=false platform=linux
popd
echo

echo "Building Kronos..."
pushd Kronos/yabause/src/highscore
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

popd
