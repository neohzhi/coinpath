#!/usr/bin/env sh
# Run once from the project root. Keeps launcher/store source art out of the app bundle.
set -e
mkdir -p assets/launcher assets/extras
for f in coinpath_fullbleed_1024 coinpath_adaptive_foreground_1024 coinpath_adaptive_background_1024 coinpath_adaptive_monochrome_1024; do
  [ -f "assets/icons/$f.png" ] && mv "assets/icons/$f.png" assets/launcher/
done
[ -f assets/icons/coinpath_rounded_2048.png ] && mv assets/icons/coinpath_rounded_2048.png assets/extras/
echo "Done. assets/icons now holds only coinpath_rounded_1024.png (the one the app loads)."
