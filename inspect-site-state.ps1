$ErrorActionPreference = "Continue"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$out = Join-Path $outDir "site-inspection-$stamp.txt"

function Add-Section {
  param([string]$Title)
  Add-Content -Path $out -Value ""
  Add-Content -Path $out -Value "============================================================"
  Add-Content -Path $out -Value $Title
  Add-Content -Path $out -Value "============================================================"
}

function Add-Text {
  param([string]$Text = "")
  Add-Content -Path $out -Value $Text
}

function Add-FilePreview {
  param(
    [string]$RelativePath,
    [int]$MaxLines = 260
  )

  $path = Join-Path $root $RelativePath

  Add-Section "FILE PREVIEW: $RelativePath"

  if (-not (Test-Path $path)) {
    Add-Text "MISSING: $RelativePath"
    return
  }

  $item = Get-Item $path
  Add-Text "FullPath: $($item.FullName)"
  Add-Text "LastWriteTime: $($item.LastWriteTime)"
  Add-Text "SizeBytes: $($item.Length)"
  Add-Text ""

  $lines = Get-Content -LiteralPath $path
  Add-Text "TotalLines: $($lines.Count)"
  Add-Text "Showing first $MaxLines lines:"
  Add-Text ""

  for ($i = 0; $i -lt [Math]::Min($lines.Count, $MaxLines); $i++) {
    $lineNumber = $i + 1
    Add-Text ("{0,5}: {1}" -f $lineNumber, $lines[$i])
  }

  if ($lines.Count -gt $MaxLines) {
    Add-Text ""
    Add-Text "...TRUNCATED..."
  }
}

function Add-TermSearch {
  param(
    [string]$RelativePath,
    [string[]]$Terms
  )

  $path = Join-Path $root $RelativePath

  Add-Section "TERM SEARCH: $RelativePath"

  if (-not (Test-Path $path)) {
    Add-Text "MISSING: $RelativePath"
    return
  }

  foreach ($term in $Terms) {
    Add-Text ""
    Add-Text "---- TERM: $term ----"

    $matches = Select-String -LiteralPath $path -SimpleMatch -Pattern $term -Context 3,5

    if (-not $matches) {
      Add-Text "No matches."
      continue
    }

    $matches | Select-Object -First 20 | ForEach-Object {
      Add-Text ""
      Add-Text "Line $($_.LineNumber): $($_.Line)"
      foreach ($pre in $_.Context.PreContext) {
        Add-Text "  $pre"
      }
      Add-Text "> $($_.Line)"
      foreach ($post in $_.Context.PostContext) {
        Add-Text "  $post"
      }
    }
  }
}

Add-Section "PROJECT INSPECTION HEADER"
Add-Text "Root: $root"
Add-Text "Generated: $(Get-Date)"
Add-Text ""

Add-Section "TOP LEVEL FILES"
Get-ChildItem -LiteralPath $root -Force |
  Where-Object { $_.Name -notin @("node_modules", ".next") } |
  Sort-Object PSIsContainer, Name |
  ForEach-Object {
    Add-Text ("{0}  {1}" -f $(if ($_.PSIsContainer) { "[DIR] " } else { "[FILE]" }), $_.Name)
  }

Add-Section "PACKAGE JSON"
$packagePath = Join-Path $root "package.json"
if (Test-Path $packagePath) {
  Get-Content -LiteralPath $packagePath | ForEach-Object { Add-Text $_ }
} else {
  Add-Text "package.json missing"
}

