"""Dev QA: check stylesheet coverage against classes emitted by src/main.rt."""
import re
import sys
from pathlib import Path

proj = Path(__file__).resolve().parent.parent
css = (proj / "public/assets/styles.css").read_text(encoding="utf-8")
js = (proj / "public/assets/app.js").read_text(encoding="utf-8")
src = (proj / "src/main.rt").read_text(encoding="utf-8")

print("css braces:", css.count("{"), css.count("}"))
print("js length:", len(js))

used = set()
for m in re.finditer(r'class=\\"([^\\"]+)', src):
    for c in m.group(1).split():
        if "{" not in c:
            used.add(c)

# classes produced through helpers like theme_class() etc. are covered by literal list
expected_dynamic = {"theme", "active"}
missing = [c for c in sorted(used) if "." + c not in css and c not in expected_dynamic]
print("classes emitted:", len(used))
print("no css rule for:", missing)

# JS hooks referenced from HTML must exist in app.js
hooks = ["gameSearch", "filterTabs", "noResult", "gameGrid", "orderForm", "sumPackage",
         "sumSubtotal", "sumFee", "sumPayment", "sumTotal", "submitOrder", "navLinks"]
print("hooks missing in js:", [h for h in hooks if h not in js])

sys.exit(1 if missing else 0)
