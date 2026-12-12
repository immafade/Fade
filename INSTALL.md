# Install fade.

Guide 74 · App 0.1.56 (60). [Phone-friendly guide](https://immafade.github.io/Fade/).

You need an iPhone on iOS 27 or later, Wi-Fi, your Apple Account and your iPhone passcode. This way of installing is still being tested.

## Already installed?

Open **fade. → Settings → Updates → Check for Updates → Install Update**. Stay on Wi-Fi. Do not delete the app.

## 1. Get two apps

- [a-Shell mini](https://apps.apple.com/app/a-shell-mini/id1543537943)
- [Karing](https://apps.apple.com/app/karing/id6472431552)

Then set up the VPN:

1. Open Karing. Skip any profile or server steps.
2. Tap **Settings → TUN**. In **Loopback Address**, type **10.7.0.1**. Type it even if it already shows in grey.
3. In Karing's **Settings**, turn on **Always-on Connection**.
4. Go back to Karing's home screen and tap the connect button. Tap **Allow** if asked.
5. Stay on Wi-Fi.

Already have LocalDevVPN? Keep using it. Open it and tap **Connect** instead.

## 2. Start the installer

Open a-Shell mini, paste this and press Return:

`curl -fsSL https://immafade.github.io/Fade/setup.sh | sh`

Tap **Allow** if asked about Local Network. Wait for the installer screen.

## 3. Install fade.

1. Tap **Install fade.**
2. Leave the small video playing.
3. When asked, open **Settings → Privacy & Security → Developer Mode → Pair with siboot**. Enter your passcode and the code shown.
4. Go back to a-Shell mini and sign in with your Apple Account.
5. Keep a-Shell mini open until it finishes.

## Or install with a Mac

Instead of steps 1 to 3, you can use Fade for Mac. It needs macOS 26.

1. Download [Fade for Mac](https://github.com/immafade/Fade-for-Mac/releases/latest/download/Fade.dmg). Open it and drag Fade to **Applications**.
2. Open Fade. If macOS can't check it, open **System Settings → Privacy & Security** and click **Open Anyway**.
3. Plug the iPhone into the Mac. Unlock it and tap **Trust**.
4. On the iPhone, turn on **Settings → Privacy & Security → Developer Mode** and let it restart.
5. In Fade, click **↓** next to your iPhone in the sidebar.
6. Sign in with your Apple Account, click **Install** and enter the code Apple sends. Keep the iPhone unlocked.
7. On the iPhone, open **Settings → General → VPN & Device Management** and trust your Apple Account.
8. Get Karing and set it up as in "1. Get two apps", then turn it on. Already have LocalDevVPN? Connect it instead.

## 4. Pair your iPhone

1. Open fade. and allow **Local Network** and **Location**.
2. Tap the status at the top left, then **Device Setup → Pair This iPhone**.
3. Tap **Begin Pairing**.
4. Open **Settings → Privacy & Security → Developer Mode → Pair with fade.** and enter the code.
5. Go back to fade. and wait for it to confirm.

## 5. Keep fade. working

1. Open **Settings → Signing & Renewal**.
2. Sign in with the same Apple Account you installed with.
3. Turn on **Renew Automatically**.

Open fade. on Wi-Fi every few days so it does not expire.

## Update fade.

1. Tap **Stop & Restore** if a location is running.
2. Open **Settings → Updates → Check for Updates → Install Update**. Stay on Wi-Fi.
3. Using LocalDevVPN? Turn it off yourself afterwards.

## Set a place or take a route

1. Search with **Where to?** and pick a place.
2. Tap **Set Location**, or **Walk, Drive or Cycle** then **Start**.
3. When finished, tap **Stop & Restore** and wait until your real location is back.

Keep the VPN on until then.

## Starting on 4G or 5G

1. Start your location.
2. Turn mobile data off and go back to fade.
3. When fade. shows **Turn Mobile Data Back On**, turn it on and tap **Done**.

Waiting more than a minute? Cancel and turn mobile data back on.

## If you get stuck

**Developer Mode:** open Settings → Privacy & Security → Developer Mode. Turn it on and restart if asked. Then turn the VPN on and paste the setup command into a-Shell mini again. Asked to trust a developer? Open Settings → General → VPN & Device Management.

**No Install fade. button:** paste the setup command again on Wi-Fi. Still missing? In the installer, choose **Install → Custom .ipa**, then paste the link below and tap **Get**, or tap **Choose an IPA** and pick the file from this kit.

`https://github.com/immafade/Fade/releases/download/v0.1.56-build60/fade.-0.1.56-unsigned.ipa`

**Asked to use an App ID:** tap **Install**. fade. needs one App ID the first time you install it with an Apple Account. Updates use the same one. No App IDs left? Wait for the date shown, or use another Apple Account.

**Update or renewal fails:** check Wi-Fi and the VPN are on. Tap Stop & Restore first. Sign in with the same Apple Account. Still failing? Paste the setup command into a-Shell mini again and tap **Install fade.** Do not delete fade.: you would lose your saved places. Do not revoke certificates or delete other apps.

**Location will not start:** open Karing and turn it on (or connect LocalDevVPN). In Karing, check **Settings → TUN → Loopback Address** says 10.7.0.1 in black. Open Settings → Help & Feedback → Connection Health and follow the repair steps. Do not delete the app.

**Real location is not back:** keep fade. open and the VPN on. Tap **Try Again** if shown.

## Downloads

[fade. IPA](https://github.com/immafade/Fade/releases/download/v0.1.56-build60/fade.-0.1.56-unsigned.ipa) · [Offline kit, guide 74](https://github.com/immafade/Fade/releases/download/v0.1.56-build60/fade.-install-kit-74.zip) · [Checksums](https://immafade.github.io/Fade/SHA256SUMS.txt) · [Privacy](https://immafade.github.io/Fade/privacy.html)

Enter your Apple password only in the installer or in fade., never on a website.
