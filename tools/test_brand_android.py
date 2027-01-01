#!/usr/bin/env python3
"""Tests for brand_android.py, and for the brand's Android resources.

Nothing here has an Android SDK, so the resources are checked the way aapt
would first fail on them: every file must be well-formed XML, and every
@color, @drawable and @mipmap it names must be one the brand defines or
flutter create writes.
"""

from __future__ import annotations

import json
import re
import shutil
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

import brand_android

REPO = Path(__file__).resolve().parent.parent
BRAND = REPO / brand_android.BRAND
ANDROID = "{http://schemas.android.com/apk/res/android}"
NAME = f"{ANDROID}name"
SCHEME = f"{ANDROID}scheme"
NODE = "{http://schemas.android.com/tools}node"

# A manifest shaped like the one flutter create writes, cut down.
MANIFEST = """\
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:label="fluenough"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity android:name=".MainActivity" android:theme="@style/LaunchTheme"/>
    </application>
</manifest>
"""

# The app's Gradle file, cut down to what the script looks for: written for
# this test, in the shape flutter create's Kotlin DSL file has.
GRADLE = """\
plugins {
    id("com.android.application")
}

android {
    namespace = "app.fluenough"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

flutter {
    source = "../.."
}
"""


# MainActivity.kt as flutter create writes it for app.fluenough.
ACTIVITY = """\
package app.fluenough

import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity()
"""


def granted(root: ET.Element) -> list[str]:
    """The permissions [root], a manifest, asks for, in order."""
    return [
        e.get(NAME) for e in root.findall("uses-permission") if e.get(NODE) != "remove"
    ]


def removed(root: ET.Element) -> list[str]:
    """The permissions [root] removes from what plugins ask for."""
    return [
        e.get(NAME) for e in root.findall("uses-permission") if e.get(NODE) == "remove"
    ]


# What flutter create puts in res/ that the brand replaces or relies on.
GENERATED = {
    "drawable/launch_background.xml": "<layer-list/>",
    "drawable-v21/launch_background.xml": "<layer-list/>",
    "mipmap-mdpi/ic_launcher.png": "flutter",
    "values/styles.xml": "<resources/>",
    "values-night/styles.xml": "<resources/>",
}


