# M1xxx

[![Build](https://github.com/fwcd/m1xxx/actions/workflows/build.yml/badge.svg)](https://github.com/fwcd/m1xxx/actions/workflows/build.yml)

> **Note**: Official snapshot builds of Mixxx for Apple Silicon are now available for download [here](https://mixxx.org/download/#testing). These are recommended for most users and can also be installed via Homebrew:
> ```bash
> brew tap homebrew/cask-versions
> brew install --cask mixxx-snapshot
> ```

Unofficial Apple Silicon (arm64 macOS) builds of the free and open source DJ software [Mixxx](https://mixxx.org/).

![Screenshot](images/screenshot.png)

## Installation

[Get the most recent binaries from GitHub Releases here.](https://github.com/fwcd/m1xxx/releases)

Alternatively you can install `m1xxx` via [Homebrew](https://brew.sh/) using

```sh
brew tap fwcd/fwcd
brew install --cask m1xxx
```

This has the additional advantage of making it easy to upgrade or remove `m1xxx`.

## Background

Mixxx traditionally only provided builds for x86-64 macOS. While these run fine under Rosetta 2, native Mixxx builds for arm64 run at roughly half the CPU load and feel noticeably more snappy than the x86-64 version.

This repo provides native builds for arm64 that are cross-compiled from GitHub's x86-64 Actions runners.

## Upstreaming process

Both the `mixxx` and the `vcpkg` branch now use the official upstream revisions.

## Building natively on Apple Silicon (arm64 macOS) hosts

While the CI workflows in this repo mainly deal with the case of cross-compiling Mixxx from x86-64 macOS runners to arm64, it is also possible to compile directly from an arm64 macOS (Apple Silicon) host.

First, make sure to have Homebrew installed and the submodules in this repo checked out (using `git submodule update`). To install the system dependencies, run:

```sh
scripts/install-macos-deps
```

To compile and install Mixxx's dependencies into `vcpkg` run:

```sh
scripts/bootstrap-vcpkg
scripts/install-vcpkg-deps
```

> Note: If vcpkg produces a 'missing Python' error message, make sure to have `python` on your PATH, e.g. by symlinking it to `python3` with `ln -s /opt/homebrew/bin/python3 /usr/local/bin/python`.

To build Mixxx, run:

```sh
scripts/configure-mixxx
scripts/build-mixxx
```

## Building for iOS (WIP)

The app requires iOS 16 or later. It uses public APIs only, so USB HID controllers, the keychain and the experimental QML interface are not supported. MIDI controllers are.

### On macOS

Install the system dependencies as above, make sure the submodules are checked out and install the dependencies by running:

```sh
scripts/bootstrap-vcpkg
scripts/install-vcpkg-deps --target arm64-ios-release
```

To configure Mixxx, run:

```sh
scripts/configure-mixxx --target arm64-ios-release
```

The Xcode project at `mixxx/build/mixxx.xcodeproj` should then contain an iOS target for Mixxx, where you can choose your signing team. To build without signing instead, pass `-- -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO` to `configure-mixxx` and run:

```sh
scripts/build-mixxx
scripts/package-ios
```

This creates an unsigned `build/Mixxx.ipa`.

### On Linux

Make sure the submodules are checked out and set up the machine by running:

```sh
scripts/setup-linux-host
```

This installs the required packages of your distro (Arch, Debian/Ubuntu, Fedora or a derivative) after asking, and sets up a toolchain in `.ios-cross`: an iOS SDK, Apple's clang from a [swift.org](https://www.swift.org/install/) toolchain and [cctools-port](https://github.com/tpoechtrager/cctools-port) for the linker. It downloads about 1.5 GB and needs an x86_64 or (untested) aarch64 machine with glibc 2.34 or later. Pass `--check` to only see what is missing.

To use another compiler, linker or SDK, run `scripts/setup-ios-cross` with `--clang`, `--cctools` or `--sdk` instead.

Then build Mixxx and package it as an unsigned `build/Mixxx.ipa` by running:

```sh
scripts/bootstrap-vcpkg
scripts/install-vcpkg-deps --host x64-linux-release --target arm64-ios-release
scripts/configure-mixxx --target arm64-ios-release
scripts/build-mixxx
scripts/package-ios
```

> [!NOTE]
> Submit to the App Store with a build from Xcode: the asset catalog with the app icons and the launch storyboard can only be compiled there. The IPA from Linux has a plain icon file and is meant for development.

## Credits

Thanks to [`daschuer`](https://github.com/daschuer) for the work involved in backporting the relevant Qt patches, parts of the CI workflows and assistance in building the dependencies!
