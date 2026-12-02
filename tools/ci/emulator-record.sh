#!/usr/bin/env bash
# CI only: runs inside reactivecircus/android-emulator-runner once the emulator has booted.
# Installs the APK, points its dev server at Metro on the host (10.0.2.2:8320, as start-all.sh does),
# warms the bundle, then records (MODE=record) or probes (MODE=probe) this shard's pages ($PAGES).
# Never fails the job: a failed page is in the results, not in the job status.
set +e
cd "$(dirname "$0")/../.."
APK="${APK:-apk/app-debug.apk}"
export ANDROID_SERIAL="${ANDROID_SERIAL:-$(adb devices | awk '/emulator-/{print $1; exit}')}"
echo "device: $ANDROID_SERIAL"
for s in window_animation_scale transition_animation_scale animator_duration_scale; do adb shell settings put global $s 0; done
for i in 1 2 3 4 5; do adb install -r "$APK" 2>&1 | tee /tmp/install.log | grep -q Success && break; echo "install attempt $i failed"; sleep 10; done
# The APK's dev server host = Metro on the host machine (same as start-all.sh).
adb shell "run-as com.mycopilotapp sh -c 'mkdir -p shared_prefs && echo \"<?xml version=\\\"1.0\\\" encoding=\\\"utf-8\\\" standalone=\\\"yes\\\" ?><map><string name=\\\"debug_http_host\\\">10.0.2.2:8320</string></map>\" > shared_prefs/com.mycopilotapp_preferences.xml'"
adb shell "run-as com.mycopilotapp cat shared_prefs/com.mycopilotapp_preferences.xml"; echo
adb reverse tcp:8320 tcp:8320 || true   # localhost:8320 on the device also reaches Metro
# A photo on the device for the Multimodal Attachments page's Attach picker (the reader picks their own).
adb push tools/attach-sample.png /sdcard/Download/attach-sample.png && adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/attach-sample.png >/dev/null || true
mkdir -p logs ci-logs
# Bundle Mode writes .worklets/<id>.js on the fly; Metro can fail the first bundles with "Failed to get the
# SHA-1" (react-native-streamdown's guide: "reload the app a few times"). Warm the exact bundle the app asks
# for until Metro serves it (HTTP 200); after 3 failures in a row, restart Metro so it indexes them.
BUNDLE_URL="http://localhost:8320/.expo/.virtual-metro-entry.bundle?platform=android&dev=true&lazy=true&minify=false&app=com.mycopilotapp&modulesOnly=false&runModule=true"
fails=0
for i in $(seq 1 15); do
  code=$(curl -s -o /tmp/bundle.js -w '%{http_code}' --max-time 300 "$BUNDLE_URL")
  echo "bundle warm attempt $i: HTTP $code ($(wc -c < /tmp/bundle.js) bytes)"
  [ "$code" = "200" ] && break
  echo "--- body (first 600 bytes) ---"; head -c 600 /tmp/bundle.js; echo; echo "---"
  fails=$((fails + 1))
  if [ "$fails" -ge 3 ]; then
    echo "3 failed warm attempts in a row: restarting Metro on :8320"
    pkill -f "react-native start --port 8320" || true; sleep 3
    (cd MyCopilotApp && nohup npx react-native start --port 8320 >> ../logs/metro-8320.log 2>&1 &)
    for j in $(seq 1 60); do curl -s -o /dev/null http://localhost:8320/status && break; sleep 2; done
    fails=0
  fi
  sleep 3
done
adb logcat -v time > ci-logs/logcat.log 2>&1 &
# Open the app once off camera: the device loads the JS bundle now, so the first filmed take starts without the "Downloading x%" banner.
adb shell monkey -p com.mycopilotapp -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
for i in $(seq 1 60); do
  sleep 3
  adb shell uiautomator dump /sdcard/warm.xml >/dev/null 2>&1
  x=$(adb shell cat /sdcard/warm.xml 2>/dev/null)
  echo "$x" | grep -qiE 'Downloading|Loading from|Bundling' && continue
  echo "$x" | grep -q 'package="com.mycopilotapp"' && { echo "app loaded after $((i * 3))s"; break; }
done
sleep 5
node autorecorder/scripts/write-versions.mjs 2>/dev/null || echo "::warning::write-versions failed"
cd autorecorder
if [ "${MODE:-record}" = "probe" ]; then
  # Every page of the shard, one at a time on this emulator; a failing page gets a second run.
  npx tsx ../tools/probe-android.mts ${PAGES//,/ } --repeat 1 --retry-fail 1 2>&1 | tee ../ci-logs/probe.log
else
  xvfb-run --auto-servernum --server-args="-screen 0 1920x1080x24" \
    npm run record -- "--pages=$PAGES" 2>&1 | tee ../ci-logs/record.log
fi
echo "exit=${PIPESTATUS[0]}"
exit 0
