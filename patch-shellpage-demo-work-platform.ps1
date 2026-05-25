$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-demo-work-platform-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-demo-work-platform-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Expand shellpage mode type only.
$content = $content.Replace(
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved";',
  'type ShellMode = "browse" | "listing" | "detail" | "regularDetail" | "chat" | "saved" | "contact" | "legal" | "inbox" | "notice" | "maintenance" | "notFound" | "signIn" | "workspace";'
)

# 2) Replace mode selector with demo/work-platform modes.
$oldModesPattern = '(?s)const businessModes: Array<\{ id: ShellMode; label: string; short: string \}> = \[.*?\];'

$newModes = @'
const businessModes: Array<{ id: ShellMode; label: string; short: string }> = [
  { id: "browse", label: "Browse", short: "B" },
  { id: "listing", label: "Post", short: "P" },
  { id: "detail", label: "Detail", short: "D" },
  { id: "regularDetail", label: "Regular", short: "R" },
  { id: "contact", label: "Contact", short: "C" },
  { id: "legal", label: "Legal", short: "L" },
  { id: "inbox", label: "Inbox", short: "I" },
  { id: "notice", label: "Notice", short: "N" },
  { id: "signIn", label: "Sign In", short: "S" },
  { id: "workspace", label: "Work", short: "W" },
];
'@

if (-not [regex]::IsMatch($content, $oldModesPattern)) {
  throw "Could not find businessModes block. Stop before patching."
}
$content = [regex]::Replace($content, $oldModesPattern, $newModes, 1)

# 3) Replace pageVersionConfig with full demo config.
$oldConfigPattern = '(?s)type PageVersionMode = "both" \| "aiOnly" \| "pageOnly";\s*const pageVersionConfig: Record<.*?\n\};'

$newConfig = @'
type PageVersionMode = "both" | "aiOnly" | "pageOnly";

const pageVersionConfig: Record<
  ShellMode,
  {
    label: string;
    pageTitle: string;
    aiTitle: string;
    versionMode: PageVersionMode;
  }
> = {
  browse: {
    label: "Browse",
    pageTitle: "Regular property feed",
    aiTitle: "AI Browse",
    versionMode: "both",
  },
  listing: {
    label: "Post Listing",
    pageTitle: "Regular listing form",
    aiTitle: "AI Listing",
    versionMode: "both",
  },
  detail: {
    label: "Property Detail",
    pageTitle: "Regular property detail",
    aiTitle: "AI Detail",
    versionMode: "both",
  },
  regularDetail: {
    label: "Regular Detail",
    pageTitle: "Regular property detail",
    aiTitle: "AI comparison view",
    versionMode: "both",
  },
  chat: {
    label: "Chat",
    pageTitle: "Regular support/contact page",
    aiTitle: "AI Chat",
    versionMode: "both",
  },
  saved: {
    label: "Saved",
    pageTitle: "Regular saved properties page",
    aiTitle: "AI Saved",
    versionMode: "both",
  },
  contact: {
    label: "Contact",
    pageTitle: "Contact and consultation page",
    aiTitle: "AI consultation assistant",
    versionMode: "both",
  },
  legal: {
    label: "Legal",
    pageTitle: "Legal guide and platform policies",
    aiTitle: "AI legal clarity guide",
    versionMode: "both",
  },
  inbox: {
    label: "Inbox",
    pageTitle: "Messages and conversations",
    aiTitle: "AI conversation memory",
    versionMode: "both",
  },
  notice: {
    label: "Notice",
    pageTitle: "Important notices and updates",
    aiTitle: "AI notice explainer",
    versionMode: "both",
  },
  maintenance: {
    label: "Maintenance",
    pageTitle: "Service temporarily unavailable",
    aiTitle: "AI status assistant",
    versionMode: "both",
  },
  notFound: {
    label: "404",
    pageTitle: "Page not found",
    aiTitle: "AI route helper",
    versionMode: "both",
  },
  signIn: {
    label: "Sign In",
    pageTitle: "Role-based sign in",
    aiTitle: "AI onboarding guide",
    versionMode: "both",
  },
  workspace: {
    label: "Workspace",
    pageTitle: "Team workspace",
    aiTitle: "AI work organizer",
    versionMode: "both",
  },
};
'@

