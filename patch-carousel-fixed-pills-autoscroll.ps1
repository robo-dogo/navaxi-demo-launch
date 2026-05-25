$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\carousel-card"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "carousel-fixed-pills-autoscroll-$stamp.txt"
$backup = Join-Path $outDir "page.before-carousel-fixed-pills-autoscroll-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-carousel-fixed-pills-autoscroll-$stamp.txt"

"=== CAROUSEL FIXED PILLS + AUTOSCROLL PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"File: $file" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $file)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $file $backup -Force
"Backup created: $backup" | Out-File $report -Append
"" | Out-File $report -Append

$content = Get-Content $file -Raw
$nl = [Environment]::NewLine

# 1. React import: add useEffect/useRef.
if ($content.Contains('import { useMemo, useState } from "react";')) {
  $content = $content.Replace(
    'import { useMemo, useState } from "react";',
    'import { useEffect, useMemo, useRef, useState } from "react";'
  )
  "React import updated with useEffect/useRef." | Out-File $report -Append
} elseif ($content.Contains('import { useEffect, useMemo, useRef, useState } from "react";')) {
  "React import already includes useEffect/useRef." | Out-File $report -Append
} else {
  "WARNING: Expected React import pattern not found." | Out-File $report -Append
}

# 2. Add refs after activeStep state.
$activeStepNeedle = '  const [activeStep, setActiveStep] = useState(0);'

if ($content.Contains($activeStepNeedle) -and $content -notmatch "stagePillRefs") {
  $activeStepReplacement = [string]::Join($nl, @(
    '  const [activeStep, setActiveStep] = useState(0);',
    '  const stagePillRefs = useRef<Array<HTMLButtonElement | null>>([]);'
  ))

  $content = $content.Replace($activeStepNeedle, $activeStepReplacement)
  "Stage pill refs inserted." | Out-File $report -Append
} elseif ($content -match "stagePillRefs") {
  "Stage pill refs already exist." | Out-File $report -Append
} else {
  "WARNING: activeStep state not found." | Out-File $report -Append
}

# 3. Add active pill auto-scroll effect before goToStep.
if ($content -notmatch "scrollIntoView\(\{[\s\S]*inline: `"center`"") {
  $effectBlock = [string]::Join($nl, @(
    '  useEffect(() => {',
    '    stagePillRefs.current[activeStep]?.scrollIntoView({',
    '      behavior: "smooth",',
    '      block: "nearest",',
    '      inline: "center",',
    '    });',
    '  }, [activeStep]);',
    ''
  ))

  $goToStepIndex = $content.IndexOf("  function goToStep")

  if ($goToStepIndex -ge 0) {
    $content = $content.Insert($goToStepIndex, $effectBlock)
    "Active pill auto-scroll effect inserted." | Out-File $report -Append
  } else {
    "WARNING: function goToStep not found. Auto-scroll effect not inserted." | Out-File $report -Append
  }
} else {
  "Active pill auto-scroll effect already exists." | Out-File $report -Append
}

# 4. Freeze 12-stage pill sizing and preserve horizontal scroll.
$oldPillWrapper = '<div className="flex min-w-max gap-1.5 md:min-w-0 md:grid md:grid-cols-12">'
$newPillWrapper = '<div className="flex min-w-max gap-1.5 pr-2">'

if ($content.Contains($oldPillWrapper)) {
  $content = $content.Replace($oldPillWrapper, $newPillWrapper)
  "Changed stage pills from expanding grid to fixed horizontal flex." | Out-File $report -Append
} else {
  "Expanding grid pill wrapper not found. It may already be flex-only." | Out-File $report -Append
}

$oldPillButton = [string]::Join($nl, @(
  '                          <button',
  '                            key={navStep.short}',
  '                            type="button"',
  '                            onClick={() => goToStep(navIndex)}',
  '                            className={`rounded-full px-2.5 py-2 text-[10px] font-black transition md:px-2 ${'
))

$newPillButton = [string]::Join($nl, @(
  '                          <button',
  '                            key={navStep.short}',
  '                            ref={(node) => {',
  '                              stagePillRefs.current[navIndex] = node;',
  '                            }}',
  '                            type="button"',
  '                            onClick={() => goToStep(navIndex)}',
  '                            className={`inline-flex h-9 w-[5.8rem] shrink-0 items-center justify-center whitespace-nowrap rounded-full px-2 text-[10px] font-black transition ${'
))

if ($content.Contains($oldPillButton)) {
  $content = $content.Replace($oldPillButton, $newPillButton)
  "Stage pill buttons frozen to fixed size and refs attached." | Out-File $report -Append
} elseif ($content -match "stagePillRefs\.current\[navIndex\]") {
  "Stage pill refs already attached." | Out-File $report -Append
} else {
  "WARNING: Exact stage pill button pattern not found. Manual inspect may be needed." | Out-File $report -Append
}

# 5. Add safe auto-advance helper after goToStep block.
if ($content -notmatch "function goToNextStepSoon") {
  $goToStepStart = $content.IndexOf("  function goToStep")

  if ($goToStepStart -ge 0) {
    $nextFunction = $content.IndexOf("  function ", $goToStepStart + 1)

    if ($nextFunction -ge 0) {
      $autoAdvanceBlock = [string]::Join($nl, @(
        '',
        '  function goToNextStepSoon(delay = 180) {',
        '    window.setTimeout(() => {',
        '      goToStep(activeStep + 1);',
        '    }, delay);',
        '  }',
        ''
      ))

      $content = $content.Insert($nextFunction, $autoAdvanceBlock)
      "Auto-advance helper inserted after goToStep block." | Out-File $report -Append
    } else {
      "WARNING: Could not locate next function after goToStep." | Out-File $report -Append
    }
  } else {
    "WARNING: function goToStep not found. Auto-advance helper not inserted." | Out-File $report -Append
  }
} else {
  "Auto-advance helper already exists." | Out-File $report -Append
}

# 6. Auto-advance after Agreement Accept only.
# Conservative: no auto-advance on text inputs.
$oldAcceptClick = 'onClick={() => setAgreementAccepted((current) => !current)}'

$newAcceptClick = [string]::Join($nl, @(
  'onClick={() => {',
  '                          setAgreementAccepted((current) => {',
  '                            const nextValue = !current;',
  '                            if (nextValue) {',
  '                              goToNextStepSoon();',
  '                            }',
  '                            return nextValue;',
  '                          });',
  '                        }}'
))

if ($content.Contains($oldAcceptClick)) {
  $content = $content.Replace($oldAcceptClick, $newAcceptClick)
  "Agreement accept now safely auto-advances." | Out-File $report -Append
} elseif ($content -match "setAgreementAccepted\(\(current\) => \{[\s\S]*goToNextStepSoon") {
  "Agreement auto-advance already exists." | Out-File $report -Append
} else {
  "Agreement accept click pattern not found. No auto-advance added there." | Out-File $report -Append
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $content, $utf8NoBom)

"" | Out-File $report -Append
"=== BUILD CHECK ===" | Out-File $report -Append

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c npm run build"
$psi.WorkingDirectory = $root
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$process = New-Object System.Diagnostics.Process
$process.StartInfo = $psi
$process.Start() | Out-Null

$stdout = $process.StandardOutput.ReadToEnd()
$stderr = $process.StandardError.ReadToEnd()

$process.WaitForExit()

$stdout | Out-File $buildOut
$stderr | Out-File $buildOut -Append

"Build exit code: $($process.ExitCode)" | Out-File $report -Append
"Build output file: $buildOut" | Out-File $report -Append
"" | Out-File $report -Append

Get-Content $buildOut | Out-File $report -Append

"" | Out-File $report -Append
"=== END REPORT ===" | Out-File $report -Append

Write-Host ""
Write-Host "Done. Upload this report:"
Write-Host $report
Write-Host ""

notepad $report