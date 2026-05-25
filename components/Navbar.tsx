"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useMemo, useState } from "react";
import { getCurrentSessionUser } from "@/lib/accountProfileStore";

function GridIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 4h7v7H4V4Zm9 0h7v7h-7V4ZM4 13h7v7H4v-7Zm9 0h7v7h-7v-7Z" />
    </svg>
  );
}

function ListIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden="true">
      <path fill="currentColor" d="M4 6.3C4 5.6 4.6 5 5.3 5h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 7.6 4 7 4 6.3Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 13.3 4 12.7 4 12Zm0 5.7c0-.7.6-1.3 1.3-1.3h13.4a1.3 1.3 0 0 1 0 2.6H5.3C4.6 19 4 18.4 4 17.7Z" />
    </svg>
  );
}

function MenuIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-5 w-5" aria-hidden="true">
      <path fill="currentColor" d="M4 7h16v2.4H4V7Zm0 4h16v2.4H4V11Zm0 4h16v2.4H4V15Z" />
    </svg>
  );
}

function normalizeCity(value: string) {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

function MessageSystemArchitectForm({ onClose }: { onClose: () => void }) {
  const [subject, setSubject] = useState("");
  const [message, setMessage] = useState("");
  const [status, setStatus] = useState("");
  const [isRecording, setIsRecording] = useState(false);
  const [mediaRecorder, setMediaRecorder] = useState<MediaRecorder | null>(null);
  const [audioBlob, setAudioBlob] = useState<Blob | null>(null);
  const [isBusy, setIsBusy] = useState(false);

  async function startRecording() {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const recorder = new MediaRecorder(stream);
      const chunks: Blob[] = [];
      recorder.ondataavailable = (e) => chunks.push(e.data);
      recorder.onstop = () => setAudioBlob(new Blob(chunks, { type: "audio/webm" }));
      recorder.start();
      setMediaRecorder(recorder);
      setIsRecording(true);
    } catch (e) {
      setStatus("Voice note not supported on this browser.");
    }
  }

  function stopRecording() {
    mediaRecorder?.stop();
    mediaRecorder?.stream.getTracks().forEach((t) => t.stop());
    setIsRecording(false);
  }

  async function send() {
    if (!message.trim()) {
      setStatus("Message required.");
      return;
    }
    setIsBusy(true);
    setStatus("Sending...");
    try {
      const user = await getCurrentSessionUser();
      if (!user) {
        setStatus("Please sign in to send a message.");
        setIsBusy(false);
        return;
      }
      
      const supabase = (await import("@/lib/demoCentralStore")).getSupabaseBrowserClient();
      let audioPath = null;
      if (audioBlob) {
        const timestamp = Date.now();
        const path = `support-messages/${user.id}/${timestamp}.webm`;
        const { data, error: uploadErr } = await supabase.storage.from("support-media").upload(path, audioBlob);
        
        if (uploadErr) {
          console.error("Storage upload failed:", uploadErr);
          setStatus("Voice note upload failed. Please try again.");
          setIsBusy(false);
          return;
        }
        audioPath = path;
      }

      const { error: insertErr } = await supabase.from("support_messages").insert({
        user_id: user.id,
        user_email: user.email,
        display_name: user.user_metadata?.display_name || user.user_metadata?.first_name || user.email?.split('@')[0] || "Navaxi user",
        phone: user.user_metadata?.phone,
        provider_type: user.user_metadata?.provider_type,
        subject,
        message,
        status: "new",
        audio_storage_path: audioPath,
        audio_mime_type: audioBlob ? "audio/webm" : null,
        audio_size_bytes: audioBlob?.size || 0,
        has_audio: !!audioPath
      });

      if (insertErr) {
        console.error("Database insert failed:", insertErr);
        setStatus("Message could not be sent. Please try again.");
        setIsBusy(false);
        return;
      }
      
      setStatus("Message sent.");
      window.setTimeout(onClose, 1500);
    } catch (e: any) {
      console.error("System Architect messaging error:", e);
      setStatus("Message could not be sent. Please try again.");
      setIsBusy(false);
    }
  }

  return (
    <div className="flex flex-col gap-4">
      <h3 className="text-lg font-black tracking-tight text-slate-950">Message System Architect</h3>
      <p className="text-sm font-semibold text-slate-500">Send a note, issue, request, or voice message.</p>
      <input type="text" value={subject} onChange={(e) => setSubject(e.target.value)} placeholder="Subject (optional)" className="w-full rounded-xl border border-slate-200 p-3 text-sm font-semibold outline-none" />
      <textarea value={message} onChange={(e) => setMessage(e.target.value)} placeholder="Message (required)" rows={3} className="w-full rounded-xl border border-slate-200 p-3 text-sm font-semibold outline-none" />
      <div className="flex gap-2">
        <button onClick={isRecording ? stopRecording : startRecording} className={`rounded-xl px-4 py-2 text-xs font-black transition ${isRecording ? "bg-red-500 text-white" : "bg-slate-100 text-slate-600"}`}>
          {isRecording ? "Stop recording" : "Record voice note"}
        </button>
        {audioBlob && <span className="text-xs text-emerald-600 font-bold self-center">Voice note attached</span>}
      </div>
      {status && <p className="text-xs font-bold text-slate-600">{status}</p>}
      <div className="flex gap-2 mt-2">
        <button onClick={onClose} className="flex-1 rounded-xl bg-slate-100 py-3 text-sm font-black text-slate-600">Cancel</button>
        <button onClick={send} disabled={isBusy} className="flex-1 rounded-xl bg-slate-950 py-3 text-sm font-black text-white">Send message</button>
      </div>
    </div>
  );
}

export default function Navbar({
  cityOptions: externalCityOptions,
  selectedCity: externalSelectedCity,
  onCityChange,
  showCitySwitch = true,
}: {
  cityOptions?: Array<[string, number]>;
  selectedCity?: string;
  onCityChange?: (city: string) => void;
  showCitySwitch?: boolean;
}) {
  const pathname = usePathname() || "/";
  const router = useRouter();
  const [menuOpen, setMenuOpen] = useState(false);
  const [isSignedIn, setIsSignedIn] = useState(false);
  const [internalSelectedCity, setInternalSelectedCity] = useState("All Cities");
  const [cityOpen, setCityOpen] = useState(false);
  const [viewMode, setViewMode] = useState<"grid" | "basic">("grid");
  const [constructionPopup, setConstructionPopup] = useState<{
    show: boolean;
    type: "admin" | "account" | "message";
  }>({ show: false, type: "admin" });

  const isBrowsePage = pathname === "/demo-view";
  
  const renderedCityOptions: Array<[string, number]> = externalCityOptions && externalCityOptions.length > 0 
    ? externalCityOptions 
    : [["All Cities", 0]];
  const renderedSelectedCity = externalSelectedCity ?? internalSelectedCity;

  useEffect(() => {
    getCurrentSessionUser()
      .then((user) => setIsSignedIn(Boolean(user)))
      .catch(() => setIsSignedIn(false));

    if (externalSelectedCity === undefined) {
        const savedCity = window.localStorage.getItem("navaxi.selectedCity.v1");
        if (savedCity) setInternalSelectedCity(savedCity);
    }

    const savedMode = window.sessionStorage.getItem("navaxi.demoView.selectedMode.v1");
    if (savedMode === "basic" || savedMode === "grid") setViewMode(savedMode);
  }, [externalSelectedCity]);

  useEffect(() => {
    const syncSelectedCity = () => {
      const saved = window.localStorage.getItem("navaxi.selectedCity.v1");
      if (externalSelectedCity === undefined) setInternalSelectedCity(saved || "All Cities");
    };
    window.addEventListener("storage", syncSelectedCity);
    window.addEventListener("navaxi-selected-city-change", syncSelectedCity as EventListener);
    return () => {
      window.removeEventListener("storage", syncSelectedCity);
      window.removeEventListener("navaxi-selected-city-change", syncSelectedCity as EventListener);
    };
  }, [externalSelectedCity]);

  const menuLinks = [
    { label: "Account", href: "/demo-accounts" },
    { label: "List Property", href: "/list-property" },
    { label: "Message System Architect", href: "#", type: "message" },
    { label: "Admin", href: "/admin", type: "admin" },
  ];

  function selectCity(city: string) {
    const next = city || "All Cities";
    if (onCityChange) {
      onCityChange(next);
    } else {
      setInternalSelectedCity(next);
      window.localStorage.setItem("navaxi.selectedCity.v1", next);
      window.dispatchEvent(new CustomEvent("navaxi-selected-city-change", { detail: { city: next } }));
    }
    setCityOpen(false);
  }

  function switchMode(mode: "grid" | "basic") {
    setViewMode(mode);
    window.sessionStorage.setItem("navaxi.demoView.selectedMode.v1", mode);
    window.dispatchEvent(new CustomEvent("navaxi-demo-view-mode-change", { detail: { mode } }));
  }

  return (
    <>
    <header className="fixed left-0 top-0 z-[500] w-full border-0 bg-transparent px-2 py-2 shadow-none outline-none">
      <nav className="mx-auto flex max-w-7xl items-center justify-between rounded-full border-0 bg-transparent px-2 py-1.5 backdrop-blur-0">
        {/* Left Side: Brand */}
        <Link
          href="/"
          className="truncate pl-2 text-left text-[14px] font-black tracking-tight text-blue-950 sm:text-base"
        >
          Navaxi
        </Link>

        {/* Right Side: Controls Group */}
        <div className="flex items-center gap-1 sm:gap-1.5">
          {isBrowsePage && (
            <>
              {/* View Switch */}
              <div className="flex h-9 w-[68px] items-center justify-center overflow-hidden rounded-full border border-blue-900/15 bg-white/70 p-1 sm:w-[74px]">
                <button
                  type="button"
                  onClick={() => switchMode("grid")}
                  className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
                    viewMode === "grid" ? "bg-emerald-300 text-slate-950" : "text-blue-950"
                  }`}
                  aria-label="Grid view"
                >
                  <GridIcon />
                </button>
                <button
                  type="button"
                  onClick={() => switchMode("basic")}
                  className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
                    viewMode === "basic" ? "bg-emerald-300 text-slate-950" : "text-blue-950"
                  }`}
                  aria-label="List view"
                >
                  <ListIcon />
                </button>
              </div>

              {/* City Switch */}
              {showCitySwitch && (
                <div className="relative w-28 sm:w-40">
                    <button
                      type="button"
                      onClick={() => setCityOpen(!cityOpen)}
                      className="h-9 w-full rounded-full border border-blue-900/15 bg-white/70 px-3 text-[10px] font-black uppercase tracking-[0.06em] text-blue-950 active:scale-95 sm:text-[11px]"
                      title={renderedSelectedCity}
                    >
                      <span className="block overflow-hidden text-ellipsis whitespace-nowrap">
                        {renderedSelectedCity}
                      </span>
                    </button>

                    {cityOpen && (
                      <div className="absolute right-0 mt-2 w-48 overflow-hidden rounded-2xl border border-blue-900/15 bg-white/95 p-1 shadow-2xl shadow-slate-900/20 z-[999]">
                        { renderedCityOptions.map(([city, count]) => {
                          const cityLabel = String(city);
                          const cityCount = typeof count === "number" ? count : Number(count) || 0;
                          return (
                            <button
                              key={cityLabel}
                              type="button"
                              onClick={() => selectCity(cityLabel)}
                              className={`block w-full rounded-xl px-3 py-2 text-left text-[11px] font-black uppercase tracking-[0.1em] ${
                                normalizeCity(renderedSelectedCity) === normalizeCity(cityLabel) ? "bg-emerald-300 text-slate-950" : "text-blue-950 hover:bg-blue-50"
                              }`}
                            >
                              {cityLabel} {cityLabel !== "All Cities" ? `(${cityCount})` : ""}
                            </button>
                          );
                        })}
                      </div>
                    )}
                  </div>
              )}
            </>
          )}

          {/* Desktop Links */}
          <Link
            href="/demo-accounts"
            className="hidden h-9 items-center justify-center rounded-full border border-blue-900/15 bg-white/70 px-4 text-[10px] font-black uppercase tracking-[0.1em] text-blue-950 active:scale-95 sm:flex sm:text-[11px]"
          >
            Account
          </Link>
          <Link
            href="/list-property"
            className="hidden h-9 items-center justify-center rounded-full border border-blue-900/15 bg-white/70 px-4 text-[10px] font-black uppercase tracking-[0.1em] text-blue-950 active:scale-95 sm:flex sm:text-[11px]"
          >
            List Property
          </Link>

          {/* Menu */}
          <div className="relative">
            <button
              type="button"
              onClick={() => setMenuOpen(!menuOpen)}
              className="grid h-9 w-9 place-items-center rounded-full border border-blue-900/15 bg-white/70 text-blue-950 active:scale-95"
              aria-label="Menu"
            >
              <MenuIcon />
            </button>

            {menuOpen && (
              <div className="absolute right-0 mt-2 w-44 overflow-hidden rounded-2xl border border-blue-900/15 bg-white p-1 text-blue-950 shadow-2xl shadow-slate-900/20 z-[999]">
                {menuLinks.map((link) => (
                  <Link
                    key={link.href}
                    href={link.href}
                    className="block rounded-xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.1em] hover:bg-blue-50"
                    onClick={(e) => {
                      e.preventDefault();
                      setMenuOpen(false);
                      if ((link as any).type === "admin") {
                        setConstructionPopup({ show: true, type: "admin" });
                      } else if ((link as any).type === "message") {
                        setConstructionPopup({ show: true, type: "message" });
                      } else {
                        router.push(link.href);
                      }
                    }}                  >
                    {link.label}
                  </Link>
                ))}
              </div>
            )}
          </div>
        </div>
      </nav>
    </header>

    {/* Under Construction Popup */}
    {constructionPopup.show && (
      <div className="fixed inset-0 z-[2000] flex items-center justify-center bg-slate-900/20 backdrop-blur-sm px-4">
        <div className="w-full max-w-sm rounded-[1.5rem] bg-white p-6 shadow-2xl ring-1 ring-slate-200 animate-in fade-in zoom-in-95 duration-200">
          {constructionPopup.type === "message" ? (
            <MessageSystemArchitectForm onClose={() => setConstructionPopup({ ...constructionPopup, show: false })} />
          ) : (
            <>
              <h3 className="text-lg font-black tracking-tight text-slate-950">This page is under construction.</h3>
              <p className="mt-2 text-sm font-semibold text-slate-500">
                {constructionPopup.type === "admin" ? "Admin access will be enabled soon." : "Account creation will be enabled soon."}
              </p>
              <button
                onClick={() => setConstructionPopup({ ...constructionPopup, show: false })}
                className="mt-6 w-full rounded-xl bg-slate-950 py-3 text-sm font-black text-white transition active:scale-95 shadow-lg shadow-slate-900/10"
              >
                Understood
              </button>
            </>
          )}
        </div>
      </div>
    )}
    </>
  );
}
