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

ARCH=$(uname -m)

if [ $ARCH == "x86_64" ]; then
  JOB_NAME="flatpak"
elif [ $ARCH == "aarch64" ]; then
  JOB_NAME="flatpak-aarch64"
else
  echo "Unsupported architecture. Nightlies are only built for x86_64 and aarch64"
  exit 1
fi

rm -f repo.tar
rm -rf repo

curl --location --url "https://gitlab.gnome.org/api/v4/projects/16267/jobs/artifacts/main/raw/repo.tar?job=$JOB_NAME" --output repo.tar

tar xf repo.tar
rm -f repo.tar

flatpak build-update-repo repo
flatpak $FLATPAK_ARG remote-add highscore-nightly repo --no-gpg-verify
flatpak $FLATPAK_ARG install highscore-nightly app.drey.Highscore.Devel
