#!/bin/sh
# fade. setup for a-Shell mini (or a-Shell). Paste there and press Return:
#   curl -fsSL https://immafade.github.io/Fade/setup.sh | sh
#
# Installs the pinned siboot build, downloads the fade. IPA, and opens siboot
# with fade. already selected, so its page shows "Install fade.".
#
# Both downloads are checked against the SHA-256 values below before anything
# in them is used. siboot.zip is the build siboot's own install.sh carries at
# the pinned commit; it is put in place by siboot's own update.place(), as
# install.sh does. The IPA becomes siboot's downloads/Custom.ipa, selected by
# siboot's own App.set_custom(), the same call its "Choose an IPA" makes.
# If the IPA can't be fetched or checked, siboot still opens and the guide's
# Install > Custom .ipa steps apply.
#
# Written within what siboot's install.sh found a-Shell's dash allows: no
# exit, no cd, no python3 -c, no heredoc; the Python is written with printf
# and siboot starts on the last line, once dash has read the whole script.
# Update FADE_URL and FADE_SHA256 with every app release
# (Fade/scripts/check-setup-script.py compares them with versions.json).
SIBOOT_COMMIT=8ef2e212193fe3d20e79e58c0f7a73be93ce2b32
SIBOOT_SHA256=6f696923727d3318984f2ee0fa9cc7e740f0f5f236e7f9ae34a75fd1739b7abe
SIBOOT_URL=https://raw.githubusercontent.com/FrizzleM/siboot/$SIBOOT_COMMIT/ashell/bin/siboot.zip
FADE_URL=https://github.com/immafade/Fade/releases/download/v0.1.28-build31/fade.-0.1.28-unsigned.ipa
FADE_SHA256=f362f78b1359b2c35a26e0f9145aeaa3c9d854f070b79536f8bcc7a6f3b87dbb

DOCS="$HOME/Documents"
WORK="$DOCS/.siboot/fade-setup"
ok=1
if [ "$TERM_PROGRAM" != "a-Shell" ]; then
  echo "This line runs in a-Shell mini, free on the"
  echo "App Store. Open it and paste the line there:"
  echo "  curl -fsSL https://immafade.github.io/Fade/setup.sh | sh"
  ok=0
fi
if [ "$ok" = 1 ]; then
  rm -rf "$WORK"
  if ! mkdir -p "$WORK" "$DOCS/bin" 2>/dev/null; then
    echo "Setup can't write in $DOCS."
    ok=0
  fi
fi
if [ "$ok" = 1 ]; then
  printf '%s\n' \
    'import hashlib' \
    'import os' \
    'import sys' \
    '' \
    'work, siboot_sha, fade_sha = sys.argv[1:4]' \
    'added = []' \
    '' \
    '' \
    'def digest(path):' \
    '    h = hashlib.sha256()' \
    '    try:' \
    '        with open(path, "rb") as f:' \
    '            while True:' \
    '                piece = f.read(1 << 20)' \
    '                if not piece:' \
    '                    return h.hexdigest()' \
    '                h.update(piece)' \
    '    except OSError:' \
    '        return ""' \
    '' \
    '' \
    'def use(build):' \
    '    """Imports of siboot come from `build` alone (a-Shell keeps modules' \
    '    loaded from one command to the next)."""' \
    '    for name in [m for m in sys.modules if m == "siboot" or m.startswith("siboot.")]:' \
    '        del sys.modules[name]' \
    '    while added:' \
    '        path = added.pop()' \
    '        if path in sys.path:' \
    '            sys.path.remove(path)' \
    '    sys.path.insert(0, build)' \
    '    added.append(build)' \
    '' \
    '' \
    'def run():' \
    '    build = os.path.join(work, "siboot.zip")' \
    '    if digest(build) != siboot_sha:' \
    '        print("Couldn" + chr(39) + "t download siboot. Check")' \
    '        print("Wi-Fi and paste the line again.")' \
    '        return 1' \
    '    use(build)' \
    '    from siboot import update' \
    '    version = update.place(build, siboot_sha)' \
    '    placed = update.current()' \
    '    if not placed:' \
    '        print("siboot wasn" + chr(39) + "t installed whole.")' \
    '        print("Paste the line again.")' \
    '        return 1' \
    '    print("siboot %s is installed." % version)' \
    '    use(placed)' \
    '    from siboot import app, catalog, main, state' \
    '    ipa = os.path.join(catalog.downloads_dir(), "Custom.ipa")' \
    '    got = os.path.join(work, "fade.ipa")' \
    '    if digest(got) == fade_sha:' \
    '        os.makedirs(catalog.downloads_dir(), exist_ok=True)' \
    '        os.replace(got, ipa)' \
    '    if digest(ipa) == fade_sha:' \
    '        class Fade(app.App):' \
    '            def __init__(self):' \
    '                super().__init__()' \
    '                try:' \
    '                    self.set_custom(ipa)' \
    '                except Exception as e:' \
    '                    print("fade. isn" + chr(39) + "t selected (%s)." % e)' \
    '                    print("Choose Install > Custom .ipa.")' \
    '        app.App = Fade' \
    '        print("fade. is ready: tap Install fade.")' \
    '    else:' \
    '        print("Couldn" + chr(39) + "t download fade. In siboot,")' \
    '        print("choose Install > Custom .ipa and")' \
    '        print("paste the link from the guide.")' \
    '    print("")' \
    '    state.remove_tree(work)' \
    '    code = main.main([])' \
    '    if code == main.UPDATED:' \
    '        print("Type siboot to open it.")' \
    '        return 0' \
    '    return code' \
    '' \
    '' \
    'try:' \
    '    code = run()' \
    'except Exception as e:' \
    '    print("Setup stopped: %s" % e)' \
    '    print("Paste the line again, or follow the")' \
    '    print("guide" + chr(39) + "s Install > Custom .ipa steps.")' \
    '    code = 1' \
    'sys.exit(code)' \
    > "$WORK/open.py"
  echo "Downloading siboot 2.1.0..."
  curl -fsSL --connect-timeout 20 -o "$WORK/siboot.zip" "$SIBOOT_URL"
  echo "Downloading fade. ..."
  curl -fsSL --connect-timeout 20 -o "$WORK/fade.ipa" "$FADE_URL"
fi
if [ "$ok" = 1 ]; then
  python3 "$WORK/open.py" "$WORK" "$SIBOOT_SHA256" "$FADE_SHA256"
fi
