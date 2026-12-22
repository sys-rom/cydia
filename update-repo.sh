#!/bin/sh
# Regenerates the Cydia repo index. Put .deb files in debs/, then run ./update-repo.sh
set -e
cd "$(dirname "$0")"
dpkg-scanpackages -m debs /dev/null > Packages
bzip2 -kf Packages
gzip -kf9 Packages
{
cat <<H
Origin: iPhone Database
Label: iPhone Database
Suite: stable
Version: 1.0
Codename: ios
Architectures: iphoneos-arm
Components: main
Description: iPhone Database tweaks
H
echo "MD5Sum:"
for f in Packages Packages.bz2 Packages.gz; do echo " $(md5 -q $f) $(stat -f%z $f) $f"; done
echo "SHA256:"
for f in Packages Packages.bz2 Packages.gz; do echo " $(shasum -a 256 $f | cut -d' ' -f1) $(stat -f%z $f) $f"; done
} > Release
echo "Repo updated: $(grep -c '^Package:' Packages) package(s)"
