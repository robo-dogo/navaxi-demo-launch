$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"
$debugDir = "$project\debug-output"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path $debugDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (!(Test-Path $file)) {
  Write-Host "List property page not found:"
  Write-Host $file
  exit 1
}

Copy-Item $file "$backupDir\list-property.before-carousel-$timestamp.tsx" -Force

$content = Get-Content $file -Raw
$warnings = @()

function Replace-First {
  param(
    [string]$Text,
    [string]$Old,
    [string]$New,
    [string]$Label
  )

  $index = $Text.IndexOf($Old)

  if ($index -lt 0) {
    $script:warnings += "Could not find: $Label"
    return $Text
  }

  return $Text.Substring(0, $index) + $New + $Text.Substring($index + $Old.Length)
}

# ------------------------------------------------------------
# 1. Add carousel step definitions after mandatory labels.
# ------------------------------------------------------------

$mandatoryPattern = 'const mandatoryLabels = \[[\s\S]*?\];'

$mandatoryMatch = [regex]::Match($content, $mandatoryPattern)

if (!$mandatoryMatch.Success) {
  $warnings += "mandatoryLabels block not found."
} elseif ($content -notmatch "const intakeCarouselSteps") {
  $insert = $mandatoryMatch.Value + @'

const intakeCarouselSteps = [
  {
    title: "Human Verification Agreement",
    short: "Agreement",
    description: "Accept the verification rule before starting.",
  },
  {
    title: "City and Listing Type",
    short: "Type",
    description: "Choose city and business dimension.",
  },
  {
    title: "Purpose and Subcategory",
    short: "Category",
    description: "Classify the listing correctly.",
  },
  {
    title: "Vital Information",
    short: "Vital",
    description: "Minimum structured details for AI and HumanAgent verification.",
  },
  {
    title: "Spatial / Operational Info",
    short: "Space",
    description: "Counters for rooms, beds, parking, service capacity, and more.",
  },
  {
    title: "Feature Switchboard",
    short: "Features",
    description: "Toggle the important attributes for this listing.",
  },
  {
    title: "Media and Visuals",
    short: "Media",
    description: "Minimum two images now; AI media standards later.",
  },
  {
    title: "Description and Context",
    short: "Context",
    description: "Tell the platform what the structured fields do not capture.",
  },
  {
    title: "Legal and Local Formalities",
    short: "Legal",
    description: "Flag ownership, compliance, disputes, and local conditions.",
  },
  {
    title: "Contact and Assistance",
    short: "Contact",
    description: "Who should be contacted and whether HumanAgent help is needed.",
  },
  {
    title: "Review and Verification",
    short: "Review",
    description: "Save draft, submit for verification, or create support ticket.",
  },
] as const;
'@

  $content = $content.Substring(0, $mandatoryMatch.Index) + $insert + $content.Substring($mandatoryMatch.Index + $mandatoryMatch.Length)
}

# ------------------------------------------------------------
# 2. Add activeStep state.
# ------------------------------------------------------------

$content = Replace-First `
  -Text $content `
  -Old '  const [supportTicketMessage, setSupportTicketMessage] = useState("");' `
  -New '  const [supportTicketMessage, setSupportTicketMessage] = useState("");
  const [activeStep, setActiveStep] = useState(0);' `
  -Label "activeStep state"

# ------------------------------------------------------------
# 3. Add active step derived values after currentFeatureFields.
# ------------------------------------------------------------

$content = Replace-First `
  -Text $content `
  -Old '  const currentFeatureFields = featureFields[dimension];' `
  -New '  const currentFeatureFields = featureFields[dimension];
  const activeStepInfo = intakeCarouselSteps[activeStep];
  const lastStepIndex = intakeCarouselSteps.length - 1;' `
  -Label "active step derived values"

# ------------------------------------------------------------
# 4. Add carousel helpers after updateFeature.
# ------------------------------------------------------------

$helperOld = @'
  function updateFeature(label: string, value: boolean) {
    setFeatures((current) => ({
      ...current,
      [label]: value,
    }));
  }
'@

$helperNew = @'
  function updateFeature(label: string, value: boolean) {
    setFeatures((current) => ({
      ...current,
      [label]: value,
    }));
  }

  function goToStep(stepIndex: number) {
    setActiveStep(Math.max(0, Math.min(lastStepIndex, stepIndex)));
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  function goNextStep() {
    goToStep(activeStep + 1);
  }

  function goPreviousStep() {
    goToStep(activeStep - 1);
  }

  function carouselCardClass(stepIndex: number, extra = "") {
    const isActive = activeStep === stepIndex;

    return glassCardClass(
      `${extra} ${
        isActive
          ? "block animate-[fadeIn_180ms_ease-out]"
          : "hidden"
      }`
    );
  }
'@

$content = Replace-First `
  -Text $content `
  -Old $helperOld `
  -New $helperNew `
  -Label "carousel helper functions"

# ------------------------------------------------------------
# 5. Convert stacked sections into carousel-controlled sections.
# ------------------------------------------------------------

$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(0)}>' "agreement card"
$content = Replace-First $content '<section className={glassCardClass(!agreementAccepted ? "opacity-60" : "")}>' '<section className={carouselCardClass(1, !agreementAccepted ? "opacity-60" : "")}>' "city/type card"
$content = Replace-First $content '<section className={glassCardClass(!agreementAccepted ? "opacity-60" : "")}>' '<section className={carouselCardClass(2, !agreementAccepted ? "opacity-60" : "")}>' "purpose/subcategory card"

