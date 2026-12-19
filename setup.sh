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
# siboot 2.3.0 reaches the iPhone through WireGuard's Loopback tunnel and
# answers it itself while it runs; its page shows how to set it up. It checks
# the tunnel with a TCP connection through 10.7.0.1 that comes back to it,
# as LocalDevVPN's does too.
# loopback() swaps siboot's published WireGuard keys for a pair made once for
# this iPhone (kept in .siboot/fade-loopback.key); the Loopback.conf siboot
# saves gets them, and the app gets the same pair as Loopback.key.
# amnezia() has siboot's page, messages and App Store button name AmneziaWG,
# which imports the same Loopback.conf and keeps running with mobile data
# off; only words change, in memory, never siboot's files or checks.
#
# Written within what siboot's install.sh found a-Shell's dash allows: no
# exit, no cd, no python3 -c, no heredoc; the Python is written with printf
# and siboot starts on the last line, once dash has read the whole script.
# Update FADE_URL and FADE_SHA256 with every app release
# (Fade/scripts/check-setup-script.py compares them with versions.json).
SIBOOT_COMMIT=899a48652c096baa0ba36c8c0f28a6638e30c7c1
SIBOOT_SHA256=c8e62ecf1ae624e983804e6ea9fc82d3b178299eded77ee99ffba720d6812337
SIBOOT_URL=https://raw.githubusercontent.com/FrizzleM/siboot/$SIBOOT_COMMIT/ashell/bin/siboot.zip
FADE_URL=https://github.com/immafade/Fade/releases/download/v0.1.101-build119/fade.-0.1.101-unsigned.ipa
FADE_SHA256=55a2d6fd3457001ccaa25ad979c1eb1256bd2ae9cf6924489305573fdec448b1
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
    'def loopback():' \
    '    """siboot comes with SideStore keys that everyone knows: with them, any' \
    '    app holding the port could answer WireGuard. So siboot answers with keys' \
    '    made once for this iPhone and kept in its folder. The Loopback.conf it' \
    '    saves gets them, and Fade gets the same pair inside the app' \
    '    (Loopback.key), so one Loopback tunnel serves both. Returns the pair."""' \
    '    import base64' \
    '    from siboot import crypto, state' \
    '    from siboot.device import wireguard' \
    '    path = os.path.join(state.home(), "fade-loopback.key")' \
    '    try:' \
    '        with open(path, "rb") as f:' \
    '            keys = f.read()' \
    '    except OSError:' \
    '        keys = b""' \
    '    if len(keys) != 64:' \
    '        made = bytearray(os.urandom(64))' \
    '        for start in (0, 32):' \
    '            made[start] &= 248' \
    '            made[start + 31] = (made[start + 31] & 127) | 64' \
    '        keys = bytes(made)' \
    '        os.makedirs(state.home(), exist_ok=True)' \
    '        with open(path + ".new", "wb") as f:' \
    '            f.write(keys)' \
    '        os.chmod(path + ".new", 0o600)' \
    '        os.replace(path + ".new", path)' \
    '    server, client = keys[:32], keys[32:]' \
    '    client_public = crypto.x25519_private(client)[1]' \
    '    server_public = crypto.x25519_private(server)[1]' \
    '    base = wireguard.Reflector' \
    '' \
    '    class Reflector(base):' \
    '        def __init__(self, host=wireguard.HOST, port=wireguard.PORT, private=None, peer=None):' \
    '            base.__init__(self, host, port, server, client_public)' \
    '    wireguard.Reflector = Reflector' \
    '    wireguard.SERVER_PRIVATE, wireguard.CLIENT_PUBLIC = server, client_public' \
    '    wireguard.CONFIG = ("[Interface]\nPrivateKey = %s\nAddress = 10.7.0.10/24\n\n[Peer]\nPublicKey = %s\n"' \
    '                        "AllowedIPs = 10.7.0.1/32\nEndpoint = 127.0.0.1:51820\n"' \
    '                        % (base64.b64encode(client).decode(), base64.b64encode(server_public).decode()))' \
    '    return keys' \
    '' \
    '' \
    '' \
    'def amnezia_words(text):' \
    '    """siboot’s words with AmneziaWG for WireGuard: AmneziaWG imports the same' \
    '    Loopback.conf and keeps running with mobile data off, so the guide names' \
    '    it. What siboot says only of WireGuard (it stops in Airplane Mode) goes."""' \
    '    import re' \
    '    text = re.sub(r"WireGuard works only while siboot runs, and stops in Airplane Mode, "' \
    '                  r"so Mobile Data Mode can.t use it\.", "Loopback works only while siboot runs. Install on Wi-Fi.", text)' \
    '    text = re.sub(r":\s*WireGuard stops in Airplane Mode, so Mobile Data Mode can.t use it\.", ".", text)' \
    '    return text.replace("WireGuard", "AmneziaWG")' \
    '' \
    '' \
    'def amnezia():' \
    '    """siboot’s page, messages and App Store button name AmneziaWG. Only words' \
    '    change, in memory: siboot’s files, its checks and the names it compares' \
    '    stay as they are, and nothing here stops setup."""' \
    '    try:' \
    '        from siboot import loopback as tunnel' \
    '        tunnel.WIREGUARD_STORE = "https://apps.apple.com/app/amneziawg/id6478942365"' \
    '    except Exception:' \
    '        pass' \
    '    try:' \
    '        from siboot.device import session' \
    '        for name in ("NO_VPN", "NO_ROUTE", "WIREGUARD_TAKEN", "MOBILE_DATA_WIREGUARD"):' \
    '            if isinstance(getattr(session, name, None), str):' \
    '                setattr(session, name, amnezia_words(getattr(session, name)))' \
    '    except Exception:' \
    '        pass' \
    '    try:' \
    '        from siboot import app' \
    '        guide = app.route_guide' \
    '' \
    '        def route_guide(why):' \
    '            found = guide(why)' \
    '            try:' \
    '                found["steps"] = [amnezia_words(s) for s in found["steps"]]' \
    '            except Exception:' \
    '                pass' \
    '            return found' \
    '        app.route_guide = route_guide' \
    '    except Exception:' \
    '        pass' \
    '    try:' \
    '        from siboot import main' \
    '        checklist = main.checklist' \
    '        main.checklist = lambda *a, **k: [amnezia_words(s) for s in checklist(*a, **k)]' \
    '    except Exception:' \
    '        pass' \
    '    try:' \
    '        from siboot import web' \
    '        files = web.pkgutil' \
    '' \
    '        class Files:' \
    '            def __getattr__(self, name):' \
    '                return getattr(files, name)' \
    '' \
    '            def get_data(self, package, resource):' \
    '                data = files.get_data(package, resource)' \
    '                if resource == "web.html" and data:' \
    '                    page = amnezia_words(data.decode("utf-8"))' \
    '                    page = page.replace("+ d.via :", "+ d.via.replace(/WireGuard/, \"AmneziaWG\") :")' \
    '                    data = page.encode("utf-8")' \
    '                return data' \
    '        web.pkgutil = Files()' \
    '    except Exception:' \
    '        pass' \
    '' \
    '' \
    'def keyed(ipa, out, loopback_keys):' \
    '    """A copy of the checked IPA with siboot’s signing key inside the app, as' \
    '    SharedSigningKey.der, the buyer’s Fade key as AccessKey.txt and the' \
    '    Loopback keys as Loopback.key. Fade then signs its updates with the' \
    '    certificate siboot signs it with, needs no room for one of its own,' \
    '    gets its updates with that key and answers the same Loopback tunnel."""' \
    '    extra = {"Loopback.key": loopback_keys}' \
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
    '    keys = loopback()' \
    '    amnezia()' \
    '    ipa = os.path.join(catalog.downloads_dir(), "Custom.ipa")' \
    '    got = os.path.join(work, "fade.ipa")' \
    '    if digest(got) == fade_sha:' \
    '        os.makedirs(catalog.downloads_dir(), exist_ok=True)' \
    '        os.replace(got, ipa)' \
    '    if digest(ipa) == fade_sha:' \
    '        chosen = keyed(ipa, os.path.join(catalog.downloads_dir(), "fade.ipa"), keys)' \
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
    '        print("Paste the line again to open it.")' \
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
  echo "Downloading siboot 2.3.0..."
  curl -fsSL --connect-timeout 20 -o "$WORK/siboot.zip" "$SIBOOT_URL"
  echo "Downloading Fade ..."
  curl -fsSL --connect-timeout 20 -o "$WORK/fade.ipa" "$FADE_URL"
fi
if [ "$ok" = 1 ]; then
  python3 "$WORK/open.py" "$WORK" "$SIBOOT_SHA256" "$FADE_SHA256" "$FADE_ACCESS_KEY"
fi