if (-not [regex]::IsMatch($content, $oldConfigPattern)) {
  throw "Could not find pageVersionConfig block. Stop before patching."
}
$content = [regex]::Replace($content, $oldConfigPattern, $newConfig, 1)

# 4) Add demo listing + role state after messages useState.
$stateAnchor = @'
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: "welcome",
      role: "assistant",
      text:
        "Shellpage law: promptbar and chatbot panel share one fixed shell layer. Only inner payloads scroll.",
    },
  ]);
'@

$stateReplacement = @'
  const [messages, setMessages] = useState<ChatMessage[]>([
    {
      id: "welcome",
      role: "assistant",
      text:
        "Shellpage law: promptbar and chatbot panel share one fixed shell layer. Only inner payloads scroll.",
    },
  ]);

  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);
  const [activeRole, setActiveRole] = useState("Property Owner");
'@

if ($content.Contains($stateAnchor) -and $content -notmatch "const \[demoListings") {
  $content = $content.Replace($stateAnchor, $stateReplacement)
}

# 5) Use combinedProperties so demo-created listings appear in browse/detail.
$selectedBlockPattern = '(?s)  const selectedProperty =\s*shellProperties\.find\(.*?\|\|\s*shellProperties\[0\];'

$selectedReplacement = @'
  const combinedProperties = [...demoListings, ...shellProperties];

  const selectedProperty =
    combinedProperties.find((property) => String(property.id) === selectedPropertyId) ||
    combinedProperties[0];
'@

if (-not [regex]::IsMatch($content, $selectedBlockPattern)) {
  throw "Could not find selectedProperty block. Stop before patching."
}
$content = [regex]::Replace($content, $selectedBlockPattern, $selectedReplacement, 1)

$content = $content.Replace('shellProperties.slice(0, 12)', 'combinedProperties.slice(0, 12)')
$content = $content.Replace('shellProperties.slice(0, 10)', 'combinedProperties.slice(0, 10)')
$content = $content.Replace('shellProperties.slice(0, 8)', 'combinedProperties.slice(0, 8)')
$content = $content.Replace('shellProperties.slice(0, 3)', 'combinedProperties.slice(0, 3)')

# 6) Add demo listing submit function before renderBrowseMode.
$renderBrowseAnchor = @'
  function renderBrowseMode() {
'@

$demoSubmitFunction = @'
  function handleDemoListingSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const formData = new FormData(event.currentTarget);

    const title = String(formData.get("title") || "Demo property").trim();
    const location = String(formData.get("location") || "Demo location").trim();
    const price = String(formData.get("price") || "On request").trim();
    const type = String(formData.get("type") || "Property").trim();
    const description = String(formData.get("description") || "Demo listing created from Shellpage.").trim();

    const newListing: ShellProperty = {
      id: `demo-${Date.now()}`,
      title,
      location,
      city: location,
      price,
      type,
      bedrooms: String(formData.get("bedrooms") || "2"),
      area: String(formData.get("area") || "1200 sq.ft"),
      image: "/property1.jpg",
      description,
      status: "Demo visible",
    };

    setDemoListings((current) => [newListing, ...current]);
    setSelectedPropertyId(String(newListing.id));
    setActiveMode("detail");
    setIsOpen(true);

    event.currentTarget.reset();
  }

'@

if (-not $content.Contains($renderBrowseAnchor)) {
  throw "Could not find renderBrowseMode anchor. Stop before patching."
}
if ($content -notmatch "handleDemoListingSubmit") {
  $content = $content.Replace($renderBrowseAnchor, $demoSubmitFunction + $renderBrowseAnchor)
}

# 7) Replace renderListingMode with demo posting form + category outline.
$listingPattern = '(?s)  function renderListingMode\(\) \{.*?\n  function renderDetailMode\(\) \{'

