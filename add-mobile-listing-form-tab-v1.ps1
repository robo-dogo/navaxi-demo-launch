$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$page = Join-Path $root "app\list-property\page.tsx"
$shell = Join-Path $root "components\PublicAIShell.tsx"
$componentDir = Join-Path $root "components\journey"
$component = Join-Path $componentDir "MobileListingJourneyTab.tsx"
$schema = Join-Path $root "data\listingJourneySchema.ts"

$outDir = Join-Path $root "debug-output\journey-schema"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
New-Item -ItemType Directory -Force -Path $componentDir | Out-Null

$report = Join-Path $outDir "add-mobile-listing-form-tab-v1-$stamp.txt"
$pageBackup = Join-Path $outDir "page.before-mobile-listing-tab-v1-$stamp.tsx.txt"
$shellBackup = Join-Path $outDir "PublicAIShell.before-mobile-listing-tab-v1-$stamp.tsx.txt"
$componentBackup = Join-Path $outDir "MobileListingJourneyTab.before-$stamp.tsx.txt"
$buildOut = Join-Path $outDir "build-after-mobile-listing-tab-v1-$stamp.txt"

"=== ADD MOBILE LISTING FORM TAB V1 ===" | Out-File $report
"Date: $(Get-Date)" | Out-File $report -Append
"" | Out-File $report -Append

