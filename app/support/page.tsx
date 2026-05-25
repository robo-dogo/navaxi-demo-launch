import Link from "next/link";

export default function SupportPage() {
  return (
    <main className="min-h-screen bg-white px-3 py-4 text-slate-950 sm:px-4 md:px-6">
      <section className="mx-auto max-w-5xl rounded-[1.5rem] border border-slate-200 bg-white p-4 shadow-sm md:p-6">
        <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
          Support
        </p>
        <h1 className="mt-2 text-2xl font-black tracking-tight md:text-4xl">
          Need help with a listing or workspace?
        </h1>
        <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-slate-600 md:text-base">
          For the first demo, support is handled directly by the Navaxi team.
          This page prevents dead links and gives users a clear place to return
          if they need help.
        </p>

        <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
          {[
            ["Listing help", "Use this if a property is incomplete or needs correction."],
            ["Account help", "Use this if a consultant workspace is not opening."],
            ["Data help", "Use this if a saved listing is not visible."],
            ["Demo feedback", "Use this to report confusing or missing UI."],
          ].map(([title, body]) => (
            <article key={title} className="rounded-[1.15rem] border border-slate-200 bg-slate-50 p-3">
              <h2 className="text-sm font-black">{title}</h2>
              <p className="mt-2 text-xs font-semibold leading-5 text-slate-500">{body}</p>
            </article>
          ))}
        </div>

        <div className="mt-5 flex flex-wrap gap-2">
          <Link href="/demo-listing" className="rounded-xl bg-slate-950 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-white">
            Create Listing
          </Link>
          <Link href="/consultant-workspace" className="rounded-xl bg-emerald-300 px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-950">
            Open Workspace
          </Link>
          <Link href="/" className="rounded-xl border border-slate-200 bg-white px-4 py-2 text-xs font-black uppercase tracking-[0.12em] text-slate-700">
            Back Home
          </Link>
        </div>
      </section>
    </main>
  );
}




