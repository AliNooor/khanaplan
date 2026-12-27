"""End-to-end check of the real APK on an Android emulator or phone, using adb.

Run:  python tool/android_check.py path/to/app.apk
Checks CRUD, search, the planner, data after a restart with no internet, and
the notification when it is denied, allowed and tapped. Saves screenshots.
"""
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

APP = "com.alinoor.khanaplan"
OUT = Path("android-shots")
OUT.mkdir(exist_ok=True)


def adb(*args, binary=False):
    done = subprocess.run(["adb", *args], capture_output=True, timeout=90)
    return done.stdout if binary else done.stdout.decode(errors="replace")


def shot(name):
    (OUT / f"{name}.png").write_bytes(adb("exec-out", "screencap", "-p", binary=True))


def nodes():
    """Everything on screen: (text, class, (left, top, right, bottom))."""
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    raw = adb("exec-out", "cat", "/sdcard/ui.xml")
    try:
        root = ET.fromstring(raw)
    except ET.ParseError:
        return []
    found = []
    for n in root.iter("node"):
        box = tuple(map(int, re.findall(r"-?\d+", n.get("bounds", ""))))
        text = " ".join(filter(None, [n.get("text"), n.get("content-desc"), n.get("hint")]))
        found.append((text, n.get("class", ""), box))
    frozen = [t for t, _, _ in found if "isn't responding" in t]
    if frozen and "KhanaPlan" in frozen[0]:
        raise SystemExit("FAIL: " + frozen[0])
    if frozen:  # another app on the slow emulator, its message covers our screen
        print("  note:", frozen[0])
        for text, _, (x1, y1, x2, y2) in found:
            if text == "Wait":
                adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))
                time.sleep(2)
        return []
    return found


def find(pattern, wait=20):
    end = time.time() + wait
    while time.time() < end:
        for text, _, box in nodes():
            if re.search(pattern, text):
                return text, box
        time.sleep(0.7)
    return None


def see(pattern, wait=20):
    hit = find(pattern, wait)
    if not hit:
        shot("FAILED")
        print("ON SCREEN:", [t for t, _, _ in nodes() if t])
        raise SystemExit(f"FAIL: did not see {pattern!r}")
    print(f"  ok: {pattern}")
    return hit


def tap(pattern, wait=20):
    box = see(pattern, wait)[1]
    for _ in range(10):  # wait until the button stops moving
        time.sleep(0.4)
        again = find(pattern, 5)
        if again and again[1] == box:
            break
        box = again[1] if again else box
    x1, y1, x2, y2 = box
    adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))
    time.sleep(1.2)


