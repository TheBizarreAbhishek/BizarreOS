#!/usr/bin/env python3
"""Fetch latest Pixel Canary fingerprints and Pixel security patch into pif/*.json."""

import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.request

PRODUCTS = [
    ("bluejay_beta", "bluejay", "32", "Pixel 6a"),
    ("panther_beta", "panther", "33", "Pixel 7"),
    ("cheetah_beta", "cheetah", "33", "Pixel 7 Pro"),
    ("lynx_beta", "lynx", "33", "Pixel 7a"),
    ("felix_beta", "felix", "33", "Pixel Fold"),
    ("tangorpro_beta", "tangorpro", "33", "Pixel Tablet"),
    ("shiba_beta", "shiba", "34", "Pixel 8"),
    ("husky_beta", "husky", "34", "Pixel 8 Pro"),
    ("akita_beta", "akita", "34", "Pixel 8a"),
    ("tokay_beta", "tokay", "34", "Pixel 9"),
    ("caiman_beta", "caiman", "34", "Pixel 9 Pro"),
    ("komodo_beta", "komodo", "34", "Pixel 9 Pro XL"),
    ("comet_beta", "comet", "34", "Pixel 9 Pro Fold"),
    ("tegu_beta", "tegu", "35", "Pixel 9a"),
    ("frankel_beta", "frankel", "36", "Pixel 10"),
    ("blazer_beta", "blazer", "36", "Pixel 10 Pro"),
    ("mustang_beta", "mustang", "36", "Pixel 10 Pro XL"),
    ("rango_beta", "rango", "36", "Pixel 10 Pro Fold"),
    ("stallion_beta", "stallion", "36", "Pixel 10a"),
    ("cubs_beta", "cubs", "36", "Pixel 11"),
    ("grizzly_beta", "grizzly", "36", "Pixel 11 Pro"),
    ("kodiak_beta", "kodiak", "36", "Pixel 11 Pro XL"),
    ("yogi_beta", "yogi", "36", "Pixel 11 Pro Fold"),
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


def fetch_build_for_product(key: str, product: str):
    url = f"https://content-flashstation-pa.googleapis.com/v1/builds?product={product}&key={key}"
    try:
        data = json.loads(fetch(url, {"Referer": "https://flash.android.com"}))
    except (urllib.error.URLError, urllib.error.HTTPError, json.JSONDecodeError) as e:
        print(f"Skipping {product}: {e}", file=sys.stderr)
        return None, False

    builds = data.get("flashstationBuild", [])
    if not builds:
        return None, False

    canaries = [b for b in builds if b.get("previewMetadata", {}).get("canary") is True]
    if canaries:
        return canaries[-1], True
    return builds[-1], False


def write_pif_json(path: str, payload: dict):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2)
        f.write("\n")


def main() -> int:
    key = get_flashstation_key()
    sec_patch = get_latest_security_patch()
    version = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d")

    out_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "pif")
    os.makedirs(out_dir, exist_ok=True)

    default_pif = None
    updated_count = 0

    for product, device, sdk, model in PRODUCTS:
        latest, is_canary = fetch_build_for_product(key, product)
        if not latest:
            continue

        build_id = latest["releaseCandidateName"]
        incremental = latest["buildId"]
        pif = {
            "VERSION": version,
            "FINGERPRINT": f"google/{product}/{device}:CANARY/{build_id}/{incremental}:user/release-keys",
            "MANUFACTURER": "Google",
            "MODEL": model,
            "BRAND": "google",
            "PRODUCT": product,
            "DEVICE": device,
            "RELEASE": "CANARY",
            "ID": build_id,
            "INCREMENTAL": incremental,
            "SECURITY_PATCH": sec_patch,
            "DEVICE_INITIAL_SDK_INT": sdk,
        }
        write_pif_json(os.path.join(out_dir, f"{device}.json"), pif)
        updated_count += 1

        if default_pif is None and is_canary:
            default_pif = pif

    if default_pif is None:
        raise RuntimeError("No canary builds returned by FlashStation")

    write_pif_json(os.path.join(out_dir, "pif.json"), default_pif)
    print(f"Updated {updated_count} device PIF files + pif.json")
    print(json.dumps(default_pif, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
