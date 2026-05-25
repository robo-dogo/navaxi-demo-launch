$ErrorActionPreference = "Continue"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugRoot = Join-Path $root "debug-output"
$reportDir = Join-Path $debugRoot "tsconfig-fix"

New-Item -ItemType Directory -Force -Path $debugRoot | Out-Null
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null

$report = Join-Path $reportDir "tsconfig-fix-report-$stamp.txt"
$tsconfigPath = Join-Path $root "tsconfig.json"
$backupPath = Join-Path $reportDir "tsconfig.backup-before-clean-$stamp.json"
$buildOut = Join-Path $reportDir "build-output-after-tsconfig-clean-$stamp.txt"

"=== TSCONFIG CLEAN FIX REPORT ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"Root: $root" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $tsconfigPath)) {
  "ERROR: tsconfig.json not found." | Out-File $report -Append
  notepad $report
  exit
}

"=== STEP 1: Backup current tsconfig.json ===" | Out-File $report -Append
Copy-Item $tsconfigPath $backupPath -Force
"Backup created: $backupPath" | Out-File $report -Append
"" | Out-File $report -Append

"=== STEP 2: Overwrite tsconfig.json with clean UTF-8 no-BOM JSON ===" | Out-File $report -Append

$cleanTsconfig = @'
{
  "compilerOptions": {
    "target": "ES2017",
    "lib": [
      "dom",
      "dom.iterable",
      "esnext"
    ],
    "allowJs": true,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "esModuleInterop": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "react-jsx",
    "incremental": true,
    "plugins": [
      {
        "name": "next"
      }
    ],
    "paths": {
      "@/*": [
        "./*"
      ]
    }
  },
  "include": [
    "next-env.d.ts",
    "**/*.ts",
    "**/*.tsx",
    ".next/types/**/*.ts"
  ],
  "exclude": [
    "node_modules",
    "debug-output",
    "debug-output/**/*"
  ]
}
'@

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($tsconfigPath, $cleanTsconfig, $utf8NoBom)

"tsconfig.json rewritten cleanly." | Out-File $report -Append
"" | Out-File $report -Append

"=== STEP 3: Verify first 20 bytes of tsconfig.json ===" | Out-File $report -Append
$bytes = [System.IO.File]::ReadAllBytes($tsconfigPath)
$firstBytes = $bytes[0..([Math]::Min(19, $bytes.Length - 1))] | ForEach-Object { $_.ToString("X2") }
"First bytes: $($firstBytes -join ' ')" | Out-File $report -Append
"Expected start should be 7B, which means {" | Out-File $report -Append
"" | Out-File $report -Append

"=== STEP 4: Build check ===" | Out-File $report -Append

cmd /c "npm run build > `"$buildOut`" 2>&1"

Get-Content $buildOut | Out-File $report -Append

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report