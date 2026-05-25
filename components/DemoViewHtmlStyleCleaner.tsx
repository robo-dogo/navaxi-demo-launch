"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function clearHtmlScrollLocks() {
  const html = document.documentElement;

  html.style.removeProperty("overflow");
  html.style.removeProperty("overflow-y");
  html.style.removeProperty("overscroll-behavior");
  html.style.removeProperty("overscroll-behavior-y");
  html.style.removeProperty("height");
  html.style.removeProperty("position");
  html.style.removeProperty("touch-action");

  // If no inline styles remain, remove the empty style attribute completely.
  if ((html.getAttribute("style") || "").trim() === "") {
    html.removeAttribute("style");
  }
}

export default function DemoViewHtmlStyleCleaner() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    if (!isDemoView(pathname)) return;

    clearHtmlScrollLocks();

    const timers = [
      window.setTimeout(clearHtmlScrollLocks, 100),
      window.setTimeout(clearHtmlScrollLocks, 500),
      window.setTimeout(clearHtmlScrollLocks, 1200),
    ];

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
    };
  }, [pathname]);

  return null;
}
