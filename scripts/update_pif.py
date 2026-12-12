#!/usr/bin/env python3
"""Fetch latest Pixel Canary fingerprint and Pixel security patch into pif/pif.json."""

import datetime
import json
import os
import re
import sys
import urllib.request

PRODUCTS = [
    ("bluejay_beta", "bluejay", "32"),
    ("felix_beta", "felix", "33"),
    ("tangorpro_beta", "tangorpro", "33"),
    ("akita_beta", "akita", "34"),
    ("tokay_beta", "tokay", "34"),
]


def fetch(url, headers=None):
    h = {"User-Agent": "Mozilla/5.0"}
    if headers:
        h.update(headers)
    req = urllib.request.Request(url, headers=h)
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.read().decode("utf-8", "ignore")


def get_flashstation_key() -> str:
    html = fetch("https://flash.android.com/")
    m = re.search(r"<body data-client-config=([^>]+)>", html)
    if not m:
        raise RuntimeError("Could not find data-client-config in flash.android.com")
    return m.group(1).split(";")[1].split("&")[0]


def get_latest_security_patch() -> str:
    html = fetch("https://source.android.com/docs/security/bulletin/pixel")
    dates = re.findall(r"<td>(202[5-9]-[0-9]{2}-[0-9]{2})</td>", html)
    if not dates:
        dates = re.findall(r"(202[5-9]-[0-9]{2}-0[15])", html)
    if not dates:
        raise RuntimeError("Could not find security patch date")
    return sorted(set(dates), reverse=True)[0]


def get_latest_canary(key):
    for product, device, sdk in PRODUCTS:
        url = f"https://content-flashstation-pa.googleapis.com/v1/builds?product={product}&key={key}"
        data = json.loads(fetch(url, {"Referer": "https://flash.android.com"}))
        canaries = [b for b in data.get("flashstationBuild", []) if b.get("previewMetadata", {}).get("canary") is True]
        if canaries:
            latest = canaries[-1]
            return (
                product,
                device,
                latest["releaseCandidateName"],
                latest["buildId"],
                sdk,
            )
    raise RuntimeError("No canary builds returned by FlashStation")


def main() -> int:
    key = get_flashstation_key()
    product, device, build_id, incremental, sdk = get_latest_canary(key)
    sec_patch = get_latest_security_patch()
    version = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d")

    pif = {
        "VERSION": version,
        "FINGERPRINT": f"google/{product}/{device}:CANARY/{build_id}/{incremental}:user/release-keys",
        "SECURITY_PATCH": sec_patch,
        "DEVICE_INITIAL_SDK_INT": sdk,
    }

    out_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "pif")
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, "pif.json")
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(pif, f, indent=2)
        f.write("\n")

    print(json.dumps(pif, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
