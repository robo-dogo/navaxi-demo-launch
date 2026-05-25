$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-navaxi-account-journey-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-navaxi-account-journey-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# Public terminology update.
$content = $content.Replace("HumanAgents", "Consultants")
$content = $content.Replace("HumanAgent", "Consultant")
$content = $content.Replace("Field Agent", "Consultant")

# 1) Replace old role-state with intent/account journey state.
$oldState = @'
  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);
  const [activeRole, setActiveRole] = useState("Property Owner");
'@

$newState = @'
  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);
  const [accountStep, setAccountStep] = useState<"signIn" | "intent" | "details" | "prepare" | "ready">("signIn");
  const [selectedIntents, setSelectedIntents] = useState<string[]>(["sellList"]);
  const [accountProfile, setAccountProfile] = useState({
    name: "Demo User",
    contact: "",
    city: "Jamshedpur",
  });
'@

if ($content.Contains($oldState)) {
  $content = $content.Replace($oldState, $newState)
} elseif ($content -notmatch "accountStep") {
  throw "Could not find old account state block. Stop before patching."
}

# 2) Add account intent/workspace helpers inside renderPageCanvas.
$oldConfigLine = @'
    const config = pageVersionConfig[activeMode];
'@

$newConfigBlock = @'
    const config = pageVersionConfig[activeMode];

    const accountIntentCards = [
      {
        id: "buyFind",
        title: "Find / Buy / Rent",
        body: "Search properties, save options, inquire, and request visits.",
        icon: "⌕",
      },
      {
        id: "sellList",
        title: "List / Sell / Offer Property",
        body: "Post properties, rooms, hotels, PGs, commercial spaces, or land.",
        icon: "⌂",
      },
      {
        id: "getDone",
        title: "Get Work Done",
        body: "Build, renovate, repair, verify, or request support.",
        icon: "⚒",
      },
      {
        id: "offerWork",
        title: "Offer Work / Services",
        body: "Add services, contractor capacity, vendor work, or local business support.",
        icon: "✦",
      },
      {
        id: "consultant",
        title: "Join as Consultant",
        body: "Handle leads, verification, client follow-ups, and field coordination.",
        icon: "◆",
      },
      {
        id: "operate",
        title: "Manage Business / System",
        body: "Operate listings, teams, verification, notices, and platform workflows.",
        icon: "7D",
      },
    ];

    function toggleIntent(intentId: string) {
      setSelectedIntents((current) =>
        current.includes(intentId)
          ? current.filter((item) => item !== intentId)
          : [...current, intentId]
      );
    }

    const workspaceCards = [
      ...(selectedIntents.includes("buyFind")
        ? [
            ["Search Workspace", "Saved properties, inquiries, visit requests, and recommendations."],
            ["Buyer / Renter Tasks", "Track what you are looking for and what needs follow-up."],
          ]
        : []),
      ...(selectedIntents.includes("sellList")
        ? [
            ["Listing Workspace", "Post listings, track listing status, inquiries, and verification."],
            ["Seller / Owner Desk", "Manage property information and customer interest."],
          ]
        : []),
      ...(selectedIntents.includes("getDone")
        ? [
            ["Project Requests", "Build, renovation, repair, verification, and support requests."],
            ["Work Status", "See what Navaxi or the team is doing for you."],
          ]
        : []),
      ...(selectedIntents.includes("offerWork")
        ? [
            ["Service Profile", "Show what work you offer, your area, capacity, and availability."],
            ["Work Requests", "Receive project, service, repair, or contractor opportunities."],
          ]
        : []),
      ...(selectedIntents.includes("consultant")
        ? [
            ["Consultant Workspace", "Assigned leads, verification tasks, client follow-ups, and performance."],
            ["Senior Consultant Path", "Grow into higher-trust coordination, training, and leadership work."],
          ]
        : []),
      ...(selectedIntents.includes("operate")
        ? [
            ["Business Operations", "Listings, leads, notices, team activity, and verification queue."],
            ["System Overview", "Performance, platform health, and business control previews."],
          ]
        : []),
      ["Inbox", "Human conversations, AI conversations, support threads, and business messages."],
      ["Trust / Verification", "Phone, identity, business details, service proof, and credibility status."],
      ["Growth Map", "Relevant next opportunities based on your current intent and activity."],
    ];
