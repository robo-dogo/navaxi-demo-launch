"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { usePathname } from "next/navigation";
import { properties } from "@/data/properties";
import { fetchCentralDemoListings } from "@/lib/demoCentralStore";
import { getCurrentSessionUser } from "@/lib/accountProfileStore";

type DemoMode = "grid" | "basic";

type CityOption = {
  name: string;
  count: number;
};


function normalizeCity(value: string) {
  return value.trim().toLowerCase().replace(/\s+/g, " ");
}

function parseCityFromLocation(value: string) {
  const clean = value.trim();
  if (!clean) return "";

  const parts = clean
    .split(",")
    .map((part) => part.trim())
    .filter(Boolean);

  if (parts.length < 2) return "";
  return parts[parts.length - 1] || "";
}

function extractCityFromListing(value: unknown) {
  if (!value || typeof value !== "object") return "";
  const record = value as Record<string, unknown>;

  const fromCity = ["city", "locationCity", "propertyCity"]
    .map((key) => record[key])
    .find((item) => typeof item === "string" && item.trim().length > 0) as string | undefined;

  if (fromCity) return fromCity.trim();

  const fromLocation = ["location", "address", "preferred_location"]
    .map((key) => record[key])
    .find((item) => typeof item === "string" && item.trim().length > 0) as string | undefined;

  if (!fromLocation) return "";
  return parseCityFromLocation(fromLocation);
}

function collectValidCities() {
  const uniqueMap = new Map<string, CityOption>();

  uniqueMap.set(normalizeCity("All Cities"), { name: "All Cities", count: 0 });

  for (const property of properties) {
    const raw = extractCityFromListing(property);
    if (!raw) continue;
    const key = normalizeCity(raw);
    const current = uniqueMap.get(key);

    if (current) {
      current.count += 1;
    } else {
      uniqueMap.set(key, { name: raw, count: 1 });
    }
  }

  return Array.from(uniqueMap.values()).sort((a, b) => {
    if (a.name === "All Cities") return -1;
    if (b.name === "All Cities") return 1;
    return a.name.localeCompare(b.name);
  });
}

function isDemoView(pathname: string) {
  return pathname === "/demo-view" || pathname.startsWith("/demo-view/");
}

function textOf(element: Element | null) {
  return element?.textContent?.trim().toLowerCase() || "";
}

function clickExistingModeButton(mode: DemoMode) {
  window.dispatchEvent(
    new CustomEvent("navaxi-demo-view-mode-change", {
      detail: {
        mode,
      },
    })
  );

  return true;
}
function markBasicCards() {
  const articles = Array.from(document.querySelectorAll<HTMLElement>("main article"));

  for (const article of articles) {
    const text = textOf(article);

    const looksBasic =
      text.includes("like") &&
      text.includes("share") &&
      text.includes("save") &&
      (text.includes("detail") || text.includes("details"));

    if (looksBasic) {
      article.classList.add("navaxi-demo-basic-card");
    }
  }
}

function hideCopiedNavbarPieces() {
  document.body.classList.add("navaxi-demo-view-five-slot-active");

  const candidates = Array.from(document.querySelectorAll<HTMLElement>("nav, header, section.fixed, div.fixed"));

  for (const item of candidates) {
    if (item.closest(".navaxi-demo-view-five-slot-navbar")) continue;
    if (item.closest(".navaxi-demo-view-local-promptbar")) continue;
    if (item.closest(".navaxi-existing-promptbar-demo-mount")) {
      item.classList.remove("navaxi-demo-view-hide-copied-topbar");
      continue;
    }

    const rect = item.getBoundingClientRect();
    if (rect.top < 96 && rect.height < 90) {
      item.classList.add("navaxi-demo-view-hide-copied-topbar");
    }
  }
}

function dispatchSelectedCity(city: string) {
  const clean = city.trim();

  window.dispatchEvent(
    new CustomEvent("navaxi-selected-city-change", {
      detail: {
        city: clean || "All Cities",
      },
    })
  );
}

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