def fill(index, value):
    """Replaces the text in the n-th text box on screen."""
    boxes = [b for _, c, b in nodes() if "EditText" in c]
    x1, y1, x2, y2 = boxes[index]
    adb("shell", "input", "tap", str((x1 + x2) // 2), str((y1 + y2) // 2))
    time.sleep(0.8)
    adb("shell", "input", "keyevent", "123", *["67"] * 14)  # end, then delete
    adb("shell", "input", "text", value.replace(" ", "%s"))
    time.sleep(0.5)


def keyboard_open():
    return "mInputShown=true" in adb("shell", "dumpsys", "input_method")


def hide_keyboard():
    if keyboard_open():
        adb("shell", "input", "keyevent", "4")
        time.sleep(0.8)


def scroll_down():
    size = list(map(int, re.findall(r"\d+", adb("shell", "wm", "size"))[-2:]))
    x, h = size[0] // 2, size[1]
    adb("shell", "input", "swipe", str(x), str(int(h * 0.7)), str(x), str(int(h * 0.3)), "400")
    time.sleep(1.2)


def pending_alarms():
    """Alarms that Android will still fire for the app (not its alarm history)."""
    return re.findall(r"RTC\w* #\d+: Alarm\{[^}]*" + re.escape(APP) + r"[^}]*\}", adb("shell", "dumpsys", "alarm"))


def start():
    return adb("shell", "am", "start", "-W", "-n", f"{APP}/.MainActivity")


def save_evidence():
    """Phone log and the state of every app thread, to find out why it stopped."""
    (OUT / "logcat.txt").write_text(adb("logcat", "-d", "-b", "main,system,crash,events"), encoding="utf-8")
    pid = adb("shell", "pidof", APP).strip()
    adb("root")
    time.sleep(3)
    parts = [adb("shell", "uptime"), adb("shell", "top", "-b", "-n", "1", "-m", "15")]
    if pid:
        parts.append(adb("shell", "debuggerd", "-b", pid))
    (OUT / "threads.txt").write_text("\n\n".join(parts), encoding="utf-8")


def first_starts(count):
    """Starts the app like a new user, several times, and measures how long it loads."""
    print(f"== {count} first starts with an empty phone storage")
    for i in range(count):
        adb("shell", "pm", "clear", APP)
        began = time.time()
        start()
        see("No plan yet", 60)
        print(f"  start {i + 1}: ready within {time.time() - began:.1f} s")


def main():
    adb("logcat", "-G", "16M")
    print("== Phone:", adb("shell", "nproc").strip(), "processors, load", adb("shell", "cat", "/proc/loadavg").strip())
    print("== Install and first start")
    adb("uninstall", APP)
    print(adb("install", sys.argv[1]))
    start()
    see("No plan yet", 90)
    shot("01_first_start")
    first_starts(10)

    print("== Make a plan (FR-06, FR-07)")
    tap("^Make a plan")
    see("Tell me about")
    fill(0, "2000")
    hide_keyboard()
    tap("^Create my week")
    see("lowest budget that works")
    shot("02_no_plan_fits")
    tap("^OK$")
    fill(0, "7500")
    hide_keyboard()
    tap("^Create my week")
    see("21 meals")
    time.sleep(5)  # the message at the bottom goes away
    shot("02_week")

    print("== Add a dish: errors first, then save (FR-01, validation)")
    tap("^Dishes")
    see("30 saved")
    shot("03_dishes")
    tap("^Add dish")
    tap("^Save dish")
    see("cannot be empty")
    shot("04_form_errors")
    fill(0, "Lauki chana")
    hide_keyboard()
    fill(1, "48")
    hide_keyboard()
    fill(2, "430")
    hide_keyboard()
    fill(3, "15")
    hide_keyboard()
    tap("^Add$")
    see("^Add ingredient")
    fill(-1, "Lauki 250 g")
    tap("^Add$")
    hide_keyboard()
    tap("^Save dish")
    see("31 saved")
    tap("^Shopping")
    see("0 of .* bought")
    tap("^Onion|^Tomatoes|^Roti")
    see("1 of .* bought")
    shot("12_shopping")
    tap("^Dishes")

    print("== Search (FR-05), detail (FR-02), edit (FR-03)")
    fill(0, "lauki")
    hide_keyboard()
    time.sleep(1)
    shot("13_search")
    tap("Lauki chana")
    see("Rs 48")
    tap("^Edit dish")
    see("Save dish")
    fill(1, "52")
    hide_keyboard()
    tap("^Save dish")
    see("Rs 52")
    shot("05_detail_edited")

    print("== Restart with no internet: everything must still be there (NFR-02)")
    adb("shell", "cmd", "connectivity", "airplane-mode", "enable")
    adb("shell", "am", "force-stop", APP)
    timing = start()
    print("  cold start:", re.findall(r"TotalTime: \d+", timing))
    see("21 meals", 60)
    shot("06_after_restart")
    tap("^Shopping")
    see("1 of .* bought")
    tap("^Dishes")
    see("31 saved")
    fill(0, "lauki")
    hide_keyboard()
    tap("Lauki chana")
    see("Rs 52")

    print("== Delete asks first (FR-04)")
    tap("^Delete dish")
    see("Delete this dish")
    shot("07_delete_confirm")
    tap("^Delete$")
    see("30 saved")
    time.sleep(2)
    if keyboard_open():
        shot("FAILED")
        raise SystemExit("FAIL: the keyboard opened again after coming back from a dish")
    print("  ok: keyboard stays closed after coming back")

    print("== Reminder (FR-08): deny, then allow")
    tap("^Settings")
    if pending_alarms():
        raise SystemExit("FAIL: an alarm exists before the reminder is on")
    tap("Remind me to plan")
    see("Allow KhanaPlan to send you notifications|Allow.*notifications")
    shot("08_permission")
    tap("(?i)^Don.t allow$")
    see("Notifications are blocked")
    shot("09_denied")
    tap("^OK$")
    see("Remind me to plan")
    adb("shell", "pm", "grant", APP, "android.permission.POST_NOTIFICATIONS")
    tap("Remind me to plan")
    time.sleep(3)
    alarms = pending_alarms()
    if not alarms:
        shot("FAILED")
        raise SystemExit("FAIL: no weekly alarm was scheduled")
    print("  ok: weekly alarm is scheduled", alarms)
    if not find("Send test notification", 4):
        scroll_down()
    shot("10_settings")
    tap("Send test notification")
    time.sleep(3)
    adb("shell", "cmd", "statusbar", "expand-notifications")
    see("Time to plan next week")
    shot("11_notification")
    tap("Time to plan next week")
    see("Tell me about")
    print("  ok: tapping the notification opened Make a plan")

    print("== Tap the notification while the app is closed")
    adb("shell", "input", "keyevent", "4")
    tap("^Settings")
    if not find("Send test notification", 4):
        scroll_down()
    tap("Send test notification")
    time.sleep(2)
    adb("shell", "input", "keyevent", "3")  # Home
    time.sleep(2)
    adb("shell", "am", "kill", APP)
    time.sleep(2)
    if adb("shell", "pidof", APP).strip():
        raise SystemExit("FAIL: the app did not close, so this check would prove nothing")
    print("  ok: the app is closed")
    adb("shell", "cmd", "statusbar", "expand-notifications")
    tap("Time to plan next week")
    see("Tell me about", 60)

    print("== The reminder is still scheduled after an app restart")
    adb("shell", "am", "force-stop", APP)
    start()
    see("21 meals", 60)
    time.sleep(3)
    print("  alarms:", pending_alarms())
    if not pending_alarms():
        raise SystemExit("FAIL: the reminder was lost after a restart")

    print("== Unsaved changes, copy the shopping list, clear the plan")
    tap("^Dishes")
    tap("^Add dish")
    fill(0, "Half typed")
    hide_keyboard()
    tap("^Close")
    see("Leave without saving")
    shot("14_unsaved")
    tap("^Leave$")
    tap("^Shopping")
    tap("^Copy list")
    see("List copied")
    tap(r"^Week\b")  # not "Weekly budget"
    for _ in range(4):
        if find("^Clear this plan", 2):
            break
        scroll_down()
    time.sleep(5)  # the message at the bottom goes away
    tap("^Clear this plan")
    see("Your dishes and settings stay")
    shot("15_clear_plan")
    tap("^Clear plan$")
    see("No plan yet")
    tap("^Shopping")
    see("No shopping list yet")
    shot("16_empty_shopping")

    print("== Delete all data: the app says what to do next")
    tap("^Settings")
    for _ in range(4):
        if find("^Delete all data", 2):
            break
        scroll_down()
    tap("^Delete all data")
    tap("^Delete all$")
    see("All data deleted")
    tap(r"^Week\b")  # not "Weekly budget"
    see("No dishes saved")
    shot("17_no_dishes")
    tap("^Load sample dishes")
    see("No plan yet")

    no_crashes()
    print("ALL ANDROID CHECKS PASSED")


def no_crashes():
    crashes = adb("logcat", "-d", "-b", "crash")
    if APP in crashes:
        raise SystemExit("FAIL: the app crashed\n" + crashes)


def run(check):
    try:
        check()
    except BaseException:
        save_evidence()
        raise


if __name__ == "__main__":
    run(main)
