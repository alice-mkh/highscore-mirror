#!/bin/bash

if [ ! -d cores-extra ]; then
  mkdir cores-extra
fi

pushd cores-extra

rm -rf blastem-highscore/highscore/build
rm -rf bsnes-jg/highscore/build
rm -rf desmume/desmume/src/frontend/highscore/build
rm -rf Gearsystem/platforms/highscore/build
rm -rf Kronos/yabause/src/highscore/build

popd
