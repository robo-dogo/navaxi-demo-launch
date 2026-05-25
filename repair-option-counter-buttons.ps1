$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file = Join-Path $root "app\list-property\page.tsx"
$outDir = Join-Path $root "debug-output\runtime-button"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "repair-option-counter-buttons-$stamp.txt"
$backup = Join-Path $outDir "page.before-option-counter-button-repair-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-option-counter-repair-$stamp.txt"

"=== OPTION + COUNTER BUTTON REPAIR ===" | Out-File $report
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

$optionStart = $content.IndexOf("function OptionButton")
$counterStart = $content.IndexOf("function CounterButton")
$switchStart = $content.IndexOf("function SwitchPill")

if ($optionStart -lt 0) {
  "ERROR: function OptionButton not found." | Out-File $report -Append
  notepad $report
  exit
}

if ($counterStart -lt 0) {
  "ERROR: function CounterButton not found." | Out-File $report -Append
  notepad $report
  exit
}

if ($switchStart -lt 0) {
  "ERROR: function SwitchPill not found." | Out-File $report -Append
  notepad $report
  exit
}

if (!($optionStart -lt $counterStart -and $counterStart -lt $switchStart)) {
  "ERROR: Component order is unexpected. No patch applied." | Out-File $report -Append
  notepad $report
  exit
}

$beforeOption = $content.Substring(0, $optionStart)
$afterSwitch = $content.Substring($switchStart)

$replacement = @'
function OptionButton({
  option,
  selected,
  onClick,
  disabled,
}: {
  option: Option;
  selected: boolean;
  onClick: () => void;
  disabled?: boolean;
}) {
  return (
    <button
      type="button"
      disabled={disabled}
      onClick={onClick}
      className={`rounded-3xl border p-4 text-left transition ${
        selected
          ? "border-slate-950 bg-slate-950 text-white shadow-xl dark:border-white dark:bg-white dark:text-slate-950"
          : "border-white/70 bg-white/58 text-slate-950 hover:-translate-y-0.5 hover:bg-white/85 hover:shadow-lg dark:border-white/10 dark:bg-white/5 dark:text-white dark:hover:bg-white/10"
      } ${disabled ? "cursor-not-allowed opacity-45" : ""}`}
    >
      <div className="flex items-start gap-3">
        <span
          className={`grid h-11 w-11 shrink-0 place-items-center rounded-2xl ${
            selected
              ? "bg-white/15 text-current dark:bg-slate-950/10"
              : "bg-slate-950 text-white dark:bg-white dark:text-slate-950"
          }`}
        >
          <LineIcon name={option.icon} />
        </span>

        <span>
          <span className="block text-sm font-black">{option.label}</span>
          <span
            className={`mt-1 block text-xs font-semibold leading-5 ${
              selected ? "text-white/75 dark:text-slate-700" : "text-slate-500 dark:text-slate-400"
            }`}
          >
            {option.description}
          </span>
        </span>
      </div>
    </button>
  );
}

function CounterButton({
  label,
  value,
  onChange,
}: {
  label: string;
  value: number;
  onChange: (nextValue: number) => void;
}) {
  return (
    <div className="rounded-3xl border border-white/70 bg-white/55 p-4 shadow-sm dark:border-white/10 dark:bg-white/5">
      <div className="flex items-start justify-between gap-3">
        <div className="relative grid h-14 w-14 place-items-center rounded-2xl bg-slate-950 text-white dark:bg-white dark:text-slate-950">
          <LineIcon name="grid" />
          {value > 0 && (
            <span className="absolute -right-1 -top-1 grid h-6 min-w-6 place-items-center rounded-full bg-emerald-500 px-1.5 text-[10px] font-black text-white shadow-lg">
              {value}
            </span>
          )}
        </div>

        <div className="flex gap-1">
          <button
            type="button"
            onClick={() => onChange(Math.max(0, value - 1))}
            className="grid h-8 w-8 place-items-center rounded-full bg-white/80 text-lg font-black text-slate-700 transition hover:bg-white dark:bg-white/10 dark:text-white"
          >
            -
          </button>

          <button
            type="button"
            onClick={() => onChange(value + 1)}
            className="grid h-8 w-8 place-items-center rounded-full bg-emerald-600 text-lg font-black text-white transition hover:bg-emerald-700"
          >
            +
          </button>
        </div>
      </div>

      <p className="mt-3 text-sm font-black text-slate-950 dark:text-white">{label}</p>
    </div>
  );
}

'@

$newContent = $beforeOption + $replacement + $afterSwitch

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($file, $newContent, $utf8NoBom)

"Repaired OptionButton and CounterButton component blocks." | Out-File $report -Append
"" | Out-File $report -Append

"=== VERIFY COMPONENT TAGS ===" | Out-File $report -Append
$checkContent = Get-Content $file -Raw

$crystalStart = $checkContent.IndexOf("function CrystalSlab")
$optionStart2 = $checkContent.IndexOf("function OptionButton")
$counterStart2 = $checkContent.IndexOf("function CounterButton")
$switchStart2 = $checkContent.IndexOf("function SwitchPill")

$crystalBlock = $checkContent.Substring($crystalStart, $optionStart2 - $crystalStart)
$optionBlock = $checkContent.Substring($optionStart2, $counterStart2 - $optionStart2)
$counterBlock = $checkContent.Substring($counterStart2, $switchStart2 - $counterStart2)

if ($crystalBlock -match "<button") {
  "WARNING: CrystalSlab still contains <button>." | Out-File $report -Append
} else {
  "OK: CrystalSlab has no button wrapper." | Out-File $report -Append
}

if ($optionBlock -match "<button" -and $optionBlock -match "</button>") {
  "OK: OptionButton has matching button wrapper." | Out-File $report -Append
} else {
  "WARNING: OptionButton button wrapper check failed." | Out-File $report -Append
}

if ($counterBlock -match "<button" -and $counterBlock -match "</button>") {
  "OK: CounterButton has real plus/minus buttons." | Out-File $report -Append
} else {
  "WARNING: CounterButton button check failed." | Out-File $report -Append
}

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