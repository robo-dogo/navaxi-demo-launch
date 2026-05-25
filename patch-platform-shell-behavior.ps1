$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$pageFile = "$project\app\page.tsx"
$navbarFile = "$project\components\Navbar.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $pageFile) {
  Copy-Item $pageFile "$backupDir\page.before-platform-shell-$timestamp.tsx" -Force
}

if (Test-Path $navbarFile) {
  Copy-Item $navbarFile "$backupDir\Navbar.before-platform-shell-$timestamp.tsx" -Force
}

$page = Get-Content $pageFile -Raw
$navbar = Get-Content $navbarFile -Raw

# ------------------------------------------------------------
# 1. Make the tiny lever simple + reliable: normal onClick.
# ------------------------------------------------------------

$newTinyLeverSwitch = @'
function TinyLeverSwitch({
  isOn,
  onClick,
}: {
  isOn: boolean;
  onClick: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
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

$page = [regex]::Replace(
  $page,
  'function TinyLeverSwitch\(\{[\s\S]*?\n\}\r?\n\r?\nfunction SakaFrame',
  $newTinyLeverSwitch + "`r`n`r`nfunction SakaFrame"
)

# ------------------------------------------------------------
# 2. Lock body/page scroll only when full chatbot is open.
#    This prevents the train/content from moving under the full bot.
# ------------------------------------------------------------

$anchorEffect = @'
  useEffect(() => {
    if (!hasLoadedChatMemory) return;

    window.sessionStorage.setItem(GUEST_AI_THREADS_KEY, JSON.stringify(threads));
  }, [hasLoadedChatMemory, threads]);
'@

$newEffectBlock = @'
  useEffect(() => {
    if (!hasLoadedChatMemory) return;

    window.sessionStorage.setItem(GUEST_AI_THREADS_KEY, JSON.stringify(threads));
  }, [hasLoadedChatMemory, threads]);

  useEffect(() => {
    const previousOverflow = document.body.style.overflow;

    if (isChatOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = previousOverflow || "";
    }

    return () => {
      document.body.style.overflow = previousOverflow;
    };
  }, [isChatOpen]);
'@

$page = $page.Replace($anchorEffect, $newEffectBlock)

# ------------------------------------------------------------
# 3. The AI layer is now fixed in both states.
#    Open state: fixed shell + body locked.
#    Minimized state: fixed prompt + body scroll available.
# ------------------------------------------------------------

$oldBotSection = @'
      <section
        className={`mx-auto w-full px-3 md:px-6 ${
          isChatOpen
            ? "relative z-10"
            : "fixed inset-x-0 top-[4.65rem] z-40 md:top-24"
        }`}
      >
'@

$newBotSection = @'
      <section className="fixed inset-x-0 top-[5.15rem] z-40 mx-auto w-full px-3 md:top-[6.35rem] md:px-6">
'@

$page = $page.Replace($oldBotSection, $newBotSection)

# ------------------------------------------------------------
# 4. Slightly reduce full bot height and avoid navbar/bottom dock overlap.
#    Keep width/overall size intact.
# ------------------------------------------------------------

$page = $page.Replace(
  'max-h-[calc(100svh-7.5rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-7rem)]',
  'max-h-[calc(100svh-10.1rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-11rem)] md:max-h-[calc(100svh-8rem)]'
)

# ------------------------------------------------------------
# 5. Restore spacer logic.
#    Open bot is fixed, but body is locked; spacer prevents layout jump.
#    Minimized prompt needs only prompt clearance.
# ------------------------------------------------------------

$oldSpacer = @'
      <div
        aria-hidden="true"
        className={isChatOpen ? "h-4 md:h-6" : "h-32 md:h-36"}
      />
'@

$newSpacer = @'
      <div
        aria-hidden="true"
        className={isChatOpen ? "h-[calc(100svh-4rem)] md:h-[calc(100svh-3.5rem)]" : "h-32 md:h-36"}
      />
'@

$page = $page.Replace($oldSpacer, $newSpacer)

# ------------------------------------------------------------
# 6. Add a close X to chat tabs.
# ------------------------------------------------------------

$createNewThreadBlock = @'
  function createNewThread() {
    const nextThread = createThread(threads.length + 1);

    setThreads((current) => [nextThread, ...current]);
    setActiveThreadId(nextThread.id);
    setQuery("");
    setIsChatOpen(true);
  }

  function selectThread(thread: ChatThread) {
'@

$createNewThreadWithClose = @'
  function createNewThread() {
    const nextThread = createThread(threads.length + 1);

    setThreads((current) => [nextThread, ...current]);
    setActiveThreadId(nextThread.id);
    setQuery("");
    setIsChatOpen(true);
  }

  function closeThread(threadId: string) {
    setThreads((current) => {
      if (current.length <= 1) {
        const freshThread = createThread(1);
        setActiveThreadId(freshThread.id);
        setQuery("");
        return [freshThread];
      }

      const nextThreads = current.filter((thread) => thread.id !== threadId);

      if (activeThreadId === threadId) {
        setActiveThreadId(nextThreads[0]?.id || "");
        setQuery("");
      }

      return nextThreads;
    });
  }

  function selectThread(thread: ChatThread) {
'@

$page = $page.Replace($createNewThreadBlock, $createNewThreadWithClose)

$oldThreadTabs = @'
                  {threads.map((thread) => (
                    <button
                      key={thread.id}
                      type="button"
                      onClick={() => selectThread(thread)}
                      className={`shrink-0 rounded-full px-3 py-2 text-xs font-black transition ${
                        activeThread?.id === thread.id
                          ? "bg-white text-slate-950"
                          : "bg-white/10 text-white ring-1 ring-white/10 hover:bg-white/20"
                      }`}
                    >
                      {thread.title}
                    </button>
                  ))}
'@

$newThreadTabs = @'
                  {threads.map((thread) => (
                    <div
                      key={thread.id}
                      className={`flex shrink-0 items-center gap-1 rounded-full px-2 py-1.5 text-xs font-black transition ${
                        activeThread?.id === thread.id
                          ? "bg-white text-slate-950"
                          : "bg-white/10 text-white ring-1 ring-white/10 hover:bg-white/20"
                      }`}
                    >
                      <button
                        type="button"
                        onClick={() => selectThread(thread)}
                        className="max-w-28 truncate px-1"
                      >
                        {thread.title}
                      </button>

                      <button
                        type="button"
                        onClick={() => closeThread(thread.id)}
                        className={`grid h-5 w-5 place-items-center rounded-full text-[10px] transition ${
                          activeThread?.id === thread.id
                            ? "bg-slate-950/10 text-slate-700 hover:bg-slate-950/20"
                            : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"
                        }`}
                        aria-label={`Close ${thread.title}`}
                      >
                        x
                      </button>
                    </div>
                  ))}
'@

$page = $page.Replace($oldThreadTabs, $newThreadTabs)

# ------------------------------------------------------------
# 7. Mobile business dock: fixed to absolute bottom, icon-only, minimal spacing.
# ------------------------------------------------------------

$oldBottomDock = @'
      <nav className="fixed bottom-3 left-1/2 z-50 w-[calc(100%-1.5rem)] max-w-md -translate-x-1/2 rounded-3xl border border-white/30 bg-slate-950/88 p-2 shadow-2xl backdrop-blur-xl md:hidden">
        <div className="grid grid-cols-5 gap-1">
          {portalLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={`flex flex-col items-center justify-center rounded-2xl px-1.5 py-2 text-center transition ${
                isActive(link.href)
                  ? "bg-white text-slate-950"
                  : "text-white/80 hover:bg-white/10 hover:text-white"
              }`}
            >
              <span className="grid h-7 min-w-7 place-items-center rounded-full border border-current px-1.5 text-[10px] font-black">
                {link.shortLabel}
              </span>
              <span className="mt-1 text-[10px] font-bold leading-tight">
                {link.label}
              </span>
            </Link>
          ))}
        </div>
      </nav>
'@

$newBottomDock = @'
      <nav className="fixed inset-x-0 bottom-0 z-50 border-t border-white/20 bg-slate-950/92 px-1 py-1 shadow-2xl backdrop-blur-xl md:hidden">
        <div className="mx-auto grid max-w-md grid-cols-5 gap-1">
          {portalLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              aria-label={link.label}
              title={link.label}
              className={`flex items-center justify-center rounded-2xl px-1 py-2 text-center transition ${
                isActive(link.href)
                  ? "bg-white text-slate-950"
                  : "text-white/80 hover:bg-white/10 hover:text-white"
              }`}
            >
              <span className="grid h-8 min-w-8 place-items-center rounded-full border border-current px-2 text-[10px] font-black">
                {link.shortLabel}
              </span>
            </Link>
          ))}
        </div>
      </nav>
'@

$navbar = $navbar.Replace($oldBottomDock, $newBottomDock)

Set-Content -Path $pageFile -Value $page -Encoding UTF8
Set-Content -Path $navbarFile -Value $navbar -Encoding UTF8

Write-Host ""
Write-Host "Platform shell behavior patch complete."
Write-Host "Updated:"
Write-Host $pageFile
Write-Host $navbarFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir