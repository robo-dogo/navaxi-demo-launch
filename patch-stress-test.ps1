$file = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\stress-test\page.tsx"

$content = Get-Content -LiteralPath $file -Raw

# Add admin QA imports if missing.
if ($content -notmatch 'aiListingQualityGate') {
  $content = $content.Replace(
    'import { useEffect, useState } from "react";',
    'import { useEffect, useState } from "react";' + "`r`n" + 'import { adminModules, aiListingQualityGate, auditLogs } from "@/data/adminExpansion";'
  )
}

# Fix broken rupee symbol safely using character codes.
# Bad string = â‚¹
$badRupee = [string]([char]0x00E2) + [string]([char]0x201A) + [string]([char]0x00B9)
$goodRupee = [string]([char]0x20B9)

$content = $content.Replace($badRupee, $goodRupee)

# Add computed QA stats inside the component.
if ($content -notmatch 'stressQaCards') {
  $statsBlock = @'
  const activeModuleCount = adminModules.filter(
    (moduleItem) => moduleItem.status === "Active"
  ).length;

  const qualityGateCheckCount = aiListingQualityGate.reduce(
    (total, gate) => total + gate.checks.length,
    0
  );

  const stressQaCards = [
    {
      label: "Admin Modules",
      value: adminModules.length,
      note: `${activeModuleCount} active`,
    },
    {
      label: "Audit Records",
      value: auditLogs.length,
      note: "Mock append-only logs",
    },
    {
      label: "AI Quality Gates",
      value: aiListingQualityGate.length,
      note: `${qualityGateCheckCount} checks`,
    },
    {
      label: "Stress Properties",
      value: stressProperties.length,
      note: "Seedable test listings",
    },
  ];

'@

  $content = [regex]::Replace(
    $content,
    '(  const \[status, setStatus\] = useState<Status>\(\{[\s\S]*?\n  \}\);\r?\n)',
    '${1}' + "`r`n" + $statsBlock,
    1
  )
}

# Insert QA panel before main action/status grid.
if ($content -notmatch 'Admin QA Control Layer') {
  $insertBlock = @'
        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5 shadow">
          <h2 className="text-xl font-bold text-blue-950">
            Admin QA Control Layer
          </h2>

          <p className="mt-2 max-w-4xl text-sm leading-6 text-blue-800">
            This page is the safe test bench for property detail stability,
            field visibility, custom dimensions, fallback values, stress
            listings, localStorage behavior, and future AI listing-quality
            checks.
          </p>

          <div className="mt-5 grid gap-4 md:grid-cols-4">
            {stressQaCards.map((card) => (
              <div key={card.label} className="rounded-xl bg-white p-4">
                <p className="text-sm text-slate-500">{card.label}</p>
                <p className="mt-2 text-3xl font-bold text-slate-900">
                  {card.value}
                </p>
                <p className="mt-1 text-xs text-slate-500">{card.note}</p>
              </div>
            ))}
          </div>
        </section>

'@

  $content = [regex]::Replace(
    $content,
    '(\s*<div className="grid gap-6 lg:grid-cols-\[1fr_320px\]">)',
    "`r`n" + $insertBlock + '$1',
    1
  )
}

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

Write-Host "Stress Test page patched successfully."