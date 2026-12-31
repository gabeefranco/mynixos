#!/usr/bin/env python3
"""Prints the state of every KDE Connect device as one line of JSON.

Quickshell has no generic D-Bus client, so this asks kdeconnectd through busctl.
"""
import json
import subprocess

SERVICE = "org.kde.kdeconnect"
ROOT = "/modules/kdeconnect"
DEVICE = "org.kde.kdeconnect.device"


def call(path, interface, method, *args):
    out = subprocess.run(
        ["busctl", "--user", "--json=short", "call", SERVICE, path, interface, method, *args],
        capture_output=True, text=True, timeout=5, check=True).stdout
    return json.loads(out)["data"] if out.strip() else []


def properties(path, interface):
    """All properties of an interface, or {} if the object isn't there."""
    try:
        data = call(path, "org.freedesktop.DBus.Properties", "GetAll", "s", interface)
    except subprocess.CalledProcessError:
        return {}
    return {key: value["data"] for key, value in data[0].items()}


def notifications(path):
    try:
        ids = call(path + "/notifications", DEVICE + ".notifications", "activeNotifications")[0]
    except subprocess.CalledProcessError:
        return []
    result = []
    for public_id in ids:
        item = properties(f"{path}/notifications/{public_id}", DEVICE + ".notifications.notification")
        if item:
            result.append({
                "id": public_id,
                "app": item.get("appName", ""),
                "title": item.get("title", ""),
                "text": item.get("text") or item.get("ticker", ""),
                "dismissable": item.get("dismissable", False),
                "replyable": bool(item.get("replyId")),
            })
    return result


def device(device_id):
    path = f"{ROOT}/devices/{device_id}"
    info = properties(path, DEVICE)
    result = {
        "id": device_id,
        "name": info.get("name", ""),
        "type": info.get("type", ""),
        "reachable": info.get("isReachable", False),
        "paired": info.get("isPaired", False),
        "pairRequested": info.get("isPairRequested", False),
        "pairRequestedByPeer": info.get("isPairRequestedByPeer", False),
        "key": info.get("verificationKey", ""),
    }
    if not (result["paired"] and result["reachable"]):
        return result

    battery = properties(path + "/battery", DEVICE + ".battery")
    if battery.get("charge", -1) >= 0:
        result["battery"] = battery["charge"]
        result["charging"] = battery.get("isCharging", False)

    signal = properties(path + "/connectivity_report", DEVICE + ".connectivity_report")
    if signal.get("cellularNetworkStrength", -1) >= 0:
        result["network"] = signal.get("cellularNetworkType", "")
        result["strength"] = signal["cellularNetworkStrength"]  # 0 to 4

    commands = properties(path + "/remotecommands", DEVICE + ".remotecommands").get("commands")
    try:
        commands = json.loads(bytes(commands or b"{}"))
        result["commands"] = [{"key": key, "name": value.get("name", key)} for key, value in commands.items()]
    except (ValueError, AttributeError):
        result["commands"] = []

    result["notifications"] = notifications(path)
    return result


def main():
    try:
        ids = call(ROOT, "org.kde.kdeconnect.daemon", "devices", "bb", "false", "false")[0]
        print(json.dumps([device(i) for i in ids]))
    except (OSError, subprocess.SubprocessError, ValueError):
        print("null")  # kdeconnect isn't installed or isn't answering


if __name__ == "__main__":
    main()