$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(3)}>' "vital card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(4)}>' "spatial card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(5)}>' "features card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(6)}>' "media card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(7)}>' "description card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(8)}>' "legal card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(9)}>' "contact card"
$content = Replace-First $content '<section className={glassCardClass()}>' '<section className={carouselCardClass(10)}>' "review card"

# ------------------------------------------------------------
# 6. Insert carousel navigation after the hero card.
# ------------------------------------------------------------

$navAnchor = @'
          <section className={carouselCardClass(0)}>
'@

$carouselNav = @'
          <section className="rounded-[2rem] border border-white/60 bg-white/72 p-3 shadow-xl ring-1 ring-slate-200/70 backdrop-blur-xl dark:border-white/10 dark:bg-white/5 dark:ring-white/10 md:p-4">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
              <div>
                <p className="text-xs font-black uppercase tracking-[0.2em] text-slate-500 dark:text-slate-400">
                  Intake Journey
                </p>

                <h2 className="mt-1 text-xl font-black text-slate-950 dark:text-white">
                  {activeStep + 1}. {activeStepInfo.title}
                </h2>

                <p className="mt-1 text-xs font-semibold leading-5 text-slate-500 dark:text-slate-400">
                  {activeStepInfo.description}
                </p>
              </div>

              <div className="flex flex-wrap gap-2">
                <button
                  type="button"
                  onClick={goPreviousStep}
                  disabled={activeStep === 0}
                  className="rounded-full border border-slate-200 bg-white/85 px-4 py-2 text-xs font-black text-slate-700 transition hover:bg-white disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/10 dark:bg-white/5 dark:text-slate-200"
                >
                  Previous
                </button>

                <button
                  type="button"
                  onClick={goNextStep}
                  disabled={activeStep === lastStepIndex}
                  className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white transition hover:bg-slate-800 disabled:cursor-not-allowed disabled:opacity-40 dark:bg-white dark:text-slate-950"
                >
                  Next
                </button>
              </div>
            </div>

            <div className="mt-4 flex gap-2 overflow-x-auto pb-1">
              {intakeCarouselSteps.map((step, index) => (
                <button
                  key={step.short}
                  type="button"
                  onClick={() => goToStep(index)}
                  className={`shrink-0 rounded-full px-3 py-2 text-[11px] font-black transition ${
                    activeStep === index
                      ? "bg-emerald-600 text-white shadow-md"
                      : "bg-slate-100 text-slate-600 hover:bg-slate-200 dark:bg-white/10 dark:text-slate-300 dark:hover:bg-white/15"
                  }`}
                  title={step.title}
                >
                  {index + 1}. {step.short}
                </button>
              ))}
            </div>
          </section>

          <section className={carouselCardClass(0)}>
'@

$content = Replace-First `
  -Text $content `
  -Old $navAnchor `
  -New $carouselNav `
  -Label "carousel navigation insertion"

# ------------------------------------------------------------
# 7. Add bottom carousel controls before closing main section.
# ------------------------------------------------------------

$bottomAnchor = @'
          </section>
        </section>
      </main>
'@

$bottomControls = @'
          </section>

          <section className="flex flex-col gap-3 rounded-[2rem] border border-white/60 bg-white/72 p-4 shadow-xl ring-1 ring-slate-200/70 backdrop-blur-xl dark:border-white/10 dark:bg-white/5 dark:ring-white/10 sm:flex-row sm:items-center sm:justify-between">
            <p className="text-sm font-black text-slate-600 dark:text-slate-300">
              Step {activeStep + 1} of {intakeCarouselSteps.length}: {activeStepInfo.short}
            </p>

            <div className="flex gap-2">
              <button
                type="button"
                onClick={goPreviousStep}
                disabled={activeStep === 0}
                className="rounded-full border border-slate-200 bg-white/85 px-5 py-3 text-sm font-black text-slate-700 transition hover:bg-white disabled:cursor-not-allowed disabled:opacity-40 dark:border-white/10 dark:bg-white/5 dark:text-slate-200"
              >
                Previous
              </button>

              <button
                type="button"
                onClick={goNextStep}
                disabled={activeStep === lastStepIndex}
                className="rounded-full bg-emerald-600 px-5 py-3 text-sm font-black text-white transition hover:bg-emerald-700 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Next
              </button>
            </div>
          </section>
        </section>
      </main>
'@

$content = Replace-First `
  -Text $content `
  -Old $bottomAnchor `
  -New $bottomControls `
  -Label "bottom carousel controls"

# ------------------------------------------------------------
# 8. Save warnings if any.
# ------------------------------------------------------------

if ($warnings.Count -gt 0) {
  $warnings | Out-File "$debugDir\patch-listing-intake-carousel-warnings.txt"
  Write-Host ""
  Write-Host "Warnings saved to:"
  Write-Host "$debugDir\patch-listing-intake-carousel-warnings.txt"
}

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Listing intake carousel patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir