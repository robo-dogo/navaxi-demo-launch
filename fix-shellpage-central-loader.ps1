$ErrorActionPreference = "Stop"

$root = Get-Location
$file = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $file)) {
  throw "Missing file: $file"
}

$backup = "$file.central-loader-fix-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $file $backup

$text = Get-Content $file -Raw

if ($text -like "*loadCentralListingsForShellpage*") {
  Write-Host "Central shellpage loader already exists. No patch applied."
  Write-Host "Backup created:"
  Write-Host $backup
  exit 0
}

$anchor = @'
  useEffect(() => {
    try {
      window.localStorage.setItem(demoListingStorageKey, JSON.stringify(demoListings));
    } catch {
      // Demo-safe: ignore local storage write failures.
    }
  }, [demoListings]);
'@

$insert = @'
  useEffect(() => {
    try {
      window.localStorage.setItem(demoListingStorageKey, JSON.stringify(demoListings));
    } catch {
      // Demo-safe: ignore local storage write failures.
    }
  }, [demoListings]);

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

if ($text -notlike "*window.localStorage.setItem(demoListingStorageKey*") {
  throw "Could not find shellpage demoListings localStorage effect. Patch stopped safely."
}

$text = $text.Replace($anchor, $insert)

Set-Content -Path $file -Value $text -Encoding UTF8

Write-Host "Patched shellpage central loader."
Write-Host "Backup created:"
Write-Host $backup