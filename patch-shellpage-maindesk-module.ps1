$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-maindesk-module-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-maindesk-module-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add Maindesk mode.
$content = $content.Replace(
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace";',
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace" | "maindesk";'
)

# 2) Add Maindesk to top mode selector.
if ($content -notmatch 'id: "maindesk"') {
  $content = $content.Replace(
    '  { id: "workspace", label: "Work", short: "W" },
];',
    '  { id: "workspace", label: "Work", short: "W" },
  { id: "maindesk", label: "Maindesk", short: "M" },
];'
  )
}

# 3) Add Maindesk page config.
if ($content -notmatch 'maindesk:\s*\{') {
  $content = $content.Replace(
    '  workspace: {
    label: "Workspace",
    pageTitle: "Team workspace",
    aiTitle: "AI work organizer",
    versionMode: "both",
  },
};',
    '  workspace: {
    label: "Workspace",
    pageTitle: "Team workspace",
    aiTitle: "AI work organizer",
    versionMode: "both",
  },
  maindesk: {
    label: "Maindesk",
    pageTitle: "Contact Maindesk",
    aiTitle: "Maindesk assistant",
    versionMode: "both",
  },
};'
  )
}

# 4) Add local demo ticket state.
$profileState = @'
  const [accountProfile, setAccountProfile] = useState({
    name: "Demo User",
    contact: "",
    city: "Jamshedpur",
  });
'@

$profileStateNew = @'
  const [accountProfile, setAccountProfile] = useState({
    name: "Demo User",
    contact: "",
    city: "Jamshedpur",
  });

  const [maindeskTickets, setMaindeskTickets] = useState([
    {
      id: "ticket-demo-1",
      title: "Verification photo unclear",
      category: "Verification help",
      priority: "Normal",
      status: "In review",
      body: "Consultant needs Maindesk guidance before approving a property media set.",
    },
  ]);
'@

if ($content.Contains($profileState) -and $content -notmatch "maindeskTickets") {
  $content = $content.Replace($profileState, $profileStateNew)
}

# 5) Add Contact Maindesk to generated workspace sections.
if ($content -notmatch '\["Contact Maindesk"') {
  $content = $content.Replace(
    '      ["Growth Map", "Relevant next opportunities based on your current intent and activity."],
    ];',
    '      ["Growth Map", "Relevant next opportunities based on your current intent and activity."],
      ["Contact Maindesk", "Raise tickets, request a call, access FAQs, legal information, and escalation support."],
    ];'
  )
}

# 6) Add ticket submit handler before demo listing submit.
$handlerAnchor = @'
  function handleDemoListingSubmit(event: FormEvent<HTMLFormElement>) {
'@

$maindeskHandler = @'
  function handleMaindeskTicketSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const formData = new FormData(event.currentTarget);

    const title = String(formData.get("title") || "Maindesk request").trim();
    const category = String(formData.get("category") || "General support").trim();
    const priority = String(formData.get("priority") || "Normal").trim();
    const body = String(formData.get("body") || "Support requested from Maindesk.").trim();

    setMaindeskTickets((current) => [
      {
        id: `ticket-${Date.now()}`,
        title,
        category,
        priority,
        status: "Open",
        body,
      },
      ...current,
    ]);

    event.currentTarget.reset();
  }

'@

if ($content.Contains($handlerAnchor) -and $content -notmatch "handleMaindeskTicketSubmit") {
  $content = $content.Replace($handlerAnchor, $maindeskHandler + $handlerAnchor)
}

