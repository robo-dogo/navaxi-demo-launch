$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-vault\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.central-view-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

$oldImport = @'
} from "@/lib/demoVault";
'@

$newImport = @'
} from "@/lib/demoVault";
import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";
'@

if ($text -notlike "*fetchCentralDemoListings*") {
  $text = $text.Replace($oldImport, $newImport)
}

$insertBefore = @'
export default function DemoVaultPage() {
'@

$helperBlock = @'
function readCentralPayloadString(
  payload: Record<string, unknown>,
  key: string,
  fallback = ""
) {
  const value = payload[key];

  if (typeof value === "string" && value.trim().length > 0) {
    return value.trim();
  }

  return fallback;
}

function readCentralPayloadNumber(
  payload: Record<string, unknown>,
  key: string,
  fallback = 0
) {
  const value = payload[key];

  if (typeof value === "number" && Number.isFinite(value)) {
    return value;
  }

  if (typeof value === "string") {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : fallback;
  }

  return fallback;
}

function normalizeCentralPosterType(value: unknown): DemoPosterType {
  if (value === "regular") return "regular";
  if (value === "consultant") return "consultant";
  if (value === "admin") return "admin";
  return "unknown";
}

function centralListingToDemoListing(row: CentralDemoListing): DemoListing {
  const payload = row.payload || {};
  const localListingId = readCentralPayloadString(payload, "localListingId");

  return {
    id: localListingId || `central-${row.id}`,
    title: row.title || readCentralPayloadString(payload, "title", "Untitled central listing"),
    location: readCentralPayloadString(payload, "location", "Location not provided"),
    city: row.city || readCentralPayloadString(payload, "city", "City not provided"),
    price: readCentralPayloadString(payload, "price", "Price not provided"),
    type: readCentralPayloadString(payload, "type", "Demo Listing"),
    bedrooms: readCentralPayloadString(payload, "bedrooms", "-"),
    area: readCentralPayloadString(payload, "area", "Area not provided"),
    image: readCentralPayloadString(payload, "image", "/property1.jpg"),
    description:
      readCentralPayloadString(payload, "description") ||
      readCentralPayloadString(payload, "note", "Central shared demo listing."),
    status: readCentralPayloadString(payload, "status", row.status || "demo_visible"),
    postedBy:
      row.submitted_by ||
      readCentralPayloadString(payload, "postedBy", "Demo Team Member"),
    posterType: normalizeCentralPosterType(payload.posterType),
    createdAt: row.created_at,
    updatedAt: row.updated_at || row.created_at,
    openCount: readCentralPayloadNumber(payload, "openCount", 0),
    shareCount: readCentralPayloadNumber(payload, "shareCount", 0),
    source: "import",
    notes: readCentralPayloadString(payload, "notes", "Central shared listing"),
  };
}

function mergeLocalAndCentralListings(
  localListings: DemoListing[],
  centralRows: CentralDemoListing[]
) {
  const localIds = new Set(localListings.map((listing) => listing.id));

  const centralListings = centralRows
    .map(centralListingToDemoListing)
    .filter((listing) => !localIds.has(listing.id));

  return [...centralListings, ...localListings];
}

'@

if ($text -notlike "*centralListingToDemoListing*") {
  $text = $text.Replace($insertBefore, $helperBlock + $insertBefore)
}

$oldRefresh = @'
  function refreshVault() {
    setListings(loadDemoListings());
    setEvents(loadDemoEvents());
  }
'@

$newRefresh = @'
  async function refreshVault() {
    const localListings = loadDemoListings();

    setListings(localListings);
    setEvents(loadDemoEvents());

    try {
      const centralRows = await fetchCentralDemoListings();
      setListings(mergeLocalAndCentralListings(localListings, centralRows));
    } catch (error) {
      console.error("Central demo vault load failed:", error);
      setMessage("Demo Vault loaded local fallback. Central shared listings did not load.");
    }
  }
'@

$text = $text.Replace($oldRefresh, $newRefresh)

$text = $text.Replace("    refreshVault();", "    void refreshVault();")

$text = $text.Replace(
  "Saved demo property leads",
  "Saved local + central demo property leads"
)

$text = $text.Replace(
  "No demo listings yet. Add a seed listing or wire the listing journey into this vault.",
  "No demo listings yet. Add a listing from the demo journey or create one in central storage."
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched app\demo-vault\page.tsx"
Write-Host "Backup created:"
Write-Host $backup