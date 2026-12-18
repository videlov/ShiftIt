# Making a release

A release of ShiftIt 2 is built on a Mac and published with the GitHub CLI. It's signed with a self-signed certificate, not with a Developer ID, so Apple doesn't notarize it. The release notes tell users how to open it anyway.

## What you need

- Xcode 27 or later, and the X11 headers from Homebrew (`brew install libx11`).
- The GitHub CLI (`gh`), signed in with write access to videlov/ShiftIt.
- A code signing certificate named "Local Code Signing" in the login keychain: [APPLE-SILICON.md](APPLE-SILICON.md) says how to make one. Without it, the build script signs the app ad hoc, and macOS then asks users for the Accessibility permission again after each update.

## Steps

1. Set the version (X.Y.Z below) in `ShiftIt/ShiftIt-Info.plist`, under both `CFBundleShortVersionString` and `CFBundleVersion`. In CHANGELOG.md, rename "Unreleased" to the version and date. Commit and push.
2. Build the app and check its signature:
   ```
   scripts/build-apple-silicon.sh
   codesign --verify --deep --strict ._build/Release/ShiftIt.app
   codesign -d -r- ._build/Release/ShiftIt.app
   ```
   The last command must show `certificate leaf = H"…"` with the same value as for the last release. An app signed ad hoc shows `cdhash` instead.
3. Test the build, then zip it:
   ```
   ditto -c -k --keepParent ._build/Release/ShiftIt.app ._build/ShiftIt-X.Y.Z-arm64.zip
   ```
4. Write the release notes, in the parts that v2.1.0 has: what the release is, New, Changed, Removed, Install or update, and Coming from ShiftIt 1. Take the changes from CHANGELOG.md.
5. Publish the release, with the tag on the commit that you built:
   ```
   gh release create vX.Y.Z ._build/ShiftIt-X.Y.Z-arm64.zip -R videlov/ShiftIt \
     --target <commit> --title "ShiftIt X.Y.Z" --notes-file notes.md
   ```
6. Download the zip from the release, unzip it, and check the app with `codesign --verify --deep --strict`.

## No release script

The original project released with a fabric script, `fabfile.py`. It built the app, signed it with a Developer ID and updated the Sparkle appcast in `release/`, from which ShiftIt 1 updated itself. ShiftIt 2 has no Sparkle, so 2.1.0 removed the script, the appcast and an old Travis CI configuration, which built with Xcode 6.4.
