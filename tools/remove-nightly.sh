#!/bin/bash

if [ "$1" == "-h" ] || [ "$1" == "--help" ]; then
  echo "Usage: ./install-nightly [-u|--user] [-s|--system]"
  exit 0
fi

if [ "$1" == "-u" ] || [ "$1" == "--user" ]; then
  FLATPAK_ARG="--user"
elif [ "$1" == "-s" ] || [ "$1" == "--system" ]; then
  FLATPAK_ARG="--system"
else
  FLATPAK_ARG=""
fi

flatpak $FLATPAK_ARG remove app.drey.Highscore.Devel
flatpak $FLATPAK_ARG remote-delete highscore-nightly

rm -rf repo