'@

if (-not $content.Contains($oldConfigLine)) {
  throw "Could not find renderPageCanvas config line. Stop before patching."
}

if ($content -notmatch "accountIntentCards") {
  $content = $content.Replace($oldConfigLine, $newConfigBlock)
}

# 3) Replace Sign In mode with common portal + create account journey.
$signInPattern = '(?s)    if \(activeMode === "signIn"\) \{.*?\n    if \(activeMode === "workspace"\) \{'

$newSignInBlock = @'
    if (activeMode === "signIn") {
      return (
        <div className="grid gap-4">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Navaxi AI Access
            </p>
            <h2 className="mt-1 text-3xl font-black tracking-tight text-slate-950">
              One account for the real-estate ecosystem
            </h2>
            <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
              Sign in normally. Create Account helps Navaxi understand your intention and prepare only the workspaces relevant to you.
            </p>
          </div>

          {accountStep === "signIn" && (
            <div className="grid gap-4 lg:grid-cols-[1fr_24rem]">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <h3 className="text-xl font-black text-slate-950">Sign in</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Common entrance for owners, customers, consultants, contractors, vendors, teams, and admins.
                </p>

                <div className="mt-5 grid gap-3">
                  <input
                    placeholder="Email or phone number"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    type="password"
                    placeholder="Password"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />

                  <button
                    type="button"
                    onClick={() => setActiveMode("workspace")}
                    className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white shadow-lg transition active:scale-95"
                  >
                    Sign In Demo
                  </button>

                  <button
                    type="button"
                    onClick={() => setAccountStep("intent")}
                    className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950 shadow-lg transition active:scale-95"
                  >
                    Create Account
                  </button>
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Account law
                </p>
                <h3 className="mt-2 text-2xl font-black">One human. Many intentions.</h3>
                <p className="mt-3 text-sm font-semibold leading-6 text-white/60">
                  Navaxi does not lock users into one title. The account grows as the user buys, sells, gets work done, offers work, joins as a consultant, or manages operations.
                </p>
              </div>
            </div>
          )}

          {accountStep === "intent" && (
            <div className="grid gap-4">
              <div className="flex flex-wrap items-end justify-between gap-3">
                <div>
                  <h3 className="text-2xl font-black text-slate-950">What brings you to Navaxi?</h3>
                  <p className="mt-2 text-sm font-semibold text-slate-500">
                    Choose one or more. You can add more intentions later from your account page.
                  </p>
                </div>
                <button
                  type="button"
                  onClick={() => setAccountStep("details")}
                  className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                >
                  Continue
                </button>
              </div>

              <div className="grid gap-3 md:grid-cols-2 lg:grid-cols-3">
                {accountIntentCards.map((intent) => {
                  const active = selectedIntents.includes(intent.id);

                  return (
                    <button
                      key={intent.id}
                      type="button"
                      onClick={() => toggleIntent(intent.id)}
                      className={`rounded-[1.5rem] p-4 text-left shadow-sm ring-1 transition ${
                        active
                          ? "bg-slate-950 text-white ring-slate-950"
                          : "bg-white text-slate-950 ring-slate-200 hover:-translate-y-0.5 hover:shadow-xl"
                      }`}
                    >
                      <div className={`grid h-12 w-12 place-items-center rounded-2xl text-sm font-black ${
                        active ? "bg-emerald-300 text-slate-950" : "bg-emerald-50 text-emerald-700"
                      }`}>
                        {intent.icon}
                      </div>
                      <h4 className="mt-4 text-lg font-black">{intent.title}</h4>
                      <p className={`mt-2 text-sm font-semibold leading-6 ${
                        active ? "text-white/65" : "text-slate-500"
                      }`}>
                        {intent.body}
                      </p>
                    </button>
                  );
                })}
              </div>
            </div>
          )}

          {accountStep === "details" && (
            <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <h3 className="text-2xl font-black text-slate-950">Tell us your basic details</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Keep it simple. Navaxi can collect deeper information only when it becomes useful.
                </p>

                <div className="mt-5 grid gap-3">
                  <input
                    value={accountProfile.name}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, name: event.target.value }))
                    }
                    placeholder="Your name"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    value={accountProfile.contact}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, contact: event.target.value }))
                    }
                    placeholder="Phone or email"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                  <input
                    value={accountProfile.city}
                    onChange={(event) =>
                      setAccountProfile((current) => ({ ...current, city: event.target.value }))
                    }
                    placeholder="City / working area"
                    className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
                  />
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
                <h4 className="text-lg font-black text-slate-950">Alternate methods allowed</h4>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Users can complete details later, get consultant support, upload photos, or use phone/WhatsApp-assisted entry in future versions.
                </p>
                <button
                  type="button"
                  onClick={() => setAccountStep("prepare")}
                  className="mt-5 rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                >
                  Continue
                </button>
              </div>
            </div>
          )}

          {accountStep === "prepare" && (
            <div className="grid gap-4">
              <div>
                <h3 className="text-2xl font-black text-slate-950">
                  What should Navaxi prepare for you?
                </h3>
                <p className="mt-2 text-sm font-semibold text-slate-500">
                  Your account page will show only relevant workspace sections. You can activate more later.
                </p>
              </div>

              <div className="grid gap-3 md:grid-cols-2">
                {workspaceCards.slice(0, 8).map(([title, body]) => (
                  <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                    <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                      Prepared workspace
                    </p>
                    <h4 className="mt-2 text-lg font-black text-slate-950">{title}</h4>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                ))}
              </div>

              <button
                type="button"
                onClick={() => {
                  setAccountStep("ready");
                  setActiveMode("workspace");
                }}
                className="w-fit rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950"
              >
                Prepare my workspace
              </button>
            </div>
          )}
        </div>
      );
    }

    if (activeMode === "workspace") {
'@

if (-not [regex]::IsMatch($content, $signInPattern)) {
  throw "Could not find signIn block. Stop before patching."
}

$content = [regex]::Replace($content, $signInPattern, $newSignInBlock, 1)

# 4) Replace Workspace with relevant workspace cards only.
$workspacePattern = '(?s)    if \(activeMode === "workspace"\) \{.*?\n    if \(activeMode === "inbox"\) \{'

$newWorkspaceBlock = @'
    if (activeMode === "workspace") {
      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              My Navaxi Workspace
            </p>
            <h2 className="mt-2 text-3xl font-black">
              {accountProfile.name || "Demo User"}
            </h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-white/60">
              One account, many intentions. This page shows only the workspaces relevant to the user right now.
            </p>

            <div className="mt-4 flex flex-wrap gap-2">
              {selectedIntents.map((intentId) => {
                const intent = accountIntentCards.find((item) => item.id === intentId);

                return (
                  <span key={intentId} className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white">
                    {intent?.title || intentId}
                  </span>
                );
              })}
            </div>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {workspaceCards.map(([title, body]) => (
              <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:shadow-xl">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Workspace section
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{title}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  {body}
                </p>
              </div>
            ))}
          </div>

          <div className="rounded-[1.5rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
              Growth Map / Next Axis
            </p>
            <h3 className="mt-2 text-2xl font-black text-slate-950">
              Navaxi can grow with the user
            </h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              A consultant can later add a service business. A seller can become a consultant.
              A contractor can join Build Project teams. The account evolves without forcing the user into one fixed title.
            </p>
          </div>
        </div>
      );
    }

    if (activeMode === "inbox") {
'@

if (-not [regex]::IsMatch($content, $workspacePattern)) {
  throw "Could not find workspace block. Stop before patching."
}

$content = [regex]::Replace($content, $workspacePattern, $newWorkspaceBlock, 1)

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

Write-Host "Navaxi account journey patched. Build green."