$newListing = @'
  function renderListingMode() {
    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-emerald-300 p-3 text-slate-950">
          <p className="text-[10px] font-black uppercase tracking-[0.22em]">
            Demo listing payload
          </p>
          <h2 className="mt-1 text-lg font-black">
            Add a property and watch it enter the feed
          </h2>
          <p className="mt-1 text-xs font-bold text-slate-700">
            Demo storage is local for now. The emotional flow is post → feed → detail → share.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <form onSubmit={handleDemoListingSubmit} className="grid gap-2 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <input name="title" required placeholder="Property title" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
            <input name="location" required placeholder="Location / city" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
            <div className="grid grid-cols-2 gap-2">
              <input name="price" placeholder="Price" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
              <input name="type" placeholder="Type e.g. Flat" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
            </div>
            <div className="grid grid-cols-2 gap-2">
              <input name="bedrooms" placeholder="Bedrooms" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
              <input name="area" placeholder="Area" className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
            </div>
            <textarea name="description" placeholder="Short description" rows={3} className="resize-none rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none" />
            <button type="submit" className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950 shadow-lg transition active:scale-95">
              Post demo listing
            </button>
          </form>

          <div className="mt-3 grid gap-2">
            {["Property", "Hotel", "B&B", "PG / Hostel", "Service", "Commercial"].map((item) => (
              <div key={item} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <h3 className="text-sm font-black text-white">{item}</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Future intake: fields, media rules, AI checks, human verification, approval.
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderDetailMode() {
'@

if (-not [regex]::IsMatch($content, $listingPattern)) {
  throw "Could not find renderListingMode block. Stop before patching."
}
$content = [regex]::Replace($content, $listingPattern, $newListing, 1)

# 8) Replace renderPageCanvas with modular regular page views.
$pageCanvasPattern = '(?s)  function renderPageCanvas\(\) \{.*?\n  const composer = \('

$newPageCanvas = @'
  function renderPageCanvas() {
    const config = pageVersionConfig[activeMode];

    if (activeMode === "browse") {
      return (
        <div className="grid gap-4">
          <div className="flex flex-wrap items-end justify-between gap-3">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular browse page
              </p>
              <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
                Property feed outside the AI shell
              </h2>
              <p className="mt-2 text-sm font-semibold text-slate-500">
                Demo listings posted from AI List appear here first.
              </p>
            </div>
            <span className="rounded-full bg-slate-950 px-4 py-2 text-xs font-black text-white">
              {combinedProperties.length} listings
            </span>
          </div>

          <div className="grid grid-cols-2 gap-3 md:grid-cols-3 lg:grid-cols-4">
            {combinedProperties.slice(0, 8).map((property) => (
              <button
                key={String(property.id)}
                type="button"
                onClick={() => openProperty(property)}
                className="group overflow-hidden rounded-[1.4rem] bg-white text-left shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-0.5 hover:shadow-xl"
              >
                <img
                  src={normalizeImageSrc(property.image)}
                  alt={safeText(property.title) || "Property"}
                  className="h-40 w-full object-cover transition duration-500 group-hover:scale-105"
                />
                <div className="p-3">
                  <h3 className="truncate text-sm font-black text-slate-950">
                    {safeText(property.title) || "Property"}
                  </h3>
                  <p className="mt-1 truncate text-xs font-semibold text-slate-500">
                    {safeText(property.location) || safeText(property.city)}
                  </p>
                </div>
              </button>
            ))}
          </div>
        </div>
      );
    }

    if (activeMode === "listing") {
      return (
        <div className="grid gap-4">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Regular listing page
            </p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
              Full-page listing form outline
            </h2>
            <p className="mt-2 max-w-2xl text-sm font-semibold leading-6 text-slate-500">
              This is the normal website version. The same listing system can render as AI flow,
              full form, or carousel journey.
            </p>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {["Property", "Hotel", "B&B", "PG / Hostel", "Service", "Commercial"].map((item) => (
              <div key={item} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Intake module
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{item}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Guided fields, media standards, verification, support, and approval.
                </p>
              </div>
            ))}
          </div>
        </div>
      );
    }

    if ((activeMode === "detail" || activeMode === "regularDetail") && selectedProperty) {
      const sharePath = `/shellpage?demoProperty=${encodeURIComponent(String(selectedProperty.id))}`;

      return (
        <div className="overflow-hidden rounded-[1.7rem] bg-[#f8fafc] shadow-inner ring-1 ring-slate-200">
          <img
            src={normalizeImageSrc(selectedProperty.image)}
            alt={safeText(selectedProperty.title) || "Property detail"}
            className="h-64 w-full object-cover md:h-80"
          />

          <div className="grid gap-5 p-4 md:grid-cols-[1fr_20rem] md:p-6">
            <div>
              <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
                Regular property detail
              </p>

              <h2 className="mt-2 text-3xl font-black tracking-tight">
                {safeText(selectedProperty.title) || "Selected property"}
              </h2>

              <p className="mt-2 text-sm font-semibold text-slate-500">
                {safeText(selectedProperty.location) || safeText(selectedProperty.city)}
              </p>

              <div className="mt-4 grid grid-cols-2 gap-2 md:grid-cols-4">
                {[
                  ["Price", safeText(selectedProperty.price) || "On request"],
                  ["Type", safeText(selectedProperty.type) || "Property"],
                  ["Beds", safeText(selectedProperty.bedrooms) || "-"],
                  ["Area", safeText(selectedProperty.area) || "-"],
                ].map(([label, value]) => (
                  <div key={label} className="rounded-2xl bg-white p-3 ring-1 ring-slate-200">
                    <p className="text-[10px] font-black uppercase tracking-[0.14em] text-slate-400">
                      {label}
                    </p>
                    <p className="mt-1 text-sm font-black text-slate-950">{value}</p>
                  </div>
                ))}
              </div>

              <p className="mt-4 text-sm font-semibold leading-6 text-slate-600">
                {safeText(selectedProperty.description) ||
                  "This is the regular property detail version. It can be shared and reviewed outside the chatbot shell."}
              </p>
            </div>

            <aside className="rounded-[1.5rem] bg-slate-950 p-4 text-white shadow-xl">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-300">
                Demo actions
              </p>
              <h3 className="mt-2 text-lg font-black">Listing is live</h3>
              <p className="mt-2 text-xs font-semibold leading-5 text-white/60">
                This is the feeling we want: post, see it in feed, open it, share it.
              </p>

              <div className="mt-4 grid gap-2">
                <button type="button" className="rounded-full bg-emerald-400 px-4 py-3 text-sm font-black text-slate-950">
                  Contact Owner
                </button>
                <button
                  type="button"
                  onClick={() => navigator.clipboard?.writeText(`${window.location.origin}${sharePath}`)}
                  className="rounded-full bg-white/10 px-4 py-3 text-sm font-black text-white"
                >
                  Copy demo link
                </button>
              </div>
            </aside>
          </div>
        </div>
      );
    }

    if (activeMode === "signIn") {
      const roles = ["Property Owner", "Customer", "HumanAgent", "Staff", "Admin", "Vendor"];

      return (
        <div className="grid gap-4">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Role-based sign in
            </p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
              Choose how you enter the platform
            </h2>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              Demo selector only. Later this becomes real auth and permissions.
            </p>
          </div>

          <div className="grid gap-3 md:grid-cols-3">
            {roles.map((role) => (
              <button
                key={role}
                type="button"
                onClick={() => {
                  setActiveRole(role);
                  setActiveMode("workspace");
                }}
                className={`rounded-[1.4rem] p-4 text-left shadow-sm ring-1 transition ${
                  activeRole === role
                    ? "bg-slate-950 text-white ring-slate-950"
                    : "bg-white text-slate-950 ring-slate-200 hover:-translate-y-0.5 hover:shadow-xl"
                }`}
              >
                <p className="text-[10px] font-black uppercase tracking-[0.2em] opacity-60">
                  User type
                </p>
                <h3 className="mt-2 text-lg font-black">{role}</h3>
              </button>
            ))}
          </div>
        </div>
      );
    }

    if (activeMode === "workspace") {
      const tasksByRole: Record<string, string[]> = {
        "Property Owner": ["Post new listing", "Check inquiries", "Track verification", "Update property status"],
        Customer: ["Saved properties", "Property chats", "Visit requests", "AI recommendations"],
        HumanAgent: ["Assigned leads", "Field verification", "Commission preview", "Follow-up tasks"],
        Staff: ["Pending listings", "Support tickets", "Inbox triage", "Notice updates"],
        Admin: ["Listings manager", "Verification queue", "Team activity", "Business controls"],
        Vendor: ["Service requests", "Assigned jobs", "Customer chats", "Payout status"],
      };

      return (
        <div className="grid gap-4">
          <div className="rounded-[1.5rem] bg-slate-950 p-5 text-white">
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Workspace preview
            </p>
            <h2 className="mt-2 text-2xl font-black">{activeRole}</h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-white/60">
              A simple view of how this user would organize daily work inside StayFinder.
            </p>
          </div>

          <div className="grid gap-3 md:grid-cols-2">
            {(tasksByRole[activeRole] || tasksByRole["Property Owner"]).map((task) => (
              <div key={task} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
                <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-400">
                  Work item
                </p>
                <h3 className="mt-2 text-lg font-black text-slate-950">{task}</h3>
                <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
                  Placeholder workflow card for real-world feedback.
                </p>
              </div>
            ))}
          </div>
        </div>
      );
    }

    if (activeMode === "inbox") {
      return (
        <div className="grid gap-3">
          {[
            ["Owner inquiry", "A customer asked about price negotiation and visit timing."],
            ["AI conversation", "AI helped prepare a listing description and missing media checklist."],
            ["Support thread", "Human verification requested extra location proof."],
          ].map(([title, body]) => (
            <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <h3 className="text-lg font-black text-slate-950">{title}</h3>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
            </div>
          ))}
        </div>
      );
    }

    if (activeMode === "legal") {
      return (
        <div className="grid gap-3">
          {[
            ["RERA awareness", "Check whether a project or agent falls under local/state real-estate registration requirements."],
            ["Listing responsibility", "Owners/agents should provide accurate price, location, ownership, availability, and media."],
            ["Platform disclaimer", "This page provides general information, not legal advice."],
            ["Privacy and data", "Chats, contacts, images, and documents need a clear privacy and retention policy."],
          ].map(([title, body]) => (
            <div key={title} className="rounded-[1.4rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
              <h3 className="text-lg font-black text-slate-950">{title}</h3>
              <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
            </div>
          ))}
        </div>
      );
    }

    if (activeMode === "contact") {
      return (
        <div className="grid gap-4 md:grid-cols-[1fr_22rem]">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-600">
              Contact / consultation
            </p>
            <h2 className="mt-1 text-2xl font-black tracking-tight text-slate-950">
              Talk to StayFinder
            </h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
              A normal contact page can coexist with AI-led support.
            </p>
          </div>
          <div className="grid gap-2 rounded-[1.5rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
            <input placeholder="Name" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <input placeholder="Phone / email" className="rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <textarea placeholder="Message" rows={4} className="resize-none rounded-2xl bg-slate-50 px-4 py-3 text-sm font-bold outline-none ring-1 ring-slate-200" />
            <button className="rounded-full bg-slate-950 px-4 py-3 text-sm font-black text-white">Create support request</button>
          </div>
        </div>
      );
    }

    if (activeMode === "notice") {
      return (
        <div className="rounded-[1.5rem] bg-amber-50 p-5 ring-1 ring-amber-200">
          <p className="text-[11px] font-black uppercase tracking-[0.22em] text-amber-700">
            Important notice
          </p>
          <h2 className="mt-2 text-2xl font-black text-slate-950">Business update / government notice area</h2>
          <p className="mt-2 text-sm font-semibold leading-6 text-slate-600">
            Use this page for service updates, rule changes, city launch announcements, verification delays, or safety advisories.
          </p>
        </div>
      );
    }

    if (activeMode === "maintenance") {
      return (
        <div className="grid min-h-[18rem] place-items-center rounded-[1.5rem] bg-slate-950 p-6 text-center text-white">
          <div>
            <p className="text-[11px] font-black uppercase tracking-[0.22em] text-emerald-300">
              Maintenance
            </p>
            <h2 className="mt-2 text-3xl font-black">Service temporarily unavailable</h2>
            <p className="mt-2 text-sm font-semibold text-white/60">
              We are upgrading this section. Please check back soon.
            </p>
          </div>
        </div>
      );
    }

    if (activeMode === "notFound") {
      return (
        <div className="grid min-h-[18rem] place-items-center rounded-[1.5rem] bg-white p-6 text-center ring-1 ring-slate-200">
          <div>
            <p className="text-7xl font-black text-slate-950">404</p>
            <h2 className="mt-2 text-2xl font-black text-slate-950">Page not found</h2>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              The AI shell can help route the user back to Browse, Listing, or Support.
            </p>
          </div>
        </div>
      );
    }

    return (
      <div className="grid gap-3 md:grid-cols-3">
        {[
          ["AI shell version", "Shown inside the floating chatbot screen."],
          ["Regular page version", "Shown here in the normal website canvas."],
          ["Backend selection", "This local config can later move to admin/database controls."],
        ].map(([title, body]) => (
          <div key={title} className="rounded-[1.5rem] bg-[#f8fafc] p-4 ring-1 ring-slate-200">
            <h2 className="text-lg font-black text-slate-950">{title}</h2>
            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{body}</p>
          </div>
        ))}
      </div>
    );
  }

  const composer = (
'@

if (-not [regex]::IsMatch($content, $pageCanvasPattern)) {
  throw "Could not find renderPageCanvas block. Stop before patching."
}
$content = [regex]::Replace($content, $pageCanvasPattern, $newPageCanvas, 1)

# 9) Make renderPayload handle utility modes in the chatbot screen.
$oldPayload = @'
  function renderPayload() {
    if (activeMode === "browse") return renderBrowseMode();
    if (activeMode === "listing") return renderListingMode();
    if (activeMode === "detail") return renderDetailMode();
    if (activeMode === "regularDetail") return renderRegularDetailMode();
    if (activeMode === "chat") return renderChatMode();
    return renderSavedMode();
  }
'@

$newPayload = @'
  function renderUtilityShellMode() {
    const config = pageVersionConfig[activeMode];

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
          <p className="text-[10px] font-black uppercase tracking-[0.22em] text-emerald-300">
            {config.aiTitle}
          </p>
          <h2 className="mt-1 text-lg font-black text-white">{config.label}</h2>
          <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
            AI-shell version is represented here while the regular page version appears behind the shell.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          <div className="grid gap-2">
            {["AI summary", "User task", "Support / next action"].map((item) => (
              <div key={item} className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
                <h3 className="text-sm font-black text-white">{item}</h3>
                <p className="mt-1 text-xs font-semibold leading-5 text-white/55">
                  Placeholder for chatbot-assisted workflow.
                </p>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  function renderPayload() {
    if (activeMode === "browse") return renderBrowseMode();
    if (activeMode === "listing") return renderListingMode();
    if (activeMode === "detail") return renderDetailMode();
    if (activeMode === "regularDetail") return renderRegularDetailMode();
    if (activeMode === "chat") return renderChatMode();
    if (activeMode === "saved") return renderSavedMode();
    return renderUtilityShellMode();
  }
'@

if (-not $content.Contains($oldPayload)) {
  throw "Could not find renderPayload block. Stop before patching."
}
$content = $content.Replace($oldPayload, $newPayload)

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

npm run build *> $buildOut
$code = $LASTEXITCODE

Write-Host ""
Write-Host "Backup:"
Write-Host $backup
Write-Host ""
Write-Host "Build output:"
Write-Host $buildOut
Write-Host ""

if ($code -ne 0) {
  Write-Host "Build failed. Send the build output file."
  exit $code
}

Write-Host "Shellpage demo work-platform patched. Build green."