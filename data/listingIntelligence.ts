export const listingSignals = [
  {
    id: "SIG-001",
    title: "2BHK rental demand rising",
    category: "Rental Search",
    city: "Jamshedpur",
    priority: "High",
    impact: "More users are searching for 2BHK rentals near Sakchi and Bistupur.",
    suggestedAction:
      "Push active 2BHK rental listings higher in search results and homepage cards.",
  },
  {
    id: "SIG-002",
    title: "PG listings need better filtering",
    category: "PG Search",
    city: "Jamshedpur",
    priority: "Medium",
    impact:
      "PG users need filters for gender, food preference, Wi-Fi, and sharing type.",
    suggestedAction:
      "Add PG-specific filter controls before scaling PG listing inventory.",
  },
  {
    id: "SIG-003",
    title: "Property visit service opportunity",
    category: "Service Lead",
    city: "Jamshedpur",
    priority: "High",
    impact:
      "Users browsing rentals may need paid/assisted property visit coordination.",
    suggestedAction:
      "Connect property inquiry flow with HumanAgents and property visit service.",
  },
  {
    id: "SIG-004",
    title: "Office space search is low but valuable",
    category: "Commercial",
    city: "Jamshedpur",
    priority: "Medium",
    impact:
      "Office space search volume is lower but may produce higher-value leads.",
    suggestedAction:
      "Keep office listings visible but separate from rental-heavy user flows.",
  },
] as const;

export const searchFilterControls = [
  {
    name: "City Filter",
    status: "Active",
    ownerEditable: true,
    notes: "Owner can manage supported cities and locality display.",
  },
  {
    name: "Budget Filter",
    status: "Active",
    ownerEditable: true,
    notes: "Owner can adjust visible price ranges later.",
  },
  {
    name: "Property Type Filter",
    status: "Active",
    ownerEditable: true,
    notes: "Flat, land, office, rental, PG, sub-lease categories.",
  },
  {
    name: "AI Prompt Search",
    status: "Planned",
    ownerEditable: false,
    notes:
      "Builder/framework layer should control prompt interpretation and ranking logic.",
  },
] as const;

export const rankingRules = [
  {
    rule: "Verified listings first",
    status: "Recommended",
    reason: "Improves trust and reduces low-quality property discovery.",
  },
  {
    rule: "Recently updated listings higher",
    status: "Recommended",
    reason: "Keeps fresh inventory visible.",
  },
  {
    rule: "High lead conversion listings higher",
    status: "Review",
    reason:
      "Useful later after real lead data exists. Do not over-optimize mock data.",
  },
  {
    rule: "HumanAgent-supported listings highlighted",
    status: "Planned",
    reason:
      "Useful when agents can verify, visit, or coordinate properties locally.",
  },
] as const;