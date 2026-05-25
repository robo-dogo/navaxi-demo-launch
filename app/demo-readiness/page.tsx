import Link from "next/link";

const primaryLinks = [
  {
    href: "/demo-view",
    label: "Demo View",
    helper: "Public visual demo: grid, basic view, and detail preview.",
    tag: "VIEW",
  },
  {
    href: "/create-account",
    label: "Create Account",
    helper: "Start with a calm role/workspace entry.",
    tag: "START",
  },
  {
    href: "/consultant-workspace",
    label: "Consultant Workspace",
    helper: "Review, edit, and manage demo listings.",
    tag: "WORK",
  },
  {
    href: "/demo-listing",
    label: "Upload Listing",
    helper: "Add a property into the shared demo vault.",
    tag: "POST",
  },
  {
    href: "/",
    label: "Browse Listings",
    helper: "View the common public feed.",
    tag: "FEED",
  },
  {
    href: "/demo-vault",
    label: "Demo Vault",
    helper: "Check saved listings and demo records.",
    tag: "VAULT",
  },
  {
    href: "/build-project",
    label: "Build Project",
    helper: "Presentation page for the project expansion.",
    tag: "BUILD",
  },
  {
    href: "/support",
    label: "Support",
    helper: "Fallback help page for demo users.",
    tag: "HELP",
  },
];

const checks = [
  "Chatbot disabled from regular demo pages",
  "Promptbar behaves as search/input bar",
  "Fullscreen hidden from public demo navigation",
  "Consultant can open workspace",
  "Consultant can upload listing",
  "Consultant can edit listing",
  "Listings appear in shared demo space",
  "Build Project page opens",
];

export default function DemoReadinessPage() {
  return (
    <main className="min-h-screen bg-white px-3 pb-24 pt-28 text-slate-950 sm:px-4 md:px-6 md:pt-32">
      <section className="mx-auto max-w-7xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
            Demo Readiness
          </p>
          <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
            Regular website demo path.
          </h1>
          <p className="mt-2 max-w-3xl text-sm font-semibold leading-6 text-slate-600">
            This demo is intentionally calm: create account, open consultant workspace,
            upload listing, edit listing, browse listings, and share property information.
            Chatbot and fullscreen experiences are kept out of the first presentation.
          </p>
        </div>

        <section className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {primaryLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className="rounded-[1.15rem] border border-slate-200 bg-white p-3 shadow-sm transition active:scale-[0.99]"
            >
              <div className="mb-2 inline-flex rounded-xl bg-slate-950 px-2.5 py-1 text-[10px] font-black text-white">
                {link.tag}
              </div>
              <h2 className="text-sm font-black leading-5">{link.label}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">
                {link.helper}
              </p>
            </Link>
          ))}
        </section>

        <details className="mt-4 rounded-[1.25rem] border border-slate-200 bg-slate-50 p-4">
          <summary className="cursor-pointer text-sm font-black">
            Demo promise for first testers
          </summary>
          <p className="mt-3 text-sm font-semibold leading-6 text-slate-600">
            The first demo is not a full AI product launch. It is a practical website
            workflow for real-estate people to collect listings, organize property
            information, review records, and share listing details.
          </p>
        </details>

        <section className="mt-4 rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm">
          <h2 className="text-lg font-black">Final quick checks</h2>
          <div className="mt-3 grid grid-cols-2 gap-2 md:grid-cols-4">
            {checks.map((check) => (
              <div
                key={check}
                className="rounded-2xl border border-emerald-100 bg-emerald-50 p-3 text-xs font-bold leading-5 text-emerald-900"
              >
                {check}
              </div>
            ))}
          </div>
        </section>
      </section>
    </main>
  );
}