export default function DemoViewFiveSlotNavbar() {
  const pathname = usePathname() || "/";
  const [mode, setMode] = useState<DemoMode>("grid");
  const [city, setCity] = useState("Goa");
  const [cityOpen, setCityOpen] = useState(false);
  const [menuOpen, setMenuOpen] = useState(false);
  const [isSignedIn, setIsSignedIn] = useState(false);
  const [cityOptions, setCityOptions] = useState<CityOption[]>([]);
  const accountLabel = isSignedIn ? "Account" : "Sign In";
  const listHref = isSignedIn ? "/demo-listing" : "/demo-accounts?next=/demo-listing";

  const visible = isDemoView(pathname);

  useEffect(() => {
    if (!visible) return;

    hideCopiedNavbarPieces();

    const timers = [
      window.setTimeout(hideCopiedNavbarPieces, 120),
      window.setTimeout(hideCopiedNavbarPieces, 600),
      window.setTimeout(() => {
        markBasicCards();
        dispatchSelectedCity(city);
      }, 700),
    ];

    return () => {
      timers.forEach((timer) => window.clearTimeout(timer));
      document.body.classList.remove("navaxi-demo-view-five-slot-active");
    };
  }, [visible]);

  useEffect(() => {
    if (!visible) return;

    getCurrentSessionUser()
      .then((user) => setIsSignedIn(Boolean(user)))
      .catch(() => setIsSignedIn(false));

    const savedMode = window.sessionStorage.getItem("navaxi.demoView.selectedMode.v1");
    if (savedMode === "basic" || savedMode === "grid") {
      setMode(savedMode);
    }

    const applyOptions = (options: CityOption[]) => {
      if (options.length === 0) {
        setCity("All Cities");
        window.localStorage.setItem("navaxi.selectedCity.v1", "All Cities");
        window.setTimeout(() => dispatchSelectedCity("All Cities"), 80);
        return;
      }

      const savedCity = window.localStorage.getItem("navaxi.selectedCity.v1");
      const cleaned = savedCity?.trim();
      const selected =
        cleaned && options.some((item) => normalizeCity(item.name) === normalizeCity(cleaned))
          ? cleaned
          : options[0].name;

      setCity(selected);
      window.localStorage.setItem("navaxi.selectedCity.v1", selected);
      window.setTimeout(() => dispatchSelectedCity(selected), 80);
    };

    const starterOptions = collectValidCities();
    const starterAllCount = starterOptions
      .filter((option) => option.name !== "All Cities")
      .reduce((sum, option) => sum + option.count, 0);
    const starterOptionsWithAllCount = starterOptions.map((option) =>
      option.name === "All Cities" ? { ...option, count: starterAllCount } : option
    );

    setCityOptions(starterOptionsWithAllCount);
    applyOptions(starterOptionsWithAllCount);

    fetchCentralDemoListings()
      .then((rows) => {
        const merged = new Map<string, CityOption>();

        for (const option of starterOptions) {
          merged.set(normalizeCity(option.name), { ...option });
        }

        for (const row of rows || []) {
          const raw = extractCityFromListing(row?.payload || row);
          if (!raw) continue;
          const key = normalizeCity(raw);
          const current = merged.get(key);
          if (current) current.count += 1;
          else merged.set(key, { name: raw, count: 1 });
        }

        const nextOptions = Array.from(merged.values()).sort((a, b) => {
          if (a.name === "All Cities") return -1;
          if (b.name === "All Cities") return 1;
          return a.name.localeCompare(b.name);
        });
        const allCount = nextOptions
          .filter((option) => option.name !== "All Cities")
          .reduce((sum, option) => sum + option.count, 0);
        const withAllCount = nextOptions.map((option) =>
          option.name === "All Cities" ? { ...option, count: allCount } : option
        );

        setCityOptions(withAllCount);
        applyOptions(withAllCount);
      })
      .catch(() => undefined);
  }, [visible]);

  if (!visible) return null;

  function switchMode(nextMode: DemoMode) {
    setMode(nextMode);
    window.sessionStorage.setItem("navaxi.demoView.selectedMode.v1", nextMode);
    clickExistingModeButton(nextMode);

    window.setTimeout(() => {
      markBasicCards();
      dispatchSelectedCity(city);
    }, 180);
  }

  function selectCity(nextCity: string) {
    setCity(nextCity);
    setCityOpen(false);
    window.localStorage.setItem("navaxi.selectedCity.v1", nextCity);

    window.setTimeout(() => dispatchSelectedCity(nextCity), 100);
  }

  return (
    <nav className="navaxi-demo-view-five-slot-navbar fixed inset-x-0 top-0 z-[500] border-0 bg-transparent px-2 py-2 text-blue-950 shadow-none backdrop-blur-0">
      <div className="grid w-full grid-cols-[minmax(72px,1fr)_70px_minmax(120px,1fr)_44px] items-center gap-1 sm:grid-cols-[minmax(108px,1fr)_78px_92px_74px_74px_48px]">
        <Link
          href="/"
          className="truncate pl-1 text-left text-[14px] font-black tracking-tight text-blue-950 sm:text-base"
          aria-label="Navaxi AI"
        >
          Navaxi
        </Link>

        <div className="mx-auto flex h-9 w-[68px] items-center justify-center overflow-hidden rounded-full border border-blue-900/15 bg-white/70 p-1 sm:w-[74px]">
          <button
            type="button"
            onClick={() => switchMode("grid")}
            className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
              mode === "grid" ? "bg-emerald-300 text-slate-950" : "text-blue-950"
            }`}
            aria-label="Grid view"
          >
            <GridIcon />
          </button>
          <button
            type="button"
            onClick={() => switchMode("basic")}
            className={`grid h-7 w-7 place-items-center rounded-full transition active:scale-95 ${
              mode === "basic" ? "bg-emerald-300 text-slate-950" : "text-blue-950"
            }`}
            aria-label="List view"
          >
            <ListIcon />
          </button>
        </div>

        <div className="relative mx-auto w-full">
          <button
            type="button"
            onClick={() => setCityOpen((current) => !current)}
            className="h-9 w-full rounded-full border border-blue-900/15 bg-white/70 px-3 text-[10px] font-black uppercase tracking-[0.06em] text-blue-950 active:scale-95 sm:text-[11px]"
            title={city}
          >
            <span className="block overflow-hidden text-ellipsis whitespace-nowrap">{city}</span>
          </button>

          {cityOpen ? (
            <div className="absolute right-0 mt-2 w-40 overflow-hidden rounded-2xl border border-blue-900/15 bg-white/95 p-1 shadow-2xl shadow-slate-900/20 z-[999]">
              {cityOptions.map((option) => (
                <button
                  key={option.name}
                  type="button"
                  onClick={() => selectCity(option.name)}
                  className={`block w-full rounded-xl px-3 py-2 text-left text-[11px] font-black uppercase tracking-[0.1em] ${
                    option.name === city
                      ? "bg-emerald-300 text-slate-950"
                      : "text-blue-950 hover:bg-blue-50"
                  }`}
                >
                  {option.name} ({option.count})
                </button>
              ))}
            </div>
          ) : null}
        </div>

        <Link
          href="/demo-accounts"
          className="mx-auto hidden h-9 w-full place-items-center rounded-full border border-blue-900/15 bg-white/70 px-2 text-[10px] font-black uppercase tracking-[0.1em] text-blue-950 active:scale-95 sm:grid sm:text-[11px]"
        >
          {accountLabel}
        </Link>

        <Link
          href={listHref}
          className="mx-auto hidden h-9 w-full place-items-center rounded-full border border-blue-900/15 bg-white/70 px-2 text-[10px] font-black uppercase tracking-[0.1em] text-blue-950 active:scale-95 sm:grid sm:text-[11px]"
        >
          List
        </Link>

        <div className="relative ml-auto">
          <button
            type="button"
            onClick={() => setMenuOpen((current) => !current)}
            className="grid h-9 w-9 place-items-center rounded-full border border-blue-900/15 bg-white/70 text-blue-950 active:scale-95"
            aria-label="Menu"
          >
            <MenuIcon />
          </button>

          {menuOpen ? (
            <div className="absolute right-0 mt-2 w-44 overflow-hidden rounded-2xl border border-blue-900/15 bg-white/95 p-1 text-blue-950 shadow-2xl shadow-slate-900/20 z-[999]">
              {[
                [accountLabel, "/demo-accounts"],
                ["List", listHref],
                ["Browse", "/demo-view"],
                ["Consultant Workspace", "/consultant-workspace"],
                ["Admin", "/admin"],
                ["Contact", "/contact#consultation"],
                ["Platform/Home", "/"],
              ].map(([label, href]) => (
                <Link
                  key={href}
                  href={href}
                  className="block rounded-xl px-3 py-2 text-[11px] font-black uppercase tracking-[0.1em] hover:bg-blue-50"
                  onClick={() => setMenuOpen(false)}
                >
                  {label}
                </Link>
              ))}
            </div>
          ) : null}
        </div>
      </div>
    </nav>
  );
}
