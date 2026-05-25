$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-share-action-fix-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-share-action-fix-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Replace share helper with URL-safe encoded listing links.
$helperPattern = '(?s)  function copyDemoListingLink\(property: ShellProperty\) \{.*?\n  function handleMaindeskTicketSubmit'

$helperReplacement = @'
  function encodeDemoListing(property: ShellProperty) {
    const json = JSON.stringify(property);
    const bytes = new TextEncoder().encode(json);
    const binary = Array.from(bytes, (byte) => String.fromCharCode(byte)).join("");

    return encodeURIComponent(window.btoa(binary));
  }

  function decodeDemoListing(value: string) {
    const safeValue = decodeURIComponent(value).replace(/ /g, "+");
    const binary = window.atob(safeValue);
    const bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));

    return JSON.parse(new TextDecoder().decode(bytes)) as ShellProperty;
  }

  function copyDemoListingLink(property: ShellProperty) {
    try {
      const encodedListing = encodeDemoListing(property);
      const shareUrl = `${window.location.origin}${window.location.pathname}?demoListing=${encodedListing}`;

      void navigator.clipboard?.writeText(shareUrl);
    } catch {
      // Demo-safe: ignore clipboard failures.
    }
  }

  function handleMaindeskTicketSubmit
'@

if (-not [regex]::IsMatch($content, $helperPattern)) {
  throw "Could not find copyDemoListingLink helper block. Stop before patching."
}

$content = [regex]::Replace($content, $helperPattern, $helperReplacement, 1)

# 2) Replace old shared-link decoder in useEffect with the new safe decoder.
$oldDecode = @'
        const parsedSharedListing = JSON.parse(
          decodeURIComponent(window.atob(sharedListing))
        ) as ShellProperty;
'@

$newDecode = @'
        const parsedSharedListing = decodeDemoListing(sharedListing);
'@

if ($content.Contains($oldDecode)) {
  $content = $content.Replace($oldDecode, $newDecode)
}

# 3) Remove unused old sharePath line if present.
$content = [regex]::Replace(
  $content,
  '\s*const sharePath = `/shellpage\?demoProperty=\$\{encodeURIComponent\(String\(selectedProperty\.id\)\)\}`;\s*',
  "`r`n",
  1
)

# 4) Standardize older Inquiry panels:
# Contact Owner + Ask AI  -> Contact Owner + Copy share link + Contact AI.
$oldTwoButtonPanel = @'
                  <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                    Contact Owner
                  </button>
                  <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                    Ask AI
                  </button>
'@

$newThreeButtonPanel = @'
                  <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                    Contact Owner
                  </button>
                  <button
                    type="button"
                    onClick={() => copyDemoListingLink(selectedProperty)}
                    className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white"
                  >
                    Copy share link
                  </button>
                  <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                    Contact AI
                  </button>
'@

$content = $content.Replace($oldTwoButtonPanel, $newThreeButtonPanel)

# 5) Standardize demo action panels that already had Copy share link by adding Contact AI after it.
$oldCopyOnlyPanel = @'
                <button
                  type="button"
                  onClick={() => copyDemoListingLink(selectedProperty)}
                  className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white"
                >
                  Copy share link
                </button>
'@

$newCopyPlusAiPanel = @'
                <button
                  type="button"
                  onClick={() => copyDemoListingLink(selectedProperty)}
                  className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white"
                >
                  Copy share link
                </button>
                <button type="button" className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white">
                  Contact AI
                </button>
'@

# Only add Contact AI once to the first demo action panel if it doesn't already have this exact section.
if ($content.Contains($oldCopyOnlyPanel) -and $content -notmatch "Contact AI</button>") {
  $content = $content.Replace($oldCopyOnlyPanel, $newCopyPlusAiPanel)
} elseif ($content.Contains($oldCopyOnlyPanel)) {
  # If Contact AI already exists elsewhere, still add it after remaining copy-only panels without duplicating identical blocks too wildly.
  $content = $content.Replace($oldCopyOnlyPanel, $newCopyPlusAiPanel)
}

# 6) Normalize any remaining old label.
$content = $content.Replace("Ask AI", "Contact AI")

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Share link + property action panels fixed. Build green."