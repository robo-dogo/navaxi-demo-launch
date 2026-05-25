"use client";

import { useEffect } from "react";
import { usePathname } from "next/navigation";

/**
 * Target only regular frontend journey / form / information-exchange pages.
 * Keep this allowlist narrow for safety.
 *
 * Add future journey pages here only after visual review.
 */
const targetPrefixes = [
  "/list-property",
  "/demo-listing",
  "/create-account",
  "/demo-accounts",
  "/build-project",
  "/contact",
  "/support",
];

/**
 * Double-lock exclusions.
 * Even if a route is accidentally added above later, these stay protected.
 */
const protectedPrefixes = [
  "/",
  "/browse",
  "/properties",
  "/property",
  "/basic",
  "/basic-view",
  "/tiles",
  "/shellpage",
  "/demo-fullscreen",
  "/admin",
  "/demo-admin",
  "/demo-admin-data-tools",
  "/demo-analytics",
  "/demo-vault",
  "/api",
];

function matchesPrefix(pathname: string, prefix: string) {
  return pathname === prefix || pathname.startsWith(`${prefix}/`);
}

export default function FrontendJourneyUiRouteClass() {
  const pathname = usePathname() || "/";

  useEffect(() => {
    const isTarget = targetPrefixes.some((prefix) => matchesPrefix(pathname, prefix));

    const isProtected =
      pathname === "/" ||
      protectedPrefixes.some((prefix) => {
        if (prefix === "/") return pathname === "/";
        return matchesPrefix(pathname, prefix);
      });

    const shouldApply = isTarget && !isProtected;

    document.body.classList.toggle("navaxi-frontend-journey-ui", shouldApply);

    return () => {
      document.body.classList.remove("navaxi-frontend-journey-ui");
    };
  }, [pathname]);

  return null;
}
