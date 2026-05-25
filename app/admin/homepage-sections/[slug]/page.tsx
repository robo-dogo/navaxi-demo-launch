import Link from "next/link";
import { notFound } from "next/navigation";
import { homepageSections } from "@/data/adminExpansion";

type HomepageSectionManagePageProps = {
  params: Promise<{
    slug: string;
  }>;
};

const statusClasses: Record<string, string> = {
  Locked: "bg-gray-100 text-gray-700 border-gray-200",
  Visible: "bg-green-100 text-green-700 border-green-200",
  Hidden: "bg-yellow-100 text-yellow-700 border-yellow-200",
};

function getStatusClass(status: string) {
  return statusClasses[status] || "bg-gray-100 text-gray-700 border-gray-200";
}

export default async function HomepageSectionManagePage({
  params,
}: HomepageSectionManagePageProps) {
  const { slug } = await params;
  const section = homepageSections.find((item) => item.slug === slug);

  if (!section) {
    notFound();
  }

  const sectionReadinessItems = [
    {
      label: "Linked Route",
      value: section.linkedRoute,
    },
    {
      label: "Button Text",
      value: section.buttonText,
    },
    {
      label: "Lead Routing",
      value: section.leadRouting,
    },
    {
      label: "Editable Controls",
      value: section.controls,
    },
  ];

  return (
    <main className="min-h-screen bg-gray-50 px-4 py-8 text-gray-900">
      <div className="mx-auto max-w-7xl">
        <div className="mb-6 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <p className="text-sm font-semibold text-blue-600">
              Homepage Section Management
            </p>
            <h1 className="text-3xl font-bold">{section.title}</h1>
            <p className="mt-2 max-w-4xl text-sm leading-6 text-gray-600">
              {section.description}
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            <Link
              href="/admin/homepage-sections"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Back to Sections
            </Link>

            <Link
              href="/admin/services"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Services
            </Link>

            <Link
              href="/admin/master-control/lead-routing"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Lead Routing
            </Link>

            <Link
              href="/admin/modules"
              className="rounded-xl border bg-white px-4 py-2 text-sm font-semibold shadow-sm hover:bg-gray-100"
            >
              Modules
            </Link>
          </div>
        </div>

        <section className="mb-6 grid gap-4 md:grid-cols-4">
          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Status</p>
            <span
              className={`mt-3 inline-flex rounded-full border px-3 py-1 text-xs font-bold ${getStatusClass(
                section.status
              )}`}
            >
              {section.status}
            </span>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Order</p>
            <p className="mt-2 text-3xl font-bold">{section.order}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Type</p>
            <p className="mt-2 text-lg font-bold">{section.type}</p>
          </div>

          <div className="rounded-2xl border bg-white p-5 shadow-sm">
            <p className="text-sm text-gray-500">Template</p>
            <p className="mt-2 text-lg font-bold">{section.template}</p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5">
          <h2 className="text-lg font-bold text-blue-900">
            Safe Homepage Section Boundary
          </h2>
          <p className="mt-2 text-sm leading-6 text-blue-800">
            This page controls section-level business variables only. Core
            branding, colors, visual identity, core layout, and marketplace
            transformation remain locked to the builder/framework-owner layer.
          </p>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Section Configuration</h2>

            <div className="mt-5 space-y-4">
              {sectionReadinessItems.map((item) => (
                <div key={item.label} className="rounded-xl bg-gray-50 p-4">
                  <p className="text-sm font-semibold">{item.label}</p>
                  <p className="mt-1 text-sm leading-6 text-gray-600">
                    {item.value}
                  </p>
                </div>
              ))}
            </div>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Safe Template Lock</h2>

            <p className="mt-3 text-sm leading-6 text-gray-600">
              Business owner controls should stay inside predefined safe
              templates. The owner can adjust business content and routing, but
              not rebuild the website identity from this screen.
            </p>

            <div className="mt-5 rounded-xl border border-green-100 bg-green-50 p-4">
              <p className="text-sm font-semibold text-green-900">Allowed</p>
              <p className="mt-1 text-sm leading-6 text-green-800">
                Visibility, copy, button text, linked route, order, and lead
                routing inside safe section rules.
              </p>
            </div>

            <div className="mt-4 rounded-xl border border-red-100 bg-red-50 p-4">
              <p className="text-sm font-semibold text-red-900">Blocked</p>
              <p className="mt-1 text-sm leading-6 text-red-800">
                Color scheme changes, brand transformation, core layout
                redesign, unrelated marketplace blocks, and builder-level
                template switching.
              </p>
            </div>
          </article>
        </section>

        <section className="mb-6 grid gap-4 lg:grid-cols-2">
          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Allowed Controls</h2>

            <ul className="mt-4 space-y-2">
              {section.allowedControls.map((control) => (
                <li
                  key={control}
                  className="rounded-xl bg-green-50 px-4 py-3 text-sm text-green-800"
                >
                  {control}
                </li>
              ))}
            </ul>
          </article>

          <article className="rounded-2xl border bg-white p-5 shadow-sm">
            <h2 className="text-xl font-bold">Blocked Controls</h2>

            <ul className="mt-4 space-y-2">
              {section.blockedControls.map((control) => (
                <li
                  key={control}
                  className="rounded-xl bg-red-50 px-4 py-3 text-sm text-red-800"
                >
                  {control}
                </li>
              ))}
            </ul>
          </article>
        </section>

        <section className="rounded-2xl border bg-white p-5 shadow-sm">
          <h2 className="text-xl font-bold">Section Actions</h2>

          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <button className="rounded-xl bg-blue-600 px-4 py-3 text-sm font-semibold text-white hover:bg-blue-700">
              Save Section Draft
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Toggle Visibility
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              Preview Homepage Block
            </button>

            <button className="rounded-xl border px-4 py-3 text-sm font-semibold hover:bg-gray-100">
              View Lead Routing
            </button>
          </div>
        </section>
      </div>
    </main>
  );
}
