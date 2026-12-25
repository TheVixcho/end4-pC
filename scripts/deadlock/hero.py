#!/usr/bin/env python3
"""Download a Deadlock hero's art into the cache and print its data as JSON."""
import json, os, re, sys, urllib.request

API = "https://api.deadlock-api.com/v1/assets/heroes"
CACHE = os.path.join(os.environ.get("XDG_CACHE_HOME", os.path.expanduser("~/.cache")), "quickshell", "deadlock")


def download(url, path):
    req = urllib.request.Request(url, headers={"User-Agent": "quickshell-widget"})
    with urllib.request.urlopen(req, timeout=20) as r:
        data = r.read()
    with open(path + ".part", "wb") as f:
        f.write(data)
    os.replace(path + ".part", path)


def main(name):
    slug = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
    meta = os.path.join(CACHE, slug + ".json")
    if not os.path.exists(meta):
        os.makedirs(CACHE, exist_ok=True)
        index = os.path.join(CACHE, "heroes.json")
        download(API, index)
        with open(index) as f:
            hero = next((h for h in json.load(f) if h["name"].lower() == name.lower()), None)
        if hero is None:
            sys.exit("unknown hero: " + name)
        card = os.path.join(CACHE, slug + ".png")
        logo = os.path.join(CACHE, slug + "-name.svg")
        download(hero["images"]["icon_hero_card"], card)
        download(hero["images"]["name_image"], logo)
        with open(meta, "w") as f:
            json.dump({"name": hero["name"], "card": card, "logo": logo,
                       "role": hero["description"].get("role", ""),
                       "color": hero["colors"]["style_hex"]}, f)
    with open(meta) as f:
        print(f.read())


main(sys.argv[1])
