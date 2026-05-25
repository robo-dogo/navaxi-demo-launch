$file = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app\app\admin\fields\page.tsx"

$content = Get-Content -LiteralPath $file -Raw

# Add AI Listing Quality Gate import if missing.
if ($content -notmatch 'aiListingQualityGate') {
  $content = $content.Replace(
    'import Link from "next/link";',
    'import Link from "next/link";' + "`r`n" + 'import { aiListingQualityGate } from "@/data/adminExpansion";'
  )
}

# Replace corrupted icon/default field block with clean unicode-safe values.
$cleanDefaults = @'
const defaultFields: PropertyField[] = [
  {
    key: "bedrooms",
    label: "Bedrooms",
    icon: "\u{1F6CF}\uFE0F",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "bathrooms",
    label: "Bathrooms",
    icon: "\u{1F6C1}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "area",
    label: "Area",
    icon: "\u{1F4D0}",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "type",
    label: "Type",
    icon: "\u{1F3F7}\uFE0F",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "livingRoom",
    label: "Living Room",
    icon: "\u{1F6CB}\uFE0F",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "balcony",
    label: "Balcony",
    icon: "\u{1F305}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "gardenArea",
    label: "Garden",
    icon: "\u{1F331}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "terraceArea",
    label: "Terrace",
    icon: "\u{1F3E0}",
    type: "number",
    visible: true,
    core: true,
  },
  {
    key: "status",
    label: "Status",
    icon: "\u2705",
    type: "text",
    visible: true,
    core: true,
  },
  {
    key: "parking",
    label: "Parking",
    icon: "\u{1F697}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "furnishing",
    label: "Furnishing",
    icon: "\u{1FA91}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "floor",
    label: "Floor",
    icon: "\u{1F3E2}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "facing",
    label: "Facing",
    icon: "\u{1F9ED}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "propertyAge",
    label: "Property Age",
    icon: "\u23F0",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "petFriendly",
    label: "Pet Friendly",
    icon: "\u{1F43E}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "waterSupply",
    label: "Water Supply",
    icon: "\u{1F4A7}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "powerBackup",
    label: "Power Backup",
    icon: "\u26A1",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "wifi",
    label: "Wi-Fi",
    icon: "\u{1F4F6}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "security",
    label: "Security",
    icon: "\u{1F6E1}\uFE0F",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "lift",
    label: "Lift",
    icon: "\u{1F6D7}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "kitchen",
    label: "Kitchen",
    icon: "\u{1F373}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "deposit",
    label: "Deposit",
    icon: "\u{1F4B0}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbySchool",
    label: "Nearby School",
    icon: "\u{1F3EB}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyHospital",
    label: "Nearby Hospital",
    icon: "\u{1F3E5}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "nearbyMarket",
    label: "Nearby Market",
    icon: "\u{1F6D2}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "publicTransport",
    label: "Public Transport",
    icon: "\u{1F68C}",
    type: "text",
    visible: true,
    core: false,
  },
  {
    key: "gym",
    label: "Gym",
    icon: "\u{1F3CB}\uFE0F",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "pool",
    label: "Pool",
    icon: "\u{1F3CA}",
    type: "boolean",
    visible: true,
    core: false,
  },
  {
    key: "airConditioning",
    label: "Air Conditioning",
    icon: "\u2744\uFE0F",
    type: "boolean",
    visible: true,
    core: false,
  },
];

const emptyField: PropertyField = {
  key: "",
  label: "",
  icon: "\u2728",
  type: "text",
  visible: true,
  core: false,
};
'@

$content = [regex]::Replace(
  $content,
  'const defaultFields: PropertyField\[] = \[[\s\S]*?\];\s*const emptyField: PropertyField = \{[\s\S]*?\};',
  [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $cleanDefaults },
  1
)

