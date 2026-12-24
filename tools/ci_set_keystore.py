#!/usr/bin/env python3
"""Write the release keystore into export_presets.cfg for CI builds.

Godot reads the Android keystore from the export preset. CI creates a key at
run time, so the preset needs that path before the export starts. The keys are
never committed: the values come from the environment.

    KS        path to the keystore file
    KS_USER   key alias
    KS_PASS   store and key password
"""

import os
import re
import sys

PRESET = "export_presets.cfg"


def main() -> int:
    ks = os.environ.get("KS", "")
    user = os.environ.get("KS_USER", "")
    password = os.environ.get("KS_PASS", "")
    if not ks or not user:
        print("KS and KS_USER must be set", file=sys.stderr)
        return 1
    if not os.path.isfile(ks):
        print("keystore not found: " + ks, file=sys.stderr)
        return 1

    text = open(PRESET, encoding="utf-8").read()
    block = (
        '[preset.1.options]\n'
        'keystore/release="%s"\n'
        'keystore/release_user="%s"\n'
        'keystore/release_password="%s"\n' % (ks, user, password)
    )

    # Replace any earlier values, then insert after the Android options header.
    text = re.sub(r'^keystore/release(_user|_password)?="[^"]*"\n', "", text, flags=re.M)
    text = re.sub(r"^keystore/release\w*=\n", "", text, flags=re.M)
    text = text.replace("[preset.1.options]\n\n", block + "\n", 1)
    if "keystore/release=" not in text:
        text = text.replace("[preset.1.options]\n", block + "\n", 1)

    open(PRESET, "w", encoding="utf-8").write(text)
    print("keystore written to the Android preset")
    return 0


if __name__ == "__main__":
    sys.exit(main())
