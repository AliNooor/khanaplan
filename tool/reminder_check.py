"""Checks that the weekly reminder really appears on Android.

Run:  python tool/reminder_check.py path/to/app.apk
Needs an emulator without Google services, because it sets the clock (root).
The reminder is on Sunday 19:00. The check restarts the phone, sets the clock
to a few minutes before that, and then waits for the notification.
"""
import re
import sys
import time

from android_check import APP, adb, find, no_crashes, pending_alarms, run, scroll_down, see, shot, start, tap


def wait_for_phone():
    adb("wait-for-device")
    end = time.time() + 240
    while time.time() < end:
        if adb("shell", "getprop", "sys.boot_completed").strip() == "1":
            time.sleep(10)
            return
        time.sleep(3)
    raise SystemExit("FAIL: the phone did not start again")


def main():
    adb("uninstall", APP)
    print(adb("install", sys.argv[1]))
    start()
    see("No plan yet", 90)
    adb("shell", "pm", "grant", APP, "android.permission.POST_NOTIFICATIONS")

    print("== Turn the reminder on")
    tap("^Settings")
    tap("Remind me to plan")
    see("Next reminder: Sunday")
    time.sleep(2)
    print("  alarms:", pending_alarms())
    if not pending_alarms():
        raise SystemExit("FAIL: no weekly alarm was scheduled")
    if not find("Send test notification", 4):
        scroll_down()
    shot("20_reminder_on")

    print("== Restart the phone, do not open the app")
    adb("reboot")
    time.sleep(8)
    wait_for_phone()
    adb("shell", "input", "keyevent", "82")
    for _ in range(20):
        if pending_alarms():
            break
        time.sleep(3)
    print("  alarms:", pending_alarms())
    if not pending_alarms():
        raise SystemExit("FAIL: the reminder was lost when the phone restarted")
    print("  ok: the reminder is scheduled again after a phone restart")

    print("== Sunday 18:57: wait for the real reminder with the app closed")
    adb("root")
    time.sleep(4)
    adb("wait-for-device")
    adb("shell", "settings", "put", "global", "auto_time", "0")
    weekday = int(adb("shell", "date", "+%u"))
    stamp = int(adb("shell", "date", "+%s")) + (7 - weekday) * 86400
    day = adb("shell", "date", "-d", f"@{stamp}", "+%m%d")
    year = adb("shell", "date", "-d", f"@{stamp}", "+%Y")
    adb("shell", "date", f"{day.strip()}1857{year.strip()}.00")
    print("  phone clock:", adb("shell", "date").strip())
    start()  # the app schedules the reminder again when it opens
    see("No plan yet", 60)
    time.sleep(3)
    adb("shell", "input", "keyevent", "3")
    time.sleep(2)
    adb("shell", "am", "kill", APP)
    time.sleep(2)
    adb("shell", "input", "swipe", "540", "2000", "540", "600", "300")  # list of apps, to see the icon
    time.sleep(3)
    shot("22_app_icon")
    print("  app closed:", not adb("shell", "pidof", APP).strip())
    end = time.time() + 14 * 60  # Android may show it some minutes later to save battery
    while time.time() < end:
        if re.search(re.escape(APP), adb("shell", "dumpsys", "notification", "--noredact").split("mArchive")[0].split("Notification List:")[-1].split("\n\n")[0]):
            break
        time.sleep(10)
    else:
        print(adb("shell", "dumpsys", "alarm")[:6000])
        raise SystemExit("FAIL: the reminder did not appear")
    print("  ok: the reminder appeared at", adb("shell", "date").strip())
    adb("shell", "cmd", "statusbar", "expand-notifications")
    see("Time to plan next week")
    shot("21_real_reminder")
    tap("Time to plan next week")
    see("Tell me about", 60)
    if not pending_alarms():
        raise SystemExit("FAIL: next week's reminder is not scheduled")
    print("  ok: next week's reminder is scheduled", pending_alarms())
    no_crashes()
    print("REMINDER CHECKS PASSED")


run(main)
