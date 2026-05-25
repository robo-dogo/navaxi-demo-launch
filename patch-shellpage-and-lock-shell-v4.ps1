$ErrorActionPreference = "Stop"

$root = Get-Location
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $outDir "backup-shellpage-and-lock-shell-v4-$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

$shellFile = Join-Path $root "components\PublicAIShell.tsx"
$shellPageDir = Join-Path $root "app\shellpage"
$shellPageFile = Join-Path $shellPageDir "page.tsx"
$buildOut = Join-Path $outDir "shellpage-and-lock-shell-v4-build-$stamp.txt"

Copy-Item -LiteralPath $shellFile -Destination (Join-Path $backupDir "PublicAIShell-before-v4.tsx")

if (Test-Path $shellPageFile) {
  Copy-Item -LiteralPath $shellPageFile -Destination (Join-Path $backupDir "shellpage-before-v4.tsx")
}

New-Item -ItemType Directory -Force -Path $shellPageDir | Out-Null

# ------------------------------------------------------------
# 1) Create shell scripture page.
# ------------------------------------------------------------
$shellPage = @'
"use client";

import PublicAIShell from "@/components/PublicAIShell";

function LockedListingShellPreview() {
  return (
    <div className="flex h-full min-h-0 w-full flex-col overflow-hidden rounded-[1.15rem] bg-slate-950 text-white">
      <div className="shrink-0 border-b border-white/10 px-4 py-3">
        <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
          Locked Shell Reference
        </p>
        <h1 className="mt-1 text-xl font-black tracking-tight">
          Listing Form shell behavior
        </h1>
        <p className="mt-1 max-w-2xl text-xs font-semibold leading-5 text-white/55">
          This page is the fallback reference. The shell must stay fixed. Only this inner
          payload area may scroll.
        </p>
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto p-3">
        <div className="grid gap-3">
          {[
            "Agreement and human verification",
            "Category and listing type",
            "Location and Google pin",
            "Price and availability",
            "Rooms, features, and dimensions",
            "Media upload standards",
            "Legal notes and owner contact",
            "Final review and submit",
          ].map((item, index) => (
            <div
              key={item}
              className="rounded-3xl bg-white/8 p-4 ring-1 ring-white/10"
            >
              <div className="flex items-center justify-between gap-3">
                <div>
                  <p className="text-[11px] font-black uppercase tracking-[0.18em] text-white/40">
                    Step {index + 1}
                  </p>
                  <h2 className="mt-1 text-sm font-black text-white">{item}</h2>
                </div>

                <div className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-emerald-300 text-xs font-black text-slate-950">
                  {index + 1}
                </div>
              </div>

              <p className="mt-3 text-xs font-semibold leading-5 text-white/55">
                Test card. Scroll inside this panel only. The chatbot shell and promptbar
                must not move when this content grows.
              </p>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

export default function ShellPage() {
  return (
    <>
      <PublicAIShell
        defaultOpen
        compactLabel="SF"
        placeholder="Test the locked shell behavior..."
        listingJourney={<LockedListingShellPreview />}
        listingJourneyLabel="Shell Lock"
      />

      <main className="min-h-screen bg-slate-950 px-4 py-28 text-white">
        <section className="mx-auto max-w-5xl rounded-[2rem] bg-white/5 p-6 ring-1 ring-white/10">
          <p className="text-[11px] font-black uppercase tracking-[0.25em] text-emerald-300">
            StayFinder Shellpage
          </p>
          <h1 className="mt-3 text-3xl font-black tracking-tight">
            Shell scripture reference
          </h1>
          <p className="mt-3 max-w-2xl text-sm font-semibold leading-6 text-white/60">
            Use this page when shell behavior drifts. The visible AI shell should stay
            bottom-anchored and stable. The listing payload must scroll internally.
          </p>
        </section>
      </main>
    </>
  );
}
'@

Set-Content -LiteralPath $shellPageFile -Value $shellPage -Encoding UTF8

# ------------------------------------------------------------
# 2) Rewrite PublicAIShell with locked shell behavior.
# ------------------------------------------------------------
$publicShell = @'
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
      <div className="flex min-h-[3.2rem] w-full max-w-full items-center gap-1.5 rounded-[1.45rem] bg-slate-950 px-1.5 py-1.5 text-white md:gap-2 md:px-2">
        <button
          type="button"
          onClick={() => setIsOpen((current) => !current)}
          className={`grid h-7 w-7 shrink-0 place-items-center rounded-full shadow-md transition active:scale-95 md:h-8 md:w-8 ${
            isOpen
              ? "bg-gradient-to-br from-emerald-200 via-emerald-400 to-teal-500 shadow-emerald-500/30"
              : "bg-gradient-to-br from-amber-200 via-yellow-300 to-orange-300 shadow-yellow-400/30"
          }`}
          aria-label={isOpen ? "AI activated" : "AI on standby"}
          title={isOpen ? "AI activated" : "AI on standby"}
        >
          <span
            className={`h-2 w-2 rounded-full bg-slate-950/95 shadow-[0_0_14px_rgba(15,23,42,0.45)] ${
              isOpen ? "ring-[3px] ring-emerald-50/85" : "ring-[3px] ring-amber-50/85"
            }`}
          />
        </button>

        <button
          type="button"
          className="grid h-8 shrink-0 place-items-center rounded-full bg-white/10 px-2 text-[10px] font-black text-white ring-1 ring-white/15 transition hover:bg-white/15 md:h-9 md:px-3 md:text-[11px]"
          title="Grid / Basic view"
        >
          View
        </button>

        <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1 rounded-[1.05rem] bg-slate-950 px-1 py-0.5 md:gap-1.5 md:px-1.5">
          <label
            className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full bg-white/10 text-base font-black text-white transition hover:bg-white/15"
            title="Attach file"
          >
            +
            <input type="file" className="hidden" aria-label="Attach file" />
          </label>

          <textarea
            value={query}
            onFocus={() => {
              setIsOpen(true);
            }}
            onChange={(event) => setQuery(event.target.value)}
            placeholder={placeholder}
            rows={1}
            className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-white outline-none placeholder:text-white/50"
          />

          <select
            aria-label="AI model"
            className="hidden h-8 shrink-0 rounded-full bg-white/10 px-2 text-[10px] font-black text-white outline-none transition hover:bg-white/15 md:block"
            defaultValue="sf-ai"
          >
            <option value="sf-ai">SF AI</option>
            <option value="fast">Fast</option>
            <option value="deep">Deep</option>
          </select>

          <button
            type="button"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white/10 text-[10px] font-black text-white transition hover:bg-white/15 active:scale-95"
            aria-label="Voice input"
            title="Voice input"
          >
            mic
          </button>

          <button
            type="submit"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-white text-lg font-black leading-none text-slate-950 shadow-md transition hover:bg-slate-100 active:scale-95"
            aria-label="Send"
            title="Send"
          >
            ↑
          </button>
        </div>
      </div>
    </form>
  );

  return (
    <section className="fixed inset-x-0 bottom-[3.65rem] z-40 mx-auto w-full px-3 md:bottom-[3.85rem] lg:bottom-4 lg:px-6">
      <div className="mx-auto w-full max-w-5xl">
        {isOpen ? (
          <SakaFrame>
            <div className="relative flex h-[calc(100svh-10.25rem)] max-h-[calc(100svh-10.25rem)] w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-10.75rem)] md:max-h-[calc(100svh-10.75rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
              <div className="flex w-full max-w-full shrink-0 items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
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

              <div className="min-h-0 flex-1 overflow-hidden px-2 py-3 md:px-4 md:py-4">
                {activeShellPanel === "listing" && listingJourney ? (
                  <div className="listing-form-shell-panel h-full min-h-0 w-full overflow-hidden rounded-[1.35rem] bg-white/5 p-1.5 ring-1 ring-white/10 md:p-2">
                    <div className="h-full min-h-0 w-full overflow-y-auto overscroll-contain">
                      {listingJourney}
                    </div>
                  </div>
                ) : activeThread?.messages.length ? (
                  <div className="flex h-full min-h-0 w-full flex-col justify-end gap-3 overflow-y-auto">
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
                  <div className="grid h-full min-h-0 w-full place-items-center">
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

              <div className="shrink-0 bg-slate-950 px-2 pb-2 pt-0 md:px-3 md:pb-3">
                {composer}
              </div>
            </div>
          </SakaFrame>
        ) : (
          <div className="mx-auto w-full rounded-[1.45rem] bg-slate-950">{composer}</div>
        )}
      </div>
    </section>
  );
}
'@

Set-Content -LiteralPath $shellFile -Value $publicShell -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup saved to:"
Write-Host $backupDir
Write-Host ""
Write-Host "Build output saved to:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Shellpage created and PublicAIShell locked. Build green."
Write-Host "Check /shellpage first, then /list-property."