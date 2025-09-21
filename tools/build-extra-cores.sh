#!/bin/bash

if [ ! -d cores ]; then
  mkdir cores
fi

pushd cores

echo "Building BlastEm..."
pushd blastem-highscore/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
popd
echo

echo "Building bsnes JG..."
pushd bsnes-jg/highscore
meson setup build --prefix=/usr --optimization=2
ninja -C build
sudo ninja -C build install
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
