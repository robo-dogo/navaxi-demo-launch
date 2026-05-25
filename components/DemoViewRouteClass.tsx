"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

export default function DemoViewRouteClass() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    const isDemoView = pathname === "/demo-view" || pathname.startsWith("/demo-view/");
    document.body.classList.toggle("navaxi-demo-view-route", isDemoView);

    return () => {
      document.body.classList.remove("navaxi-demo-view-route");
    };
  }, [pathname]);

  return null;
}
