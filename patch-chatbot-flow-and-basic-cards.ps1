$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\page.before-chatbot-flow-and-basic-cards-$timestamp.tsx" -Force
}

$content = Get-Content $file -Raw

# 1. Replace TinyLeverSwitch with a mobile-reliable pointer version.
$newTinyLeverSwitch = @'
function TinyLeverSwitch({
  isOn,
  onClick,
}: {
  isOn: boolean;
  onClick: () => void;
}) {
  function handleToggle(event: React.PointerEvent<HTMLButtonElement>) {
    event.preventDefault();
    event.stopPropagation();
    onClick();
  }

  function handleKeyToggle(event: React.KeyboardEvent<HTMLButtonElement>) {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      onClick();
    }
  }

  return (
    <button
      type="button"
      onPointerUp={handleToggle}
      onKeyDown={handleKeyToggle}
      className="group relative grid h-12 w-10 shrink-0 touch-manipulation place-items-center rounded-2xl border border-slate-300 bg-slate-100 shadow-inner transition active:scale-95"
      aria-label={isOn ? "Hide chat" : "Show chat"}
      title={isOn ? "Hide chat" : "Show chat"}
    >
      <span className="pointer-events-none absolute top-1 text-[10px] leading-none text-slate-500 transition group-hover:rotate-45">
        {"\u2699"}
      </span>

      <span className="pointer-events-none relative mt-3 h-7 w-3 rounded-full bg-slate-300">
        <span
          className={`absolute left-1/2 h-3 w-3 -translate-x-1/2 rounded-full shadow transition-all duration-300 ${
            isOn
              ? "top-0 bg-emerald-500 shadow-emerald-500/40"
              : "top-4 bg-red-500 shadow-red-500/40"
          }`}
        />
      </span>
    </button>
  );
}
'@

$content = [regex]::Replace(
  $content,
  'function TinyLeverSwitch\(\{[\s\S]*?\n\}\r?\n\r?\nfunction SakaFrame',
  $newTinyLeverSwitch + "`r`n`r`nfunction SakaFrame"
)

