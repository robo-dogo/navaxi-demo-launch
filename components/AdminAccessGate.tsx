"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import { usePathname } from "next/navigation";

const ADMIN_UNLOCK_KEY = "navaxi.demo.admin.unlocked.v1";

export default function AdminAccessGate() {
  const pathname = usePathname() || "";
  const [isReady, setIsReady] = useState(false);
  const [isUnlocked, setIsUnlocked] = useState(false);
  const [passcode, setPasscode] = useState("");
  const [message, setMessage] = useState("");

  const isProtectedRoute = useMemo(() => {
    return pathname.startsWith("/admin") || pathname.startsWith("/demo-admin");
  }, [pathname]);

  useEffect(() => {
    if (!isProtectedRoute) {
      setIsUnlocked(true);
      setIsReady(true);
      return;
    }

    const unlocked = window.sessionStorage.getItem(ADMIN_UNLOCK_KEY) === "1";
    setIsUnlocked(unlocked);
    setIsReady(true);
  }, [isProtectedRoute]);

  function handleUnlock(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const expected = process.env.NEXT_PUBLIC_DEMO_ADMIN_PASSCODE || "navaxi-admin";

    if (passcode.trim() !== expected) {
      setMessage("Incorrect passcode.");
      return;
    }

    window.sessionStorage.setItem(ADMIN_UNLOCK_KEY, "1");
    setIsUnlocked(true);
    setMessage("");
  }

  if (!isProtectedRoute || !isReady || isUnlocked) {
    return null;
  }

  return (
    <section className="fixed inset-0 z-[120] grid place-items-center bg-slate-950/92 p-4">
      <form
        onSubmit={handleUnlock}
        className="w-full max-w-md rounded-3xl border border-white/15 bg-slate-900 p-5 text-white shadow-2xl"
      >
        <p className="text-xs font-black uppercase tracking-[0.24em] text-amber-300">Admin Access</p>
        <h1 className="mt-2 text-2xl font-black">Enter demo passcode</h1>
        <p className="mt-2 text-sm font-semibold text-slate-300">
          This admin workspace is protected by demo access code.
        </p>

        <label className="mt-4 block text-xs font-black uppercase tracking-[0.14em] text-slate-400">
          Passcode
          <input
            type="password"
            value={passcode}
            onChange={(event) => setPasscode(event.target.value)}
            className="mt-1 w-full rounded-2xl border border-white/15 bg-slate-950 px-4 py-3 text-sm font-semibold text-white outline-none"
          />
        </label>

        {message ? (
          <p className="mt-3 rounded-xl bg-red-400/15 px-3 py-2 text-sm font-semibold text-red-200">
            {message}
          </p>
        ) : null}

        <button
          type="submit"
          className="mt-4 w-full rounded-2xl bg-amber-300 px-4 py-3 text-sm font-black text-slate-950"
        >
          Unlock Admin
        </button>
      </form>
    </section>
  );
}
