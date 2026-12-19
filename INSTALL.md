# Get Fade on your iPhone

Guide 88 · App 0.1.101 (119). The same steps, with buttons: [the Fade guide](https://immafade.github.io/Fade/).

You need an iPhone on iOS 27 or later, Wi-Fi, your Apple Account and your iPhone passcode. The download is free.

## Already have Fade?

Open **Fade → Settings → Updates → Check for Updates → Update Now** (Install Update in older versions). Stay on Wi-Fi. Do not delete the app.

## Install on iPhone

### 1. Get two free apps

- [a-Shell mini](https://apps.apple.com/app/a-shell-mini/id1543537943)
- [AmneziaWG](https://apps.apple.com/app/amneziawg/id6478942365)

Stay on Wi-Fi.

### 2. Start the installer

Open a-Shell mini, paste this and press Return:

`curl -fsSL https://immafade.github.io/Fade/setup.sh | sh`

Tap **Allow** if asked about Local Network. Wait for the installer screen.

### 3. Turn on Loopback

The installer shows **Turn on Loopback** the first time.

1. Tap **Set up Loopback**, then **Save Loopback.conf**.
2. Open AmneziaWG. Tap **+ → Create from file or archive**.
3. Pick **Loopback.conf** in **On My iPhone → a-Shell mini → siboot**. Tap **Allow**.
4. Turn **Loopback** on and go back to a-Shell mini.

Leave Loopback on. Only Fade uses it, so your other apps work as normal. AmneziaWG already has a Loopback? Delete it first.

### 4. Install Fade

1. Tap **Install Fade**
2. Leave the small video playing.
3. When asked, open **Settings → Privacy & Security → Developer Mode → Pair with siboot**. Enter your passcode and the code shown.
4. Go back to a-Shell mini and sign in with your Apple Account.
5. Keep a-Shell mini open until it finishes.

## Or install with a Mac

Fade for Mac installs the iPhone app for you. It needs macOS 26.

1. Download [Fade for Mac](https://github.com/immafade/Fade-for-Mac/releases/latest/download/Fade.dmg). Open it and drag Fade to **Applications**.
2. Open Fade. If macOS can't check it, open **System Settings → Privacy & Security** and click **Open Anyway**.
3. Plug the iPhone into the Mac. Unlock it and tap **Trust**.
4. On the iPhone, turn on **Settings → Privacy & Security → Developer Mode** and let it restart.
5. In Fade for Mac, click **↓** next to your iPhone in the sidebar.
6. Sign in with your Apple Account, click **Install** and enter the code Apple sends. Keep the iPhone unlocked.
7. On the iPhone, open **Settings → General → VPN & Device Management** and trust your Apple Account.
8. On the iPhone, get [AmneziaWG](https://apps.apple.com/app/amneziawg/id6478942365). Open Fade, tap the status at the top left, then **Add Loopback File**. Pick **AmneziaWG**, tap **Allow** and turn **Loopback** on.

## Set up Fade

Do this once, right after installing.

**Start your free trial**

1. Open Fade. Allow **Local Network** and **Location**.
2. If Fade asks, tap **Start free trial**. You get 3 days free, then $7.99 a month.
3. Have a key? Tap **Enter license key** instead.

**Pair your iPhone**

1. Tap the status at the top left, then **Device Setup → Pair This iPhone**.
2. Tap **Begin Pairing**.
3. Open **Settings → Privacy & Security → Developer Mode → Pair with fade.** Enter the code.
4. Go back to Fade and wait for it to confirm.

**Keep Fade working**

1. In Fade, open **Settings → Signing & Renewal**.
2. Sign in with the same Apple Account you installed with. Fade then renews itself.

Open Fade on Wi-Fi every few days so it does not expire.

## Use Fade

Turn Loopback on in AmneziaWG first (or your other VPN app). Then:

1. Search with **Where to?** and tap a place, or drop a pin on the map.
2. Tap **Set Location**. Or tap **Walk, Drive or Cycle**, then **Start**.
3. When you're done, tap **Stop & Restore** and wait until your real location is back.

Keep it on until then.

**Starting on 4G or 5G**

Turn Loopback on in AmneziaWG. Then follow the steps Fade shows: turn mobile data off, then on for 5 seconds, then off again. When Fade says **Connected**, turn mobile data back on.

## Update Fade

1. Tap **Stop & Restore** if a location is running.
2. Open **Settings → Updates → Check for Updates → Update Now** (Install Update in older versions). Stay on Wi-Fi.

## Need a hand?

**Where is Developer Mode?** Open Settings → Privacy & Security → Developer Mode. Turn it on and restart if asked. Then turn Loopback on in AmneziaWG and paste the setup command into a-Shell mini again. Asked to trust a developer? Open Settings → General → VPN & Device Management.

**There's no Install Fade button:** paste the setup command again on Wi-Fi. Still missing? In the installer, choose **Install → Custom .ipa**, paste this link and tap **Get**:

`https://github.com/immafade/Fade/releases/download/v0.1.101-build119/fade.-0.1.101-unsigned.ipa`

**It asks me to use an App ID:** tap **Install**. Fade needs one App ID the first time you install it with an Apple Account. Updates use the same one. No App IDs left? Wait for the date shown, or use another Apple Account.

**An update or renewal fails:** check Wi-Fi and Loopback are on. Tap Stop & Restore first. Sign in with the same Apple Account. Still failing? Install again the way you first did: the setup command, or Fade for Mac. Do not delete Fade: you would lose your saved places. Do not revoke certificates or delete other apps.

**My location won't start:** turn Loopback on in AmneziaWG. Close a-Shell mini if it's open. On mobile data? Turn mobile data off, then on for 5 seconds, then off again. Still using WireGuard? Get AmneziaWG, then tap **Add Loopback File** in Fade. Fade says Loopback doesn't match? Delete it in AmneziaWG, then tap **Add Loopback File** in Fade. Then in Fade, open Settings → Help & Feedback → Connection Health and follow the steps. Do not delete the app.

**My real location isn't back:** keep Fade open and Loopback on. Tap **Try Again** if shown. Other apps can take a moment to catch up.

**Fade says it's locked:** your trial or subscription ended, or Fade couldn't check it. Connect to the internet, open Fade and tap the button it shows. Just paid? Wait a minute, then tap **Restore access**.

Still stuck? [Ask us on Discord](https://discord.gg/EPDRWj4UuU).

Enter your Apple password only in the installer, Fade or Fade for Mac, never on a website. [Terms](https://immafade.github.io/Fade/terms.html) · [Privacy](https://immafade.github.io/Fade/privacy.html)
