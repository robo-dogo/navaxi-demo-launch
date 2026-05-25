"use client";

import { usePathname } from "next/navigation";

export default function UnderConstructionNotice() {
  const pathname = usePathname() || "";

  const hideOnAdminRoutes =
    pathname.startsWith("/admin") ||
    pathname.startsWith("/demo-admin") ||
    pathname.startsWith("/demo-admin-hub") ||
    pathname.startsWith("/demo-admin-data-tools");
  const isDemoView = pathname === "/demo-view" || pathname.startsWith("/demo-view/");

  if (hideOnAdminRoutes) {
    return null;
  }

  return (
    <div
      className={`mx-auto w-full max-w-7xl px-4 pt-2 sm:px-6 ${
        isDemoView
          ? "sticky top-[7.15rem] z-[114] bg-[#f8fafc]/95 py-1 backdrop-blur"
          : ""
      }`}
    >
      <p className="text-center text-xs font-semibold text-slate-500 dark:text-slate-400">
        This website is under construction.
      </p>
    </div>
  );
}