# 7) Add full Maindesk regular page canvas before Sign In branch.
$pageCanvasAnchor = @'
    if (activeMode === "signIn") {
'@

$maindeskCanvas = @'
    if (activeMode === "maindesk") {
      const faqItems = [
        "How do I verify a listing?",
        "What details are required before a property goes live?",
        "How do consultant commissions work?",
        "How do I report a suspicious listing?",
        "What should I do if owner details are incomplete?",
      ];

      const legalItems = [
        "Listing policy",
        "Verification policy",
        "Consultant conduct",
        "Privacy and data handling",
        "Real estate legal awareness",
        "Safety and fraud prevention",
      ];

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
            <div className="flex flex-wrap items-start justify-between gap-4">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
                  Contact Maindesk
                </p>
                <h2 className="mt-2 text-3xl font-black">Central support for Navaxi work</h2>
                <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-white/60">
                  Consultants, owners, contractors, vendors, and staff can raise tickets,
                  request calls, access FAQs, check policy/legal information, and escalate issues.
                </p>
              </div>

              <div className="rounded-[1.2rem] bg-emerald-300 px-4 py-3 text-slate-950">
                <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-700">
                  Maindesk Status
                </p>
                <p className="mt-1 text-lg font-black">Available</p>
                <p className="text-xs font-bold text-slate-700">Requests: Normal load</p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-[1fr_22rem]">
            <form onSubmit={handleMaindeskTicketSubmit} className="grid gap-3 rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <div>
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Create ticket
                </p>
                <h3 className="mt-1 text-2xl font-black text-slate-950">Ask Maindesk for assistance</h3>
              </div>

              <input
                name="title"
                required
                placeholder="Ticket title"
                className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <div className="grid gap-2 md:grid-cols-2">
                <select name="category" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Listing issue</option>
                  <option>Verification help</option>
                  <option>Client/customer issue</option>
                  <option>Payment or commission question</option>
                  <option>Legal / policy clarification</option>
                  <option>Technical problem</option>
                  <option>Contractor / project support</option>
                  <option>Other</option>
                </select>

                <select name="priority" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200">
                  <option>Normal</option>
                  <option>Urgent</option>
                  <option>Critical</option>
                </select>
              </div>

              <textarea
                name="body"
                rows={4}
                placeholder="Explain the issue or assistance needed"
                className="resize-none rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200"
              />

              <button type="submit" className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white">
                Submit Ticket
              </button>
            </form>

            <div className="grid gap-3">
              <div className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
                  Request call
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Call Maindesk directly</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Use this when a consultant or team member needs quick guidance on a live issue.
                </p>
                <button type="button" className="mt-4 rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Request callback
                </button>
              </div>

              <div className="rounded-[1.7rem] bg-amber-50 p-5 ring-1 ring-amber-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
                  Escalation
                </p>
                <h3 className="mt-2 text-xl font-black text-slate-950">Escalate safety or trust issue</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
                  Suspicious listing, unsafe site visit, client dispute, fraud concern, or document mismatch.
                </p>
              </div>
            </div>
          </div>

          <div className="grid gap-4 lg:grid-cols-2">
            <section className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Consultant tickets
              </p>
              <div className="mt-4 grid gap-3">
                {maindeskTickets.map((ticket) => (
                  <div key={ticket.id} className="rounded-[1.25rem] bg-slate-50 p-4 ring-1 ring-slate-200">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <h4 className="text-base font-black text-slate-950">{ticket.title}</h4>
                      <span className="rounded-full bg-white px-3 py-1.5 text-[11px] font-black text-slate-700 ring-1 ring-slate-200">
                        {ticket.status}
                      </span>
                    </div>
                    <p className="mt-2 text-xs font-black uppercase tracking-[0.18em] text-slate-400">
                      {ticket.category} · {ticket.priority}
                    </p>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{ticket.body}</p>
                  </div>
                ))}
              </div>
            </section>

            <section className="grid gap-4">
              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  FAQ
                </p>
                <div className="mt-4 grid gap-2">
                  {faqItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
              </div>

              <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
                <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                  Legal / policy information
                </p>
                <div className="mt-4 grid gap-2">
                  {legalItems.map((item) => (
                    <div key={item} className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold text-slate-700 ring-1 ring-slate-200">
                      {item}
                    </div>
                  ))}
                </div>
                <p className="mt-3 text-xs font-semibold leading-5 text-slate-500">
                  General information only. Not legal advice.
                </p>
              </div>
            </section>
          </div>

          <div className="rounded-[1.7rem] bg-slate-100 p-5 ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-slate-500">
              Maindesk notes
            </p>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Future use: support hours, known technical issues, verification delays, policy updates,
              city-specific alerts, and internal admin announcements.
            </p>
          </div>
        </div>
      );
    }

'@

if (-not $content.Contains($pageCanvasAnchor)) {
  throw "Could not find Sign In page canvas anchor. Stop before patching."
}

if ($content -notmatch 'activeMode === "maindesk"') {
  $content = $content.Replace($pageCanvasAnchor, $maindeskCanvas + $pageCanvasAnchor)
}

# 8) Add Maindesk action inside Workspace chatbot screen.
$workspaceButtonAnchor = @'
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
'@

$workspaceButtonNew = @'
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
                onClick={() => setActiveMode("maindesk")}
                className="rounded-[1.25rem] bg-emerald-300 p-3 text-left text-slate-950 transition active:scale-[0.99]"
              >
                <h3 className="text-sm font-black">Contact Maindesk</h3>
                <p className="mt-1 text-xs font-bold leading-5 text-slate-700">
                  Raise tickets, request calls, check FAQs, legal info, and escalation support.
                </p>
              </button>
'@

if ($content.Contains($workspaceButtonAnchor) -and $content -notmatch "Contact Maindesk</h3>") {
  $content = $content.Replace($workspaceButtonAnchor, $workspaceButtonNew)
}

# 9) Add Maindesk chatbot assistant branch before Sign In assistant branch.
$utilityAnchor = @'
    if (activeMode === "signIn") {
'@

$maindeskUtility = @'
    if (activeMode === "maindesk") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Maindesk Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">Central support desk</h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              Quick support actions for consultants, owners, vendors, contractors, and staff.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
            <div className="grid gap-2">
              {[
                ["Create Ticket", "Use the page canvas ticket form to raise a support request."],
                ["Request Call", "Ask Maindesk to call back for urgent guidance."],
                ["Open FAQ", "Check common workflow and verification questions."],
                ["Legal Info", "Access policy and legal-awareness guidance."],
                ["Escalate Issue", "Flag safety, trust, fraud, dispute, or document mismatch issues."],
              ].map(([title, body]) => (
                <div key={title} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                  <h3 className="text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-white/55">{body}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      );
    }

'@

# Insert only in renderUtilityShellMode; this is intentionally broad but guarded.
if ($content.Contains($utilityAnchor) -and $content -notmatch "Maindesk Assistant") {
  $content = $content.Replace($utilityAnchor, $maindeskUtility + $utilityAnchor)
}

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

Write-Host "Maindesk module integrated into shellpage. Build green."