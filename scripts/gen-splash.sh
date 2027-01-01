#!/bin/sh
# The packaged start-up picture (assets/app/splash-default.jpg, 1920 x 1080): a glass tile with the icon's house and the
# name over muted slate. The TV shows it while the launcher starts. Run: sh scripts/gen-splash.sh
# CHROME: the browser's program, where it is not the Mac's.
set -e
cd "$(dirname "$0")/.."
CHROME=${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}
T=$(mktemp -d)
HOUSE=$(sed -n 's/.*<path id="house" fill-rule="evenodd" d="\([^"]*\)".*/\1/p' assets/app/icon.svg)
[ -n "$HOUSE" ] || { echo "no house in assets/app/icon.svg" >&2; exit 1; }
cp fonts/inter-600.ttf "$T/"
cat > "$T/splash.html" <<HTML
<html><head><style>
@font-face { font-family: Inter; font-weight: 600; src: url(inter-600.ttf); }
html, body { margin: 0; width: 1920px; height: 1080px; overflow: hidden; }
body { background: linear-gradient(160deg, #14171c 0%, #262b33 60%, #39404a 100%); display: flex; align-items: center; justify-content: center; }
div { width: 320px; height: 320px; border-radius: 76px; position: relative;
	background: linear-gradient(150deg, rgba(255, 255, 255, .24), rgba(255, 255, 255, .08) 55%, rgba(255, 255, 255, .14));
	box-shadow: 0 30px 80px rgba(0, 0, 0, .34), inset 0 1.5px 1px rgba(255, 255, 255, .55), inset 0 -1px 1px rgba(255, 255, 255, .20), inset 0 0 0 1px rgba(255, 255, 255, .14); }
svg { position: absolute; left: 0; top: 0; width: 320px; height: 320px; }
</style></head><body><div><svg viewBox="0 0 130 130">
<defs><linearGradient id="w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".95"/><stop offset="1" stop-color="#fff" stop-opacity=".62"/></linearGradient></defs>
<path transform="translate(20.8 3.3) scale(.68)" fill="url(#w)" fill-rule="evenodd" d="$HOUSE"/>
<text x="65" y="101" text-anchor="middle" font-family="Inter" font-weight="600" font-size="20" letter-spacing="-.3" fill="#fff" fill-opacity=".92">JuresTV</text></svg></div></body></html>
HTML
"$CHROME" --headless --disable-gpu --allow-file-access-from-files --hide-scrollbars --window-size=1920,1080 --screenshot="$T/splash.png" "file://$T/splash.html" >/dev/null 2>&1
# to JPEG in the browser too: its own JPEG screenshots are pressed so hard that the sky shows coloured bands
cat > "$T/jpeg.html" <<'HTML'
<body><script>
const i = new Image();
i.onload = () => { const c = document.createElement('canvas'); c.width = 1920; c.height = 1080; c.getContext('2d').drawImage(i, 0, 0); document.body.textContent = '[' + c.toDataURL('image/jpeg', .96) + ']'; };
i.src = 'splash.png';
</script></body>
HTML
"$CHROME" --headless --disable-gpu --allow-file-access-from-files --virtual-time-budget=5000 --dump-dom "file://$T/jpeg.html" 2>/dev/null | tr -d '\n' | sed 's/.*\[data:image\/jpeg;base64,\([^]]*\)\].*/\1/' | base64 -d > "$T/splash.jpg"
[ -s "$T/splash.jpg" ] || { echo "the picture was not drawn" >&2; exit 1; }
mv "$T/splash.jpg" assets/app/splash-default.jpg
rm -r "$T"
echo "assets/app/splash-default.jpg"