if (!(Test-Path $page)) {
  "ERROR: app\list-property\page.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

if (!(Test-Path $shell)) {
  "ERROR: components\PublicAIShell.tsx not found." | Out-File $report -Append
  notepad $report
  exit
}

if (!(Test-Path $schema)) {
  "ERROR: data\listingJourneySchema.ts not found. Run add-modular-listing-journey-schema.ps1 first." | Out-File $report -Append
  notepad $report
  exit
}

Copy-Item $page $pageBackup -Force
Copy-Item $shell $shellBackup -Force

if (Test-Path $component) {
  Copy-Item $component $componentBackup -Force
}

"Backups created." | Out-File $report -Append
"Page backup: $pageBackup" | Out-File $report -Append
"Shell backup: $shellBackup" | Out-File $report -Append
"" | Out-File $report -Append

# ------------------------------------------------------------
# PART 1: Create schema-driven MobileListingJourneyTab component.
# ------------------------------------------------------------

$componentContent = @'
"use client";

import { ChangeEvent, useMemo, useState } from "react";
import {
  listingJourneySchema,
  ListingJourneyField,
  ListingJourneyStage,
} from "@/data/listingJourneySchema";

type AnswerValue = string | boolean | string[] | number | null;

type Answers = Record<string, AnswerValue>;

function getDisplayValue(value: AnswerValue) {
  if (Array.isArray(value)) return value.join(", ");
  if (typeof value === "boolean") return value ? "Yes" : "No";
  if (value === null || value === undefined || value === "") return "Not filled";
  return String(value);
}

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
    "w-full rounded-[1.15rem] border border-white/15 bg-white px-3 py-2.5 text-sm font-semibold text-slate-950 outline-none transition placeholder:text-slate-400 focus:border-emerald-400";

  if (field.type === "agreement") {
    return (
      <button
        type="button"
        onClick={() => onChange(field.id, value !== true)}
        className={`w-full rounded-[1.25rem] border px-3 py-3 text-left text-sm font-black transition ${
          value === true
            ? "border-emerald-400 bg-emerald-500 text-white"
            : "border-white/15 bg-white text-slate-800"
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
        rows={4}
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
        <div className="rounded-[1.15rem] border border-dashed border-slate-300 bg-white/80 p-3 text-xs font-bold text-slate-600">
          Options will be generated from the selected business dimension.
        </div>
      );
    }

    return (
      <div className="grid gap-2">
        {options.map((option, index) => (
          <button
            key={option}
            type="button"
            onClick={() => onChange(field.id, option)}
            className={`rounded-[1.15rem] border px-3 py-2 text-left text-xs font-black transition ${
              value === option
                ? "border-emerald-400 bg-emerald-500 text-white"
                : "border-white/15 bg-white text-slate-800"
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
      <div className="grid grid-cols-2 gap-2">
        {["Bedrooms", "Bathrooms", "Rooms", "Beds"].map((item) => (
          <div
            key={item}
            className="rounded-[1.15rem] border border-white/15 bg-white p-3 text-slate-950"
          >
            <p className="text-xs font-black">{item}</p>
            <p className="mt-1 text-[11px] font-semibold text-slate-500">
              Tap + / - in full version
            </p>
          </div>
        ))}
      </div>
    );
  }

  if (field.type === "switchGroup") {
    return (
      <div className="grid grid-cols-2 gap-2">
        {["Parking", "Balcony", "Furnished", "Pet friendly"].map((item) => (
          <button
            key={item}
            type="button"
            className="rounded-[1.15rem] border border-white/15 bg-white px-3 py-2 text-left text-xs font-black text-slate-800"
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
      <div className="space-y-3">
        <label className="block cursor-pointer rounded-[1.25rem] border border-dashed border-emerald-400/70 bg-emerald-50 p-4 text-center text-sm font-black text-emerald-800">
          Attach images/videos
          <input
            type="file"
            multiple
            accept="image/*,video/*"
            onChange={handleFiles}
            className="hidden"
          />
        </label>

        <p className="text-xs font-bold leading-5 text-slate-600">
          {field.helperText ||
            "Minimum 2 clear images are required. 5 images are highly recommended."}
        </p>

        {Array.isArray(value) && value.length > 0 && (
          <div className="grid gap-2">
            {value.map((name, index) => (
              <div
                key={`${name}-${index}`}
                className="rounded-[1rem] border border-white/15 bg-white px-3 py-2 text-xs font-bold text-slate-800"
              >
                {index + 1}. {name}
                <p className="mt-1 text-[11px] font-semibold text-emerald-700">
                  Next: ask user to label this upload.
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
      <div className="rounded-[1.25rem] border border-emerald-200 bg-emerald-50 p-3 text-sm font-bold text-emerald-900">
        Review summary will appear here. Missing items will explain why they matter.
      </div>
    );
  }

  if (field.type === "supportAction") {
    return (
      <button
        type="button"
        className="rounded-[1.15rem] border border-slate-200 bg-white px-3 py-2 text-left text-xs font-black text-slate-700"
      >
        {field.label}
      </button>
    );
  }

  return (
    <div className="rounded-[1.15rem] border border-white/15 bg-white/80 p-3 text-xs font-bold text-slate-600">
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
    <div className="shrink-0 rounded-[1.05rem] border border-emerald-200/80 bg-white/92 p-2 shadow-sm">
      <div className="flex items-center justify-between gap-2">
        <div className="min-w-0">
          <h2 className="truncate text-sm font-black text-emerald-700">
            {stage.title}
          </h2>
          <p className="text-[10px] font-bold text-slate-500">
            {activeIndex + 1}/{total}
          </p>
        </div>

        <div className="flex shrink-0 items-center gap-1.5">
          <button
            type="button"
            onClick={onPrevious}
            disabled={activeIndex === 0}
            className="rounded-full border border-emerald-200 px-2 py-1 text-[10px] font-black text-slate-700 disabled:opacity-35"
          >
            Prev
          </button>
          <button
            type="button"
            onClick={onNext}
            disabled={activeIndex === total - 1}
            className="rounded-full bg-emerald-600 px-2 py-1 text-[10px] font-black text-white disabled:opacity-35"
          >
            Next
          </button>
          <span className="text-xs font-black text-emerald-700">
            {progress}%
          </span>
        </div>
      </div>

      <div className="mt-2 h-1 overflow-hidden rounded-full bg-emerald-100">
        <div
          className="h-full rounded-full bg-emerald-600 transition-all duration-300"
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
    <div className="flex h-full min-h-0 flex-col overflow-hidden rounded-[1.35rem] bg-slate-100 text-slate-950">
      <div className="shrink-0 border-b border-slate-200 bg-white/90 p-2">
        <CompactLabelPill
          stage={activeStage}
          activeIndex={activeIndex}
          total={stages.length}
          progress={progress}
          onPrevious={() => goTo(activeIndex - 1)}
          onNext={() => goTo(activeIndex + 1)}
        />

        <div className="mt-2 overflow-x-auto pb-1">
          <div className="flex min-w-max gap-1">
            {stages.map((stage, index) => (
              <button
                key={stage.id}
                type="button"
                onClick={() => goTo(index)}
                className={`h-7 w-[4.7rem] shrink-0 rounded-full text-[9px] font-black transition ${
                  activeIndex === index
                    ? "text-emerald-700 underline decoration-emerald-500 decoration-2 underline-offset-4"
                    : "text-slate-500"
                }`}
                title={stage.title}
              >
                {index + 1}. {stage.short}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto p-2">
        <div className="rounded-[1.25rem] border border-white bg-white/88 p-3 shadow-sm">
          <div className="mb-3 flex items-start gap-2">
            <div className="grid h-9 w-9 shrink-0 place-items-center rounded-[1rem] bg-slate-950 text-xs font-black text-white">
              {activeStage.icon.slice(0, 2).toUpperCase()}
            </div>

            <div>
              <p className="text-xs font-black uppercase tracking-[0.12em] text-emerald-700">
                {activeStage.short}
              </p>
              <p className="mt-1 text-sm font-black">{activeStage.compactPrompt}</p>
              <p className="mt-1 text-xs font-semibold leading-5 text-slate-500">
                {activeStage.whyThisStageMatters}
              </p>
            </div>
          </div>

          <div className="grid gap-3">
            {activeStage.fields.map((field) => (
              <div key={field.id} className="grid gap-1.5">
                <label className="text-[10px] font-black uppercase tracking-[0.13em] text-slate-500">
                  {field.label}
                  {field.required ? " *" : ""}
                </label>

                <FieldRenderer
                  field={field}
                  value={answers[field.id] ?? null}
                  onChange={setFieldValue}
                />

                {field.whyThisMatters && (
                  <p className="rounded-[0.9rem] bg-emerald-50 px-3 py-2 text-[11px] font-semibold leading-5 text-emerald-900">
                    Why this matters: {field.whyThisMatters}
                  </p>
                )}
              </div>
            ))}
          </div>
        </div>

        <div className="mt-2 rounded-[1.15rem] bg-slate-950 px-3 py-2 text-xs font-bold leading-5 text-white">
          Tip: You can use another chat tab for AI help, then return to this Listing Form tab.
        </div>
      </div>
    </div>
  );
}
'@

[System.IO.File]::WriteAllText($component, $componentContent, (New-Object System.Text.UTF8Encoding($false)))
"Created MobileListingJourneyTab component." | Out-File $report -Append

# ------------------------------------------------------------
# PART 2: Patch PublicAIShell with a safe listingJourney tab.
# ------------------------------------------------------------

$shellContent = Get-Content $shell -Raw

if ($shellContent -notmatch "listingJourney\?: ReactNode") {
  $shellContent = $shellContent.Replace(
    '  compactLabel?: string;' + "`r`n" + '};',
    '  compactLabel?: string;' + "`r`n" +
    '  listingJourney?: ReactNode;' + "`r`n" +
    '  listingJourneyLabel?: string;' + "`r`n" +
    '};'
  )
  "Added listingJourney props to PublicAIShellProps." | Out-File $report -Append
} else {
  "listingJourney props already present." | Out-File $report -Append
}

if ($shellContent -notmatch "listingJourneyLabel = `"Listing Form`"") {
  $shellContent = $shellContent.Replace(
    '  compactLabel = "AI",' + "`r`n" + '}: PublicAIShellProps) {',
    '  compactLabel = "AI",' + "`r`n" +
    '  listingJourney,' + "`r`n" +
    '  listingJourneyLabel = "Listing Form",' + "`r`n" +
    '}: PublicAIShellProps) {'
  )
  "Added listingJourney destructuring." | Out-File $report -Append
} else {
  "listingJourney destructuring already present." | Out-File $report -Append
}

if ($shellContent -notmatch "activeShellPanel") {
  $shellContent = $shellContent.Replace(
    '  const [activeThreadId, setActiveThreadId] = useState("");',
    '  const [activeThreadId, setActiveThreadId] = useState("");' + "`r`n" +
    '  const [activeShellPanel, setActiveShellPanel] = useState<"listing" | "chat">("chat");'
  )
  "Added activeShellPanel state." | Out-File $report -Append
} else {
  "activeShellPanel already present." | Out-File $report -Append
}

if ($shellContent -notmatch "const hasListingJourney = Boolean\(listingJourney\)") {
  $shellContent = $shellContent.Replace(
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];',
    '  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];' + "`r`n" +
    '  const hasListingJourney = Boolean(listingJourney);'
  )
  "Added hasListingJourney const." | Out-File $report -Append
} else {
  "hasListingJourney already present." | Out-File $report -Append
}

if ($shellContent -notmatch "Mobile/tablet listing journey tab auto-open") {
  $autoOpenEffect = @'
  // Mobile/tablet listing journey tab auto-open.
  useEffect(() => {
    if (!hasListingJourney) return;

    const mediaQuery = window.matchMedia("(max-width: 1023px)");

    if (mediaQuery.matches) {
      setIsOpen(true);
      setActiveShellPanel("listing");
    }
  }, [hasListingJourney]);

'@

  $anchor = '  const hasListingJourney = Boolean(listingJourney);'
  $idx = $shellContent.IndexOf($anchor)

  if ($idx -ge 0) {
    $shellContent = $shellContent.Insert($idx + $anchor.Length, "`r`n`r`n" + $autoOpenEffect)
    "Added mobile/tablet auto-open effect." | Out-File $report -Append
  } else {
    "WARNING: Could not insert auto-open effect." | Out-File $report -Append
  }
} else {
  "Auto-open effect already present." | Out-File $report -Append
}

# Add Listing Form tab button at the start of the thread tab row.
if ($shellContent -notmatch "listing-form-shell-tab") {
  $tabRow = '              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">'
  $tabRowReplacement = @'
              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
                {hasListingJourney && (
                  <button
                    type="button"
                    onClick={() => {
                      setIsOpen(true);
                      setActiveShellPanel("listing");
                    }}
                    className={`listing-form-shell-tab shrink-0 rounded-full px-3 py-1.5 text-xs font-black transition ${
                      activeShellPanel === "listing"
                        ? "bg-emerald-300 text-slate-950"
                        : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"
                    }`}
                  >
                    {listingJourneyLabel}
                  </button>
                )}
'@

  if ($shellContent.Contains($tabRow)) {
    $shellContent = $shellContent.Replace($tabRow, $tabRowReplacement)
    "Inserted Listing Form tab button." | Out-File $report -Append
  } else {
    "WARNING: Could not find tab row." | Out-File $report -Append
  }
} else {
  "Listing Form tab button already present." | Out-File $report -Append
}

# Render listingJourney in the message area.
if ($shellContent -notmatch "listing-form-shell-panel") {
  $messageConditional = '                {activeThread?.messages.length ? ('
  $messageReplacement = @'
                {activeShellPanel === "listing" && listingJourney ? (
                  <div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    {listingJourney}
                  </div>
                ) : activeThread?.messages.length ? (
'@

  if ($shellContent.Contains($messageConditional)) {
    $shellContent = $shellContent.Replace($messageConditional, $messageReplacement)
    "Inserted Listing Form panel render." | Out-File $report -Append
  } else {
    "WARNING: Could not find message conditional." | Out-File $report -Append
  }
} else {
  "Listing Form panel already present." | Out-File $report -Append
}

# Make composer focus return to chat panel.
$shellContent = $shellContent.Replace(
  '          onFocus={() => setIsOpen(true)}',
  '          onFocus={() => {' + "`r`n" +
  '            setIsOpen(true);' + "`r`n" +
  '            setActiveShellPanel("chat");' + "`r`n" +
  '          }}'
)

[System.IO.File]::WriteAllText($shell, $shellContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 3: Patch /list-property to pass MobileListingJourneyTab.
# ------------------------------------------------------------

$pageContent = Get-Content $page -Raw

if ($pageContent -notmatch 'MobileListingJourneyTab') {
  $pageContent = $pageContent.Replace(
    'import PublicAIShell from "@/components/PublicAIShell";',
    'import PublicAIShell from "@/components/PublicAIShell";' + "`r`n" +
    'import MobileListingJourneyTab from "@/components/journey/MobileListingJourneyTab";'
  )
  "Imported MobileListingJourneyTab in /list-property." | Out-File $report -Append
} else {
  "MobileListingJourneyTab import/reference already present." | Out-File $report -Append
}

if ($pageContent -notmatch 'listingJourney=\{<MobileListingJourneyTab />\}') {
  $oldShellCall = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
      />
'@

  $newShellCall = @'
<PublicAIShell
        placeholder="Ask for listing help, legal guidance, media standards, or HumanAgent support..."
        compactLabel="SF"
        listingJourney={<MobileListingJourneyTab />}
        listingJourneyLabel="Listing Form"
      />
'@

  if ($pageContent.Contains($oldShellCall)) {
    $pageContent = $pageContent.Replace($oldShellCall, $newShellCall)
    "Passed MobileListingJourneyTab into PublicAIShell." | Out-File $report -Append
  } else {
    "WARNING: Could not find exact PublicAIShell call. No prop added." | Out-File $report -Append
  }
} else {
  "PublicAIShell already receives MobileListingJourneyTab." | Out-File $report -Append
}

[System.IO.File]::WriteAllText($page, $pageContent, (New-Object System.Text.UTF8Encoding($false)))

# ------------------------------------------------------------
# PART 4: Build.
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