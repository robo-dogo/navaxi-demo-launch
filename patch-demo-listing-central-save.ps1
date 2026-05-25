$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\demo-listing\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.central-save-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

$oldImport = @'
} from "@/lib/demoVault";
'@

$newImport = @'
} from "@/lib/demoVault";
import { saveCentralDemoListing } from "@/lib/demoCentralStore";
'@

if ($text -notlike "*saveCentralDemoListing*") {
  $text = $text.Replace($oldImport, $newImport)
}

$text = $text.Replace(
  "  function saveListing() {",
  "  async function saveListing() {"
)

$oldSave = @'
    addDemoListing(listing);

    recordDemoEvent("listing_created", {
'@

$newSave = @'
    addDemoListing(listing);

    let centralSaveWorked = false;

    try {
      await saveCentralDemoListing(
        {
          localListingId: listing.id,
          title: form.title.trim(),
          city: form.city.trim(),
          location: form.location.trim(),
          price: form.price.trim(),
          type: form.type.trim(),
          bedrooms: form.bedrooms.trim(),
          area: form.area.trim(),
          image: form.image.trim(),
          description: form.description.trim(),
          status: form.status.trim() || "Demo verification pending",
          postedBy: form.postedBy.trim(),
          posterType: form.posterType,
          notes: form.notes.trim(),
          sourcePage: "demo-listing",
          savedAt: new Date().toISOString(),
        },
        form.postedBy.trim() || "Demo Team Member"
      );

      centralSaveWorked = true;
    } catch (error) {
      console.error("Central demo save failed:", error);
    }

    recordDemoEvent("listing_created", {
'@

if ($text -notlike "*centralSaveWorked*") {
  $text = $text.Replace($oldSave, $newSave)
}

$text = $text.Replace(
  '    setMessage("Listing saved to Demo Vault.");',
  '    setMessage(centralSaveWorked ? "Listing saved to Demo Vault and central shared storage." : "Listing saved locally to Demo Vault. Central shared storage did not save.");'
)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched app\demo-listing\page.tsx"
Write-Host "Backup created:"
Write-Host $backup