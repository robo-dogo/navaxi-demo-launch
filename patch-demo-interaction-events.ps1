$ErrorActionPreference = "Stop"

$root = Get-Location

# ============================================================
# Patch 1: shellpage interaction events
# ============================================================

$shellFile = Join-Path $root "app\shellpage\page.tsx"

if (-not (Test-Path $shellFile)) {
  throw "Missing file: $shellFile"
}

$shellBackup = "$shellFile.interaction-events-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
Copy-Item $shellFile $shellBackup

$shell = Get-Content $shellFile -Raw

if (-not $shell.Contains('saveDemoEvent')) {
  $shell = $shell.Replace(
    'import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";',
    'import { fetchCentralDemoListings, type CentralDemoListing } from "@/lib/demoCentralStore";' + "`r`n" + 'import { saveDemoEvent } from "@/lib/demoEventStore";'
  )
}

if (-not $shell.Contains('function trackShellEvent')) {
  $anchor = @'
  const selectedProperty =
    combinedProperties.find((property) => String(property.id) === selectedPropertyId) ||
    combinedProperties[0];
'@

  $insert = @'
  const selectedProperty =
    combinedProperties.find((property) => String(property.id) === selectedPropertyId) ||
    combinedProperties[0];

  function trackShellEvent(input: Parameters<typeof saveDemoEvent>[0]) {
    void saveDemoEvent({
      page: "/shellpage",
      mode: activeMode,
      actor_role: "demo_user",
      ...input,
    }).catch((error) => {
      console.error("Shell interaction event failed:", error);
    });
  }
'@

  if (-not $shell.Contains($anchor)) {
    throw "Could not find selectedProperty block in shellpage. Patch stopped safely."
  }

  $shell = $shell.Replace($anchor, $insert)
}

$oldOpenMode = @'
  function openMode(mode: ShellMode) {
    setActiveMode(mode);
    setIsOpen(true);
  }
'@

$newOpenMode = @'
  function openMode(mode: ShellMode) {
    trackShellEvent({
      event_type: "mode_opened",
      mode,
      journey: "shell_navigation",
      stage: "mode_opened",
      metadata: {
        previousMode: activeMode,
        nextMode: mode,
      },
    });

    setActiveMode(mode);
    setIsOpen(true);
  }
'@

if ($shell.Contains($oldOpenMode) -and -not $shell.Contains('event_type: "mode_opened"')) {
  $shell = $shell.Replace($oldOpenMode, $newOpenMode)
}

$oldOpenProperty = @'
  function openProperty(property: ShellProperty) {
    setSelectedPropertyId(String(property.id));
    setActiveMode("detail");
    setIsOpen(true);
  }
'@

$newOpenProperty = @'
  function openProperty(property: ShellProperty) {
    trackShellEvent({
      event_type: "property_opened",
      mode: "browse",
      journey: "browse_journey",
      stage: "property_detail_opened",
      entity_type: "property",
      entity_id: String(property.id),
      metadata: {
        title: safeText(property.title),
        city: safeText(property.city),
        location: safeText(property.location),
        price: safeText(property.price),
        type: safeText(property.type),
      },
    });

    setSelectedPropertyId(String(property.id));
    setActiveMode("detail");
    setIsOpen(true);
  }
'@

if ($shell.Contains($oldOpenProperty) -and -not $shell.Contains('event_type: "property_opened"')) {
  $shell = $shell.Replace($oldOpenProperty, $newOpenProperty)
}

$oldPrompt = @'
    const lower = cleanQuery.toLowerCase();
'@

$newPrompt = @'
    const lower = cleanQuery.toLowerCase();

    trackShellEvent({
      event_type: "prompt_submitted",
      journey: "promptbar",
      stage: "query_submitted",
      metadata: {
        queryPreview: cleanQuery.slice(0, 160),
      },
    });
'@

if ($shell.Contains($oldPrompt) -and -not $shell.Contains('event_type: "prompt_submitted"')) {
  $shell = $shell.Replace($oldPrompt, $newPrompt)
}

$oldShellListingSubmit = @'
    setDemoListings((current) => [newListing, ...current]);
    setSelectedPropertyId(String(newListing.id));
'@

$newShellListingSubmit = @'
    trackShellEvent({
      event_type: "listing_saved",
      mode: "listing",
      journey: "listing_journey",
      stage: "shell_listing_submitted",
      entity_type: "listing",
      entity_id: String(newListing.id),
      metadata: {
        title,
        location,
        price,
        type,
        status,
      },
    });

    setDemoListings((current) => [newListing, ...current]);
    setSelectedPropertyId(String(newListing.id));
