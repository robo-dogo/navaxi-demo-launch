$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.central-display-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -notlike '*from "@/lib/demoCentralStore"*') {
  $reactImportPattern = 'import\s+\{[^}]*useEffect[^}]*\}\s+from\s+"react";'
  $match = [regex]::Match($text, $reactImportPattern)

  if (-not $match.Success) {
    throw "Could not find React import. Patch stopped safely."
  }

  $insertAt = $match.Index + $match.Length
  $text = $text.Insert(
    $insertAt,
    "`r`nimport { fetchCentralDemoListings, type CentralDemoListing } from `"@/lib/demoCentralStore`";"
  )
}

$helperMarker = "function centralRowToShellProperty"
if ($text -notlike "*$helperMarker*") {
  $exportDefaultPattern = 'export\s+default\s+function\s+'
  $match = [regex]::Match($text, $exportDefaultPattern)

  if (-not $match.Success) {
    throw "Could not find export default function. Patch stopped safely."
  }

  $helperBlock = @'
function readCentralShellString(
  payload: Record<string, unknown>,
  keys: string[],
  fallback = ""
) {
  for (const key of keys) {
    const value = payload[key];

    if (typeof value === "string" && value.trim().length > 0) {
      return value.trim();
    }
  }

  return fallback;
}

function centralRowToShellProperty(row: CentralDemoListing): ShellProperty {
  const payload = row.payload || {};
  const localListingId = readCentralShellString(payload, ["localListingId"]);

  return {
    id: localListingId || `central-${row.id}`,
    title:
      row.title ||
      readCentralShellString(payload, ["title", "propertyTitle", "name"], "Untitled central listing"),
    location: readCentralShellString(payload, ["location", "address", "area"], "Location not provided"),
    city:
      row.city ||
      readCentralShellString(payload, ["city", "locationCity", "propertyCity"], "City not provided"),
    price: readCentralShellString(payload, ["price", "rent", "salePrice"], "Price not provided"),
    type: readCentralShellString(payload, ["type", "category"], "Demo Listing"),
    bedrooms: readCentralShellString(payload, ["bedrooms", "beds"], "2"),
    area: readCentralShellString(payload, ["area", "size"], "Area not provided"),
    image: readCentralShellString(payload, ["image", "coverImage", "photo"], "/property1.jpg"),
    description:
      readCentralShellString(payload, ["description", "note", "notes"]) ||
      "Central shared demo listing.",
    status:
      readCentralShellString(payload, ["status"], row.status || "demo_visible") ||
      "demo_visible",
  };
}

function mergeShellDisplayListings(
  centralListings: ShellProperty[],
  localListings: ShellProperty[]
) {
  const localIds = new Set(localListings.map((listing) => String(listing.id)));

  return centralListings.filter((listing) => !localIds.has(String(listing.id)));
}

'@

  $text = $text.Insert($match.Index, $helperBlock)
}

$oldState = '  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);'
$newState = @'
  const [demoListings, setDemoListings] = useState<ShellProperty[]>([]);
  const [centralListings, setCentralListings] = useState<ShellProperty[]>([]);
'@

if ($text -notlike "*centralListings, setCentralListings*") {
  $text = $text.Replace($oldState, $newState)
}

$firstEffectPattern = '(?s)(  useEffect\(\(\) => \{\s*try \{\s*const savedListings = window\.localStorage\.getItem\(demoListingStorageKey\);.*?  \}, \[\];)'
$centralEffect = @'

  useEffect(() => {
    let isMounted = true;

    async function loadCentralListingsForShellpage() {
      try {
        const rows = await fetchCentralDemoListings();

        if (!isMounted) return;

        setCentralListings(rows.map(centralRowToShellProperty));
      } catch (error) {
        console.error("Shellpage central listings load failed:", error);
      }
    }

    void loadCentralListingsForShellpage();

    return () => {
      isMounted = false;
    };
  }, []);
'@

if ($text -notlike "*loadCentralListingsForShellpage*") {
  $text = [regex]::Replace(
    $text,
    $firstEffectPattern,
    ('$1' + $centralEffect),
    1
  )
}

$text = $text.Replace(
  '  const combinedProperties = [...demoListings, ...shellProperties];',
  '  const combinedProperties = [...mergeShellDisplayListings(centralListings, demoListings), ...demoListings, ...shellProperties];'
)

$text = $text.Replace(
  "Demo listings appear first. Tap a tile to open Detail.",
  "Central shared listings and local demo listings appear first. Tap a tile to open Detail."
)

$text = $text.Replace(
  '{demoListings.length} posted listing{demoListings.length === 1 ? "" : "s"} in this browser.',
  '{centralListings.length + demoListings.length} shared/demo listing{centralListings.length + demoListings.length === 1 ? "" : "s"} visible in this feed.'
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched app\shellpage\page.tsx"
Write-Host "Backup created:"
Write-Host $backup