class ApplyTest(unittest.TestCase):
    def setUp(self) -> None:
        self.root = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.root)
        shutil.copytree(BRAND, self.root / brand_android.BRAND)
        shutil.copytree(
            REPO / brand_android.WIDGET_TEMPLATES,
            self.root / brand_android.WIDGET_TEMPLATES,
        )
        arb = self.root / brand_android.ARB
        arb.parent.mkdir(parents=True)
        arb.write_text(json.dumps({"appTitle": "Fluenough"}), encoding="utf-8")
        res = self.root / brand_android.RES
        for path, text in GENERATED.items():
            (res / path).parent.mkdir(parents=True, exist_ok=True)
            (res / path).write_text(text, encoding="utf-8")
        self.manifest = self.root / brand_android.MANIFEST
        self.manifest.write_text(MANIFEST, encoding="utf-8")
        self.gradle = self.root / brand_android.GRADLE
        self.gradle.write_text(GRADLE, encoding="utf-8")
        self.activity = self.root / brand_android.ACTIVITY
        self.activity.parent.mkdir(parents=True)
        self.activity.write_text(ACTIVITY, encoding="utf-8")


    def _running_twice_is_the_same_as_once(self) -> None:
        brand_android.apply(self.root)
        files = (
            self.manifest,
            self.gradle,
            self.root / brand_android.OTA_PATHS,
            self.activity,
        )
        once = [f.read_text(encoding="utf-8") for f in files]
        brand_android.apply(self.root)
        self.assertEqual([f.read_text(encoding="utf-8") for f in files], once)


    def _the_microphone_and_the_recogniser_are_declared(self) -> None:
        brand_android.apply(self.root)
        text = self.manifest.read_text(encoding="utf-8")
        root = ET.fromstring(text)
        self.assertEqual(
            granted(root),
            [
                "android.permission.RECORD_AUDIO",
                "android.permission.INTERNET",
                "android.permission.POST_NOTIFICATIONS",
                "android.permission.RECEIVE_BOOT_COMPLETED",
                "android.permission.FOREGROUND_SERVICE",
                "android.permission.FOREGROUND_SERVICE_DATA_SYNC",
            ],
        )
        actions = [e.get(NAME) for e in root.findall("queries/intent/action")]
        self.assertIn("android.speech.RecognitionService", actions)

    def _the_reminder_can_be_shown_and_survives_a_reboot(self) -> None:
        # The plugin's own manifest has POST_NOTIFICATIONS but not the boot
        # permission or the receivers: without them a scheduled reminder
        # never shows, or is lost at a reboot (#90). And inexact scheduling
        # means no exact-alarm permission.
        brand_android.apply(self.root)
        root = ET.fromstring(self.manifest.read_text(encoding="utf-8"))
        permissions = granted(root)
        self.assertIn("android.permission.POST_NOTIFICATIONS", permissions)
        self.assertIn("android.permission.RECEIVE_BOOT_COMPLETED", permissions)
        for exact in ("SCHEDULE_EXACT_ALARM", "USE_EXACT_ALARM"):
            self.assertNotIn(f"android.permission.{exact}", permissions)
        receivers = {
            e.get(NAME): e
            for e in root.findall("application/receiver")
            if e.get(NAME).startswith("com.dexterous.")
        }
        plugin = "com.dexterous.flutterlocalnotifications."
        self.assertEqual(
            sorted(receivers),
            [
                plugin + "ScheduledNotificationBootReceiver",
                plugin + "ScheduledNotificationReceiver",
            ],
        )
        for receiver in receivers.values():
            self.assertEqual(
                receiver.get(f"{ANDROID}exported"), "false", "never exported"
            )
        boot = receivers[plugin + "ScheduledNotificationBootReceiver"]
        actions = [a.get(NAME) for a in boot.findall("intent-filter/action")]
        self.assertIn("android.intent.action.BOOT_COMPLETED", actions)
        self.assertIn("android.intent.action.MY_PACKAGE_REPLACED", actions)

    def _the_home_screen_widget_is_added_and_survives_a_second_run(self) -> None:
        # The widget (#108) is native code that android/ cannot keep, so it is
        # written from tools/android_templates/widget/ on every run.
        brand_android.apply(self.root)
        root = ET.fromstring(self.manifest.read_text(encoding="utf-8"))
        receivers = {e.get(NAME): e for e in root.findall("application/receiver")}
        provider = receivers[brand_android.WIDGET_PROVIDER_CLASS]
        actions = [a.get(NAME) for a in provider.findall("intent-filter/action")]
        self.assertEqual(actions, ["android.appwidget.action.APPWIDGET_UPDATE"])
        meta = provider.find("meta-data")
        self.assertEqual(meta.get(NAME), "android.appwidget.provider")
        self.assertEqual(meta.get(f"{ANDROID}resource"), "@xml/due_widget_info")
        medium = receivers[brand_android.WIDGET_MEDIUM_PROVIDER_CLASS]
        self.assertEqual(
            medium.find("meta-data").get(f"{ANDROID}resource"),
            "@xml/due_medium_widget_info",
        )
        # The plugin's receiver, so the phone draws it at the day's turn.
        schedule = receivers[brand_android.WIDGET_SCHEDULE_RECEIVER]
        self.assertEqual(schedule.get(f"{ANDROID}exported"), "false")
        self.assertIn(
            "android.permission.RECEIVE_BOOT_COMPLETED",
            granted(root),
            "the receiver restores its alarms after a reboot",
        )
        # Once each, however many runs.
        brand_android.apply(self.root)
        text = self.manifest.read_text(encoding="utf-8")
        self.assertEqual(text.count(brand_android.WIDGET_PROVIDER_CLASS), 1)
        self.assertEqual(text.count(brand_android.WIDGET_MEDIUM_PROVIDER_CLASS), 1)
        self.assertEqual(text.count(brand_android.WIDGET_SCHEDULE_RECEIVER), 1)
        # The files the manifest and the provider name are written.
        res = self.root / brand_android.RES
        for path in (
            "layout/due_widget.xml",
            "layout/due_medium_widget.xml",
            "xml/due_medium_widget_info.xml",
            "drawable/due_widget_button_background.xml",
            "xml/due_widget_info.xml",
            "drawable/due_widget_background.xml",
            "values/due_widget_strings.xml",
            "values/due_widget_colors.xml",
            "values-night/due_widget_colors.xml",
            "values-v31/due_widget_colors.xml",
            "values-night-v31/due_widget_colors.xml",
        ):
            with self.subTest(path):
                ET.parse(res / path)
        kotlin = (self.root / brand_android.WIDGET_PROVIDER_FILE).read_text(
            encoding="utf-8"
        )
        self.assertIn("class DueWidgetProvider : HomeWidgetProvider()", kotlin)
        medium_kotlin = (
            self.root / brand_android.WIDGET_MEDIUM_PROVIDER_FILE
        ).read_text(encoding="utf-8")
        self.assertIn(
            "class DueMediumWidgetProvider : HomeWidgetProvider()", medium_kotlin
        )

    def _a_missing_widget_template_is_an_error_and_nothing_changes(self) -> None:
        shutil.rmtree(self.root / brand_android.WIDGET_TEMPLATES / "res")
        before = self.manifest.read_text(encoding="utf-8")
        with self.assertRaises(brand_android.BrandError):
            brand_android.apply(self.root)
        self.assertEqual(self.manifest.read_text(encoding="utf-8"), before)

    def _the_text_to_speech_engine_is_declared(self) -> None:
        # Android 11+ shows the app no TTS engine without the query, so
        # nothing is ever spoken.
        brand_android.apply(self.root)
        root = ET.fromstring(self.manifest.read_text(encoding="utf-8"))
        actions = [e.get(NAME) for e in root.findall("queries/intent/action")]
        self.assertEqual(actions.count("android.intent.action.TTS_SERVICE"), 1)

    def _the_internet_and_https_links_are_declared(self) -> None:
        # A release build has no internet unless the main manifest asks, and
        # url_launcher finds no browser on Android 11+ without the query.
        brand_android.apply(self.root)
        root = ET.fromstring(self.manifest.read_text(encoding="utf-8"))
        self.assertIn("android.permission.INTERNET", granted(root))
        views = [
            intent
            for intent in root.findall("queries/intent")
            if [a.get(NAME) for a in intent.findall("action")]
            == ["android.intent.action.VIEW"]
        ]
        self.assertEqual(
            sorted(
                d.get(SCHEME)
                for v in views
                for d in v.findall("data")
                if d.get(SCHEME)
            ),
            ["https", "upi"],
        )


    def _a_gradle_file_of_another_shape_is_an_error_and_nothing_changes(
        self,
    ) -> None:
        self.gradle.write_text(
            GRADLE.replace("compileOptions {", "java {"), encoding="utf-8"
        )
        with self.assertRaisesRegex(brand_android.BrandError, "compileOptions"):
            brand_android.apply(self.root)
        self.assertEqual(self.manifest.read_text(encoding="utf-8"), MANIFEST)
        png = self.root / brand_android.RES / "mipmap-mdpi/ic_launcher.png"
        self.assertEqual(png.read_text(encoding="utf-8"), "flutter")


    def _a_manifest_of_another_shape_is_an_error_and_nothing_changes(
        self,
    ) -> None:
        self.manifest.write_text(
            MANIFEST.replace(
                "<activity", '<activity android:label="Other"'
            ),
            encoding="utf-8",
        )
        with self.assertRaisesRegex(brand_android.BrandError, "2 android:label"):
            brand_android.apply(self.root)
        png = self.root / brand_android.RES / "mipmap-mdpi/ic_launcher.png"
        self.assertEqual(png.read_text(encoding="utf-8"), "flutter")


    # MainActivity's platform channel, for Settings > Voices. Nothing here
    # has an Android SDK, so the Kotlin is checked by shape, not compiled.

    def kotlin(self) -> str:
        return self.activity.read_text(encoding="utf-8")


    # Sharing a mail with files: a report's app log (ADR-0021), and later
    # the review files. Checked by shape, as nothing here can compile it.


    def _automatic_backup_copies_the_database_alone(self) -> None:
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        text = self.manifest.read_text(encoding="utf-8")
        app = ET.fromstring(text).find("application")
        self.assertEqual(app.get(f"{ANDROID}allowBackup"), "true")
        self.assertEqual(
            app.get(f"{ANDROID}fullBackupContent"), "@xml/full_backup_content"
        )
        self.assertEqual(
            app.get(f"{ANDROID}dataExtractionRules"), "@xml/data_extraction_rules"
        )
        self.assertEqual(text.count("android:allowBackup"), 1)
        res = self.root / brand_android.RES / "xml"
        full = ET.fromstring((res / "full_backup_content.xml").read_text("utf-8"))
        data = ET.fromstring((res / "data_extraction_rules.xml").read_text("utf-8"))
        databases = {
            "app_flutter/fluenough-default.sqlite",
            "app_flutter/fluenough-default.sqlite-wal",
            "app_flutter/fluenough-default.sqlite-journal",
        }
        for rules in (full, data.find("cloud-backup"), data.find("device-transfer")):
            included = {
                i.get("path")
                for i in rules.findall("include")
                if i.get("domain") == "root"
            }
            self.assertEqual(included, databases)
            self.assertEqual(len(rules.findall("include")), 3)
            # Lint rejects an exclude outside an included path; the include
            # list alone leaves every other folder out.
            self.assertEqual(rules.findall("exclude"), [])

    def _a_manifest_that_already_says_something_about_backup_is_corrected(
        self,
    ) -> None:
        self.manifest.write_text(
            MANIFEST.replace(
                "<application",
                '<application android:allowBackup="false"',
            ),
            encoding="utf-8",
        )
        brand_android.apply(self.root)
        text = self.manifest.read_text(encoding="utf-8")
        self.assertEqual(text.count("android:allowBackup"), 1)
        self.assertIn('android:allowBackup="true"', text)

    def _the_files_are_lent_through_the_apps_own_provider(self) -> None:
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        root = ET.fromstring(self.manifest.read_text(encoding="utf-8"))
        shares = [
            p
            for p in root.findall("application/provider")
            if p.get(NAME) == "app.fluenough.ShareFileProvider"
        ]
        self.assertEqual(len(shares), 1)
        provider = shares[0]
        authority = provider.get(f"{ANDROID}authorities")
        self.assertEqual(authority, "${applicationId}.share")
        self.assertEqual(provider.get(f"{ANDROID}exported"), "false")
        self.assertEqual(provider.get(f"{ANDROID}grantUriPermissions"), "true")
        self.assertEqual(
            [
                (m.get(NAME), m.get(f"{ANDROID}resource"))
                for m in provider.findall("meta-data")
            ],
            [("android.support.FILE_PROVIDER_PATHS", "@xml/share_paths")],
        )
        # The activity asks for the same authority: the app's id, ".share".
        self.assertIn('"$packageName.share"', self.kotlin())
        # ota_update's is still there, beside it.
        self.assertEqual(len(root.findall("application/provider")), 2)


    def _a_kept_update_reopens_the_installer_through_the_ota_provider(self) -> None:
        # #487: Install after a cancelled install opens the same file again.
        brand_android.apply(self.root)
        self.assertIn(
            '"installApk" -> result.success(installApk(call))', self.kotlin()
        )
        self.assertIn('"$packageName.ota_update_provider"', self.kotlin())
        # An activity written before installApk gets it, once.
        self.activity.write_text(self.earlier_activity(), encoding="utf-8")
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin().count("private fun installApk"), 1)

    def _the_wallpaper_colour_is_read_on_android_12_and_later_only(self) -> None:
        # Wallpaper colours: the channel answers the system's accent, and
        # null below API 31, once, in a new and an earlier activity.
        brand_android.apply(self.root)
        self.assertIn(
            '"wallpaperColour" -> result.success(wallpaperColour())', self.kotlin()
        )
        self.assertIn("import android.os.Build", self.kotlin())
        body = self.kotlin().split("private fun wallpaperColour", 1)[1]
        body = body.split("\n    }\n", 1)[0]
        self.assertIn("Build.VERSION_CODES.S) return null", body)
        self.assertIn("android.R.color.system_accent1_500", body)
        self.activity.write_text(self.earlier_activity(), encoding="utf-8")
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin().count("private fun wallpaperColour"), 1)
        self.assertEqual(self.kotlin().count("import android.os.Build"), 1)

    def _say_can_listen_and_keep_the_voice_through_the_audio_source_extra(self) -> None:
        # ADR-0054 option 2: one stream for the recogniser and the kept
        # audio, on Android 13 and later; "unsupported" below it, once, in a
        # new and an earlier activity. Checked by shape.
        brand_android.apply(self.root)
        k = self.kotlin()
        for line in (
            '"canListenWithAudio" -> result.success(canListenWithAudio())',
            '"listenWithAudio" -> listenWithAudio(call, result)',
            '"cancelListen" ->',
        ):
            self.assertIn(line, k)
        body = k.split("private fun listenWithAudio", 1)[1]
        body = body.split("\n    }\n", 1)[0]
        self.assertIn("RecognizerIntent.EXTRA_AUDIO_SOURCE, source", body)
        self.assertIn("EXTRA_AUDIO_SOURCE_SAMPLING_RATE, rate", body)
        self.assertIn("EXTRA_AUDIO_SOURCE_CHANNEL_COUNT, 1", body)
        self.assertIn("EXTRA_AUDIO_SOURCE_ENCODING, AudioFormat.ENCODING_PCM_16BIT", body)
        self.assertIn("EXTRA_AUDIO_SOURCE_ENCODING", body)
        self.assertIn("AudioRecord", body)
        self.assertIn("ParcelFileDescriptor.createPipe()", body)
        self.assertIn('"unsupported"', k)
        self.assertIn("Build.VERSION.SDK_INT >= 33", k)
        # The recogniser is destroyed, the recorder released, the pipe
        # closed, and nothing is written to disk.
        self.assertIn("recognizer.destroy()", body)
        self.assertIn("recorder.release()", body)
        self.assertIn("source.close()", body)
        self.assertNotIn("FileOutputStream(File", body)
        # An abandoned listen lets go of the microphone at once; finish never
        # waits for the recorder thread on the main thread.
        self.assertIn("override fun onPause()", k)
        self.assertIn("override fun onDestroy()", k)
        self.assertEqual(k.count("sayAbort?.invoke()"), 3)
        self.assertNotIn(".join(", body)
        self.assertIn('"aborted"', body)
        # A writer that never started leaves nothing open.
        self.assertIn("sink.close()", body)
        for name in (
            "android.Manifest",
            "android.media.AudioRecord",
            "android.speech.RecognizerIntent",
            "android.speech.SpeechRecognizer",
            "android.os.ParcelFileDescriptor",
        ):
            self.assertEqual(k.count(f"import {name}\n"), 1, name)
        self.activity.write_text(self.earlier_activity(), encoding="utf-8")
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin().count("private fun listenWithAudio"), 1)
        self.assertEqual(self.kotlin().count("import android.speech.SpeechRecognizer"), 1)

    def _the_on_device_listener_runtime_is_added_once(self) -> None:
        # #1004: onnxruntime-android pinned, minSdk 24, the keep rule,
        # AsrChannel.kt and its one registering line, in a new and an
        # earlier activity; running again changes nothing.
        brand_android.apply(self.root)
        gradle = self.gradle.read_text(encoding="utf-8")
        lib = "com.microsoft.onnxruntime:onnxruntime-android:1.31.1"
        self.assertEqual(gradle.count(f'implementation("{lib}")'), 1)
        self.assertEqual(gradle.count("coreLibraryDesugaring("), 1)
        self.assertNotRegex(lib, r"[\[\]+]|latest")
        k = self.kotlin()
        register = "AsrChannel.register(flutterEngine.dartExecutor.binaryMessenger)"
        self.assertEqual(k.count(register), 1)
        self.assertLess(
            k.index("super.configureFlutterEngine(flutterEngine)"), k.index(register)
        )
        rules = (self.root / brand_android.PROGUARD_RULES).read_text(encoding="utf-8")
        self.assertEqual(rules.count("-keep class ai.onnxruntime.** { *; }"), 1)
        channel = (self.root / brand_android.ASR_FILE).read_text(encoding="utf-8")
        self.assertIn("package app.fluenough", channel)
        self.assertIn('MethodChannel(messenger, "app.fluenough/asr")', channel)
        for method in ('"load" ->', '"run" ->', '"close" ->'):
            self.assertIn(method, channel)
        # Names from the session's metadata, never hard-coded.
        self.assertIn("opened.inputInfo", channel)
        self.assertIn("opened.outputInfo", channel)
        self.assertNotIn('"audio_signal"', channel)
        self.assertNotIn('"features"]', channel)
        # Off the main thread, answered on it, one thread so run never meets close.
        self.assertIn("Executors.newSingleThreadExecutor", channel)
        self.assertIn("main.post", channel)
        for code in ("no_model", "load_failed", "run_failed", "out_of_memory"):
            self.assertIn(f'"{code}"', channel)
        self.assertIn("catch (e: OutOfMemoryError)", channel)
        self.assertIn("ByteOrder.LITTLE_ENDIAN", channel)
        self.assertIn("tensor.close()", channel)
        # An int32 length is a buffer of one int, not two.
        self.assertIn("allocateDirect(4).order(ByteOrder.nativeOrder()).asIntBuffer()", channel)
        self.assertIn("allocateDirect(8).order(ByteOrder.nativeOrder()).asLongBuffer()", channel)
        # One process-wide channel, so a recreated engine leaks nothing.
        self.assertEqual(channel.count("AsrChannel()"), 1)
        self.assertIn("private val shared = AsrChannel()", channel)
        self.assertIn("setMethodCallHandler(shared::handle)", channel)
        self.assertIn("opened?.close()", channel)
        files = (
            self.gradle,
            self.activity,
            self.root / brand_android.PROGUARD_RULES,
            self.root / brand_android.ASR_FILE,
        )
        once = [f.read_text(encoding="utf-8") for f in files]
        self.activity.write_text(self.earlier_activity(), encoding="utf-8")
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin().count(register), 1)
        upgraded = self.kotlin()
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin(), upgraded)
        self.assertEqual(self.gradle.read_text(encoding="utf-8"), once[0])
        self.assertEqual(files[2].read_text(encoding="utf-8"), once[2])
        self.assertEqual(files[3].read_text(encoding="utf-8"), once[3])

    def _downloads_go_on_in_a_foreground_service(self) -> None:
        # Leaving the app must not cut a download off: a data-sync foreground
        # service, its two permissions, its one registering line, in a new and
        # an earlier activity; running again changes nothing.
        brand_android.apply(self.root)
        manifest = self.manifest.read_text(encoding="utf-8")
        root = ET.fromstring(manifest)
        permissions = {p.get(NAME) for p in root.iter("uses-permission")}
        self.assertIn("android.permission.FOREGROUND_SERVICE", permissions)
        self.assertIn("android.permission.FOREGROUND_SERVICE_DATA_SYNC", permissions)
        services = [
            s for s in root.iter("service") if s.get(NAME) == "app.fluenough.DownloadService"
        ]
        self.assertEqual(len(services), 1)
        self.assertEqual(services[0].get(f"{ANDROID}foregroundServiceType"), "dataSync")
        self.assertEqual(services[0].get(f"{ANDROID}exported"), "false")
        k = self.kotlin()
        register = (
            "DownloadChannel.register(flutterEngine.dartExecutor.binaryMessenger, "
            "applicationContext)"
        )
        self.assertEqual(k.count(register), 1)
        self.assertLess(
            k.index("super.configureFlutterEngine(flutterEngine)"), k.index(register)
        )
        service = (self.root / brand_android.DOWNLOAD_FILE).read_text(encoding="utf-8")
        self.assertIn("class DownloadService : Service()", service)
        self.assertIn("FOREGROUND_SERVICE_TYPE_DATA_SYNC", service)
        self.assertIn('MethodChannel(messenger, "app.fluenough/downloads")', service)
        self.assertIn('"start" ->', service)
        self.assertIn('"stop" ->', service)
        self.assertIn("START_NOT_STICKY", service)
        self.assertIn("override fun onTaskRemoved", service)
        self.activity.write_text(self.earlier_activity(), encoding="utf-8")
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin().count(register), 1)
        again = self.kotlin()
        brand_android.apply(self.root)
        self.assertEqual(self.kotlin(), again)
        self.assertEqual(self.manifest.read_text(encoding="utf-8").count("DownloadService"), 1)

    def _the_minimum_sdk_is_raised_only_when_below_what_onnx_runtime_needs(self) -> None:
        raised = brand_android.min_sdk
        flutter = "        minSdk = flutter.minSdkVersion\n"
        text = raised(flutter)
        self.assertEqual(
            text, "        minSdk = maxOf(flutter.minSdkVersion, 24)\n"
        )
        self.assertEqual(raised(text), text)
        self.assertEqual(raised("minSdk = 21\n"), "minSdk = 24\n")
        self.assertEqual(raised("minSdk = 26\n"), "minSdk = 26\n")
        self.assertEqual(raised("no sdk here\n"), "no sdk here\n")
        # An existing keep file keeps its own rules.
        self.assertEqual(
            brand_android.proguard("-dontwarn x.**\n").count("-dontwarn x.**"), 1
        )
        self.assertIn("-keep class ai.onnxruntime.**", brand_android.proguard("-dontwarn x.**\n"))

    def _a_release_build_leaves_out_every_library_but_the_arm_ones(self) -> None:
        # Owner, 2027-01-01: the release APK is arm64-v8a and armeabi-v7a.
        # The other kinds are dropped for the release build type alone, so a
        # debug build still runs on an x86_64 emulator.
        brand_android.apply(self.root)
        gradle = self.gradle.read_text(encoding="utf-8")
        block = gradle[gradle.index("androidComponents {"):]
        self.assertEqual(gradle.count("androidComponents {"), 1)
        self.assertIn('onVariants(selector().withBuildType("release"))', block)
        self.assertIn('jniLibs.excludes.add("**/x86_64/**")', block)
        for abi in brand_android.RELEASE_ABIS:
            self.assertNotIn(f"/{abi}/", block)
        self.assertNotIn("abiFilters", gradle)
        self.assertNotIn('withBuildType("debug")', gradle)
        brand_android.apply(self.root)
        self.assertEqual(self.gradle.read_text(encoding="utf-8"), gradle)

    def _an_activity_without_the_engine_hook_is_an_error(self) -> None:
        with self.assertRaises(brand_android.BrandError):
            brand_android.asr("class MainActivity : FlutterActivity() {}")

    def _the_installer_is_visible_and_not_gated_on_resolve_activity(self) -> None:
        # #487: on Android 11+ the package installer is hidden from
        # resolveActivity without this <queries> entry.
        brand_android.apply(self.root)
        brand_android.apply(self.root)
        manifest = self.manifest.read_text(encoding="utf-8")
        self.assertEqual(manifest.count("application/vnd.android.package-archive"), 1)
        root = ET.fromstring(manifest)
        mimes = [
            data.get(f"{ANDROID}mimeType")
            for data in root.findall("queries/intent/data")
        ]
        self.assertIn("application/vnd.android.package-archive", mimes)
        body = self.kotlin().split("private fun installApk", 1)[1]
        body = body.split("\n    }\n", 1)[0]
        self.assertNotIn("resolveActivity", body)
        self.assertNotIn("startIfHandled", body)
        self.assertIn("catch (e: ActivityNotFoundException)", body)

    def earlier_activity(self) -> str:
        """MainActivity as the version before shareFiles wrote it."""
        old_imports = [
            "android.content.ActivityNotFoundException",
            "android.content.Intent",
            "android.provider.Settings",
            "android.speech.tts.TextToSpeech",
            "io.flutter.embedding.android.FlutterActivity",
            "io.flutter.embedding.engine.FlutterEngine",
            "io.flutter.plugin.common.MethodChannel",
        ]
        return (
            "package app.fluenough\n\n"
            + "".join(f"import {name}\n" for name in old_imports)
            + "\nclass MainActivity : FlutterActivity() {"
            + brand_android.VOICE_MEMBERS
            + "}\n"
        )


    def test_running_twice_is_running_once_and_another_shape_changes_nothing(self) -> None:
        cases = (
            self._running_twice_is_the_same_as_once,
            self._a_manifest_of_another_shape_is_an_error_and_nothing_changes,
            self._a_gradle_file_of_another_shape_is_an_error_and_nothing_changes,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                # Each case on a test of its own: its own setUp, cleanups.
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()

    def test_the_microphone_speech_internet_and_share_provider_are_declared(self) -> None:
        cases = (
            self._the_microphone_and_the_recogniser_are_declared,
            self._the_reminder_can_be_shown_and_survives_a_reboot,
            self._the_home_screen_widget_is_added_and_survives_a_second_run,
            self._a_missing_widget_template_is_an_error_and_nothing_changes,
            self._the_text_to_speech_engine_is_declared,
            self._the_internet_and_https_links_are_declared,
            self._automatic_backup_copies_the_database_alone,
            self._a_manifest_that_already_says_something_about_backup_is_corrected,
            self._the_files_are_lent_through_the_apps_own_provider,
            self._a_kept_update_reopens_the_installer_through_the_ota_provider,
            self._the_wallpaper_colour_is_read_on_android_12_and_later_only,
            self._say_can_listen_and_keep_the_voice_through_the_audio_source_extra,
            self._the_installer_is_visible_and_not_gated_on_resolve_activity,
            self._the_on_device_listener_runtime_is_added_once,
            self._downloads_go_on_in_a_foreground_service,
            self._the_minimum_sdk_is_raised_only_when_below_what_onnx_runtime_needs,
            self._a_release_build_leaves_out_every_library_but_the_arm_ones,
            self._an_activity_without_the_engine_hook_is_an_error,
        )
        for case in cases:
            with self.subTest(case.__name__.lstrip("_")):
                # Each case on a test of its own: its own setUp, cleanups.
                fresh = type(self)(case.__name__)
                fresh.setUp()
                try:
                    getattr(fresh, case.__name__)()
                finally:
                    fresh.doCleanups()


if __name__ == "__main__":
    unittest.main()