# Add computed field stats if missing.
if ($content -notmatch 'visibleFieldCount') {
  $statsBlock = @'
  const visibleFieldCount = fields.filter((field) => field.visible).length;
  const hiddenFieldCount = fields.length - visibleFieldCount;
  const coreFieldCount = fields.filter((field) => field.core).length;
  const customFieldCount = fields.length - coreFieldCount;
  const qualityGateCheckCount = aiListingQualityGate.reduce(
    (total, gate) => total + gate.checks.length,
    0
  );

'@

  $content = $content.Replace('  }, [fields, search]);' + "`r`n`r`n", '  }, [fields, search]);' + "`r`n`r`n" + $statsBlock)
}

# Improve intro copy.
$content = $content.Replace(
  '              Add, hide, show, rename, or remove fields used by property' + "`r`n" +
  '              listings. Core fields can be hidden, but not deleted.',
  '              Control property fields and custom dimensions used by listings.' + "`r`n" +
  '              These fields are the foundation for future AI listing quality' + "`r`n" +
  '              checks, search readiness, and cleaner property intake.'
)

# Insert AI quality/stats panels before Add New Field.
if ($content -notmatch 'AI Listing Quality Gate Alignment') {
  $insertBlock = @'
        <section className="mb-6 grid gap-4 md:grid-cols-5">
          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Total Fields</p>
            <p className="mt-2 text-3xl font-bold text-slate-900">
              {fields.length}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Visible</p>
            <p className="mt-2 text-3xl font-bold text-green-700">
              {visibleFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Hidden</p>
            <p className="mt-2 text-3xl font-bold text-amber-700">
              {hiddenFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Core Fields</p>
            <p className="mt-2 text-3xl font-bold text-blue-700">
              {coreFieldCount}
            </p>
          </div>

          <div className="rounded-2xl bg-white p-5 shadow">
            <p className="text-sm text-slate-500">Custom Fields</p>
            <p className="mt-2 text-3xl font-bold text-purple-700">
              {customFieldCount}
            </p>
          </div>
        </section>

        <section className="mb-6 rounded-2xl border border-blue-100 bg-blue-50 p-5 shadow">
          <h2 className="text-xl font-bold text-blue-950">
            AI Listing Quality Gate Alignment
          </h2>

          <p className="mt-2 max-w-4xl text-sm leading-6 text-blue-800">
            Property fields are not just display settings. They become the
            structured listing DNA used for future AI checks, cleaner property
            intake, better search filters, and stronger customer trust.
          </p>

          <div className="mt-5 grid gap-4 lg:grid-cols-3">
            {aiListingQualityGate.map((gate) => (
              <article
                key={gate.title}
                className="rounded-xl border border-blue-100 bg-white p-4"
              >
                <div className="flex items-start justify-between gap-3">
                  <h3 className="font-bold text-slate-900">{gate.title}</h3>
                  <span className="rounded-full bg-blue-100 px-3 py-1 text-xs font-bold text-blue-700">
                    {gate.status}
                  </span>
                </div>

                <p className="mt-2 text-sm leading-6 text-slate-600">
                  {gate.description}
                </p>

                <p className="mt-3 text-xs font-semibold text-slate-500">
                  Checks: {gate.checks.length}
                </p>
              </article>
            ))}
          </div>

          <p className="mt-4 rounded-xl bg-white px-4 py-3 text-sm font-semibold text-slate-700">
            Total future AI checks connected to field quality:{" "}
            {qualityGateCheckCount}
          </p>
        </section>

'@

  $content = $content.Replace(
    '        <section className="rounded-2xl bg-white p-5 shadow">' + "`r`n" +
    '            <h2 className="text-xl font-bold text-slate-900">' + "`r`n" +
    '              Add New Field',
    $insertBlock +
    '        <section className="rounded-2xl bg-white p-5 shadow">' + "`r`n" +
    '            <h2 className="text-xl font-bold text-slate-900">' + "`r`n" +
    '              Add New Field'
  )
}

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

Write-Host "Fields page patched successfully."