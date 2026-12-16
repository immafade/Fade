#!/bin/sh
# Fade setup for a-Shell mini (or a-Shell). Paste there and press Return:
#   curl -fsSL https://immafade.github.io/Fade/setup.sh | sh
#
# Installs the pinned siboot build, downloads the Fade IPA, and opens siboot
# with Fade already selected, so its page shows "Install Fade".
#
# Both downloads are checked against the SHA-256 values below before anything
# in them is used. siboot.zip is the build siboot's own install.sh carries at
# the pinned commit; it is put in place by siboot's own update.place(), as
# install.sh does. The IPA becomes siboot's downloads/Custom.ipa, selected by
# siboot's own App.set_custom(), the same call its "Choose an IPA" makes.
# What siboot installs is a copy with siboot's signing key added inside the
# app (SharedSigningKey.der): Fade then signs its own updates with the
# certificate siboot signed it with, so Apple's certificate limit can't stop
# them. If the key can't be added, the checked IPA is installed as it is.
# A buyer's setup line comes from the key server, which fills in
# FADE_ACCESS_KEY: that key goes inside the app too (AccessKey.txt), so Fade
# gets its updates with it. This public copy leaves it empty.
# If the IPA can't be fetched or checked, siboot still opens and the guide's
# Install > Custom .ipa steps apply.
#
# siboot checks the VPN with a UDP echo that only LocalDevVPN answers.
# Karing's loopback is checked over TCP, so vpn() also accepts a TCP connection
# through 10.7.0.1 and makes siboot's VPN steps name Karing.
#
# Written within what siboot's install.sh found a-Shell's dash allows: no
# exit, no cd, no python3 -c, no heredoc; the Python is written with printf
# and siboot starts on the last line, once dash has read the whole script.
# Update FADE_URL and FADE_SHA256 with every app release
# (Fade/scripts/check-setup-script.py compares them with versions.json).
SIBOOT_COMMIT=8ef2e212193fe3d20e79e58c0f7a73be93ce2b32
SIBOOT_SHA256=6f696923727d3318984f2ee0fa9cc7e740f0f5f236e7f9ae34a75fd1739b7abe
SIBOOT_URL=https://raw.githubusercontent.com/FrizzleM/siboot/$SIBOOT_COMMIT/ashell/bin/siboot.zip
FADE_URL=https://github.com/immafade/Fade/releases/download/v0.1.84-build100/fade.-0.1.84-unsigned.ipa
FADE_SHA256=e7fc3563ed1ae828af922c702bab878cefb329764f38d1a6c52c217aec9eb9d1
FADE_ACCESS_KEY=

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
    'access = sys.argv[4] if len(sys.argv) > 4 else ""' \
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
    'def vpn(app, main):' \
    '    """siboot asks whether the VPN is on with a UDP echo, which only' \
    '    LocalDevVPN answers; Karing is checked over TCP. A TCP' \
    '    connection through 10.7.0.1 counts too, and siboot names both apps."""' \
    '    try:' \
    '        import socket' \
    '        from siboot import web' \
    '        from siboot.device import session' \
    '    except Exception:' \
    '        return' \
    '    q = chr(39)' \
    '    play = "Open Karing and turn it on, or connect LocalDevVPN."' \
    '    words = [("Connect LocalDevVPN", "Turn on the VPN"),' \
    '             ("Open LocalDevVPN and tap Connect.", play),' \
    '             ("Checking Wi-Fi and LocalDevVPN", "Checking Wi-Fi and the VPN"),' \
    '             ("Check LocalDevVPN", "Check the VPN"),' \
    '             ("2. LocalDevVPN: Connect, on Wi-Fi", "2. VPN on (Karing), on Wi-Fi"),' \
    '             (q + "LocalDevVPN" + q, q + "VPN" + q)]' \
    '' \
    '    def fix(x):' \
    '        if isinstance(x, bytes):' \
    '            return fix(x.decode("utf-8")).encode("utf-8")' \
    '        if isinstance(x, str):' \
    '            for old, new in words:' \
    '                x = x.replace(old, new)' \
    '            return x' \
    '        if isinstance(x, (list, tuple)):' \
    '            return type(x)(fix(v) for v in x)' \
    '        if isinstance(x, dict):' \
    '            return {k: fix(v) for k, v in x.items()}' \
    '        return x' \
    '' \
    '    echo = session.udp_echo' \
    '' \
    '    def reaches(host, data, wait):' \
    '        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)' \
    '        s.settimeout(min(wait, 0.6))' \
    '        try:' \
    '            s.connect((host, session.PAIRING_PORT))' \
    '            return True' \
    '        except OSError:' \
    '            pass' \
    '        finally:' \
    '            s.close()' \
    '        return echo(host, data, wait)' \
    '' \
    '    session.udp_echo = reaches' \
    '    session.NO_VPN = "The VPN is off. " + play' \
    '    session.NO_ROUTE = "No connection to this iPhone. Join Wi-Fi and turn on the VPN."' \
    '' \
    '    def wrap(owner, name):' \
    '        original = getattr(owner, name, None)' \
    '        if original is None:' \
    '            return' \
    '' \
    '        def wrapped(*args, **kw):' \
    '            return fix(original(*fix(args), **fix(kw)))' \
    '        setattr(owner, name, wrapped)' \
    '' \
    '    for owner, name in ((app.App, "guide"), (app.App, "status"),' \
    '                        (app.Failure, "__init__"), (main, "checklist")):' \
    '        wrap(owner, name)' \
    '    real = web.pkgutil' \
    '' \
    '    class Page:' \
    '        def __getattr__(self, name):' \
    '            return getattr(real, name)' \
    '' \
    '        def get_data(self, package, name):' \
    '            data = real.get_data(package, name)' \
    '            return fix(data) if data and name.endswith(".html") else data' \
    '' \
    '    web.pkgutil = Page()' \
    '' \
    '' \
    'def keyed(ipa, out):' \
    '    """A copy of the checked IPA with siboot’s signing key inside the app, as' \
    '    SharedSigningKey.der, and the buyer’s Fade key as AccessKey.txt. Fade' \
    '    then signs its updates with the certificate siboot signs it with, needs' \
    '    no room for one of its own, and gets its updates with that key."""' \
    '    extra = {}' \
    '    try:' \
    '        from siboot import crypto' \
    '        from siboot.apple import portal' \
    '        key = crypto.rsa_to_der(portal.load_or_create_key())' \
    '        if key:' \
    '            extra["SharedSigningKey.der"] = key' \
    '    except Exception as e:' \
    '        print("siboot" + chr(39) + "s key wasn" + chr(39) + "t shared (%s)." % e)' \
    '    if access:' \
    '        extra["AccessKey.txt"] = access.encode()' \
    '    try:' \
    '        import shutil' \
    '        import zipfile' \
    '        with zipfile.ZipFile(ipa) as z:' \
    '            names = z.namelist()' \
    '        apps = sorted(set(n.split("/")[1] for n in names if n.startswith("Payload/")' \
    '                          and n.count("/") >= 2 and n.split("/")[1].endswith(".app")))' \
    '        if len(apps) != 1:' \
    '            return ipa' \
    '        added = {"Payload/%s/%s" % (apps[0], k): v for k, v in extra.items()}' \
    '        added = {k: v for k, v in added.items() if k not in names}' \
    '        if not added:' \
    '            return ipa' \
    '        shutil.copyfile(ipa, out)' \
    '        with zipfile.ZipFile(out, "a") as z:' \
    '            for name in sorted(added):' \
    '                z.writestr(name, added[name])' \
    '        return out' \
    '    except Exception as e:' \
    '        print("Fade wasn" + chr(39) + "t prepared (%s)." % e)' \
    '        return ipa' \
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
    '    try:' \
    '        vpn(app, main)' \
    '    except Exception as e:' \
    '        print("VPN check unchanged (%s)." % e)' \
    '    ipa = os.path.join(catalog.downloads_dir(), "Custom.ipa")' \
    '    got = os.path.join(work, "fade.ipa")' \
    '    if digest(got) == fade_sha:' \
    '        os.makedirs(catalog.downloads_dir(), exist_ok=True)' \
    '        os.replace(got, ipa)' \
    '    if digest(ipa) == fade_sha:' \
    '        chosen = keyed(ipa, os.path.join(catalog.downloads_dir(), "fade.ipa"))' \
    '' \
    '        class Fade(app.App):' \
    '            def __init__(self):' \
    '                super().__init__()' \
    '                try:' \
    '                    self.set_custom(chosen)' \
    '                except Exception as e:' \
    '                    print("Fade isn" + chr(39) + "t selected (%s)." % e)' \
    '                    print("Choose Install > Custom .ipa.")' \
    '        app.App = Fade' \
    '        print("Fade is ready: tap Install Fade")' \
    '    else:' \
    '        print("Couldn" + chr(39) + "t download Fade. In siboot,")' \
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
  echo "Downloading Fade ..."
  curl -fsSL --connect-timeout 20 -o "$WORK/fade.ipa" "$FADE_URL"
fi
if [ "$ok" = 1 ]; then
  python3 "$WORK/open.py" "$WORK" "$SIBOOT_SHA256" "$FADE_SHA256" "$FADE_ACCESS_KEY"
fi
