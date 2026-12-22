import os
import platform

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
CROSS_ROOT = ROOT / '.ios-cross'
SCRIPTS_ROOT = ROOT / 'scripts' / 'ios-cross'
TOOLCHAIN_FILE = SCRIPTS_ROOT / 'ios-cross.toolchain.cmake'

def is_ios_cross(target: str) -> bool:
    """Whether the target needs the toolchain from setup-ios-cross, i.e. there is no Xcode."""
    return '-ios' in target and platform.system() != 'Darwin'

def ios_cross_env() -> dict[str, str]:
    """The environment for vcpkg and CMake to build for iOS without Xcode."""
    sdk = CROSS_ROOT / 'iPhoneOS.sdk'
    if not sdk.exists():
        raise SystemExit("There is no iOS toolchain, please run 'scripts/setup-ios-cross' first!")
    return {
        'PATH': f"{SCRIPTS_ROOT / 'shims'}:{os.environ['PATH']}",
        # Read by the arm64-ios-release triplet
        'VCPKG_IOS_CROSS_TOOLCHAIN_FILE': str(TOOLCHAIN_FILE),
        'VCPKG_IOS_CROSS_SDK': str(sdk.resolve()),
    }
