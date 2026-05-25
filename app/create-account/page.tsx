import Link from "next/link";

type CreateAccountPageProps = {
  searchParams: Promise<{ intent?: string; next?: string }>;
};

const accountPaths = [
  {
    title: "Find Property",
    body: "Browse properties, save favorites, and continue from your account workspace.",
    href: "/demo-accounts",
    intent: "find_property",
  },
  {
    title: "List / Sell",
    body: "Create listing workflows and manage property posting from one account.",
    href: "/demo-accounts",
    intent: "list_property",
  },
  {
    title: "Get Work Done",
    body: "Request property-related support and services from your workspace.",
    href: "/demo-accounts",
    intent: "get_work_done",
  },
  {
    title: "Offer Services",
    body: "Offer skills and services while keeping the same account identity.",
    href: "/demo-accounts",
    intent: "offer_services",
  },
  {
    title: "Join as Consultant",
    body: "Join consultant workflows using your existing account and identity.",
    href: "/demo-accounts",
    intent: "join_consultant",
  },
  {
    title: "Build a Project",
    body: "Start project planning and execution from the build project workspace.",
    href: "/build-project",
  },
];

function makePathHref(path: { href: string; intent?: string }, nextRoute: string | null) {
  const params = new URLSearchParams();

  if (path.intent) {
    params.set("intent", path.intent);
  }

  if (nextRoute && path.href === "/demo-accounts") {
    params.set("next", nextRoute);
  }

  const query = params.toString();
  return query ? `${path.href}?${query}` : path.href;
}

export default async function CreateAccountPage({ searchParams }: CreateAccountPageProps) {
  const params = await searchParams;
  const nextParam = params.next?.trim();
  const nextRoute = nextParam?.startsWith("/") ? nextParam : null;

  return (
    <main className="min-h-screen bg-white px-3 py-4 text-slate-950 sm:px-4 md:px-6">
      <section className="mx-auto max-w-6xl">
        <div className="rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
          <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
            Create Account
          </p>
          <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
            Choose how you want to use Navaxi.
          </h1>
          <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 md:text-base">
            For this demo, account creation opens a simple workspace path.
            Full login, verification, and permissions will be expanded after feedback.
          </p>
        </div>

        <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {accountPaths.map((path) => (
            <Link
              key={path.title}
              href={makePathHref(path, nextRoute)}
              className="rounded-[1.15rem] border border-slate-200 bg-white p-3 shadow-sm transition active:scale-[0.99]"
            >
              <div className="mb-2 grid h-8 w-8 place-items-center rounded-xl bg-emerald-100 text-xs font-black text-emerald-700">
                GO
              </div>
              <h2 className="text-sm font-black leading-5">{path.title}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">
                {path.body}
              </p>
            </Link>
          ))}
        </div>
      </section>
    </main>
  );
}
