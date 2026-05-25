$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"
$outDir = Join-Path $root "debug-output"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backup = Join-Path $outDir "shellpage-before-post-listing-polish-$stamp.tsx"
$buildOut = Join-Path $outDir "shellpage-post-listing-polish-build-$stamp.txt"

Copy-Item -LiteralPath $file -Destination $backup

$content = Get-Content -LiteralPath $file -Raw

# 1) Add demo listing success state near demoListings state.
$stateLine = '  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);'

if ($content.Contains($stateLine) -and $content -notmatch "demoListingSuccess") {
  $content = $content.Replace(
    $stateLine,
    $stateLine + "`r`n" + '  const [demoListingSuccess, setDemoListingSuccess] = useState("");'
  )
}

# 2) Upgrade handleDemoListingSubmit to support image, status, clearer success.
$handlerPattern = '(?s)  function handleDemoListingSubmit\(event: FormEvent<HTMLFormElement>\) \{.*?\n  function renderBrowseMode\(\) \{'

$newHandler = @'
  function handleDemoListingSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const formData = new FormData(event.currentTarget);

    const title = String(formData.get("title") || "Demo property").trim();
    const location = String(formData.get("location") || "Demo location").trim();
    const price = String(formData.get("price") || "On request").trim();
    const type = String(formData.get("type") || "Property").trim();
    const description = String(formData.get("description") || "Demo listing created from Shellpage.").trim();
    const image = String(formData.get("image") || "/property1.jpg").trim();
    const status = String(formData.get("status") || "Needs Human Verification").trim();

    const newListing: ShellProperty = {
      id: `demo-${Date.now()}`,
      title,
      location,
      city: location,
      price,
      type,
      bedrooms: String(formData.get("bedrooms") || "2"),
      area: String(formData.get("area") || "1200 sq.ft"),
      image,
      description,
      status,
    };

    setDemoListings((current) => [newListing, ...current]);
    setSelectedPropertyId(String(newListing.id));
    setDemoListingSuccess(`${title} is now visible in the demo feed.`);
    setActiveMode("detail");
    setIsOpen(true);

    event.currentTarget.reset();
  }

  function renderBrowseMode() {
'@

if (-not [regex]::IsMatch($content, $handlerPattern)) {
  throw "Could not find handleDemoListingSubmit block. Stop before patching."
}

$content = [regex]::Replace($content, $handlerPattern, $newHandler, 1)

# 3) Replace renderListingMode with clearer post-listing journey.
$listingPattern = '(?s)  function renderListingMode\(\) \{.*?\n  function renderDetailMode\(\) \{'

$newListingMode = @'
  function renderListingMode() {
    const demoImageOptions = [
      ["/property1.jpg", "Home"],
      ["/property2.jpg", "Flat"],
      ["/property3.jpg", "Room"],
      ["/property4.jpg", "Villa"],
      ["/property5.jpg", "Commercial"],
    ];

    const listingJourney = [
      ["1", "Basic identity", "Title, city, location, and listing type."],
      ["2", "Price and essentials", "Price, bedrooms, area, and current status."],
      ["3", "Media", "Choose a demo image now. Real upload/storage comes later."],
      ["4", "Verification", "Demo listing can be visible, but real listings need human verification."],
      ["5", "Publish", "Listing enters feed, opens detail, and can be shared."],
    ];

    return (
      <div className="grid h-full min-h-0 grid-rows-[auto_minmax(0,1fr)] gap-3">
        <div className="shrink-0 rounded-[1.35rem] bg-emerald-300 p-3 text-slate-950">
          <p className="text-[10px] font-black uppercase tracking-[0.22em]">
            Demo listing journey
          </p>
          <h2 className="mt-1 text-lg font-black">
            Post → Feed → Detail → Share
          </h2>
          <p className="mt-1 text-xs font-bold text-slate-700">
            This is the core birthday-demo flow. It stores locally and creates a shareable demo link.
          </p>
        </div>

        <div className="min-h-0 overflow-y-auto overscroll-contain pr-1">
          {demoListingSuccess && (
            <div className="mb-3 rounded-[1.25rem] bg-emerald-300 p-3 text-slate-950">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-700">
                Posted
              </p>
              <p className="mt-1 text-sm font-black">{demoListingSuccess}</p>
              <p className="mt-1 text-xs font-bold text-slate-700">
                Open Browse to see it in the feed, or stay on Detail to copy the share link.
              </p>
            </div>
          )}

          <div className="mb-3 grid gap-2">
            {listingJourney.map(([num, title, body]) => (
              <div key={title} className="grid grid-cols-[2.25rem_1fr] gap-2 rounded-[1.2rem] bg-white/8 p-3 ring-1 ring-white/10">
                <div className="grid h-8 w-8 place-items-center rounded-xl bg-white text-xs font-black text-slate-950">
                  {num}
                </div>
                <div>
                  <h3 className="text-sm font-black text-white">{title}</h3>
                  <p className="mt-1 text-xs font-semibold leading-5 text-white/55">{body}</p>
                </div>
              </div>
            ))}
          </div>

          <form onSubmit={handleDemoListingSubmit} className="grid gap-2 rounded-[1.35rem] bg-white/8 p-3 ring-1 ring-white/10">
            <div className="grid gap-2">
              <input
                name="title"
                required
                placeholder="Property title e.g. 2BHK near main road"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <input
                name="location"
                required
                placeholder="Location / city / landmark"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
            </div>

            <div className="grid grid-cols-2 gap-2">
              <input
                name="price"
                placeholder="Price e.g. ₹28,000/month"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <select
                name="type"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
                defaultValue="Flat"
              >
                <option>Flat</option>
                <option>House</option>
                <option>Land / Plot</option>
                <option>Commercial</option>
                <option>PG / Hostel</option>
                <option>Hotel / B&B</option>
              </select>
            </div>

            <div className="grid grid-cols-2 gap-2">
              <input
                name="bedrooms"
                placeholder="Bedrooms"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
              <input
                name="area"
                placeholder="Area e.g. 1200 sq.ft"
                className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              />
            </div>

            <select
              name="status"
              className="rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
              defaultValue="Needs Human Verification"
            >
              <option>Needs Human Verification</option>
              <option>Demo Visible</option>
              <option>Owner Review Pending</option>
              <option>Media Incomplete</option>
            </select>

            <div className="rounded-[1.25rem] bg-white/8 p-3 ring-1 ring-white/10">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-white/35">
                Cover image
              </p>
              <div className="mt-2 grid grid-cols-5 gap-2">
                {demoImageOptions.map(([src, label]) => (
                  <label key={src} className="cursor-pointer overflow-hidden rounded-2xl bg-white/8 ring-1 ring-white/10">
                    <input
                      type="radio"
                      name="image"
                      value={src}
                      defaultChecked={src === "/property1.jpg"}
                      className="sr-only peer"
                    />
                    <img src={src} alt={label} className="h-14 w-full object-cover opacity-75 peer-checked:opacity-100" />
                    <div className="px-1 py-1 text-center text-[9px] font-black text-white/60 peer-checked:text-emerald-300">
                      {label}
                    </div>
                  </label>
                ))}
              </div>
            </div>

            <textarea
              name="description"
              placeholder="Short description / notes / owner context"
              rows={3}
              className="resize-none rounded-2xl bg-white px-4 py-3 text-sm font-bold text-slate-950 outline-none"
            />

            <div className="rounded-[1.25rem] bg-amber-300/15 p-3 ring-1 ring-amber-200/20">
              <p className="text-[10px] font-black uppercase tracking-[0.2em] text-amber-200">
                Demo note
              </p>
              <p className="mt-1 text-xs font-semibold leading-5 text-white/65">
                Real Navaxi listings will require stronger media standards, legal checks, and human verification before public approval.
              </p>
            </div>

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

$content = [regex]::Replace($content, $listingPattern, $newListingMode, 1)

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

Write-Host "Post listing journey polished. Build green."