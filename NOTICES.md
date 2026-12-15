# Installation guide notices

The installation site's MIT copyright and permission notice is preserved in [BOOTSTRAP-LICENSE.txt](BOOTSTRAP-LICENSE.txt). Fade uses its own compass branding, app content and release links.

The setup command runs this site's own `setup.sh`. It downloads the siboot 2.1.0 ZIP from siboot commit `8ef2e212193fe3d20e79e58c0f7a73be93ce2b32` and the Fade IPA from its release, checks each against the SHA-256 written in the script before using it, installs siboot with siboot's own `update.place` and opens it with the IPA selected through siboot's own `App.set_custom`. No siboot code is copied or modified; upstream's `install.sh` is no longer run. The package is downloaded from upstream. See [siboot's a-Shell notices](https://github.com/FrizzleM/siboot/blob/8ef2e212193fe3d20e79e58c0f7a73be93ce2b32/ashell/THIRD_PARTY_NOTICES.md) for its MIT and dependency attribution.

The setup route remains experimental. The app's dependency notices are bundled in the app.

Fade uses `apple-codesign-quick` 0.1.0, licensed LGPL-2.1-or-later and used unchanged. Its source: <https://crates.io/crates/apple-codesign-quick/0.1.0>. To get the files needed to rebuild Fade with a changed copy of that library, ask in the Fade Discord: <https://discord.gg/EPDRWj4UuU>.
