"use client";

import { MouseEvent, PointerEvent } from "react";
import { usePathname } from "next/navigation";
import PublicAIShell from "@/components/PublicAIShell";

const visibleRoutes = [
  "/",
  "/create-account",
  "/demo-accounts",
  "/demo-listing",
  "/list-property",
  "/build-project",
  "/support",
  "/demo-readiness",

  "/demo-vault",
  "/consultant-workspace",
  "/demo-edit-listing",
  "/contact",
  "/demo-view",
];

const protectedRoutes = [
  "/shellpage",
  "/demo-fullscreen",
  "/admin",
  "/demo-admin",
  "/demo-admin-data-tools",
  "/demo-analytics",
  "/properties",
  "/property",
  "/basic-view",
  "/api",
];

function matchesRoute(pathname: string, route: string) {
  if (route === "/") return pathname === "/";
  return pathname === route || pathname.startsWith(`${route}/`);
}

function shouldShowPromptbar(pathname: string) {
  const protectedMatch = protectedRoutes.some((route) => matchesRoute(pathname, route));
  if (protectedMatch) return false;

  return visibleRoutes.some((route) => matchesRoute(pathname, route));
}

function guardPromptbarClick(
  event: MouseEvent<HTMLDivElement> | PointerEvent<HTMLDivElement>
) {
  const target = event.target as HTMLElement | null;
  if (!target) return;

  const insideForm = target.closest("form");
  const insideInput = target.closest("input, textarea, select");

  if (insideForm || insideInput) {
    return;
  }

  const possibleToggle = target.closest(
    'button, [role="button"], [aria-label*="chat" i], [aria-label*="assistant" i], [title*="chat" i], [title*="assistant" i]'
  );

  if (possibleToggle) {
    event.preventDefault();
    event.stopPropagation();
  }
}

export default function ExistingPromptbarDemoMount() {
  const pathname = usePathname() || "/";

  if (!shouldShowPromptbar(pathname)) return null;

  return (
    <div
      className="navaxi-existing-promptbar-demo-mount"
      onClickCapture={guardPromptbarClick}
      onPointerDownCapture={guardPromptbarClick}
    >
      <PublicAIShell placeholder="Ask Navaxi..." />
    </div>
  );
}


