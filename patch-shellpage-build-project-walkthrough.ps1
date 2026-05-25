$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-build-project-walkthrough-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-build-project-walkthrough-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add Build Project shell mode.
$content = $content.Replace(
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace" | "maindesk";',
  'type ShellMode = "browse" | "listing" | "buildProject" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace" | "maindesk";'
)

# 2) Add Build Project to the mode selector, right after Post.
if ($content -notmatch 'id: "buildProject"') {
  $content = $content.Replace(
    '  { id: "listing", label: "Post", short: "P" },',
    '  { id: "listing", label: "Post", short: "P" },
  { id: "buildProject", label: "Build", short: "B+" },'
  )
}

# 3) Add Build Project to the version config.
if ($content -notmatch 'buildProject:\s*\{') {
  $content = $content.Replace(
    '  listing: {
    label: "Post Listing",
    pageTitle: "Regular listing form",
    aiTitle: "AI Listing",
    versionMode: "both",
  },',
    '  listing: {
    label: "Post Listing",
    pageTitle: "Regular listing form",
    aiTitle: "AI Listing",
    versionMode: "both",
  },
  buildProject: {
    label: "Build Project",
    pageTitle: "Build a Project walkthrough",
    aiTitle: "Build Project assistant",
    versionMode: "both",
  },'
  )
}

# 4) Add Build Project regular canvas branch.
$pageCanvasAnchor = @'
    if ((activeMode === "detail" || activeMode === "regularDetail") && selectedProperty) {
'@

$buildProjectCanvas = @'
    if (activeMode === "buildProject") {
      const projectTypes = [
        "New house construction",
        "Renovation",
        "Bathroom / kitchen work",
        "Electrical / plumbing",
        "Interior work",
        "Commercial setup",
      ];

      const contractorCategories = [
        ["Civil Contractor", "Foundation, structure, brickwork, plaster, site execution."],
        ["Plumber", "Pipes, bathroom fittings, water flow, leakage and repair work."],
        ["Electrician", "Wiring, lighting, safety checks, panels, and load planning."],
        ["Interior / Carpenter", "Furniture, storage, finishing, design execution."],
        ["Painter / Finishing", "Paint, polish, surface finish, final visual quality."],
        ["Consultant / Supervisor", "Site coordination, verification, updates, and Maindesk connection."],
      ];

      const journeySteps = [
        ["1", "Project Request", "Customer explains what they want built, repaired, or renovated."],
        ["2", "Scope Builder", "Navaxi converts rough input into project categories and missing information."],
        ["3", "Contractor Capacity", "Contractors list skills, team size, area, availability, and ability to scale."],
        ["4", "Team Assembly", "System prepares a possible execution team based on budget, location, capacity, and trust."],
        ["5", "Human Verification", "Site visit, measurements, photos, and final estimate before serious commitment."],
        ["6", "Project Workspace", "Messages, tickets, status, tasks, timeline, and Maindesk support live in one place."],
      ];

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.7rem] bg-slate-950 p-5 text-white shadow-xl">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Navaxi Build Project
            </p>
            <h2 className="mt-2 text-3xl font-black">Assemble a project team from the ground up</h2>
            <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-white/60">
              A customer asks for construction, renovation, repair, or setup work. Contractors and consultants
              list capacity, skills, availability, and service areas. Navaxi helps organize the right execution team.
            </p>
          </div>

          <section className="grid gap-3 md:grid-cols-2 lg:grid-cols-3">
            {projectTypes.map((type) => (
              <div key={type} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Project type
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{type}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Can start as a rough request and become a structured project plan.
                </p>
              </div>
            ))}
          </section>

          <section className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Journey walkthrough
            </p>
            <div className="mt-4 grid gap-3">
              {journeySteps.map(([num, title, body]) => (
                <div key={title} className="grid gap-3 rounded-[1.3rem] bg-slate-50 p-4 ring-1 ring-slate-200 md:grid-cols-[3rem_1fr]">
                  <div className="grid h-11 w-11 place-items-center rounded-2xl bg-slate-950 text-sm font-black text-white">
                    {num}
                  </div>
                  <div>
                    <h3 className="text-base font-black text-slate-950">{title}</h3>
                    <p className="mt-1 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                </div>
              ))}
            </div>
          </section>

          <section className="grid gap-4 lg:grid-cols-[1fr_22rem]">
            <div className="rounded-[1.7rem] bg-white p-5 shadow-sm ring-1 ring-slate-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Contractor network
              </p>
              <div className="mt-4 grid gap-3 md:grid-cols-2">
                {contractorCategories.map(([title, body]) => (
                  <div key={title} className="rounded-[1.3rem] bg-slate-50 p-4 ring-1 ring-slate-200">
                    <h3 className="text-base font-black text-slate-950">{title}</h3>
                    <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
                  </div>
                ))}
              </div>
            </div>

            <aside className="rounded-[1.7rem] bg-emerald-50 p-5 ring-1 ring-emerald-200">
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-700">
                India-first alternate methods
              </p>
              <h3 className="mt-2 text-xl font-black text-slate-950">Do not force perfect forms</h3>
              <ul className="mt-3 grid gap-2 text-sm font-semibold leading-6 text-slate-600">
                <li>• User can say “I am not sure.”</li>
                <li>• WhatsApp/photos/call-assisted entry later.</li>
                <li>• Consultant site visit can complete missing information.</li>
                <li>• Contractor capacity can be flexible and expandable.</li>
                <li>• Maindesk can assist when scope or trust is unclear.</li>
              </ul>
            </aside>
          </section>

          <section className="rounded-[1.7rem] bg-amber-50 p-5 ring-1 ring-amber-200">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
              Demo boundary
            </p>
            <h3 className="mt-2 text-xl font-black text-slate-950">Skeleton only for now</h3>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
              Build Project needs real contractor input before becoming product-ready. For the demo, this page shows
              the journey, roles, and team-assembly concept without pretending the engine is complete.
            </p>
          </section>
        </div>
      );
    }

