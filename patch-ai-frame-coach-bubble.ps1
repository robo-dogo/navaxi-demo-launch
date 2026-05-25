$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $file) {
  Copy-Item $file "$backupDir\page.before-ai-frame-coach-bubble-$timestamp.tsx" -Force
}

$content = Get-Content $file -Raw

$oldSuggestionConst = @'
const suggestionChips = [
  "2BHK in Panaji",
  "PG with Wi-Fi",
  "B&B near beach",
  "office space in Vasco",
  "land in Mapusa",
  "list my property",
];
'@

$newCoachConst = @'
const promptCoachTips = [
  "Try: 3BHK in Indiranagar that is kid and pet friendly, within 5 km of a school.",
  "Try: A safe PG for girls with Wi-Fi near Loyola College.",
  "Try: A quiet 2BHK with parking near the market under ₹30k.",
];
'@

$content = $content.Replace($oldSuggestionConst, $newCoachConst)

$oldState = @'
  const [activeMode, setActiveMode] = useState<SearchMode>("AI Search");
  const [saveGuestChat, setSaveGuestChat] = useState(false);
'@

$newState = @'
  const [activeMode, setActiveMode] = useState<SearchMode>("AI Search");
  const [saveGuestChat, setSaveGuestChat] = useState(false);
  const [coachTipIndex, setCoachTipIndex] = useState(0);
'@

$content = $content.Replace($oldState, $newState)

$afterSavedPropertiesEffect = @'
  useEffect(() => {
    try {
      const raw = localStorage.getItem(SAVED_PROPERTIES_KEY);
      const parsed = raw ? JSON.parse(raw) : [];

      if (Array.isArray(parsed)) {
        setSavedProperties(parsed);
      }
    } catch {
      setSavedProperties([]);
    }
  }, []);
'@

$withCoachEffect = @'
  useEffect(() => {
    try {
      const raw = localStorage.getItem(SAVED_PROPERTIES_KEY);
      const parsed = raw ? JSON.parse(raw) : [];

      if (Array.isArray(parsed)) {
        setSavedProperties(parsed);
      }
    } catch {
      setSavedProperties([]);
    }
  }, []);

  useEffect(() => {
    const interval = window.setInterval(() => {
      setCoachTipIndex((current) => (current + 1) % promptCoachTips.length);
    }, 6500);

    return () => window.clearInterval(interval);
  }, []);
'@

$content = $content.Replace($afterSavedPropertiesEffect, $withCoachEffect)

$handleChipFunction = @'
  function handleChipClick(chip: string) {
    setQuery(chip);
  }

'@

$content = $content.Replace($handleChipFunction, "")

$handleModeFunction = @'
  function handleModeChange(mode: SearchMode) {
    setActiveMode(mode);

    if (activeThread) {
      updateActiveThread({
        mode,
      });
    }
  }

'@

$content = $content.Replace($handleModeFunction, "")

$modeButtonsBlock = @'
              <div className="flex w-full max-w-full gap-2 overflow-x-auto pb-2">
                {searchModes.map((mode) => (
                  <button
                    key={mode}
                    type="button"
                    onClick={() => handleModeChange(mode)}
                    className={`shrink-0 rounded-full px-3 py-2 text-xs font-black transition ${
                      activeMode === mode
                        ? "bg-white text-slate-950"
                        : "bg-white/10 text-white hover:bg-white/20"
                    }`}
                  >
                    {mode}
                  </button>
                ))}
              </div>

'@

$content = $content.Replace($modeButtonsBlock, "")

$formStart = @'
            <form
              onSubmit={handleSearch}
'@

$coachBubbleAndFormStart = @'
            {activeThread?.messages.length === 0 && (
              <div className="px-3 pb-2">
                <div className="relative w-fit max-w-[92%] rounded-3xl border-2 border-white bg-white px-4 py-3 text-xs font-black leading-5 text-slate-950 shadow-xl">
                  {promptCoachTips[coachTipIndex]}
                  <span className="absolute -bottom-2 left-8 h-4 w-4 rotate-45 border-b-2 border-r-2 border-white bg-white" />
                </div>
              </div>
            )}

            <form
              onSubmit={handleSearch}
'@

$content = $content.Replace($formStart, $coachBubbleAndFormStart)

$suggestionRow = @'
              <div className="mt-2 flex max-w-full items-center gap-2 overflow-x-auto pb-1">
                {suggestionChips.map((chip) => (
                  <button
                    key={chip}
                    type="button"
                    onClick={() => handleChipClick(chip)}
                    className="shrink-0 rounded-full bg-white/10 px-3 py-2 text-xs font-semibold text-white ring-1 ring-white/10 transition hover:bg-white/20"
                  >
                    {chip}
                  </button>
                ))}

                {activeThread?.messages.length > 0 && (
                  <button
                    type="button"
                    onClick={clearCurrentThread}
                    className="shrink-0 rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white ring-1 ring-white/10 transition hover:bg-white/20"
                  >
                    Clear
                  </button>
                )}
              </div>
'@

$cleanFooter = @'
              {activeThread?.messages.length > 0 && (
                <div className="mt-2 flex justify-end">
                  <button
                    type="button"
                    onClick={clearCurrentThread}
                    className="rounded-full bg-white/10 px-3 py-2 text-xs font-black text-white ring-1 ring-white/10 transition hover:bg-white/20"
                  >
                    Clear
                  </button>
                </div>
              )}
'@

$content = $content.Replace($suggestionRow, $cleanFooter)

Set-Content -Path $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "AI frame coach bubble patch complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir