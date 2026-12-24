#!/usr/bin/env python3
"""Merge new strings into the ARB files.

Usage: python3 -I tool/arb_add.py strings.json [--replace]

Refuses keys that already exist (so a new string can't silently change
an old one) unless --replace is given.

strings.json: {"key": {"en": "...", "ur": "...", "hi": "...", "bn": "...",
                       "local": "...",            # optional en_PK/en_IN/en_BD override
                       "en_IN": "...",            # optional single-variant override
                       "placeholders": {"name": {"type": "String"}}}}
Missing languages fall back to English at runtime.
"""
import json, sys, os, collections

ARB_DIR = os.path.join(os.path.dirname(__file__), '..', 'lib', 'core', 'l10n', 'arb')
LANGS = ['en', 'ur', 'hi', 'bn']
LOCAL = ['en_PK', 'en_IN', 'en_BD']


def load(name):
    p = os.path.join(ARB_DIR, f'app_{name}.arb')
    if not os.path.exists(p):
        return p, collections.OrderedDict([('@@locale', name)])
    with open(p, encoding='utf-8') as f:
        return p, json.load(f, object_pairs_hook=collections.OrderedDict)


def save(p, data):
    with open(p, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write('\n')


def main():
    with open(sys.argv[1], encoding='utf-8') as f:
        items = json.load(f, object_pairs_hook=collections.OrderedDict)
    files = {n: load(n) for n in LANGS + LOCAL}
    if '--replace' not in sys.argv[2:]:
        taken = [k for k in items if k in files['en'][1]]
        if taken:
            sys.exit('Already exist (use --replace): ' + ', '.join(taken))
    for key, v in items.items():
        for lang in LANGS:
            text = v.get(lang)
            if text is None:
                continue
            files[lang][1][key] = text
        en = files['en'][1]
        if 'placeholders' in v or 'description' in v:
            meta = collections.OrderedDict()
            if 'description' in v:
                meta['description'] = v['description']
            if 'placeholders' in v:
                meta['placeholders'] = v['placeholders']
            en['@' + key] = meta
        for loc in LOCAL:
            # "en_PK": one variant; "local": all three.
            text = v.get(loc, v.get('local'))
            if text is not None:
                files[loc][1][key] = text
    for p, data in files.values():
        save(p, data)
    print(f'merged {len(items)} keys')


if __name__ == '__main__':
    main()
