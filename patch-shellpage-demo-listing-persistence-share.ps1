$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-demo-persistence-share-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-demo-persistence-share-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add useEffect to React import safely.
$content = [regex]::Replace(
  $content,
  'import\s*\{([^}]*)\}\s*from\s*"react";',
  {
    param($m)
    $imports = $m.Groups[1].Value
    if ($imports -match '\buseEffect\b') {
      return $m.Value
    }
    return 'import {' + $imports.Trim() + ', useEffect } from "react";'
  },
  1
)

# 2) Add local persistence + share-link hydrate effects after demoListings state.
$stateLine = '  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);'

$effectsBlock = @'
  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);

  const demoListingStorageKey = "navaxi-demo-listings";

  useEffect(() => {
    try {
      const savedListings = window.localStorage.getItem(demoListingStorageKey);

      if (savedListings) {
        const parsedListings = JSON.parse(savedListings) as ShellProperty[];
        setDemoListings(parsedListings);
      }

      const params = new URLSearchParams(window.location.search);
      const sharedListing = params.get("demoListing");

      if (sharedListing) {
        const parsedSharedListing = JSON.parse(
          decodeURIComponent(window.atob(sharedListing))
        ) as ShellProperty;

        setDemoListings((current) => {
          const exists = current.some(
            (property) => String(property.id) === String(parsedSharedListing.id)
          );

          return exists ? current : [parsedSharedListing, ...current];
        });

        setSelectedPropertyId(String(parsedSharedListing.id));
        setActiveMode("detail");
      }
    } catch {
      // Demo-safe: ignore malformed local storage or malformed shared links.
    }
  }, []);

  useEffect(() => {
    try {
      window.localStorage.setItem(demoListingStorageKey, JSON.stringify(demoListings));
    } catch {
      // Demo-safe: ignore local storage write failures.
    }
  }, [demoListings]);
'@

if (-not $content.Contains($stateLine)) {
  throw "Could not find demoListings state line. Stop before patching."
}

if ($content -notmatch "navaxi-demo-listings") {
  $content = $content.Replace($stateLine, $effectsBlock)
}

# 3) Add share helper before handleMaindeskTicketSubmit.
$helperAnchor = '  function handleMaindeskTicketSubmit(event: FormEvent<HTMLFormElement>) {'

$shareHelper = @'
  function copyDemoListingLink(property: ShellProperty) {
    try {
      const encodedListing = window.btoa(
        encodeURIComponent(JSON.stringify(property))
      );

      const shareUrl = `${window.location.origin}${window.location.pathname}?demoListing=${encodedListing}`;

      void navigator.clipboard?.writeText(shareUrl);
    } catch {
      // Demo-safe: ignore clipboard failures.
    }
  }

'@

if (-not $content.Contains($helperAnchor)) {
  throw "Could not find helper anchor before handleMaindeskTicketSubmit. Stop before patching."
}

if ($content -notmatch "copyDemoListingLink") {
  $content = $content.Replace($helperAnchor, $shareHelper + $helperAnchor)
}

# 4) Replace old copy demo link button action with share helper.
$content = [regex]::Replace(
  $content,
  'onClick=\{\(\) => navigator\.clipboard\?\.\writeText\(`\$\{window\.location\.origin\}\$\{sharePath\}`\)\}',
  'onClick={() => copyDemoListingLink(selectedProperty)}',
  1
)

# 5) Improve visible copy button label if found.
$content = $content.Replace(
  'Copy demo link',
  'Copy share link'
)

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

Write-Host "Demo listing persistence + encoded share link patched. Build green."