# Rebuild Windows-Seven-Style-Android-Launcher

This Android debug build procedure uses the [December 28, 2026 snapshot](https://github.com/bdredenbach/Windows-Seven-Style-Android-Launcher/tree/d4aa956cd1b1c32e834c46a89b0908d7e775e475) of `main`. The original source commit is `d4aa956cd1b1c32e834c46a89b0908d7e775e475`. The recovery branch keeps that commit as its parent. The script checks the committed tree and required files, then exports that exact revision when requested. It ignores local source edits.

## Recover on a new machine

Use a full Git clone, Bash and tar on Linux or WSL. Use a new path for each build. Install the matching tools in the same environment as the shell.

JDK 17, Android platform 36 and Build Tools 35.0.0. Use the tracked Gradle 8.13 wrapper. Set ANDROID_HOME and put the SDK command-line tools and Build Tools on PATH. Install the matching platform packages and accept their licenses. Gradle needs access to the configured repositories or a complete dependency cache.

```bash
git clone --branch recovery/rebuild-20261228 https://github.com/bdredenbach/Windows-Seven-Style-Android-Launcher.git
cd Windows-Seven-Style-Android-Launcher
bash rebuild.sh check
bash rebuild.sh build ../Windows-Seven-Style-Android-Launcher-restored
```

The check is read-only. The build creates a new source export and leaves it for inspection, including after a failure. It never replaces an existing directory. A passing source check only establishes Git object integrity and required file presence. Check the actual result of a new build before treating the snapshot as tested.

## Verify the result

Find the test package at `app/build/outputs/apk/debug/app-debug.apk` inside the export. A debug key may differ between machines. Preserve the original signing or upload key and its unlock information in separate protected backups. Compare certificates before installing over an existing app. Never commit credentials or user data.

This is the 0.7.5 source snapshot. Run bash gradlew --no-daemon :app:testDebugUnitTest separately and follow .github/workflows/android.yml for emulator checks. Test launcher selection, Start, restoring the layout and returning to Home on a spare profile. A successful compilation does not establish device behavior. Preserve exported layouts and any connected service credentials separately.

## Keep an independent copy

From the full clone, create a new bundle outside the repository and verify it. Store it on an independent protected drive. Git bundles omit untracked files, service data, LFS object content and release attachments. Keep those separately if needed.

```bash
git bundle create ../Windows-Seven-Style-Android-Launcher-20261228.bundle --branches --tags --remotes
git bundle verify ../Windows-Seven-Style-Android-Launcher-20261228.bundle
```

The recovery revision is fixed. After new work, back up the updated branches and repeat the clean build against a newly reviewed revision.
