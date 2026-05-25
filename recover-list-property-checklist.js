const fs = require("fs");
const path = require("path");
const cp = require("child_process");

const file = path.join(process.cwd(), "app", "list-property", "page.tsx");
const dir = path.dirname(file);

function stamp() {
  return new Date().toISOString().replace(/[:.]/g, "-");
}

function runBuild() {
  try {
    cp.execSync("npm run build", { stdio: "inherit" });
    return true;
  } catch {
    return false;
  }
}

function readUtf8(p) {
  return fs.readFileSync(p, "utf8");
}

function writeUtf8(p, s) {
  fs.writeFileSync(p, s, { encoding: "utf8" });
}

function findLatestBackup() {
  const names = fs.readdirSync(dir)
    .filter((n) =>
      n === "page.tsx.bak-crystalslab-jsx-fix" ||
      n.startsWith("page.tsx.bak-jsx-repair-") ||
      n.startsWith("page.tsx.bak-before-checklist-jsx-fix")
    )
    .map((n) => {
      const full = path.join(dir, n);
      return { name: n, full, mtime: fs.statSync(full).mtimeMs };
    })
    .sort((a, b) => b.mtime - a.mtime);

  return names[0] || null;
}

function addVerificationStepConst(src) {
  if (src.includes("const isVerificationChecklistStep")) return src;

  const needle = "slabSteps.map((step, index) => {";
  const pos = src.indexOf(needle);
  if (pos === -1) throw new Error("Could not find slabSteps.map((step, index) => {");

  const insertAt = pos + needle.length;
  const insert = `
              const stepAny = step as { title?: string; label?: string; short?: string; name?: string };
              const stepTitle = stepAny.title ?? stepAny.label ?? stepAny.short ?? stepAny.name ?? "";
              const isVerificationChecklistStep =
                stepTitle === "Verification Checklist" ||
                stepTitle === "Verify" ||
                index === slabSteps.length - 1;`;

  return src.slice(0, insertAt) + insert + src.slice(insertAt);
}

function gateChecklistIife(src) {
  const marker = "Ready to submit!";
  const markerPos = src.indexOf(marker);
  if (markerPos === -1) throw new Error("Could not find checklist marker: Ready to submit!");

  const before = src.slice(0, markerPos);

  const already = before.lastIndexOf("{isVerificationChecklistStep && (() => {");
  if (already !== -1) return src;

  const candidates = [
    "{(() => {",
    "{(() =>{",
  ];

  let start = -1;
  let found = "";

  for (const c of candidates) {
    const p = before.lastIndexOf(c);
    if (p > start) {
      start = p;
      found = c;
    }
  }

  if (start === -1) {
    throw new Error("Could not find checklist IIFE start before Ready to submit!");
  }

  return src.slice(0, start) + "{isVerificationChecklistStep && (() => {" + src.slice(start + found.length);
}

function removeExtraConditionCloseAfterIife(src) {
  return src.replace(
    /(\}\)\(\)\}\s*<\/div>\s*)\)\}(\s*<\/div>\s*<\/CrystalSlab>)/,
    "$1$2"
  );
}

function removeExtraDivAfterIife(src) {
  return src.replace(
    /(\}\)\(\)\}\s*<\/div>\s*)<\/div>(\s*<\/CrystalSlab>)/,
    "$1$2"
  );
}

function normalizeTailOneDiv(src) {
  return src.replace(
    /\}\)\(\)\}\s*<\/div>\s*(?:\)\}\s*)?<\/div>\s*<\/CrystalSlab>/,
    "})()}\n                    </div>\n              </CrystalSlab>"
  );
}

function normalizeTailWithConditionClose(src) {
  return src.replace(
    /\}\)\(\)\}\s*<\/div>\s*(?:\)\}\s*)?<\/div>\s*<\/CrystalSlab>/,
    "})()}\n                    </div>\n                  )}\n                </div>\n              </CrystalSlab>"
  );
}

if (!fs.existsSync(file)) {
  console.error("File not found:", file);
  process.exit(1);
}

const current = readUtf8(file);
const currentBackup = file + `.bak-current-before-recover-${stamp()}`;
fs.copyFileSync(file, currentBackup);
console.log("Current file backup:", currentBackup);

const latest = findLatestBackup();
if (!latest) {
  console.error("No backup found. Expected page.tsx.bak-jsx-repair-* or page.tsx.bak-crystalslab-jsx-fix");
  process.exit(1);
}

console.log("Using source backup:", latest.name);

const base = readUtf8(latest.full);

function prepare(src) {
  let s = src;
  s = addVerificationStepConst(s);
  s = gateChecklistIife(s);
  return s;
}

const prepared = prepare(base);

const candidates = [
  ["condition-only-from-backup", prepared],
  ["condition-plus-remove-extra-condition-close", removeExtraConditionCloseAfterIife(prepared)],
  ["condition-plus-remove-extra-div", removeExtraDivAfterIife(prepared)],
  ["condition-plus-normalize-tail-one-div", normalizeTailOneDiv(prepared)],
  ["condition-plus-normalize-tail-with-condition-close", normalizeTailWithConditionClose(prepared)],
];

for (const [name, content] of candidates) {
  console.log("\nTrying:", name);
  writeUtf8(file, content);

  if (runBuild()) {
    console.log("\nSUCCESS:", name);
    console.log("Recovered file kept:", file);
    console.log("Current broken/corrupt file backup:", currentBackup);
    process.exit(0);
  }

  console.log("Failed:", name);
}

console.error("\nNo candidate built successfully. Restoring current file.");
writeUtf8(file, current);
console.error("Restored current file from memory. Backup still available:", currentBackup);
process.exit(1);