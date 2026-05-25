"use client";

import { useEffect, useRef } from "react";
import { usePathname } from "next/navigation";
import { saveDemoEvent } from "@/lib/demoEventStore";

type DemoEventTrackerProps = {
  mode?: string;
  actorRole?: string;
};

function inferPageMode(pathname: string) {
  if (pathname.includes("fullscreen")) return "fullscreen";
  if (pathname.includes("admin")) return "admin";
  if (pathname.includes("vault")) return "vault";
  if (pathname.includes("listing")) return "listing";
  if (pathname.includes("shellpage")) return "shellpage";
  if (pathname.includes("accounts")) return "accounts";
  return "page";
}

export default function DemoEventTracker({
  mode,
  actorRole = "unknown",
}: DemoEventTrackerProps) {
  const pathname = usePathname();
  const lastPath = useRef("");

  useEffect(() => {
    if (!pathname || lastPath.current === pathname) return;

    lastPath.current = pathname;

    void saveDemoEvent({
      event_type: "page_opened",
      page: pathname,
      mode: mode || inferPageMode(pathname),
      journey: "demo_workspace",
      stage: "page_entry",
      actor_role: actorRole,
      metadata: {
        source: "DemoEventTracker",
      },
    }).catch((error) => {
      console.error("Demo page event failed:", error);
    });
  }, [pathname, mode, actorRole]);

  return null;
}
