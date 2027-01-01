#!/bin/sh
# The app's icon from assets/app/icon.svg (Chrome draws it): 400 px (LG's store size), and the package's icon.png 80 x 80 and
# largeIcon.png 130 x 130 (webOS: the two are the same picture in two sizes). Run: sh scripts/gen-app-icon.sh
# CHROME: the browser's program, where it is not the Mac's.
set -e
cd "$(dirname "$0")/.."
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
T=$(mktemp -d)
cp fonts/inter-600.ttf "$T/"
draw () {   # size file
	printf '<html><style>@font-face{font-family:Inter;font-weight:600;src:url(inter-600.ttf)}body{margin:0}svg{display:block;width:%spx;height:%spx}</style><body>%s</body></html>' "$1" "$1" "$(cat assets/app/icon.svg)" > "$T/icon.html"
	"$CHROME" --headless --disable-gpu --allow-file-access-from-files --hide-scrollbars --window-size="$1,$1" --screenshot="$PWD/assets/app/$2" "file://$T/icon.html" >/dev/null 2>&1
}
draw 400 icon-400.png
draw 130 largeIcon.png
draw 80 icon.png
# the mark in the corner of the home screen: the icon's house alone, white, with its shadow, on nothing
HOUSE=$(sed -n 's/.*<path id="house" [^>]*d="\([^"]*\)".*/\1/p' assets/app/icon.svg)
[ -n "$HOUSE" ] || { echo "no house in icon.svg"; exit 1; }
printf '<html><style>body{margin:0;background:transparent}svg{display:block;filter:drop-shadow(0 4px 10px rgba(0,0,0,.6))}</style><body><svg xmlns="http://www.w3.org/2000/svg" viewBox="9 8.6 112 112" width="224" height="224"><path fill="#fff" fill-rule="evenodd" d="%s"/></svg></body></html>' "$HOUSE" > "$T/mark.html"
"$CHROME" --headless --disable-gpu --hide-scrollbars --window-size=224,224 --default-background-color=00000000 --screenshot="$PWD/assets/glyphs/jurestv.png" "file://$T/mark.html" >/dev/null 2>&1
rm -r "$T"
echo "assets/app: icon-400.png largeIcon.png icon.png; assets/glyphs: jurestv.png"
