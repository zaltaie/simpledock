# Releasing a new version

The downloadable edition ships as two notarized DMGs on GitHub Releases, one for each kind of Mac: `SimpleDock.dmg` for Apple silicon and `SimpleDock-Intel.dmg` for Intel. Everyone's copy checks for updates once a day and offers new versions itself (Sparkle). The Mac App Store edition ships through `./build.sh --testflight` instead (`APP_STORE.md`).

## Every release

1. **Write what's new** in `Documentation/RELEASE_NOTES.md`: a few lines starting with `- `, one change each, in plain words. People see them in the update window and on the release page.
2. **Raise the version** in `Resources/Version.xcconfig`. Raise `MARKETING_VERSION` (1.0 → 1.1, or 1.0.1 for fixes) and always raise `CURRENT_PROJECT_VERSION` by one. Sparkle compares that number, so a copy only updates to a higher one. The Mac App Store build reads the same file.
3. **Commit and push** to `main`.
4. **Build:** `./build.sh --dmg`. It archives the SimpleDockDirect target twice, once for Apple silicon and once for Intel, and has Xcode sign both with Developer ID. Then it sends both to Apple and waits until Apple notarizes them (a few minutes; up to an hour), checks each holds only its Mac's code, and packs `build/SimpleDock.dmg` and `build/SimpleDock-Intel.dmg`, which open to the orange drag-to-Applications window (`Tools/dmg`).
5. **Try them:** open each DMG on its own kind of Mac (the art fills the window and both icons sit on it, their names readable), drag SimpleDock to Applications, open it. Check SimpleDock → Check for Updates… says you're up to date.
6. **Publish:** `./build.sh --release`. It checks that each DMG holds this version for its Mac and writes the update feed (`appcast.xml`) with one item for each, signed with the update key. Then it creates release `v<version>` with the three files. Within a day, every copy out there offers the update for its own Mac.

The download links never change:

- Apple silicon: https://github.com/zaltaie/simpledock/releases/latest/download/SimpleDock.dmg
- Intel: https://github.com/zaltaie/simpledock/releases/latest/download/SimpleDock-Intel.dmg

## What you need on the Mac you release from

- **Xcode** signed in to the team's account (Xcode → Settings → Accounts), or an App Store Connect API key in the login keychain (service `app-store-connect-api`, accounts `key-id`, `issuer-id` and `private-key` as base64), which `./build.sh --dmg` uses when it finds one. The Developer ID certificate is managed by Xcode in the cloud, so either can sign.
- **XcodeGen** (`brew install xcodegen`) and the **GitHub CLI** (`brew install gh`, then `gh auth login`).
- **The update key** in the login keychain (below).

## The update key

Every update is signed with a private key; each copy of the app checks the signature against the public key in `Resources/Updates.plist` (`SUPublicEDKey`) before installing. The private key was made on December 7, 2026 and lives only in this Mac's login keychain, under the account `dock-buddy`.

**Back it up now.** Without it, you can't ship updates to anyone who has SimpleDock. They'd have to download it again by hand.

```sh
# Export it, put the file's contents in your password manager, then delete the file.
build/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account dock-buddy -x ~/Desktop/dock-buddy-update-key.txt

# On a new Mac: import it again.
build/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account dock-buddy -f dock-buddy-update-key.txt
```

The tools appear in `build/SourcePackages` after the first `./build.sh --dmg`.

## If something goes wrong

- **"Not notarized after an hour"**: Xcode → Window → Organizer → the archive shows Apple's verdict. The first submission for a team can take longer.
- **A bad release**: publish a fixed version with a higher `CURRENT_PROJECT_VERSION`. Deleting a release makes the download link fall back to the one before it, but copies that already updated stay updated.
- **Updates stopped arriving**: open https://github.com/zaltaie/simpledock/releases/latest/download/appcast.xml. It should name the newest version twice: the Apple silicon item first (with `hardwareRequirements arm64`), then the Intel one. Sparkle picks the first item a Mac can run, so that order matters.
