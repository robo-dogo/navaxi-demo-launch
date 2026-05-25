$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"

if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-fetch-fallbacks-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-fetch-fallbacks-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-fetch-fallbacks-$stamp"
  }
}

"PATCH: DEMO FETCH FALLBACKS" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# ------------------------------------------------------------
# 1. lib/demoCentralStore.ts
# fetchCentralDemoListings should return [] instead of throwing.
# ------------------------------------------------------------

$centralFile = Join-Path $root "lib\demoCentralStore.ts"

if (Test-Path $centralFile) {
  Backup-File $centralFile
  $content = Get-Content -Raw -Path $centralFile
  $original = $content

  $content = $content.Replace(
'  if (error) {
    throw new Error(error.message);
  }

  return (data || []) as CentralDemoListing[];',
'  if (error) {
    console.warn(
      "[demoCentralStore] Central demo listings fetch failed; using local/demo fallback.",
      error.message
    );

    return [];
  }

  return (data || []) as CentralDemoListing[];'
  )

  if ($content -ne $original) {
    Set-Content -Path $centralFile -Value $content -Encoding UTF8
    Log "PATCHED: lib\demoCentralStore.ts fetch error now returns []"
  } else {
    Log "NO CHANGE: expected fetchCentralDemoListings error block not found"
  }
} else {
  Log "WARNING: lib\demoCentralStore.ts not found"
}

# ------------------------------------------------------------
# 2. lib/demoEventStore.ts
# saveDemoEvent should not throw on failed analytics/event save.
# ------------------------------------------------------------

$eventFile = Join-Path $root "lib\demoEventStore.ts"

if (Test-Path $eventFile) {
  Backup-File $eventFile
  $content = Get-Content -Raw -Path $eventFile
  $original = $content

  $content = $content.Replace(
'  if (error) {
    throw new Error(error.message);
  }

  return data as DemoEventRow;',
'  if (error) {
    console.warn(
      "[demoEventStore] Demo event save failed; continuing without remote event log.",
      error.message
    );

    return null as unknown as DemoEventRow;
  }

  return data as DemoEventRow;'
  )

  if ($content -ne $original) {
    Set-Content -Path $eventFile -Value $content -Encoding UTF8
    Log "PATCHED: lib\demoEventStore.ts save error now returns safely"
  } else {
    Log "NO CHANGE: expected saveDemoEvent error block not found"
  }
} else {
  Log "WARNING: lib\demoEventStore.ts not found"
}

Log ""
Log "SUMMARY"
Log "Central listing fetch errors no longer throw."
Log "Demo event save errors no longer throw."
Log "Demo page should continue working even when Supabase/network fetch fails."

Write-Host ""
Write-Host "Demo fetch fallback patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Run:"
Write-Host "npm run build 2>&1 | Tee-Object -FilePath .\debug-output\demo-build-check-fetch-fallbacks.txt"