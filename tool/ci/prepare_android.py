#!/usr/bin/env python3
"""Patch the generated android/ folder for Fynn CI and release builds.

The android/ platform folder is generated with
`flutter create --platforms=android .` and is not committed. This script
applies every patch the app needs on top of the Flutter template, so CI,
release builds and local builds all share one definition:

- compileSdk 37 + core library desugaring (flutter_local_notifications)
- legacy JNI packaging so the APK fits the landing host file-size limit
- app label "Fynn" and package name com.rishabhsharma.fynn
- voice mock + notification permissions and receivers in the manifest

Run from the repository root after `flutter create --platforms=android .`.
Fails loudly if the Flutter template changes shape.
"""
import pathlib
import shutil
import sys


def patch_gradle() -> None:
    p = pathlib.Path("android/app/build.gradle.kts")
    s = p.read_text()
    # flutter_local_notifications needs compileSdk 37 (its AAR declares
    # minCompileSdk 37) and core library desugaring for java.time APIs.
    s = s.replace("compileSdk = flutter.compileSdkVersion", "compileSdk = 37")
    s = s.replace(
        "targetCompatibility = JavaVersion.VERSION_17\n    }",
        "targetCompatibility = JavaVersion.VERSION_17\n"
        "        isCoreLibraryDesugaringEnabled = true\n    }",
    )
    # Compress native libs in the APK so it fits the landing host's
    # per-file size limit (libflutter+libapp are large stored uncompressed).
    s = s.replace(
        "    buildTypes {",
        "    packaging { jniLibs { useLegacyPackaging = true } }\n    buildTypes {",
        1,
    )
    # Package name: applicationId + namespace.
    old, new = "com.example.fynn_placement_prep", "com.rishabhsharma.fynn"
    assert old in s, "package id not found in build.gradle.kts"
    s = s.replace(old, new)
    assert "useLegacyPackaging = true" in s, "packaging block not added"
    assert "compileSdk = 37" in s, "compileSdk line not found"
    assert "isCoreLibraryDesugaringEnabled = true" in s, "compileOptions block not found"
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n}\n'
    p.write_text(s)
    print("patched android/app/build.gradle.kts")


def patch_main_activity() -> None:
    old, new = "com.example.fynn_placement_prep", "com.rishabhsharma.fynn"
    src = pathlib.Path("android/app/src/main/kotlin/com/example/fynn_placement_prep")
    assert src.is_dir(), "MainActivity dir not found"
    dst = pathlib.Path("android/app/src/main/kotlin/com/rishabhsharma/fynn")
    dst.mkdir(parents=True, exist_ok=True)
    for f in src.iterdir():
        f.write_text(f.read_text().replace(f"package {old}", f"package {new}"))
        shutil.move(str(f), str(dst / f.name))
    shutil.rmtree("android/app/src/main/kotlin/com/example")
    print("package renamed to", new)


def patch_manifest() -> None:
    p = pathlib.Path("android/app/src/main/AndroidManifest.xml")
    s = p.read_text()
    # The generated label is the project name; the launcher shows "Fynn".
    assert 'android:label="fynn_placement_prep"' in s, "label line not found"
    s = s.replace('android:label="fynn_placement_prep"', 'android:label="Fynn"')
    # Voice mock (speech_to_text) + notifications that survive reboot.
    perms = (
        '    <uses-permission android:name="android.permission.RECORD_AUDIO"/>\n'
        '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>\n'
        '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n'
        "    <queries>\n"
        "        <intent>\n"
        '            <action android:name="android.speech.RecognitionService" />\n'
        "        </intent>\n"
        "    </queries>\n"
    )
    assert "<application" in s and "RECORD_AUDIO" not in s
    s = s.replace("    <application", perms + "    <application", 1)
    receivers = (
        '        <receiver android:exported="false"'
        ' android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />\n'
        '        <receiver android:exported="false"'
        ' android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">\n'
        "            <intent-filter>\n"
        '                <action android:name="android.intent.action.BOOT_COMPLETED"/>\n'
        '                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>\n'
        '                <action android:name="android.intent.action.QUICKBOOT_POWERON" />\n'
        '                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>\n'
        "            </intent-filter>\n"
        "        </receiver>\n"
    )
    assert "</application>" in s
    s = s.replace("    </application>", receivers + "    </application>", 1)
    p.write_text(s)
    print("manifest patched: label, voice, notifications")


def main() -> int:
    if not pathlib.Path("android/app/build.gradle.kts").exists():
        print("android/ not found. Run: flutter create --platforms=android .",
              file=sys.stderr)
        return 1
    patch_gradle()
    patch_main_activity()
    patch_manifest()
    return 0


if __name__ == "__main__":
    sys.exit(main())
