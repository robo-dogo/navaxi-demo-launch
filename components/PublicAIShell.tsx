"use client";

import { FormEvent, ReactNode, useEffect, useState } from "react";
import { useRouter, usePathname } from "next/navigation";
import { demoMode } from "@/data/demoMode";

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
    const shellState = canShowChatbotScreen ? "open" : "closed";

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
    if (!hasListingJourney || !demoMode.chatbotEnabled) return;

    if (demoMode.chatbotEnabled) setIsOpen(demoMode.chatbotEnabled);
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
    if (demoMode.chatbotEnabled) setIsOpen(demoMode.chatbotEnabled);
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
    if (demoMode.chatbotEnabled) setIsOpen(demoMode.chatbotEnabled);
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

    if (isListingIntent(cleanQuery)) {
      router.push(`/demo-listing?prompt=${encodeURIComponent(cleanQuery)}`);
      setIsOpen(false);
      setQuery("");
      return;
    }

    if (typeof window !== "undefined" && window.location.pathname.includes("/demo-view")) {
      window.dispatchEvent(
        new CustomEvent("navaxi-search-query", {
          detail: { query: cleanQuery },
        })
      );
      setIsOpen(false);
    } else {
      router.push(`/demo-view?q=${encodeURIComponent(cleanQuery)}`);
      setIsOpen(false);
      setQuery("");
    }
  }
  const canShowChatbotScreen = demoMode.chatbotEnabled && Boolean(isOpen);


  const composer = (
    <form onSubmit={handleSubmit} className="w-full max-w-full">
      <div className="flex min-h-[3.2rem] w-full max-w-full items-center gap-1.5 rounded-[1.45rem] border border-[#8ab4ff]/55 bg-[#eaf3ff] px-1.5 py-1.5 text-slate-900 shadow-[0_0_0_1px_rgba(139,92,246,0.2),0_0_16px_rgba(96,165,250,0.22)] md:gap-2 md:px-2">
        <button
          type="button"
          onClick={() => setIsOpen((current) => !current)}
          className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-[#F7F700] shadow-[0_0_10px_rgba(247,247,0,0.45)] transition active:scale-95 md:h-8 md:w-8"
          aria-label={canShowChatbotScreen ? "AI activated" : "AI on standby"}
          title={canShowChatbotScreen ? "AI activated" : "AI on standby"}
        >
          <span className="h-2.5 w-2.5 rounded-full bg-[#F7F700] ring-1 ring-[#b8b800]/70" />
        </button>

        <div className="flex min-h-10 min-w-0 flex-1 items-center gap-1 rounded-[1.05rem] bg-transparent px-1 py-0.5 ring-0 md:gap-1.5 md:px-1.5">
          <label
            className="grid h-8 w-8 shrink-0 cursor-pointer place-items-center rounded-full text-xl font-semibold leading-none text-slate-600 transition hover:bg-blue-100/70"
            title="Attach file"
          >
            +
            <input type="file" className="hidden" aria-label="Attach file" />
          </label>

          <textarea
            value={query}
            onFocus={() => setIsOpen(false)}
            onChange={(event) => setQuery(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === "Enter" && !event.shiftKey) {
                event.preventDefault();
                handleSubmit(event as any);
              }
            }}
            placeholder={placeholder}
            rows={1}
            className="max-h-20 min-h-8 min-w-0 flex-1 resize-none bg-transparent px-1 py-2 text-sm font-semibold leading-5 text-slate-800 outline-none placeholder:text-slate-500"
          />

          <button
            type="button"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full text-slate-600 transition hover:bg-blue-100/70 active:scale-95"
            aria-label="Voice input"
            title="Voice input"
          >
            <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <rect x="9" y="3" width="6" height="11" rx="3" />
              <path d="M5 11a7 7 0 0 0 14 0" />
              <path d="M12 18v3" />
            </svg>
          </button>

          <button
            type="submit"
            className="grid h-8 w-8 shrink-0 place-items-center rounded-full bg-emerald-500 text-white shadow-md transition hover:bg-emerald-600 active:scale-95"
            aria-label="Send"
            title="Send"
          >
            <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
              <path d="M5 12h14" />
              <path d="m13 6 6 6-6 6" />
            </svg>
          </button>
        </div>
      </div>
    </form>
  );

  return (
    <section className="fixed inset-x-0 bottom-[3.65rem] z-40 mx-auto w-full px-3 md:bottom-[3.85rem] lg:bottom-4 lg:px-6">
      <div className="mx-auto w-full max-w-5xl">
        {canShowChatbotScreen ? (
          <SakaFrame>
            <div className="relative flex h-[calc(100svh-10.25rem)] max-h-[calc(100svh-10.25rem)] w-full max-w-full flex-col overflow-hidden rounded-[1.72rem] bg-slate-950 text-white md:h-[calc(100svh-10.75rem)] md:max-h-[calc(100svh-10.75rem)] lg:h-[calc(100svh-8.25rem)] lg:max-h-[calc(100svh-8.25rem)]">
              <div className="flex w-full max-w-full shrink-0 items-center gap-2 overflow-x-auto border-b border-white/10 px-2 py-3 md:px-4">
                {hasListingJourney && (
                  <button
                    type="button"
                    onClick={() => {
                      if (demoMode.chatbotEnabled) setIsOpen(demoMode.chatbotEnabled);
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