# 2. Replace BasicPropertyCard with a richer professional desktop layout.
$newBasicPropertyCard = @'
function BasicPropertyCard({ property }: { property: Property }) {
  const quickFacts = [
    property.purpose ? displayText(property.purpose) : "",
    property.bedrooms ? `${displayText(property.bedrooms)} Beds` : "",
    property.bathrooms ? `${displayText(property.bathrooms)} Baths` : "",
    property.area ? displayText(property.area) : "",
    property.status ? displayText(property.status) : "",
  ].filter(Boolean);

  const businessFacts = [
    property.furnishingStatus ? `Furnishing: ${displayText(property.furnishingStatus)}` : "",
    property.availableFrom ? `Available: ${displayText(property.availableFrom)}` : "",
    property.parking ? `Parking: ${displayText(property.parking)}` : "",
    property.balcony ? `Balcony: ${displayText(property.balcony)}` : "",
    property.terraceArea ? `Terrace: ${displayText(property.terraceArea)}` : "",
    property.gardenArea ? `Garden: ${displayText(property.gardenArea)}` : "",
  ].filter(Boolean);

  return (
    <Link
      href={`/property/${property.id}`}
      className="grid overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm transition hover:shadow-lg dark:border-white/10 dark:bg-white/5 md:grid-cols-[22rem_1fr] lg:grid-cols-[26rem_1fr]"
    >
      <div className="h-56 bg-slate-100 md:h-64 lg:h-72">
        <img
          src={normalizeImageSrc(property.image)}
          alt={displayText(property.title) || "Property image"}
          className="h-full w-full object-cover"
        />
      </div>

      <div className="flex min-w-0 flex-col justify-between gap-5 p-5 md:p-6">
        <div>
          <div className="flex flex-col gap-3 md:flex-row md:items-start md:justify-between">
            <div className="min-w-0">
              <p className="text-xs font-black uppercase tracking-[0.18em] text-slate-500 dark:text-slate-400">
                {displayText(property.type) || "Property"}
              </p>

              <h3 className="mt-1 text-2xl font-black leading-tight text-slate-950 dark:text-white">
                {displayText(property.title) || "Untitled Property"}
              </h3>

              <p className="mt-2 text-sm font-semibold text-slate-600 dark:text-slate-300">
                {[property.location, property.city].map(displayText).filter(Boolean).join(", ") ||
                  "Location not added"}
              </p>
            </div>

            <p className="w-fit shrink-0 rounded-full bg-slate-950 px-4 py-2 text-sm font-black text-white dark:bg-white dark:text-slate-950">
              {displayText(property.price) || "Ask"}
            </p>
          </div>

          <p className="mt-4 line-clamp-2 text-sm leading-6 text-slate-600 dark:text-slate-400">
            {displayText(property.description) || "Property details available on request."}
          </p>
        </div>

        <div className="grid gap-3">
          <div className="flex flex-wrap gap-2">
            {quickFacts.map((fact) => (
              <span
                key={fact}
                className="rounded-full bg-slate-100 px-3 py-1.5 text-xs font-black text-slate-700 dark:bg-white/10 dark:text-slate-200"
              >
                {fact}
              </span>
            ))}
          </div>

          {businessFacts.length > 0 && (
            <div className="grid gap-2 border-t border-slate-100 pt-3 text-xs font-semibold text-slate-600 dark:border-white/10 dark:text-slate-300 md:grid-cols-2">
              {businessFacts.slice(0, 6).map((fact) => (
                <span key={fact}>{fact}</span>
              ))}
            </div>
          )}

          <div className="flex justify-end">
            <span className="text-sm font-black text-slate-950 dark:text-white">
              View details {"\u2192"}
            </span>
          </div>
        </div>
      </div>
    </Link>
  );
}
'@

$content = [regex]::Replace(
  $content,
  'function BasicPropertyCard\(\{ property \}: \{ property: Property \}\) \{[\s\S]*?\n\}\r?\n\r?\nexport default function HomePage',
  $newBasicPropertyCard + "`r`n`r`nexport default function HomePage"
)

# 3. Make open chatbot normal page-flow, minimized prompt fixed under navbar.
$oldBotSection = @'
      <section className="fixed inset-x-0 top-[4.65rem] z-40 mx-auto w-full px-3 md:top-24 md:px-6">
'@

$newBotSection = @'
      <section
        className={`mx-auto w-full px-3 md:px-6 ${
          isChatOpen
            ? "relative z-10"
            : "fixed inset-x-0 top-[4.65rem] z-40 md:top-24"
        }`}
      >
'@

$content = $content.Replace($oldBotSection, $newBotSection)

# 4. Replace spacer: open bot no longer needs a viewport-height spacer because it occupies real layout space.
$oldSpacer = @'
      <div
        aria-hidden="true"
        className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-32 md:h-36"}
      />
'@

$newSpacer = @'
      <div
        aria-hidden="true"
        className={isChatOpen ? "h-4 md:h-6" : "h-32 md:h-36"}
      />
'@

$content = $content.Replace($oldSpacer, $newSpacer)

# 5. Convert listing toggle labels into compact icon labels.
$content = $content.Replace(
  @'
            >
              Tiles
            </button>
'@,
  @'
            >
              <span className="inline-flex items-center gap-1">
                <span>{"\u25A6"}</span>
                <span>Tiles</span>
              </span>
            </button>
'@
)

$content = $content.Replace(
  @'
            >
              Basic
            </button>
'@,
  @'
            >
              <span className="inline-flex items-center gap-1">
                <span>{"\u2630"}</span>
                <span>Basic</span>
              </span>
            </button>
'@
)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Chatbot flow + basic card patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir