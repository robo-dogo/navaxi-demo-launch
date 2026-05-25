"use client";

import { useEffect, useMemo, useState } from "react";
import { getSupabaseBrowserClient } from "@/lib/supabaseBrowserClient";

function safeNext(value: string | null) {
  if (!value) return null;
  const trimmed = value.trim();
  return trimmed.startsWith("/") ? trimmed : null;
}

export default function AuthCallbackPage() {
  const [message, setMessage] = useState("Completing sign-in...");

  const fallbackHref = useMemo(() => {
    if (typeof window === "undefined") return "/demo-accounts";
    const params = new URLSearchParams(window.location.search);
    return safeNext(params.get("next")) || "/demo-accounts";
  }, []);

  useEffect(() => {
    let active = true;

    async function completeAuth() {
      const supabase = getSupabaseBrowserClient();

      try {
        const url = new URL(window.location.href);
        const code = url.searchParams.get("code");

        if (code) {
          const { error } = await supabase.auth.exchangeCodeForSession(code);
          if (error) throw error;
        }

        const hashParams = new URLSearchParams(url.hash.startsWith("#") ? url.hash.slice(1) : "");
        const accessToken = hashParams.get("access_token");
        const refreshToken = hashParams.get("refresh_token");

        if (accessToken && refreshToken) {
          const { error } = await supabase.auth.setSession({
            access_token: accessToken,
            refresh_token: refreshToken,
          });
          if (error) throw error;
        }

        const { data, error } = await supabase.auth.getSession();
        if (error) throw error;

        const nextParam = safeNext(url.searchParams.get("next"));

        if (active) {
          if (data.session?.user) {
            setMessage("Authentication completed. Redirecting...");
          } else {
            setMessage("Authentication callback completed. Redirecting...");
          }
        }

        window.location.replace(nextParam || "/demo-accounts");
      } catch (error) {
        if (!active) return;
        setMessage(error instanceof Error ? error.message : "Authentication callback failed.");
        window.setTimeout(() => {
          window.location.replace(fallbackHref);
        }, 1400);
      }
    }

    completeAuth();

    return () => {
      active = false;
    };
  }, [fallbackHref]);

  return (
    <main className="min-h-screen bg-slate-100 px-4 py-8 text-slate-950">
      <section className="mx-auto max-w-xl rounded-[1.5rem] bg-white p-6 shadow-sm ring-1 ring-slate-200">
        <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">Auth Callback</p>
        <h1 className="mt-2 text-2xl font-black tracking-tight">Finishing your session</h1>
        <p className="mt-3 text-sm font-semibold text-slate-600">{message}</p>
      </section>
    </main>
  );
}