'@

if ($shell.Contains($oldShellListingSubmit) -and -not $shell.Contains('stage: "shell_listing_submitted"')) {
  $shell = $shell.Replace($oldShellListingSubmit, $newShellListingSubmit)
}

$oldCitySelect = @'
                    setSelectedCity(city);
                    setSelectedArea("All Areas");
                    setIsCitySelectorOpen(false);
'@

$newCitySelect = @'
                    trackShellEvent({
                      event_type: "city_selected",
                      journey: "browse_journey",
                      stage: "city_filter_selected",
                      metadata: {
                        selectedCity: city,
                        listingCount: cityListingCount(city),
                      },
                    });

                    setSelectedCity(city);
                    setSelectedArea("All Areas");
                    setIsCitySelectorOpen(false);
'@

if ($shell.Contains($oldCitySelect) -and -not $shell.Contains('event_type: "city_selected"')) {
  $shell = $shell.Replace($oldCitySelect, $newCitySelect)
}

$oldAreaSelect = @'
                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
'@

$newAreaSelect = @'
                        trackShellEvent({
                          event_type: "area_selected",
                          journey: "browse_journey",
                          stage: "area_filter_selected",
                          metadata: {
                            selectedCity,
                            selectedArea: area,
                            listingCount: areaListingCount(area),
                          },
                        });

                        setSelectedArea(area);
                        setIsAreaSelectorOpen(false);
'@

if ($shell.Contains($oldAreaSelect) -and -not $shell.Contains('event_type: "area_selected"')) {
  $shell = $shell.Replace($oldAreaSelect, $newAreaSelect)
}

Set-Content -Path $shellFile -Value $shell -Encoding UTF8

Write-Host "Patched shellpage interaction tracking."
Write-Host "Backup: $shellBackup"

# ============================================================
# Patch 2: demo-listing save event
# ============================================================

$listingFile = Join-Path $root "app\demo-listing\page.tsx"

if (Test-Path $listingFile) {
  $listingBackup = "$listingFile.interaction-events-backup-$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
  Copy-Item $listingFile $listingBackup

  $listing = Get-Content $listingFile -Raw

  if (-not $listing.Contains('saveDemoEvent')) {
    if ($listing.Contains('import { saveCentralDemoListing } from "@/lib/demoCentralStore";')) {
      $listing = $listing.Replace(
        'import { saveCentralDemoListing } from "@/lib/demoCentralStore";',
        'import { saveCentralDemoListing } from "@/lib/demoCentralStore";' + "`r`n" + 'import { saveDemoEvent } from "@/lib/demoEventStore";'
      )
    } else {
      $listing = $listing.Replace(
        '"use client";',
        '"use client";' + "`r`n`r`n" + 'import { saveDemoEvent } from "@/lib/demoEventStore";'
      )
    }
  }

  $oldListingMessage = @'
    setMessage(centralSaveWorked ? "Listing saved to Demo Vault and central shared storage." : "Listing saved locally to Demo Vault. Central shared storage did not save.");
'@

  $newListingMessage = @'
    void saveDemoEvent({
      event_type: "listing_saved",
      page: "/demo-listing",
      mode: "listing",
      journey: "listing_journey",
      stage: centralSaveWorked ? "central_save_complete" : "local_fallback_save",
      entity_type: "listing",
      entity_id: listing.id,
      actor_role: "demo_user",
      intent_category: "sell_property",
      intent_strength: centralSaveWorked ? 0.95 : 0.7,
      metadata: {
        title: listing.title,
        city: listing.city,
        location: listing.location,
        price: listing.price,
        type: listing.type,
        centralSaveWorked,
      },
    }).catch((error) => {
      console.error("Demo listing save event failed:", error);
    });

    setMessage(centralSaveWorked ? "Listing saved to Demo Vault and central shared storage." : "Listing saved locally to Demo Vault. Central shared storage did not save.");
'@

  if ($listing.Contains($oldListingMessage) -and -not $listing.Contains('stage: centralSaveWorked ? "central_save_complete"')) {
    $listing = $listing.Replace($oldListingMessage, $newListingMessage)
  } else {
    Write-Host "Could not find exact demo-listing message line, or event already exists. Skipped save event insertion."
  }

  Set-Content -Path $listingFile -Value $listing -Encoding UTF8

  Write-Host "Patched demo-listing save tracking where possible."
  Write-Host "Backup: $listingBackup"
} else {
  Write-Host "Skipping missing demo-listing page."
}

Write-Host ""
Write-Host "Interaction event patch complete."