Add-Section "APP ROUTES"
$appPath = Join-Path $root "app"
if (Test-Path $appPath) {
  Get-ChildItem -LiteralPath $appPath -Recurse -File |
    Where-Object {
      $_.Name -in @("page.tsx", "layout.tsx", "loading.tsx", "error.tsx", "not-found.tsx", "route.ts")
    } |
    Sort-Object FullName |
    ForEach-Object {
      Add-Text ($_.FullName.Replace($root.Path + "\", ""))
    }
} else {
  Add-Text "app folder missing"
}

Add-Section "COMPONENT FILES"
$componentsPath = Join-Path $root "components"
if (Test-Path $componentsPath) {
  Get-ChildItem -LiteralPath $componentsPath -Recurse -File |
    Where-Object { $_.Extension -in @(".tsx", ".ts", ".jsx", ".js") } |
    Sort-Object FullName |
    ForEach-Object {
      Add-Text ($_.FullName.Replace($root.Path + "\", ""))
    }
} else {
  Add-Text "components folder missing"
}

Add-Section "DATA FILES"
$dataPath = Join-Path $root "data"
if (Test-Path $dataPath) {
  Get-ChildItem -LiteralPath $dataPath -Recurse -File |
    Sort-Object FullName |
    ForEach-Object {
      Add-Text ($_.FullName.Replace($root.Path + "\", ""))
    }
} else {
  Add-Text "data folder missing"
}

Add-Section "LIKELY SHELL / AI / CHAT FILES"
Get-ChildItem -LiteralPath $root -Recurse -File |
  Where-Object {
    $_.FullName -notmatch "\\node_modules\\" -and
    $_.FullName -notmatch "\\.next\\" -and
    $_.Extension -in @(".tsx", ".ts", ".jsx", ".js") -and
    (
      $_.Name -match "shell|chat|prompt|ai|nav|dock|layout|business|mobile|public" -or
      $_.FullName -match "shell|chat|prompt|ai|nav|dock|business|mobile|public"
    )
  } |
  Sort-Object FullName |
  Select-Object -First 120 |
  ForEach-Object {
    Add-Text ($_.FullName.Replace($root.Path + "\", ""))
  }

Add-FilePreview "app\layout.tsx" 220
Add-FilePreview "app\page.tsx" 220
Add-FilePreview "app\app\page.tsx" 320
Add-FilePreview "app\list-property\page.tsx" 420
Add-FilePreview "app\admin\page.tsx" 300
Add-FilePreview "app\properties\[id]\page.tsx" 260
Add-FilePreview "app\globals.css" 260

Add-FilePreview "components\PublicAIShell.tsx" 420
Add-FilePreview "components\AppShell.tsx" 300
Add-FilePreview "components\Navbar.tsx" 260
Add-FilePreview "components\PromptBar.tsx" 260
Add-FilePreview "components\AIChat.tsx" 320
Add-FilePreview "components\BusinessDock.tsx" 260
Add-FilePreview "components\PropertyCard.tsx" 260

Add-TermSearch "app\app\page.tsx" @("PublicAIShell", "Prompt", "chat", "business", "dock", "fixed", "bottom", "navbar")
Add-TermSearch "app\list-property\page.tsx" @("carousel", "Listing Form", "stage", "prompt", "chat", "fixed", "bottom", "PublicAIShell")
Add-TermSearch "components\PublicAIShell.tsx" @("chat", "prompt", "business", "dock", "bottom", "fixed", "open", "expanded", "tab")

Add-Section "TYPESCRIPT CHECK"
try {
  $tsResult = npm run typecheck 2>&1
  if ($LASTEXITCODE -ne 0) {
    Add-Text "npm run typecheck exited with code $LASTEXITCODE"
  }
  $tsResult | ForEach-Object { Add-Text $_ }
} catch {
  Add-Text "typecheck command failed or does not exist."
  Add-Text $_
}

Add-Section "BUILD CHECK"
try {
  $buildResult = npm run build 2>&1
  if ($LASTEXITCODE -ne 0) {
    Add-Text "npm run build exited with code $LASTEXITCODE"
  }
  $buildResult | ForEach-Object { Add-Text $_ }
} catch {
  Add-Text "build command failed."
  Add-Text $_
}

Add-Section "REPORT LOCATION"
Add-Text $out

Write-Host ""
Write-Host "Inspection complete."
Write-Host "Report saved to:"
Write-Host $out
Write-Host ""