export const leadRoutingRules = [
  {
    id: "ROUTE-001",
    trigger: "Property inquiry",
    source: "Property detail page",
    destination: "Owner WhatsApp + Admin inbox",
    status: "Active",
    priority: "High",
    notes:
      "Main property inquiry flow. Should stay stable and connect directly to owner/admin first.",
  },
  {
    id: "ROUTE-002",
    trigger: "Rental agreement help request",
    source: "Service page",
    destination: "Owner + Legal documentation partner",
    status: "Active",
    priority: "High",
    notes:
      "Routes agreement-related leads to the owner and approved documentation partner.",
  },
  {
    id: "ROUTE-003",
    trigger: "Furniture rental request",
    source: "Homepage service section",
    destination: "Owner + Furniture partner",
    status: "Active",
    priority: "Medium",
    notes:
      "Routes furniture rental interest to the owner and future furniture service partner.",
  },
  {
    id: "ROUTE-004",
    trigger: "Property visit request",
    source: "Property listing / service prompt",
    destination: "Assigned HumanAgent",
    status: "Planned",
    priority: "High",
    notes:
      "Useful when HumanAgents begin coordinating paid or assisted property visits.",
  },
  {
    id: "ROUTE-005",
    trigger: "Packers and movers request",
    source: "Draft service page",
    destination: "Owner review queue",
    status: "Draft",
    priority: "Medium",
    notes:
      "Should remain owner-reviewed until relocation partners are approved.",
  },
] as const;

export const leadSources = [
  {
    name: "Property Detail Page",
    leads: 86,
    conversion: "32%",
    status: "Stable",
  },
  {
    name: "Homepage Search",
    leads: 28,
    conversion: "14%",
    status: "Basic",
  },
  {
    name: "Service Sections",
    leads: 40,
    conversion: "21%",
    status: "Growing",
  },
  {
    name: "HumanAgents",
    leads: 33,
    conversion: "24%",
    status: "Growing",
  },
] as const;

export const routingDestinations = [
  {
    name: "Owner WhatsApp",
    type: "Primary",
    status: "Active",
    access: "Owner only",
  },
  {
    name: "Admin Inbox",
    type: "Primary",
    status: "Active",
    access: "Admin only",
  },
  {
    name: "HumanAgent Queue",
    type: "Operational",
    status: "Planned",
    access: "Approved agents only",
  },
  {
    name: "Service Partner Queue",
    type: "Partner",
    status: "Planned",
    access: "Approved partners only",
  },
] as const;