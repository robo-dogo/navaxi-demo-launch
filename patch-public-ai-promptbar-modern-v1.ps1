$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-public-ai-promptbar-modern-v1-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellFile = Join-Path $root "components\PublicAIShell.tsx"
$buildOut = Join-Path $outDir "public-ai-promptbar-modern-v1-build-$stamp.txt"
$reportOut = Join-Path $outDir "public-ai-promptbar-modern-v1-report-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination (Join-Path $backupDir "PublicAIShell.tsx")

function Log {
  param([string]$Text)
  Add-Content -Path $reportOut -Value $Text
  Write-Host $Text
}

Log "Patch: Public AI promptbar modern composer v1"
Log "Time: $(Get-Date)"
Log "Backup: $backupDir"
Log ""

$current = Get-Content -LiteralPath $shellFile -Raw

# Preserve the currently working shell geometry that was copied/fixed earlier.
$outerMatch = [regex]::Match($current, '<section className="([^"]*fixed inset-x-0[^"]*)"')
if (-not $outerMatch.Success) {
  throw "Could not find current fixed outer shell class in PublicAIShell.tsx."
}
$outerClass = $outerMatch.Groups[1].Value

$frameMatch = [regex]::Match($current, '<div className="([^"]*bg-slate-950[^"]*text-white[^"]*)"')
if (-not $frameMatch.Success) {
  throw "Could not find current AI frame class in PublicAIShell.tsx."
}
$frameClass = $frameMatch.Groups[1].Value

Log "Preserved outer shell class:"
Log $outerClass
Log ""
Log "Preserved AI frame class:"
Log $frameClass
Log ""

$newShell = @'
"use client";

import { FormEvent, ReactNode, useEffect, useState } from "react";
import { useRouter } from "next/navigation";

type ChatMessage = {
  id: string;
  role: "user" | "assistant";
  text: string;
};

type ChatThread = {
  id: string;
  title: string;
  messages: ChatMessage[];
};

type PublicAIShellProps = {
  defaultOpen?: boolean;
  placeholder?: string;
  compactLabel?: string;
  listingJourney?: ReactNode;
  listingJourneyLabel?: string;
};

const GUEST_AI_THREADS_KEY = "stayfinder_public_ai_threads_session";

const coachTips = [
  "Try: Help me list a rental property with complete details.",
  "Try: Find 2BHK homes near schools with parking.",
  "Try: What details should I add for a verified property listing?",
];

function makeId(prefix: string) {
  return `${prefix}-${Date.now()}-${Math.random().toString(16).slice(2)}`;
}

function createThread(index = 1): ChatThread {
  return {
    id: makeId("thread"),
    title: `Context ${index}`,
    messages: [],
  };
}

function isListingIntent(prompt: string) {
  const text = prompt.toLowerCase();

  return [
    "list",
    "add property",
    "post property",
    "create listing",
    "make listing",
    "rent out",
    "sell my property",
  ].some((term) => text.includes(term));
}

function SakaFrame({
  children,
  className = "",
}: {
  children: ReactNode;
  className?: string;
}) {
  return (
    <div
      className={`rounded-[2rem] p-[2px] shadow-2xl ${className}`}
      style={{
        background:
          "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
      }}
    >
      <div className="overflow-hidden rounded-[1.86rem] bg-slate-950">{children}</div>
    </div>
  );
}

