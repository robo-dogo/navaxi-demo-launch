$ErrorActionPreference = "Stop"

$root = "C:\Users\Nikhil\desktop\WebsiteBuild01\real-estate-app"
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$debugDir = Join-Path $root "debug-output"
if (!(Test-Path $debugDir)) {
  New-Item -ItemType Directory -Path $debugDir | Out-Null
}

$report = Join-Path $debugDir "demo-rescue-core-$stamp.txt"

function Log {
  param([string]$Text)
  $Text | Out-File $report -Append
}

function Ensure-Dir {
  param([string]$Path)
  if (!(Test-Path $Path)) {
    New-Item -ItemType Directory -Path $Path | Out-Null
  }
}

function Backup-File {
  param([string]$Path)
  if (Test-Path $Path) {
    Copy-Item $Path "$Path.bak-demo-rescue-core-$stamp" -Force
    Log "BACKUP: $Path.bak-demo-rescue-core-$stamp"
  }
}

"DEMO RESCUE CORE PATCH" | Out-File $report
Log "Started: $(Get-Date)"
Log "Root: $root"
Log ""

# -------------------------------------------------------------------
# 1. Central demo mode flags.
# -------------------------------------------------------------------

$dataDir = Join-Path $root "data"
Ensure-Dir $dataDir

$demoModePath = Join-Path $dataDir "demoMode.ts"
Backup-File $demoModePath

$demoModeCode = @'
export const demoMode = {
  demoWebsiteMode: true,
  chatbotEnabled: false,
  fullscreenEnabled: false,
  promptMode: "search",
  orbOpensChatbot: false,
} as const;
'@

Set-Content -Path $demoModePath -Value $demoModeCode -Encoding UTF8
Log "CREATED/UPDATED: data\demoMode.ts"

# -------------------------------------------------------------------
# 2. Patch app/page.tsx regular homepage chatbot opening.
# Do not remove chat code. Just stop opening it.
# -------------------------------------------------------------------

$appPage = Join-Path $root "app\page.tsx"
if (Test-Path $appPage) {
  Backup-File $appPage
  $content = Get-Content -Raw -Path $appPage

  $content = $content.Replace("setIsChatOpen(true);", "setIsChatOpen(false);")
  $content = $content.Replace("onFocus={() => setIsChatOpen(true)}", "onFocus={() => setIsChatOpen(false)}")

  $content = [regex]::Replace(
    $content,
    'function\s+toggleChatOpen\(\)\s*\{\s*setIsChatOpen\(\(current\)\s*=>\s*!current\);\s*\}',
    "function toggleChatOpen() {`r`n    setIsChatOpen(false);`r`n  }"
  )

  Set-Content -Path $appPage -Value $content -Encoding UTF8
  Log "PATCHED: app\page.tsx chatbot opening disabled"
} else {
  Log "SKIPPED: app\page.tsx not found"
}

# -------------------------------------------------------------------
# 3. Patch PublicAIShell: keep code, disable opening, route listing intent.
# -------------------------------------------------------------------

$publicShell = Join-Path $root "components\PublicAIShell.tsx"
if (Test-Path $publicShell) {
  Backup-File $publicShell
  $content = Get-Content -Raw -Path $publicShell

  if ($content -notmatch '@/data/demoMode') {
    if ($content.Contains('import { useRouter } from "next/navigation";')) {
      $content = $content.Replace(
        'import { useRouter } from "next/navigation";',
        "import { useRouter } from `"next/navigation`";`r`nimport { demoMode } from `"@/data/demoMode`";"
      )
    } else {
      $content = $content.Replace(
        '"use client";',
        "`"use client`";`r`n`r`nimport { demoMode } from `"@/data/demoMode`";"
      )
    }
  }

  $content = $content.Replace("setIsOpen(true);", "if (demoMode.chatbotEnabled) setIsOpen(true);")
  $content = $content.Replace("if (demoMode.chatbotEnabled) if (demoMode.chatbotEnabled) setIsOpen(true);", "if (demoMode.chatbotEnabled) setIsOpen(true);")

  $oldSubmitBlock = @'
    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else if (hasListingJourney) {
      if (demoMode.chatbotEnabled) setIsOpen(true);
      setActiveShellPanel("listing");
    } else {
      setIsOpen(false);
    }
'@

  $newSubmitBlock = @'
    if (isListingIntent(cleanQuery)) {
      router.push(`/demo-listing?prompt=${encodeURIComponent(cleanQuery)}`);
      setIsOpen(false);
      return;
    }

    router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    setIsOpen(false);
'@

  if ($content.Contains($oldSubmitBlock)) {
    $content = $content.Replace($oldSubmitBlock, $newSubmitBlock)
    Log "PATCHED: PublicAIShell prompt submit routes listing intent to /demo-listing"
  } else {
    Log "NOTE: PublicAIShell exact submit block not matched; chatbot openings still gated"
  }

  Set-Content -Path $publicShell -Value $content -Encoding UTF8
  Log "PATCHED: components\PublicAIShell.tsx"
} else {
  Log "SKIPPED: components\PublicAIShell.tsx not found"
}

# -------------------------------------------------------------------
# 4. Patch ListingLockedShell: promptbar stays, panel does not open.
# -------------------------------------------------------------------

$listingShell = Join-Path $root "components\ListingLockedShell.tsx"
if (Test-Path $listingShell) {
  Backup-File $listingShell
  $content = Get-Content -Raw -Path $listingShell

  $content = $content.Replace("setIsOpen(true);", "setIsOpen(false);")
  $content = $content.Replace("onFocus={() => setIsOpen(true)}", "onFocus={() => setIsOpen(false)}")

  Set-Content -Path $listingShell -Value $content -Encoding UTF8
  Log "PATCHED: components\ListingLockedShell.tsx"
} else {
  Log "SKIPPED: components\ListingLockedShell.tsx not found"
}

# -------------------------------------------------------------------
# 5. Patch PromptSearchBar: listing intent should go to demo listing,
# not admin. Search intent remains search.
# -------------------------------------------------------------------

$promptSearch = Join-Path $root "components\PromptSearchBar.tsx"
if (Test-Path $promptSearch) {
  Backup-File $promptSearch
  $content = Get-Content -Raw -Path $promptSearch

  $content = $content.Replace(
    'router.push(`/admin?prompt=${encodeURIComponent(cleanPrompt)}`);',
    'router.push(`/demo-listing?prompt=${encodeURIComponent(cleanPrompt)}`);'
  )

  $content = $content.Replace(
    'placeholder="Example: family looking for 2BHK in Panaji"',
    'placeholder="Search: 2BHK in Sakchi, rent under 20000, land in Mango..."'
  )

  Set-Content -Path $promptSearch -Value $content -Encoding UTF8
  Log "PATCHED: components\PromptSearchBar.tsx"
} else {
  Log "SKIPPED: components\PromptSearchBar.tsx not found"
}

# -------------------------------------------------------------------
# 6. Hide fullscreen/shellpage links from demo readiness page.
# Do not delete routes.
# -------------------------------------------------------------------

$readinessPage = Join-Path $root "app\demo-readiness\page.tsx"
if (Test-Path $readinessPage) {
  Backup-File $readinessPage
  $content = Get-Content -Raw -Path $readinessPage

  $content = [regex]::Replace(
    $content,
    '\s*\{\s*href:\s*"/demo-fullscreen",\s*label:\s*"Fullscreen Workspace",\s*helper:\s*"Presentation mode"\s*\},',
    ''
  )

  $content = [regex]::Replace(
    $content,
    '\s*\{\s*href:\s*"/shellpage",\s*label:\s*"Shellpage",\s*helper:\s*"Main chatbot/workspace"\s*\},',
    ''
  )

  $content = $content.Replace(
    'note: "/demo-fullscreen gives a presentation-style chatbot/workspace view.",',
    'note: "Hidden for first demo. Regular website mode is the public presentation path.",'
  )

  Set-Content -Path $readinessPage -Value $content -Encoding UTF8
  Log "PATCHED: app\demo-readiness\page.tsx fullscreen/shellpage demo links hidden"
} else {
  Log "SKIPPED: app\demo-readiness\page.tsx not found"
}

# -------------------------------------------------------------------
# 7. Create missing /build-project presentation page.
# -------------------------------------------------------------------

$buildProjectDir = Join-Path $root "app\build-project"
Ensure-Dir $buildProjectDir
$buildProjectPage = Join-Path $buildProjectDir "page.tsx"
Backup-File $buildProjectPage

$buildProjectCode = @'
import Link from "next/link";

const projectCards = [
  {
    title: "Property development support",
    body: "Collect project requirements, location details, land context, consultant notes, and early feasibility information in one clean workspace.",
  },
  {
    title: "Consultant-assisted intake",
    body: "A consultant can help owners, developers, or land holders document the opportunity before deeper verification begins.",
  },
  {
    title: "Future construction services",
    body: "The platform can later connect architects, contractors, vendors, services, and project documentation modules.",
  },
  {
    title: "Demo purpose",
    body: "For this demo, this page is a presentation layer. The full Build Project journey can be expanded after feedback.",
  },
];

export default function BuildProjectPage() {
  return (
    <main className="min-h-screen bg-white px-3 py-4 text-slate-950 sm:px-4 md:px-6">
      <section className="mx-auto max-w-6xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-600">
            Navaxi Build Project
          </p>
          <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
            Build and project support for real-estate teams.
          </h1>
          <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 md:text-base">
            This page explains the next business expansion: helping property owners,
            consultants, land holders, and developers collect project information in
            one structured place before verification and execution.
          </p>

          <div className="mt-4 flex flex-wrap gap-2">
            <Link
              href="/demo-listing"
              className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white"
            >
              Create Listing
            </Link>
            <Link
              href="/demo-accounts"
              className="rounded-xl bg-emerald-300 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-950"
            >
              Consultant Workspace
            </Link>
            <Link
              href="/"
              className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700"
            >
              Browse Listings
            </Link>
          </div>
        </div>

        <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {projectCards.map((card) => (
            <article
              key={card.title}
              className="rounded-[1.15rem] border border-slate-200 bg-white p-3 shadow-sm"
            >
              <div className="mb-2 grid h-8 w-8 place-items-center rounded-xl bg-amber-100 text-sm font-black text-amber-700">
                BP
              </div>
              <h2 className="text-sm font-black leading-5">{card.title}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">
                {card.body}
              </p>
            </article>
          ))}
        </div>

        <details className="mt-4 rounded-[1.25rem] border border-slate-200 bg-slate-50 p-4">
          <summary className="cursor-pointer text-sm font-black">
            What this becomes after the demo
          </summary>
          <p className="mt-3 text-sm font-semibold leading-6 text-slate-600">
            After feedback, this can become a proper project intake journey for land,
            construction, renovation, development, vendor coordination, and consultant-led
            project documentation.
          </p>
        </details>
      </section>
    </main>
  );
}
'@

Set-Content -Path $buildProjectPage -Value $buildProjectCode -Encoding UTF8
Log "CREATED/UPDATED: app\build-project\page.tsx"

# -------------------------------------------------------------------
# 8. Create missing /support placeholder page.
# -------------------------------------------------------------------

$supportDir = Join-Path $root "app\support"
Ensure-Dir $supportDir
$supportPage = Join-Path $supportDir "page.tsx"
Backup-File $supportPage

$supportCode = @'
import Link from "next/link";

export default function SupportPage() {
  return (
    <main className="min-h-screen bg-white px-3 py-4 text-slate-950 sm:px-4 md:px-6">
      <section className="mx-auto max-w-5xl rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
        <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
          Support
        </p>
        <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
          Need help with a listing or workspace?
        </h1>
        <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 md:text-base">
          For the first demo, support is handled directly by the Navaxi team.
          This page prevents dead links and gives users a clear place to return
          if they need help.
        </p>

        <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {[
            ["Listing help", "Use this if a property is incomplete or needs correction."],
            ["Account help", "Use this if a consultant workspace is not opening."],
            ["Data help", "Use this if a saved listing is not visible."],
            ["Demo feedback", "Use this to report confusing or missing UI."],
          ].map(([title, body]) => (
            <article key={title} className="rounded-[1.15rem] border border-slate-200 bg-slate-50 p-3">
              <h2 className="text-sm font-black">{title}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">{body}</p>
            </article>
          ))}
        </div>

        <div className="mt-5 flex flex-wrap gap-2">
          <Link href="/demo-listing" className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white">
            Create Listing
          </Link>
          <Link href="/demo-accounts" className="rounded-xl bg-emerald-300 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-950">
            Open Workspace
          </Link>
          <Link href="/" className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700">
            Back Home
          </Link>
        </div>
      </section>
    </main>
  );
}
'@

Set-Content -Path $supportPage -Value $supportCode -Encoding UTF8
Log "CREATED/UPDATED: app\support\page.tsx"

# -------------------------------------------------------------------
# 9. Create missing /create-account calm entry page.
# -------------------------------------------------------------------

$createAccountDir = Join-Path $root "app\create-account"
Ensure-Dir $createAccountDir
$createAccountPage = Join-Path $createAccountDir "page.tsx"
Backup-File $createAccountPage

$createAccountCode = @'
import Link from "next/link";

const accountPaths = [
  {
    title: "Property Consultant",
    body: "Create a workspace to add, review, and manage property listings.",
    href: "/demo-accounts?role=consultant",
  },
  {
    title: "Property Owner",
    body: "Start a listing and keep property information organized for review.",
    href: "/demo-listing",
  },
  {
    title: "Business Admin",
    body: "Open the demo admin control room for listing and data review.",
    href: "/demo-admin",
  },
  {
    title: "Browse First",
    body: "View existing listings before creating a workspace.",
    href: "/",
  },
];

export default function CreateAccountPage() {
  return (
    <main className="min-h-screen bg-white px-3 py-4 text-slate-950 sm:px-4 md:px-6">
      <section className="mx-auto max-w-6xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
            Create Account
          </p>
          <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
            Choose how you want to use Navaxi.
          </h1>
          <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 md:text-base">
            For this demo, account creation opens a simple workspace path.
            Full login, verification, and permissions will be expanded after feedback.
          </p>
        </div>

        <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {accountPaths.map((path) => (
            <Link
              key={path.title}
              href={path.href}
              className="rounded-[1.15rem] border border-slate-200 bg-white p-3 shadow-sm transition active:scale-[0.99]"
            >
              <div className="mb-2 grid h-8 w-8 place-items-center rounded-xl bg-emerald-100 text-xs font-black text-emerald-700">
                GO
              </div>
              <h2 className="text-sm font-black leading-5">{path.title}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">
                {path.body}
              </p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}
'@

Set-Content -Path $createAccountPage -Value $createAccountCode -Encoding UTF8
Log "CREATED/UPDATED: app\create-account\page.tsx"

Log ""
Log "SUMMARY"
Log "Demo mode flags created."
Log "Regular chatbot opening disabled in app/page, PublicAIShell, ListingLockedShell."
Log "Prompt listing intent routes to demo-listing."
Log "Missing routes created: /build-project, /support, /create-account."
Log "Fullscreen/shellpage links hidden from demo-readiness."
Log "Shellpage geometry and navbar geometry were not patched."

Write-Host ""
Write-Host "Demo rescue core patch complete."
Write-Host "Report saved to:"
Write-Host $report
Write-Host ""
Write-Host "Next: run npm run dev and test the checklist."