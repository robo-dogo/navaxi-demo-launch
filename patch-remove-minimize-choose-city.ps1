$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$report = Join-Path $debugDir "remove-minimize-choose-city-$stamp.txt"
$pyFile = Join-Path $debugDir "remove-minimize-choose-city-$stamp.py"

@"
from pathlib import Path
import re
from datetime import datetime

root = Path(r"$root")
report = Path(r"$report")
stamp = "$stamp"

include_exts = {".tsx", ".ts", ".jsx", ".js"}

skip_parts = {
    "node_modules",
    ".next",
    "debug-output",
}

def should_skip(path: Path) -> bool:
    return any(part in skip_parts for part in path.parts)

files = [
    p for p in root.rglob("*")
    if p.is_file()
    and p.suffix in include_exts
    and not should_skip(p)
]

patterns = [
    # Sky-blue Minimize button: TSX/JSX source form.
    (
        "sky-blue Minimize button / className",
        re.compile(
            r'''(?sx)
            \s*
            <button\b
            (?=[^>]*\btype=["']button["'])
            (?=[^>]*\bclassName=["'][^"']*bg-sky-200[^"']*["'])
            [^>]*>
            \s*Minimize\s*
            </button>
            '''
        ),
        ""
    ),

    # Sky-blue Minimize button: rendered/html-like form.
    (
        "sky-blue Minimize button / class",
        re.compile(
            r'''(?sx)
            \s*
            <button\b
            (?=[^>]*\btype=["']button["'])
            (?=[^>]*\bclass=["'][^"']*bg-sky-200[^"']*["'])
            [^>]*>
            \s*Minimize\s*
            </button>
            '''
        ),
        ""
    ),

    # Green Choose City button: TSX/JSX source form.
    (
        "green Choose City button / className",
        re.compile(
            r'''(?sx)
            \s*
            <button\b
            (?=[^>]*\btype=["']button["'])
            (?=[^>]*\bclassName=["'][^"']*bg-emerald-300[^"']*["'])
            [^>]*>
            \s*Choose\s+City\s*
            </button>
            '''
        ),
        ""
    ),

    # Green Choose City button: rendered/html-like form.
    (
        "green Choose City button / class",
        re.compile(
            r'''(?sx)
            \s*
            <button\b
            (?=[^>]*\btype=["']button["'])
            (?=[^>]*\bclass=["'][^"']*bg-emerald-300[^"']*["'])
            [^>]*>
            \s*Choose\s+City\s*
            </button>
            '''
        ),
        ""
    ),

    # Empty wrapper after Choose City button removal.
    (
        "empty justify-end wrapper / className",
        re.compile(
            r'''(?sx)
            \s*
            <div\b
            (?=[^>]*\bclassName=["'][^"']*relative[^"']*flex[^"']*justify-end[^"']*gap-1\.5[^"']*["'])
            [^>]*>
            \s*
            </div>
            '''
        ),
        ""
    ),

    # Empty wrapper after Choose City button removal, html-like.
    (
        "empty justify-end wrapper / class",
        re.compile(
            r'''(?sx)
            \s*
            <div\b
            (?=[^>]*\bclass=["'][^"']*relative[^"']*flex[^"']*justify-end[^"']*gap-1\.5[^"']*["'])
            [^>]*>
            \s*
            </div>
            '''
        ),
        ""
    ),
]

def context_lines(text: str, needle: str, radius: int = 8) -> str:
    lines = text.splitlines()
    hits = []
    for i, line in enumerate(lines):
        if needle in line:
            start = max(0, i - radius)
            end = min(len(lines), i + radius + 1)
            block = []
            for n in range(start, end):
                marker = ">>" if n == i else "  "
                block.append(f"{marker} {n+1}: {lines[n]}")
            hits.append("\n".join(block))
    return "\n\n".join(hits)

changed = []
found = []

with report.open("w", encoding="utf-8") as r:
    r.write("PATCH: remove visible Minimize + Choose City controls above photo grid\n")
    r.write(f"Started: {datetime.now()}\n")
    r.write(f"Root: {root}\n\n")

    for path in files:
        try:
            text = path.read_text(encoding="utf-8")
            encoding = "utf-8"
        except UnicodeDecodeError:
            text = path.read_text(encoding="utf-8-sig")
            encoding = "utf-8-sig"

        has_minimize = "Minimize" in text
        has_choose_city = "Choose City" in text

        if not has_minimize and not has_choose_city:
            continue

        found.append(str(path))
        r.write("=" * 90 + "\n")
        r.write(f"FOUND: {path}\n")
        r.write(f"Contains Minimize: {has_minimize}\n")
        r.write(f"Contains Choose City: {has_choose_city}\n\n")

        if has_minimize:
            r.write("--- Context: Minimize ---\n")
            r.write(context_lines(text, "Minimize") or "No line context found.\n")
            r.write("\n\n")

        if has_choose_city:
            r.write("--- Context: Choose City ---\n")
            r.write(context_lines(text, "Choose City") or "No line context found.\n")
            r.write("\n\n")

        original = text
        hit_counts = []

        for name, pattern, replacement in patterns:
            text, count = pattern.subn(replacement, text)
            if count:
                hit_counts.append((name, count))

        if text != original:
            backup = path.with_name(path.name + f".bak-remove-minimize-choose-city-{stamp}")
            backup.write_text(original, encoding="utf-8")
            path.write_text(text, encoding="utf-8")
            changed.append(str(path))

            r.write("CHANGED: YES\n")
            r.write(f"BACKUP: {backup}\n")
            for name, count in hit_counts:
                r.write(f"Removed by pattern: {name} | Count: {count}\n")
            r.write("\n")
        else:
            r.write("CHANGED: NO\n")
            r.write("Reason: Text was found, but exact button/wrapper shape did not match safe patterns.\n")
            r.write("Send this report if the buttons still remain.\n\n")

    r.write("\nSUMMARY\n")
    r.write(f"Files containing Minimize or Choose City: {len(found)}\n")
    r.write(f"Files changed: {len(changed)}\n")

    if changed:
        r.write("\nChanged files:\n")
        for item in changed:
            r.write(f"- {item}\n")

print("")
print("Done.")
print("Report saved to:")
print(report)
print("")
print(f"Files containing Minimize or Choose City: {len(found)}")
print(f"Files changed: {len(changed)}")
"@ | Set-Content -Path $pyFile -Encoding UTF8

py -3.11 $pyFile