export default function PublicAIShell({
  defaultOpen = false,
  placeholder = "Tell me what you need...",
  compactLabel = "AI",
  listingJourney,
  listingJourneyLabel = "Listing Form",
}: PublicAIShellProps) {
  const router = useRouter();

  const [query, setQuery] = useState("");
  const [isOpen, setIsOpen] = useState(defaultOpen);
  const [coachIndex, setCoachIndex] = useState(0);
  const [threads, setThreads] = useState<ChatThread[]>(() => [createThread(1)]);
  const [activeThreadId, setActiveThreadId] = useState("");
  const [activeShellPanel, setActiveShellPanel] = useState<"listing" | "chat">("chat");

  useEffect(() => {
    const interval = window.setInterval(() => {
      setCoachIndex((current) => (current + 1) % coachTips.length);
    }, 6500);

    return () => window.clearInterval(interval);
  }, []);

  useEffect(() => {
    try {
      const storedThreads = window.sessionStorage.getItem(GUEST_AI_THREADS_KEY);

      if (storedThreads) {
        const parsed = JSON.parse(storedThreads);

        if (Array.isArray(parsed) && parsed.length > 0) {
          setThreads(parsed);
          setActiveThreadId(parsed[0].id);
          return;
        }
      }
    } catch {
      // Fresh session.
    }

    setThreads((current) => {
      if (current.length > 0) {
        setActiveThreadId(current[0].id);
        return current;
      }

      const firstThread = createThread(1);
      setActiveThreadId(firstThread.id);
      return [firstThread];
    });
  }, []);

  useEffect(() => {
    window.sessionStorage.setItem(GUEST_AI_THREADS_KEY, JSON.stringify(threads));
  }, [threads]);

  useEffect(() => {
    const shellState = isOpen ? "open" : "closed";

    document.documentElement.dataset.publicAiShell = shellState;
    document.body.dataset.publicAiShell = shellState;

    window.dispatchEvent(
      new CustomEvent("stayfinder-public-ai-shell", {
        detail: { isOpen },
      })
    );

    return () => {
      delete document.documentElement.dataset.publicAiShell;
      delete document.body.dataset.publicAiShell;
    };
  }, [isOpen]);

  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];
  const hasListingJourney = Boolean(listingJourney);

  // Listing Form tab is the listing-page shell payload in every viewport.
  useEffect(() => {
    if (!hasListingJourney) return;

    setIsOpen(true);
    setActiveShellPanel("listing");
  }, [hasListingJourney]);

  function updateActiveThread(messagePair: ChatMessage[]) {
    if (!activeThread) return;

    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread.id
          ? {
              ...thread,
              title:
                thread.messages.length === 0 && thread.title.startsWith("Context")
                  ? query.trim().slice(0, 22) || thread.title
                  : thread.title,
              messages: [...thread.messages, ...messagePair],
            }
          : thread
      )
    );
  }

  function createNewThread() {
    const nextThread = createThread(threads.length + 1);

    setThreads((current) => [nextThread, ...current]);
    setActiveThreadId(nextThread.id);
    setQuery("");
    setIsOpen(true);
    setActiveShellPanel("chat");
  }

  function closeThread(threadId: string) {
    setThreads((current) => {
      if (current.length <= 1) {
        const freshThread = createThread(1);
        setActiveThreadId(freshThread.id);
        return [freshThread];
      }

      const nextThreads = current.filter((thread) => thread.id !== threadId);

      if (activeThreadId === threadId) {
        setActiveThreadId(nextThreads[0]?.id || "");
      }

      return nextThreads;
    });
  }

  function selectThread(thread: ChatThread) {
    setActiveThreadId(thread.id);
    setIsOpen(true);
    setActiveShellPanel("chat");
  }

  function clearCurrentThread() {
    if (!activeThread) return;

    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread.id
          ? {
              ...thread,
              messages: [],
            }
          : thread
      )
    );

    setQuery("");
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const cleanQuery = query.trim();

    if (!cleanQuery) return;

    const reply = isListingIntent(cleanQuery)
      ? "Listing help is ready. The Listing Form tab is open."
      : "I can help route this request. For property discovery, I will take you back to the visual feed.";

    updateActiveThread([
      {
        id: makeId("user"),
        role: "user",
        text: cleanQuery,
      },
      {
        id: makeId("assistant"),
        role: "assistant",
        text: reply,
      },
    ]);

    setQuery("");

    if (!isListingIntent(cleanQuery)) {
      router.push(`/?q=${encodeURIComponent(cleanQuery)}#properties`);
    } else if (hasListingJourney) {
      setIsOpen(true);
      setActiveShellPanel("listing");
    } else {
      setIsOpen(false);
    }
  }

  const composer = (
    <form onSubmit={handleSubmit} className="w-full max-w-full">
      <div
        className="w-full rounded-[1.7rem] p-[2px] shadow-2xl"
        style={{
          background:
            "linear-gradient(135deg,#38bdf8 0%,#60a5fa 18%,#3b82f6 36%,#6366f1 54%,#8b5cf6 72%,#a855f7 88%,#38bdf8 100%)",
        }}
      >
        <div className="flex min-h-[3.85rem] w-full max-w-full items-end gap-1.5 rounded-[1.55rem] bg-white/96 p-2 text-slate-950 shadow-[0_18px_44px_rgba(15,23,42,0.24)] backdrop-blur-xl md:gap-2">
          <button
            type="button"
            onClick={() => setIsOpen((current) => !current)}
            className={`grid h-10 w-10 shrink-0 place-items-center rounded-2xl shadow-md transition active:scale-95 md:h-11 md:w-11 ${
              isOpen
                ? "bg-gradient-to-br from-emerald-200 via-emerald-400 to-teal-500 shadow-emerald-500/30"
                : "bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-yellow-400/30"
            }`}
            aria-label={isOpen ? "AI activated" : "AI on standby"}
            title={isOpen ? "AI activated" : "AI on standby"}
          >
            <span
              className={`h-3.5 w-3.5 rounded-full bg-slate-950/90 shadow-[0_0_18px_rgba(15,23,42,0.45)] ${
                isOpen ? "ring-4 ring-emerald-50/80" : "ring-4 ring-amber-50/80"
              }`}
            />
          </button>

          <button
            type="button"
            className="hidden h-10 shrink-0 items-center rounded-2xl bg-slate-100 px-3 text-[11px] font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-200 md:inline-flex"
            title="Photo grid / basic view switch will be wired into the app page control pass"
          >
            View
          </button>

          <label
            className="grid h-10 w-10 shrink-0 cursor-pointer place-items-center rounded-2xl bg-slate-100 text-lg font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-200 md:h-11 md:w-11"
            title="Attach file"
          >
            +
            <input type="file" className="hidden" aria-label="Attach file" />
          </label>

          <div className="flex min-h-10 min-w-0 flex-1 items-end gap-1.5 rounded-2xl bg-slate-100 px-2 py-1.5 ring-1 ring-slate-200 transition focus-within:bg-white focus-within:ring-emerald-300 md:min-h-11 md:gap-2 md:px-3">
            <textarea
              value={query}
              onFocus={() => {
                setIsOpen(true);
                setActiveShellPanel("chat");
              }}
              onChange={(event) => setQuery(event.target.value)}
              placeholder={placeholder}
              rows={1}
              className="max-h-24 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-slate-950 outline-none placeholder:text-slate-500"
            />

            <select
              aria-label="AI model"
              className="hidden h-8 shrink-0 rounded-xl bg-white px-2 text-[11px] font-black text-slate-600 ring-1 ring-slate-200 outline-none md:block"
              defaultValue="sf-ai"
            >
              <option value="sf-ai">SF AI</option>
              <option value="fast">Fast</option>
              <option value="deep">Deep</option>
            </select>

            <button
              type="button"
              className="grid h-8 w-8 shrink-0 place-items-center rounded-xl bg-white text-[11px] font-black text-slate-700 ring-1 ring-slate-200 transition hover:bg-slate-50 active:scale-95"
              aria-label="Voice input"
              title="Voice input"
            >
              mic
            </button>

            <button
              type="submit"
              className="grid h-8 w-8 shrink-0 place-items-center rounded-xl bg-slate-950 text-lg font-black leading-none text-white shadow-md transition hover:bg-slate-800 active:scale-95"
              aria-label="Send"
              title="Send"
            >
              ↑
            </button>
          </div>
        </div>
      </div>
    </form>
  );

  return (
    <section className="__OUTER_CLASS__">
      <div className="mx-auto w-full max-w-5xl">
        {isOpen ? (
          <SakaFrame>
            <div className="__FRAME_CLASS__">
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

                {threads.map((thread) => (
                  <div
                    key={thread.id}
                    className={`flex shrink-0 items-center gap-1 rounded-full px-2 py-1.5 text-xs font-black transition ${
                      activeThread?.id === thread.id && activeShellPanel === "chat"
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
                        activeThread?.id === thread.id && activeShellPanel === "chat"
                          ? "bg-slate-950/10 text-slate-700 hover:bg-slate-950/20"
                          : "bg-white/10 text-white/80 hover:bg-white/20 hover:text-white"
                      }`}
                      aria-label={`Close ${thread.title}`}
                    >
                      x
                    </button>
                  </div>
                ))}

                <button
                  type="button"
                  onClick={createNewThread}
                  className="shrink-0 rounded-full bg-emerald-500 px-3 py-2 text-xs font-black text-white transition hover:bg-emerald-600"
                >
                  + New
                </button>
              </div>

              <div className="flex min-h-0 flex-1 overflow-hidden px-2 py-3 md:px-4 md:py-4">
                {activeShellPanel === "listing" && listingJourney ? (
                  <div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>
                  </div>
                ) : activeThread?.messages.length ? (
                  <div className="flex min-h-full w-full flex-col justify-end gap-3 overflow-y-auto">
                    {activeThread.messages.map((message) => (
                      <div
                        key={message.id}
                        className={`flex ${
                          message.role === "user" ? "justify-end" : "justify-start"
                        }`}
                      >
                        <div
                          className={`max-w-[86%] rounded-3xl px-4 py-3 text-sm leading-6 ${
                            message.role === "user"
                              ? "bg-white text-slate-950"
                              : "border border-white/10 bg-white/10 text-slate-100"
                          }`}
                        >
                          {message.text}
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  <div className="grid min-h-full w-full place-items-center">
                    <div className="grid place-items-center gap-3">
                      <div className="grid h-16 w-16 place-items-center rounded-3xl bg-white text-lg font-black text-slate-950 shadow-2xl">
                        {compactLabel}
                      </div>

                      <div className="relative max-w-[18rem] rounded-3xl border-2 border-white bg-white px-4 py-3 text-xs font-black leading-5 text-slate-950 shadow-xl">
                        {coachTips[coachIndex]}
                        <span className="absolute -bottom-2 left-8 h-4 w-4 rotate-45 border-b-2 border-r-2 border-white bg-white" />
                      </div>
                    </div>
                  </div>
                )}
              </div>

              <div className="shrink-0 bg-transparent p-2 md:p-3">
                {composer}
              </div>
            </div>
          </SakaFrame>
        ) : (
          <div className="mx-auto w-full">
            {composer}
          </div>
        )}
      </div>
    </section>
  );
}
'@

$newShell = $newShell.Replace("__OUTER_CLASS__", $outerClass)
$newShell = $newShell.Replace("__FRAME_CLASS__", $frameClass)

Set-Content -LiteralPath $shellFile -Value $newShell -Encoding UTF8

npm run build *> $buildOut
$buildCode = $LASTEXITCODE

Log ""
Log "Build output:"
Log $buildOut

if ($buildCode -ne 0) {
  Log "Build failed. Send this build output file."
  exit $buildCode
}

Log "Build green. PublicAIShell promptbar modernized."
Log "Check /list-property first, then compare minimized/open promptbar behavior."