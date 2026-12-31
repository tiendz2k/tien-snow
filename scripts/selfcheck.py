#!/usr/bin/env python3
"""Aurora static self-check (no build): buttons, Vietnamese strings, links.

Checks:
1. Every Button("...")/Text("...") literal in Swift views exists as a key
   in vi.lproj/Localizable.strings (or is already Vietnamese/technical).
2. AuroraCore facade references in views resolve to methods defined in
   AuroraCore.swift.
3. No view calls core init functions (mgr.run/vfsinit/sbxescape/rcinit)
   directly outside the facade.
Exit 0 = pass, 1 = failures listed.
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
failures = []

# 1. Vietnamese string coverage
strings_file = ROOT / "lara/vi.lproj/Localizable.strings"
keys = set(re.findall(r'^"((?:[^"\\]|\\.)*)"\s*=', strings_file.read_text(errors="ignore"), re.M))
literal_re = re.compile(r'(?:Button|Text|Label|Toggle|Section|navigationTitle)\(\s*"((?:[^"\\]|\\.)*)"')
missing = {}
for swift in (ROOT / "lara").rglob("*.swift"):
    for m in literal_re.finditer(swift.read_text(errors="ignore")):
        lit = m.group(1)
        if lit not in keys and re.search(r"[A-Za-z]{3,}", lit) and "\\(" not in lit \
                and not re.search(r"[àáâãèéêìíòóôõùúýăđơưạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ]", lit, re.I) \
                and " " in lit:
            missing.setdefault(lit, []).append(str(swift.relative_to(ROOT)))
# Technical/proper nouns allowed untranslated
allowed = {"Snow", "IconBounce", "MobileGestalt", "SpringBoard", "Dock",
           "RemoteCall", "VFS", "Aurora", "OK", "Respring", "Panic!"}
missing = {k: v for k, v in missing.items() if k not in allowed}
print(f"[strings] vi keys={len(keys)} untranslated literals={len(missing)}")
for k in sorted(missing)[:20]:
    print(f"  MISSING vi: {k!r} in {missing[k][0]}")
if missing:
    failures.append(f"{len(missing)} UI literals missing Vietnamese keys")

# 2. Facade link check
core = (ROOT / "lara/classes/AuroraCore.swift").read_text()
defined = set(re.findall(r"func\s+(\w+)\s*\(", core))
called = set()
for swift in (ROOT / "lara").rglob("*.swift"):
    if swift.name == "AuroraCore.swift":
        continue
    called |= set(re.findall(r"AuroraCore\.shared\.(\w+)\s*\(", swift.read_text(errors="ignore")))
broken = called - defined
print(f"[facade] defined={sorted(defined)} called={sorted(called)} broken={sorted(broken)}")
if broken:
    failures.append(f"facade calls without definition: {sorted(broken)}")

# 3. No direct core init calls from views
direct = []
for swift in (ROOT / "lara/views").rglob("*.swift"):
    text = swift.read_text(errors="ignore")
    for fn in ("mgr.run(", "mgr.vfsinit(", "mgr.sbxescape(", "mgr.rcinit("):
        if fn in text:
            direct.append(f"{swift.relative_to(ROOT)}: {fn}")
print(f"[core-access] direct init calls from views: {direct or 'none'}")
if direct:
    failures.append("views bypass AuroraCore facade: " + "; ".join(direct))

if failures:
    print("SELF-CHECK FAIL:")
    for f in failures:
        print(" -", f)
    sys.exit(1)
print("SELF-CHECK PASS")
