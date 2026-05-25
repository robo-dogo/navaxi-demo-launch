$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-account-chatbot-actions-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-account-chatbot-actions-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Make Create Account reveal the regular account journey canvas clearly.
# It now starts the intent journey and minimizes the chatbot screen.
$content = $content.Replace(
  'onClick={() => setAccountStep("intent")}',
  'onClick={() => {
                      setAccountStep("intent");
                      setIsOpen(false);
                    }}'
)

# 2) Replace generic chatbot placeholder with useful Sign In / Workspace assistant actions.
$pattern = '(?s)  function renderUtilityShellMode\(\) \{.*?\n  function renderPayload\(\) \{'

$replacement = @'
  function renderUtilityShellMode() {
    const config = pageVersionConfig[activeMode];

    const intentLabels: Record<string, string> = {
      buyFind: "Find / Buy / Rent",
      sellList: "List / Sell",
      getDone: "Get Work Done",
      offerWork: "Offer Work / Services",
      consultant: "Consultant",
      operate: "Manage Business",
    };

    const activeIntentLabels = selectedIntents.map((intentId) => intentLabels[intentId] || intentId);

    if (activeMode === "signIn") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Navaxi Access Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">
              One account. Many intentions.
            </h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              I can help prepare the right workspace without forcing the user into one fixed role.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
            <div className="grid gap-2">
              <button
                type="button"
                onClick={() => {
                  setAccountStep("intent");
                  setIsOpen(false);
                }}
                className="rounded-[1.25rem] bg-emerald-300 p-3 text-left text-slate-950 transition active:scale-[0.99]"
              >
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                  Start
                </p>
                <h3 className="mt-1 text-sm font-black">Create Account Journey</h3>
                <p className="mt-1 text-xs font-bold leading-5 text-slate-700">
                  Opens the regular page journey: intent → details → workspace.
                </p>
              </button>

              <button
                type="button"
                onClick={() => setActiveMode("workspace")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Demo
                </p>
                <h3 className="mt-1 text-sm font-black text-white">Continue to Workspace</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Opens the current demo workspace.
                </p>
              </button>

              <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Principle
                </p>
                <h3 className="mt-1 text-sm font-black text-white">No role lock</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Navaxi reads intent first. A user can later buy, sell, offer services, join as a consultant, or manage business work from one account.
                </p>
              </div>
            </div>
          </div>
        </div>
      );
    }

    if (activeMode === "workspace") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Workspace Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">
              {accountProfile.name || "Demo User"}
            </h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              Active workspace sections are based on selected intentions.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
            <div className="grid gap-2">
              <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                  Active intentions
                </p>
                <div className="mt-2 flex flex-wrap gap-2">
                  {activeIntentLabels.map((label) => (
                    <span key={label} className="rounded-full bg-emerald-300 px-3 py-1.5 text-[11px] font-black text-slate-950">
                      {label}
                    </span>
                  ))}
                </div>
              </div>

              <button
                type="button"
                onClick={() => setActiveMode("listing")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Post Listing</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Create a demo listing and send it to the feed.
                </p>
              </button>

              <button
                type="button"
                onClick={() => setActiveMode("inbox")}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Open Inbox</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  View human, support, and AI conversation placeholders.
                </p>
              </button>

              <button
                type="button"
                onClick={() => {
                  setSelectedIntents((current) =>
                    current.includes("offerWork") ? current : [...current, "offerWork"]
                  );
                  setActiveMode("workspace");
                }}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Add Service Domain</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Demonstrates how a user can grow from one activity into another.
                </p>
              </button>

              <button
                type="button"
                onClick={() => {
                  setSelectedIntents((current) =>
                    current.includes("consultant") ? current : [...current, "consultant"]
                  );
                  setActiveMode("workspace");
                }}
                className="rounded-[1.25rem] bg-white/8 p-3 text-left ring-1 ring-white/10 transition hover:bg-white/12 active:scale-[0.99]"
              >
                <h3 className="text-sm font-black text-white">Open Consultant Path</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Adds consultant workspace sections without exposing backend HumanAgent terminology.
                </p>
              </button>
            </div>
          </div>
        </div>
      );
    }

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            {config.aiTitle}
          </p>
          <h2 className="mt-1 text-lg font-black text-white">{config.label}</h2>
          <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
            AI-shell version is represented here while the regular page version appears behind the shell.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="grid gap-2">
            {["AI summary", "User task", "Support / next action"].map((item) => (
              <div key={item} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <h3 className="text-sm font-black text-white">{item}</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Placeholder for chatbot-assisted workflow.
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderPayload() {
'@

if (-not [regex]::IsMatch($content, $pattern)) {
  throw "Could not find renderUtilityShellMode block. Stop before patching."
}

$content = [regex]::Replace($content, $pattern, $replacement, 1)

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

Write-Host "Account chatbot actions patched. Build green."