$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$shell = Join-Path $root "components\PublicAIShell.tsx"
$tab = Join-Path $root "components\journey\MobileListingJourneyTab.tsx"

$outDir = Join-Path $root "debug-output\journey-schema"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$report = Join-Path $outDir "lock-listing-form-tab-shell-size-$stamp.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-lock-listing-form-tab-shell-size-$stamp.tsx.txt"
$tabBackup = Join-Path $outDir "MobileListingJourneyTab.before-lock-shell-size-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-lock-listing-form-tab-shell-size-$stamp.txt"

"=== LOCK LISTING FORM TAB SHELL SIZE PATCH ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

foreach ($path in @($shell, $tab)) {
  if (!(Test-Path $path)) {
    "ERROR: Missing file: $path" | Out-File $report -Append
    notepad $report
    exit
  }
}

Copy-Item $shell $shellBackup -Force
Copy-Item $tab $tabBackup -Force

"Backups created." | Out-File $report -Append
"Shell backup: $shellBackup" | Out-File $report -Append
"Tab backup: $tabBackup" | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# PART 1: PublicAIShell - force stable shell height on ALL views.
# ------------------------------------------------------------

$shellContent = Get-Content $shell -Raw

# Replace the main open shell box class with a stable height class.
# This prevents the chatbot from resizing when Listing Form stage content changes.
$shellBoxRegex = New-Object System.Text.RegularExpressions.Regex(
  '<div\s+className="relative flex[^"]*bg-slate-950 text-white[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$lockedShellBox = '<div className="relative flex h-[calc(100svh-8.35rem)] max-h-[calc(100svh-8.35rem)] min-h-0 w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-7.55rem)] md:max-h-[calc(100svh-7.55rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">'

$shellBoxMatches = $shellBoxRegex.Matches($shellContent).Count

if ($shellBoxMatches -gt 0) {
  $shellContent = $shellBoxRegex.Replace($shellContent, $lockedShellBox, 1)
  "Locked PublicAIShell open container height across mobile/tablet/desktop." | Out-File $report -Append
} else {
  "WARNING: Could not find PublicAIShell open shell container." | Out-File $report -Append
}

# Replace the content/message area with a stable flex child.
# Chat scrolls here; Listing Form panel itself manages its own internal scroll.
$contentAreaRegex = New-Object System.Text.RegularExpressions.Regex(
  '<div\s+className=\{`flex min-h-0 flex-1 px-2 py-2 md:px-4 \$\{[\s\S]*?\}`\}\s*>|<div\s+className="flex min-h-\[calc\(100svh-[^"]*flex-1 overflow-y-auto[^"]*">',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$lockedContentArea = @'
<div
                className={`flex min-h-0 flex-1 overflow-hidden px-2 py-2 md:px-4 ${
                  activeShellPanel === "listing" ? "items-stretch" : "overflow-y-auto"
                }`}
              >
'@

$contentAreaMatches = $contentAreaRegex.Matches($shellContent).Count

if ($contentAreaMatches -gt 0) {
  $shellContent = $contentAreaRegex.Replace($shellContent, $lockedContentArea.TrimEnd(), 1)
  "Locked PublicAIShell content area as stable flex child." | Out-File $report -Append
} else {
  "WARNING: Could not find content/message area. Trying fallback replacements." | Out-File $report -Append

  $shellContent = $shellContent.Replace(
    'className={`flex min-h-0 flex-1 px-2 py-2 md:px-4 ${',
    'className={`flex min-h-0 flex-1 overflow-hidden px-2 py-2 md:px-4 ${'
  )

  $shellContent = $shellContent.Replace(
    'activeShellPanel === "listing" ? "overflow-hidden" : "overflow-y-auto"',
    'activeShellPanel === "listing" ? "items-stretch" : "overflow-y-auto"'
  )
}

# Ensure the Listing Form shell panel is not the scroll layer.
# The MobileListingJourneyTab body will be the actual scroll layer.
$panelRegex = New-Object System.Text.RegularExpressions.Regex(
  'className="listing-form-shell-panel[^"]*"',
  [System.Text.RegularExpressions.RegexOptions]::Singleline
)

$lockedPanelClass = 'className="listing-form-shell-panel flex h-full min-h-0 w-full flex-1 overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2"'

$panelMatches = $panelRegex.Matches($shellContent).Count

if ($panelMatches -gt 0) {
  $shellContent = $panelRegex.Replace($shellContent, $lockedPanelClass, 1)
  "Listing Form shell panel locked to h-full/min-h-0/overflow-hidden." | Out-File $report -Append
} else {
  "WARNING: Listing Form shell panel class not found." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 2: MobileListingJourneyTab - make form generated to shell size.
# ------------------------------------------------------------

$tabContent = Get-Content $tab -Raw

# Replace the component content with a tighter chatbot-theme version.
# This keeps the same schema-driven architecture but makes the UI fit the chat shell.
$tabContentNew = @'
"use client";

import { ChangeEvent, useMemo, useState } from "react";
import {
  listingJourneySchema,
  ListingJourneyField,
  ListingJourneyStage,
} from "@/data/listingJourneySchema";

type AnswerValue = string | boolean | string[] | number | null;

type Answers = Record<string, AnswerValue>;

function FieldRenderer({
  field,
  value,
  onChange,
}: {
  field: ListingJourneyField;
  value: AnswerValue;
  onChange: (fieldId: string, value: AnswerValue) => void;
}) {
  const baseInputClass =
    "w-full rounded-[0.95rem] border border-white/10 bg-slate-900/95 px-3 py-2 text-xs font-semibold text-white outline-none transition placeholder:text-white/35 focus:border-emerald-300";

  if (field.type === "agreement") {
    return (
      <button
        type="button"
        onClick={() => onChange(field.id, value !== true)}
        className={`w-full rounded-[0.95rem] border px-3 py-2 text-left text-xs font-black transition ${
          value === true
            ? "border-emerald-300 bg-emerald-400 text-slate-950"
            : "border-white/10 bg-white/10 text-white hover:bg-white/15"
        }`}
      >
        {value === true ? "Accepted" : "Tap to accept"} · {field.label}
      </button>
    );
  }

  if (field.type === "text" || field.type === "number") {
    return (
      <input
        value={typeof value === "string" || typeof value === "number" ? value : ""}
        onChange={(event) => onChange(field.id, event.target.value)}
        placeholder={field.placeholder || field.label}
        inputMode={field.type === "number" ? "numeric" : "text"}
        className={baseInputClass}
      />
    );
  }

  if (field.type === "textarea") {
    return (
      <textarea
        value={typeof value === "string" ? value : ""}
        onChange={(event) => onChange(field.id, event.target.value)}
        placeholder={field.placeholder || field.label}
        rows={3}
        className={`${baseInputClass} resize-none`}
      />
    );
  }

  if (field.type === "select") {
    return (
      <select
        value={typeof value === "string" ? value : ""}
        onChange={(event) => onChange(field.id, event.target.value)}
        className={baseInputClass}
      >
        <option value="">Select</option>
        {(field.options || []).map((option) => (
          <option key={option} value={option}>
            {option}
          </option>
        ))}
      </select>
    );
  }

  if (field.type === "optionCards") {
    const options = field.options || [];

    if (!options.length) {
      return (
        <div className="rounded-[0.95rem] border border-dashed border-white/15 bg-white/5 p-2 text-[11px] font-bold text-white/65">
          Options will be generated from the selected business dimension.
        </div>
      );
    }

    return (
      <div className="grid gap-1.5 sm:grid-cols-2">
        {options.map((option, index) => (
          <button
            key={option}
            type="button"
            onClick={() => onChange(field.id, option)}
            className={`rounded-[0.95rem] border px-2.5 py-2 text-left text-[11px] font-black transition ${
              value === option
                ? "border-emerald-300 bg-emerald-400 text-slate-950"
                : "border-white/10 bg-white/10 text-white hover:bg-white/15"
            }`}
          >
            {index + 1}. {option}
          </button>
        ))}
      </div>
    );
  }

  if (field.type === "counterGroup") {
    return (
      <div className="grid grid-cols-2 gap-1.5 sm:grid-cols-4">
        {["Bedrooms", "Bathrooms", "Rooms", "Beds"].map((item) => (
          <div
            key={item}
            className="rounded-[0.95rem] border border-white/10 bg-white/10 p-2 text-white"
          >
            <p className="text-[11px] font-black">{item}</p>
            <p className="mt-0.5 text-[10px] font-semibold text-white/50">
              Compact counter pending
            </p>
          </div>
        ))}
      </div>
    );
  }

  if (field.type === "switchGroup") {
    return (
      <div className="grid grid-cols-2 gap-1.5 sm:grid-cols-4">
        {["Parking", "Balcony", "Furnished", "Pet friendly"].map((item) => (
          <button
            key={item}
            type="button"
            className="rounded-[0.95rem] border border-white/10 bg-white/10 px-2.5 py-2 text-left text-[11px] font-black text-white hover:bg-white/15"
          >
            {item}
          </button>
        ))}
      </div>
    );
  }

  if (field.type === "mediaUpload") {
    function handleFiles(event: ChangeEvent<HTMLInputElement>) {
      const files = Array.from(event.target.files || []).map((file) => file.name);
      onChange(field.id, files);
    }

    return (
      <div className="space-y-2">
        <label className="block cursor-pointer rounded-[1rem] border border-dashed border-emerald-300/75 bg-emerald-300/10 p-3 text-center text-xs font-black text-emerald-200">
          Attach images/videos
          <input
            type="file"
            multiple
            accept="image/*,video/*"
            onChange={handleFiles}
            className="hidden"
          />
        </label>

        <p className="text-[11px] font-bold leading-4 text-white/60">
          {field.helperText ||
            "Minimum 2 clear images are required. 5 images are highly recommended."}
        </p>

        {Array.isArray(value) && value.length > 0 && (
          <div className="grid gap-1.5">
            {value.map((name, index) => (
              <div
                key={`${name}-${index}`}
                className="rounded-[0.85rem] border border-white/10 bg-white/10 px-2.5 py-2 text-[11px] font-bold text-white"
              >
                {index + 1}. {name}
                <p className="mt-0.5 text-[10px] font-semibold text-emerald-200">
                  Next: label this upload.
                </p>
              </div>
            ))}
          </div>
        )}
      </div>
    );
  }

  if (field.type === "review") {
    return (
      <div className="rounded-[1rem] border border-emerald-300/35 bg-emerald-300/10 p-2.5 text-xs font-bold text-emerald-100">
        Review summary will appear here. Missing items will explain why they matter.
      </div>
    );
  }

  if (field.type === "supportAction") {
    return (
      <button
        type="button"
        className="rounded-[0.95rem] border border-white/10 bg-white/10 px-2.5 py-2 text-left text-[11px] font-black text-white"
      >
        {field.label}
      </button>
    );
  }

  return (
    <div className="rounded-[0.95rem] border border-white/10 bg-white/10 p-2 text-[11px] font-bold text-white/65">
      Field renderer pending: {field.type}
    </div>
  );
}

function CompactLabelPill({
  stage,
  activeIndex,
  total,
  progress,
  onPrevious,
  onNext,
}: {
  stage: ListingJourneyStage;
  activeIndex: number;
  total: number;
  progress: number;
  onPrevious: () => void;
  onNext: () => void;
}) {
  return (
    <div className="shrink-0 rounded-[1rem] border border-white/10 bg-white/8 p-2">
      <div className="flex items-center justify-between gap-2">
        <div className="min-w-0">
          <h2 className="truncate text-xs font-black text-emerald-200">
            {stage.title}
          </h2>
          <p className="text-[9px] font-bold text-white/45">
            {activeIndex + 1}/{total}
          </p>
        </div>

        <div className="flex shrink-0 items-center gap-1.5">
          <button
            type="button"
            onClick={onPrevious}
            disabled={activeIndex === 0}
            className="rounded-full border border-white/10 px-2 py-1 text-[9px] font-black text-white/80 disabled:opacity-30"
          >
            Prev
          </button>
          <button
            type="button"
            onClick={onNext}
            disabled={activeIndex === total - 1}
            className="rounded-full bg-emerald-300 px-2 py-1 text-[9px] font-black text-slate-950 disabled:opacity-30"
          >
            Next
          </button>
          <span className="text-[11px] font-black text-emerald-200">
            {progress}%
          </span>
        </div>
      </div>

      <div className="mt-1.5 h-1 overflow-hidden rounded-full bg-white/10">
        <div
          className="h-full rounded-full bg-emerald-300 transition-all duration-300"
          style={{ width: `${progress}%` }}
        />
      </div>
    </div>
  );
}

export default function MobileListingJourneyTab() {
  const [activeIndex, setActiveIndex] = useState(0);
  const [answers, setAnswers] = useState<Answers>({});

  const stages = listingJourneySchema.stages;
  const activeStage = stages[activeIndex];

  const progress = useMemo(() => {
    return Math.round(((activeIndex + 1) / stages.length) * 100);
  }, [activeIndex, stages.length]);

  function setFieldValue(fieldId: string, value: AnswerValue) {
    setAnswers((current) => ({
      ...current,
      [fieldId]: value,
    }));
  }

  function goTo(index: number) {
    setActiveIndex(Math.max(0, Math.min(stages.length - 1, index)));
  }

  return (
    <div className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.15rem] bg-slate-950 text-white">
      <div className="shrink-0 border-b border-white/10 bg-slate-950 p-1.5">
        <CompactLabelPill
          stage={activeStage}
          activeIndex={activeIndex}
          total={stages.length}
          progress={progress}
          onPrevious={() => goTo(activeIndex - 1)}
          onNext={() => goTo(activeIndex + 1)}
        />

        <div className="mt-1.5 overflow-x-auto pb-0.5">
          <div className="flex min-w-max gap-1">
            {stages.map((stage, index) => (
              <button
                key={stage.id}
                type="button"
                onClick={() => goTo(index)}
                className={`h-6 w-[4.5rem] shrink-0 rounded-full text-[8.5px] font-black transition ${
                  activeIndex === index
                    ? "text-emerald-200 underline decoration-emerald-300 decoration-2 underline-offset-4"
                    : "text-white/45"
                }`}
                title={stage.title}
              >
                {index + 1}. {stage.short}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto overscroll-contain p-1.5">
        <div className="rounded-[1.1rem] border border-white/10 bg-white/7 p-2.5">
          <div className="mb-2 flex items-start gap-2">
            <div className="grid h-8 w-8 shrink-0 place-items-center rounded-[0.9rem] bg-white text-[10px] font-black text-slate-950">
              {activeStage.icon.slice(0, 2).toUpperCase()}
            </div>

            <div className="min-w-0">
              <p className="text-[10px] font-black uppercase tracking-[0.12em] text-emerald-200">
                {activeStage.short}
              </p>
              <p className="mt-0.5 text-xs font-black text-white">
                {activeStage.compactPrompt}
              </p>
              <p className="mt-1 line-clamp-2 text-[11px] font-semibold leading-4 text-white/50">
                {activeStage.whyThisStageMatters}
              </p>
            </div>
          </div>

          <div className="grid gap-2">
            {activeStage.fields.map((field) => (
              <div key={field.id} className="grid gap-1">
                <label className="text-[9.5px] font-black uppercase tracking-[0.12em] text-white/45">
                  {field.label}
                  {field.required ? " *" : ""}
                </label>

                <FieldRenderer
                  field={field}
                  value={answers[field.id] ?? null}
                  onChange={setFieldValue}
                />

                {field.whyThisMatters && (
                  <p className="rounded-[0.8rem] bg-emerald-300/10 px-2.5 py-1.5 text-[10.5px] font-semibold leading-4 text-emerald-100/90">
                    Why this matters: {field.whyThisMatters}
                  </p>
                )}
              </div>
            ))}
          </div>
        </div>

        <div className="mt-1.5 rounded-[1rem] border border-white/10 bg-white/5 px-2.5 py-2 text-[10.5px] font-bold leading-4 text-white/55">
          Use another chat tab for AI help, then return to Listing Form.
        </div>
      </div>
    </div>
  );
}
'@

[System.IO.File]::WriteAllText($tab, $tabContentNew, (New-Object System.Text.UTF8Encoding($false)))
"Rewrote MobileListingJourneyTab as compact chatbot-theme, fixed-shell-sized renderer." | Out-File $report -Append

# ------------------------------------------------------------
# PART 3: Build.
# ------------------------------------------------------------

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