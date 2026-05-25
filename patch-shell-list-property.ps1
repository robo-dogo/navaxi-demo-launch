$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$componentFile = "$project\components\PublicAIShell.tsx"
$listFile = "$project\app\list-property\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
New-Item -ItemType Directory -Path "$project\components" -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

if (Test-Path $componentFile) {
  Copy-Item $componentFile "$backupDir\PublicAIShell.before-list-property-shell-$timestamp.tsx" -Force
}

if (Test-Path $listFile) {
  Copy-Item $listFile "$backupDir\list-property.before-shell-$timestamp.tsx" -Force
}

$component = @'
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
}: PublicAIShellProps) {
  const router = useRouter();

  const [query, setQuery] = useState("");
  const [isOpen, setIsOpen] = useState(defaultOpen);
  const [coachIndex, setCoachIndex] = useState(0);
  const [threads, setThreads] = useState<ChatThread[]>(() => [createThread(1)]);
  const [activeThreadId, setActiveThreadId] = useState("");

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
    const previousOverflow = document.body.style.overflow;

    if (isOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = previousOverflow || "";
    }

    return () => {
      document.body.style.overflow = previousOverflow;
    };
  }, [isOpen]);

  const activeThread = threads.find((thread) => thread.id === activeThreadId) || threads[0];

  function updateActiveThread(messagePair: ChatMessage[]) {
    setThreads((current) =>
      current.map((thread) =>
        thread.id === activeThread?.id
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
      ? "Listing help is ready. This page is the property intake flow."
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
    } else {
      setIsOpen(false);
    }
  }

  const composer = (
    <form onSubmit={handleSubmit} className="w-full max-w-full">
      <div className="flex w-full max-w-full items-end gap-2 rounded-3xl bg-white p-2 text-slate-950 shadow-xl">
        <label className="grid h-10 w-10 shrink-0 cursor-pointer place-items-center rounded-2xl bg-slate-100 text-lg font-black text-slate-700 transition hover:bg-slate-200 md:h-11 md:w-11">
          +
          <input type="file" className="hidden" aria-label="Attach file" />
        </label>

        <textarea
          value={query}
          onFocus={() => setIsOpen(true)}
          onChange={(event) => setQuery(event.target.value)}
          placeholder={placeholder}
          rows={2}
          className="min-h-10 min-w-0 flex-1 resize-none rounded-2xl border border-slate-100 px-3 py-3 text-sm text-slate-950 outline-none transition focus:border-emerald-400 md:min-h-11 md:px-4"
        />

        <button
          type="submit"
          className="grid h-10 shrink-0 place-items-center rounded-2xl bg-emerald-600 px-3 text-xs font-black text-white transition hover:bg-emerald-700 md:h-11 md:px-4 md:text-sm"
        >
          Send
        </button>
      </div>
    </form>
  );

  return (
    <section className="fixed inset-x-0 top-[3.55rem] z-40 mx-auto w-full px-3 lg:top-auto lg:bottom-4 lg:px-6">
      <div className="mx-auto w-full max-w-5xl">
        {isOpen ? (
          <SakaFrame>
            <div className="relative flex w-full max-w-full max-h-[calc(100svh-8.35rem)] flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:min-h-[calc(100svh-10.65rem)] md:max-h-[calc(100svh-7.55rem)] lg:min-h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
              <div className="flex w-full max-w-full items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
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

                <button
                  type="button"
                  onClick={createNewThread}
                  className="shrink-0 rounded-full bg-emerald-500 px-3 py-2 text-xs font-black text-white transition hover:bg-emerald-600"
                >
                  + New
                </button>
              </div>

              <div className="flex min-h-[calc(100svh-18rem)] flex-1 overflow-y-auto px-2 py-4 md:min-h-[calc(100svh-20rem)] md:px-4">
                {activeThread?.messages.length ? (
                  <div className="flex min-h-full w-full flex-col justify-end gap-3">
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

              <div className="shrink-0 border-t border-white/10 bg-slate-900/95 p-2 backdrop-blur md:p-3">
                {composer}

                <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pb-[2px] pt-[3px]">
                  <div className="min-w-0" />

                  <button
                    type="button"
                    onClick={() => setIsOpen(false)}
                    className="touch-manipulation rounded-full bg-gradient-to-r from-emerald-300 via-emerald-500 to-teal-500 px-3 py-[4px] text-[10.5px] font-black leading-none text-slate-950 shadow-md shadow-emerald-500/20 transition active:scale-95"
                  >
                    AI ACTIVATED
                  </button>

                  <div className="flex min-w-0 justify-end">
                    {activeThread?.messages.length > 0 && (
                      <button
                        type="button"
                        onClick={clearCurrentThread}
                        className="grid h-8 w-8 place-items-center rounded-full bg-white/10 text-xs font-black text-white ring-1 ring-white/15 transition hover:bg-white/20 active:scale-95"
                        aria-label="Clear chat"
                        title="Clear chat"
                      >
                        x
                      </button>
                    )}
                  </div>
                </div>
              </div>
            </div>
          </SakaFrame>
        ) : (
          <SakaFrame className="mx-auto max-w-3xl">
            <div className="rounded-[1.72rem] bg-slate-950 p-2">
              {composer}

              <div className="grid grid-cols-[1fr_auto_1fr] items-center gap-2 px-1 pb-[2px] pt-[3px]">
                <div className="min-w-0" />

                <button
                  type="button"
                  onClick={() => setIsOpen(true)}
                  className="touch-manipulation rounded-full bg-gradient-to-r from-amber-200 via-yellow-300 to-orange-300 px-3 py-[4px] text-[10.5px] font-black leading-none text-slate-950 shadow-md shadow-yellow-400/20 transition active:scale-95"
                >
                  AI ON STANDBY
                </button>

                <div className="min-w-0" />
              </div>
            </div>
          </SakaFrame>
        )}
      </div>
    </section>
  );
}
'@

Set-Content -Path $componentFile -Value $component -Encoding UTF8

$list = Get-Content $listFile -Raw

if ($list -notmatch 'PublicAIShell') {
  $list = $list.Replace(
    'import { useRouter } from "next/navigation";',
    'import { useRouter } from "next/navigation";' + "`r`n" + 'import PublicAIShell from "@/components/PublicAIShell";'
  )
}

$list = $list.Replace(
  '<main className="min-h-screen bg-slate-50 px-6 pt-28">',
  '<main className="min-h-screen bg-[#f8fafc] px-6 pb-44 pt-44 lg:pt-28">'
)

$list = $list.Replace(
  '<main className="min-h-screen bg-slate-50 px-4 pb-20 pt-24 md:px-6 md:pt-28">',
  '<main className="min-h-screen bg-[#f8fafc] px-4 pb-44 pt-44 md:px-6 md:pt-48 lg:pt-28">'
)

$list = $list.Replace(
  'return (' + "`r`n" + '    <main',
  'return (' + "`r`n" + '    <>' + "`r`n" + '      <PublicAIShell placeholder="Ask for listing help, media standards, pricing, or property intake guidance..." compactLabel="SF" />' + "`r`n" + '      <main'
)

$list = $list.Replace(
  '    </main>' + "`r`n" + '  );' + "`r`n" + '}',
  '      </main>' + "`r`n" + '    </>' + "`r`n" + '  );' + "`r`n" + '}'
)

Set-Content -Path $listFile -Value $list -Encoding UTF8

Write-Host ""
Write-Host "Shell propagated to /list-property."
Write-Host "Updated:"
Write-Host $componentFile
Write-Host $listFile
Write-Host ""
Write-Host "Backups saved in:"
Write-Host $backupDir