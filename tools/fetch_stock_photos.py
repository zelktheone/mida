#!/usr/bin/env python3
"""Fetch REAL stock photos for Mida recipes from Wikimedia Commons and
Wikipedia lead images (all freely licensed). One photo per recipe.

Writes candidates to ../stock-candidates/<recipe_id>.jpg and a
manifest.json with source page, author and licence for credits.
"""
import json
import os
import subprocess
import sys
import urllib.parse

UA = "MidaApp/1.0 (stock photo fetch; contact zouhairelk9@gmail.com)"
OUT = os.path.join(os.path.dirname(__file__), "..", "stock-candidates")
os.makedirs(OUT, exist_ok=True)

# recipe_id -> ordered attempts: ("wiki", lang, title) or ("search", term)
PLAN = {
    "msemen_tea": [("wiki", "en", "Msemen"), ("wiki", "fr", "Msemen"),
                   ("search", "Msemen")],
    "baghrir": [("wiki", "en", "Baghrir"), ("wiki", "fr", "Baghrir"),
                ("search", "Baghrir")],
    "omelette_tomato": [("search", "omelette tomato pan"),
                        ("search", "tomato omelette")],
    "bread_cheese_olives": [("search", "Moroccan breakfast"),
                            ("search", "breakfast olives cheese bread")],
    "oat_porridge": [("search", "oatmeal porridge bowl dates"),
                     ("search", "porridge bowl")],
    "bissara": [("wiki", "en", "Bissara"), ("wiki", "fr", "Bissara"),
                ("search", "Bissara soup")],
    "eggs_peppers": [("search", "scrambled eggs peppers"),
                     ("search", "eggs peppers breakfast pan")],
    "yogurt_jam": [("search", "yogurt jam breakfast bowl"),
                   ("search", "yogurt glass jam")],
    "couscous_friday": [("wiki", "en", "Couscous"),
                        ("search", "Moroccan couscous vegetables"),
                        ("search", "Couscous Maroc")],
    "tagine_chicken_lemon": [("search", "chicken tagine lemon olives"),
                             ("wiki", "fr", "Tajine"),
                             ("search", "Tajine poulet citron")],
    "tagine_kefta_eggs": [("search", "kefta tagine eggs"),
                          ("search", "Tajine kefta oeufs"),
                          ("search", "meatballs tomato eggs tagine")],
    "tagine_beef_prunes": [("search", "tagine prunes"),
                           ("search", "Tajine pruneaux"),
                           ("search", "beef tagine prunes almonds")],
    "lentils_tomato": [("search", "lentils tomato sauce bowl"),
                       ("search", "lentil stew bowl")],
    "loubia": [("wiki", "fr", "Loubia"), ("search", "white beans tomato sauce"),
               ("search", "Loubia beans")],
    "rfissa": [("wiki", "en", "Rfissa"), ("wiki", "fr", "Rfissa"),
               ("search", "Rfissa")],
    "sardines_chermoula": [("search", "grilled sardines"),
                           ("search", "sardines grill lemon"),
                           ("wiki", "fr", "Chermoula")],
    "pasta_tuna": [("search", "pasta tuna tomato"),
                   ("search", "tuna pasta bowl")],
    "tagine_vegetable": [("search", "vegetable tagine"),
                         ("search", "Tajine legumes"),
                         ("search", "vegetable stew tagine pot")],
    "tagine_beef_greenbeans": [("search", "green beans beef stew"),
                               ("search", "green beans tomato stew")],
    "zaalouk_eggs": [("wiki", "en", "Zaalouk"), ("wiki", "fr", "Zaalouk"),
                     ("search", "Zaalouk")],
    "rice_chicken": [("search", "chicken rice peppers"),
                     ("search", "rice chicken plate")],
    "tagine_potato": [("search", "potato tagine"),
                      ("search", "potatoes olives stew")],
    "tagine_lamb_raisins": [("search", "lamb tagine"),
                            ("search", "Tajine agneau"),
                            ("search", "lamb stew raisins")],
    "harira": [("wiki", "en", "Harira"), ("wiki", "fr", "Harira"),
               ("search", "Harira soup")],
    "chorba": [("wiki", "fr", "Chorba"), ("search", "Chorba soup"),
               ("search", "vermicelli soup tomato")],
    "soup_potato_carrot": [("search", "carrot soup bowl"),
                           ("search", "potato carrot soup")],
    "omelette_salad": [("search", "omelette salad plate"),
                       ("search", "omelette breakfast salad")],
    "lentil_soup": [("search", "lentil soup bowl"),
                    ("search", "red lentil soup")],
    "tuna_potato_salad": [("search", "potato salad tuna"),
                          ("search", "tuna salad bowl")],
    "seffa": [("wiki", "fr", "Seffa"), ("wiki", "en", "Seffa"),
              ("search", "Seffa")],
    "chickpea_soup": [("search", "chickpea soup bowl"),
                      ("search", "chickpea stew cumin")],
    "zaalouk_bread": [("search", "Zaalouk aubergine salad"),
                      ("search", "aubergine salad bread")],
    "light_lben": [("search", "Moroccan dates cheese bread"),
                   ("search", "dates cheese breakfast"),
                   ("search", "fermented milk glass dates")],
    "fish_sardines_salad": [("search", "grilled sardines salad"),
                            ("search", "sardines plate salad lemon")],
    "bissara_dinner": [("search", "Bissara"),
                       ("search", "split pea soup olive oil")],
}


def api_json(host, params):
    url = f"https://{host}/w/api.php?" + urllib.parse.urlencode(params)
    out = subprocess.run(
        ["curl", "-s", "-A", UA, url], capture_output=True, text=True)
    try:
        return json.loads(out.stdout)
    except Exception:
        return {}


def wiki_lead(lang, title):
    d = api_json(f"{lang}.wikipedia.org", {
        "action": "query", "titles": title, "prop": "pageimages|imageinfo",
        "piprop": "original", "iiprop": "url|size|mime|extmetadata",
        "format": "json"})
    for p in d.get("query", {}).get("pages", {}).values():
        img = p.get("original")
        if img and img.get("source"):
            return img["source"], p.get("imageinfo", [{}])[0]
    return None, None


def commons_search(term):
    d = api_json("commons.wikimedia.org", {
        "action": "query", "list": "search", "srsearch": term + " filetype:bitmap",
        "srnamespace": 6, "srlimit": 12, "format": "json"})
    titles = [i["title"] for i in d.get("query", {}).get("search", [])]
    results = []
    for t in titles:
        d2 = api_json("commons.wikimedia.org", {
            "action": "query", "titles": t, "prop": "imageinfo",
            "iiprop": "url|size|mime|extmetadata", "iiurlwidth": 1200,
            "format": "json"})
        for p in d2.get("query", {}).get("pages", {}).values():
            ii = p.get("imageinfo", [None])[0]
            if not ii:
                continue
            w, h = ii.get("width", 0), ii.get("height", 0)
            if ii.get("mime") not in ("image/jpeg", "image/png"):
                continue
            if w < 900 or h == 0 or w / h < 0.95:
                continue
            results.append((ii.get("thumburl") or ii["url"], ii))
    return results


def download(url, dest):
    r = subprocess.run(["curl", "-sL", "-A", UA, "-o", dest, url],
                       capture_output=True)
    return r.returncode == 0 and os.path.getsize(dest) > 20000


def credit_of(ii):
    md = ii.get("extmetadata", {}) if ii else {}
    def v(k):
        x = md.get(k, {}).get("value", "")
        return x
    import re
    artist = re.sub("<[^>]+>", "", v("Artist")).strip()
    return {"author": artist[:120], "license": v("LicenseShortName"),
            "page": ii.get("descriptionurl", "") if ii else ""}


manifest = {}
only = sys.argv[1:] or None
for rid, attempts in PLAN.items():
    if only and rid not in only:
        continue
    dest = os.path.join(OUT, rid + ".jpg")
    got = None
    for att in attempts:
        if att[0] == "wiki":
            url, ii = wiki_lead(att[1], att[2])
            if url and download(url, dest):
                got = {"via": f"wiki {att[1]}:{att[2]}", "url": url,
                       **credit_of(ii or {})}
                break
        else:
            for url, ii in commons_search(att[1]):
                if download(url, dest):
                    got = {"via": f"commons search '{att[1]}'", "url": url,
                           **credit_of(ii)}
                    break
            if got:
                break
    manifest[rid] = got or {"via": "FAILED"}
    print(rid, "->", (got or {}).get("via", "FAILED"))

with open(os.path.join(OUT, "manifest.json"), "w") as f:
    json.dump(manifest, f, indent=1, ensure_ascii=False)
fails = [k for k, v in manifest.items() if v.get("via") == "FAILED"]
print("\nFAILED:", fails if fails else "none")
