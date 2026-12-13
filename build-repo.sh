#!/usr/bin/env bash
# Build the flat APT repository for the OU apps.
#
# It collects the newest .deb of every OU app from the neighbouring repo
# checkouts, then regenerates the Packages/Release metadata.  Serve the
# directory over HTTPS (GitHub Pages) or point apt at it with file:.
set -euo pipefail
cd "$(dirname "$0")"

rm -f ./*.deb
# newest .deb per package name
for deb in ../ou-file-manager/dist/*.deb ../ou-terminal/dist/*.deb ../ou-clip/dist/*.deb \
           ../ou-desktop/dist/*.deb ../ou-update-manager/dist/*.deb ../ou-themes/dist/*.deb \
           ../drivers/debs/*.deb; do
    [ -e "$deb" ] || continue
    pkg="$(dpkg-deb -f "$deb" Package)"
    newver="$(dpkg-deb -f "$deb" Version)"
    old="$(ls ./${pkg}_*.deb 2>/dev/null | head -1 || true)"
    if [ -n "$old" ]; then
        oldver="$(dpkg-deb -f "$old" Version)"
        dpkg --compare-versions "$newver" gt "$oldver" || continue
        rm -f "$old"
    fi
    cp -f "$deb" .
done

apt-ftparchive packages . > Packages
gzip -kf Packages
apt-ftparchive \
    -o APT::FTPArchive::Release::Origin="OU Linux" \
    -o APT::FTPArchive::Release::Label="OU Linux apps" \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="ou" \
    -o APT::FTPArchive::Release::Architectures="amd64" \
    -o APT::FTPArchive::Release::Components="main" \
    release . > Release

echo "repo ready: $(ls ./*.deb | wc -l) package(s)"
ls -1 ./*.deb