'@

if (-not $content.Contains($pageCanvasAnchor)) {
  throw "Could not find detail page canvas anchor. Stop before patching."
}

if ($content -notmatch 'activeMode === "buildProject"') {
  $content = $content.Replace($pageCanvasAnchor, $buildProjectCanvas + $pageCanvasAnchor)
}

# 5) Add a Build Project assistant branch to the chatbot screen utility renderer.
$utilityAnchor = @'
    if (activeMode === "maindesk") {
'@

$buildProjectUtility = @'
    if (activeMode === "buildProject") {
      return (
        <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
          <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Build Project Assistant
            </p>
            <h2 className="mt-1 text-lg font-black text-white">Project team assembly skeleton</h2>
            <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
              Demo walkthrough only: customer request, contractor capacity, team assembly, verification, and workspace.
            </p>
          </div>

          <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
            <div className="grid gap-2">
              {[
                ["Customer Request", "What do you want to build, renovate, repair, or set up?"],
                ["Scope Categories", "Civil, plumbing, electrical, interior, finishing, supervision."],
                ["Contractor Capacity", "Skill, team size, area, availability, workload, ability to scale."],
                ["Team Assembly", "Budget-friendly, balanced, premium, or fast execution options."],
                ["Human Verification", "Site visit and measurements before serious estimates."],
                ["Maindesk Support", "Tickets, calls, escalation, and policy guidance for active projects."],
              ].map(([title, body]) => (
                <div key={title} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                  <h3 className="text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-white/55">{body}</p>
                </div>
              ))}

              <button
                type="button"
                onClick={() => {
                  setSelectedIntents((current) =>
                    current.includes("getDone") ? current : [...current, "getDone"]
                  );
                  setActiveMode("workspace");
                }}
                className="rounded-[1.25rem] bg-emerald-300 p-3 text-left text-slate-950 transition active:scale-[0.99]"
              >
                <h3 className="text-sm font-black">Add Project Workspace</h3>
                <p className="mt-1 text-xs font-bold leading-5 text-slate-700">
                  Adds Get Work Done / Project Requests to the current workspace.
                </p>
              </button>
            </div>
          </div>
        </div>
      );
    }

'@

if (-not $content.Contains($utilityAnchor)) {
  throw "Could not find utility renderer anchor. Stop before patching."
}

if ($content -notmatch "Build Project Assistant") {
  $content = $content.Replace($utilityAnchor, $buildProjectUtility + $utilityAnchor)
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

Write-Host "Build Project walkthrough integrated into shellpage. Build green."