export const adminModules = [
  {
    name: "HumanAgents",
    status: "Active",
    purpose: "Affiliate, referral, and field-agent system for selling services.",
    route: "/admin/human-agents",
  },
  {
    name: "Services",
    status: "Active",
    purpose:
      "Add and manage property-related services without changing the core brand.",
    route: "/admin/services",
  },
  {
    name: "Homepage Sections",
    status: "Active",
    purpose:
      "Control homepage service visibility, order, and safe section content.",
    route: "/admin/homepage-sections",
  },
  {
    name: "Master Control Room",
    status: "Active",
    purpose:
      "Advanced analytics, AI-assisted search/filter management, and audit access.",
    route: "/admin/master-control",
  },
  {
    name: "Mobile/PWA Layer",
    status: "Planned",
    purpose: "Mobile-first web app experience before native iOS/Android apps.",
    route: "/admin/modules",
  },
] as const;

export const humanAgents = [
  {
    name: "Amit Sharma",
    slug: "amit-sharma",
    route: "/admin/human-agents/amit-sharma",
    phone: "+91 98765 43210",
    city: "Jamshedpur",
    area: "Sakchi / Bistupur",
    status: "Approved",
    role: "Field Agent",
    verification: "Verified",
    joined: "12 Jan 2026",
    lastActivity: "Today",
    services: ["Property Visits", "Rental Leads"],
    assignedServices: [
      {
        name: "Property Visits",
        status: "Active",
        leads: 11,
      },
      {
        name: "Rental Leads",
        status: "Active",
        leads: 7,
      },
    ],
    leads: 18,
    conversionRate: "31%",
    commission: "â‚¹12,400",
    payoutStatus: "Pending payout",
    bankStatus: "Bank details pending verification",
    profileNotes:
      "Strong local network in Sakchi and Bistupur. Useful for site visits and tenant-owner coordination.",
    allowedControls: [
      "Approve or suspend agent",
      "Assign services",
      "Review generated leads",
      "Track commission",
      "Record payout status",
      "Restrict city or area coverage",
    ],
    blockedControls: [
      "Agent cannot change StayFinder branding",
      "Agent cannot edit property database directly",
      "Agent cannot access Master Control Room",
      "Agent cannot edit immutable audit logs",
    ],
  },
  {
    name: "Riya Verma",
    slug: "riya-verma",
    route: "/admin/human-agents/riya-verma",
    phone: "+91 91234 56789",
    city: "Jamshedpur",
    area: "Kadma",
    status: "Pending",
    role: "Referral Agent",
    verification: "Documents required",
    joined: "18 Jan 2026",
    lastActivity: "Yesterday",
    services: ["Furniture Rental", "Tenant Leads"],
    assignedServices: [
      {
        name: "Furniture Rental",
        status: "Pending approval",
        leads: 4,
      },
      {
        name: "Tenant Leads",
        status: "Active",
        leads: 2,
      },
    ],
    leads: 6,
    conversionRate: "18%",
    commission: "â‚¹3,100",
    payoutStatus: "On hold",
    bankStatus: "Not verified",
    profileNotes:
      "Good candidate for furniture rental and tenant referral work after verification is complete.",
    allowedControls: [
      "Review application",
      "Request missing documents",
      "Approve after verification",
      "Assign limited services",
      "Track early leads",
      "Hold payouts until verified",
    ],
    blockedControls: [
      "Unverified agent cannot receive payout",
      "Unverified agent cannot access sensitive lead data",
      "Agent cannot publish services",
      "Agent cannot change homepage sections",
    ],
  },
  {
    name: "Farhan Khan",
    slug: "farhan-khan",
    route: "/admin/human-agents/farhan-khan",
    phone: "+91 99887 76655",
    city: "Ranchi",
    area: "Main Road",
    status: "Review",
    role: "Partner Agent",
    verification: "Under review",
    joined: "22 Jan 2026",
    lastActivity: "2 days ago",
    services: ["Legal Docs", "Agreement Help"],
    assignedServices: [
      {
        name: "Legal Docs",
        status: "Review",
        leads: 3,
      },
      {
        name: "Agreement Help",
        status: "Active",
        leads: 6,
      },
    ],
    leads: 9,
    conversionRate: "24%",
    commission: "â‚¹5,850",
    payoutStatus: "Review required",
    bankStatus: "Submitted",
    profileNotes:
      "Potential legal documentation partner. Needs review before wider service assignment.",
    allowedControls: [
      "Review partner profile",
      "Assign documentation services",
      "Track legal support leads",
      "Review payout eligibility",
      "Limit operating city",
      "Suspend if compliance fails",
    ],
    blockedControls: [
      "Partner cannot approve own service",
      "Partner cannot edit audit logs",
      "Partner cannot access owner-only analytics",
      "Partner cannot change service pricing globally",
    ],
  },
] as const;

export const businessServices = [
  {
    name: "Rental Agreement Help",
    slug: "rental-agreement-help",
    category: "Legal Support",
    status: "Active",
    leads: 22,
    route: "/admin/services/rental-agreement-help",
    publicRoute: "/services/rental-agreement-help",
    ownerControl: "Pricing, lead form, visibility, assigned agent",
    description:
      "Help tenants and owners create, review, and manage rental agreements.",
    pricingMode: "Fixed service fee",
    leadRouting: "Owner + legal documentation partner",
    homepageSection: "Allowed",
    assignedAgents: ["Amit Sharma", "Farhan Khan"],
    formFields: [
      "Customer name",
      "Phone number",
      "Property address",
      "Owner or tenant",
      "Agreement type",
      "Preferred contact method",
    ],
    allowedControls: [
      "Enable or disable service",
      "Edit service title and description",
      "Edit lead form fields",
      "Assign HumanAgents or partners",
      "Choose WhatsApp/contact routing",
    ],
    blockedControls: [
      "Change StayFinder brand identity",
      "Change website color scheme",
      "Convert service page into unrelated marketplace",
    ],
  },
  {
    name: "Furniture Rental",
    slug: "furniture-rental",
    category: "Home Setup",
    status: "Active",
    leads: 14,
    route: "/admin/services/furniture-rental",
    publicRoute: "/services/furniture-rental",
    ownerControl: "Packages, availability, city coverage, contact method",
    description:
      "Furniture rental support for tenants moving into flats, PGs, and rental homes.",
    pricingMode: "Package-based",
    leadRouting: "Owner + furniture partner",
    homepageSection: "Allowed",
    assignedAgents: ["Riya Verma"],
    formFields: [
      "Customer name",
      "Phone number",
      "City",
      "Furniture package",
      "Rental duration",
      "Delivery address",
    ],
    allowedControls: [
      "Enable or disable service",
      "Edit furniture packages",
      "Set city availability",
      "Assign partner/vendor",
      "Edit lead form fields",
    ],
    blockedControls: [
      "Change StayFinder brand identity",
      "Change core homepage layout",
      "Turn page into general ecommerce marketplace",
    ],
  },
  {
    name: "Packers and Movers",
    slug: "packers-and-movers",
    category: "Relocation",
    status: "Draft",
    leads: 4,
    route: "/admin/services/packers-and-movers",
    publicRoute: "/services/packers-and-movers",
    ownerControl: "Partner details, service areas, booking form",
    description:
      "Relocation help for tenants and property customers shifting homes or offices.",
    pricingMode: "Quote-based",
    leadRouting: "Owner + relocation partner",
    homepageSection: "Hidden until approved",
    assignedAgents: [],
    formFields: [
      "Customer name",
      "Phone number",
      "Pickup location",
      "Drop location",
      "Move date",
      "Item type",
    ],
    allowedControls: [
      "Prepare service draft",
      "Assign partner/vendor",
      "Set service areas",
      "Edit booking form",
      "Enable homepage section after approval",
    ],
    blockedControls: [
      "Publish without approval",
      "Change StayFinder visual identity",
      "Add unrelated marketplace categories",
    ],
  },
  {
    name: "Electrician / Plumber Support",
    slug: "electrician-plumber-support",
    category: "Home Maintenance",
    status: "Planned",
    leads: 0,
    route: "/admin/services/electrician-plumber-support",
    publicRoute: "/services/electrician-plumber-support",
    ownerControl: "Service type, city, partner assignment, lead routing",
    description:
      "Maintenance support for tenants, owners, and managed properties.",
    pricingMode: "Visit fee or quote-based",
    leadRouting: "Owner + local technician partner",
    homepageSection: "Planned",
    assignedAgents: [],
    formFields: [
      "Customer name",
      "Phone number",
      "Service type",
      "Issue description",
      "Property location",
      "Preferred visit time",
    ],
    allowedControls: [
      "Define service types",
      "Assign local technicians",
      "Set city coverage",
      "Edit lead form fields",
      "Enable after operational setup",
    ],
    blockedControls: [
      "Change StayFinder into LocalPro",
      "Change core website template",
      "Expose unverified technicians publicly",
    ],
  },
] as const;

export const homepageSections = [
  {
    title: "Featured Properties",
    slug: "featured-properties",
    route: "/admin/homepage-sections/featured-properties",
    type: "Core Section",
    status: "Locked",
    order: 1,
    template: "Property card grid",
    linkedRoute: "/",
    buttonText: "View Properties",
    leadRouting: "Property inquiry flow",
    description:
      "Main homepage property section connected to existing listings and property cards.",
    controls: "Listing visibility and display order only",
    allowedControls: [
      "Adjust listing visibility",
      "Control display order",
      "Connect to existing property categories",
      "Keep property card grid stable",
    ],
    blockedControls: [
      "Cannot remove core property identity",
      "Cannot change StayFinder visual style",
      "Cannot turn homepage into another marketplace",
      "Cannot redesign core property card system here",
    ],
  },
  {
    title: "Rental Agreement Help",
    slug: "rental-agreement-help",
    route: "/admin/homepage-sections/rental-agreement-help",
    type: "Service Section",
    status: "Visible",
    order: 2,
    template: "Service CTA card",
    linkedRoute: "/services/rental-agreement-help",
    buttonText: "Get Agreement Help",
    leadRouting: "Owner + legal documentation partner",
    description:
      "Homepage service card for rental agreement support connected to the services system.",
    controls: "Title, description, button text, service link",
    allowedControls: [
      "Show or hide section",
      "Edit title",
      "Edit description",
      "Edit button text",
      "Connect to service page",
      "Route leads to owner or partner",
    ],
    blockedControls: [
      "Cannot change website color scheme",
      "Cannot change visual identity",
      "Cannot convert section into unrelated marketplace block",
      "Cannot override builder-level template",
    ],
  },
  {
    title: "Furniture Rental",
    slug: "furniture-rental",
    route: "/admin/homepage-sections/furniture-rental",
    type: "Service Section",
    status: "Visible",
    order: 3,
    template: "Service CTA card",
    linkedRoute: "/services/furniture-rental",
    buttonText: "Explore Furniture Rental",
    leadRouting: "Owner + furniture partner",
    description:
      "Homepage service card for furniture rental support for tenants and rental homes.",
    controls: "Title, description, button text, service link",
    allowedControls: [
      "Show or hide section",
      "Edit title",
      "Edit description",
      "Edit button text",
      "Connect to service page",
      "Route leads to service partner",
    ],
    blockedControls: [
      "Cannot change StayFinder brand identity",
      "Cannot turn section into ecommerce marketplace",
      "Cannot change homepage aesthetic system",
      "Cannot add unrelated product grid here",
    ],
  },
  {
    title: "Packers and Movers",
    slug: "packers-and-movers",
    route: "/admin/homepage-sections/packers-and-movers",
    type: "Service Section",
    status: "Hidden",
    order: 4,
    template: "Partner service card",
    linkedRoute: "/services/packers-and-movers",
    buttonText: "Plan My Move",
    leadRouting: "Owner + relocation partner",
    description:
      "Hidden homepage section for relocation support. Can be activated after service approval.",
    controls: "Visibility, description, contact routing",
    allowedControls: [
      "Keep hidden until approved",
      "Edit section copy",
      "Connect to approved service page",
      "Set partner contact routing",
      "Change display order inside safe section rules",
    ],
    blockedControls: [
      "Cannot publish unapproved partner service",
      "Cannot change core homepage layout",
      "Cannot change site color scheme",
      "Cannot add unrelated marketplace categories",
    ],
  },
] as const;

export const masterAnalytics = [
  {
    label: "Property Leads",
    value: "148",
    note: "Across listings and service pages",
  },
  {
    label: "Service Leads",
    value: "40",
    note: "Furniture, agreements, relocation, visits",
  },
  {
    label: "HumanAgent Leads",
    value: "33",
    note: "Referral and field-generated leads",
  },
  {
    label: "Admin Actions",
    value: "217",
    note: "Logged in immutable audit trail",
  },
] as const;

export const performanceScores = [
  {
    name: "Featured Listings",
    score: 86,
  },
  {
    name: "Rental Agreement Help",
    score: 72,
  },
  {
    name: "Furniture Rental",
    score: 58,
  },
  {
    name: "HumanAgents",
    score: 64,
  },
] as const;

export const auditLogs = [
  {
    id: "LOG-0001",
    time: "Today 10:42",
    timestamp: "2026-05-03 10:42",
    actor: "Admin",
    area: "Master Control",
    action: "Opened Master Control Room",
    severity: "Info",
    status: "Recorded",
    immutable: true,
    details:
      "Admin accessed the Master Control Room dashboard for business intelligence and operational overview.",
  },
  {
    id: "LOG-0002",
    time: "Today 10:31",
    timestamp: "2026-05-03 10:31",
    actor: "Admin",
    area: "Homepage Sections",
    action: "Changed homepage section visibility",
    severity: "Tracked",
    status: "Recorded",
    immutable: true,
    details:
      "Homepage service section visibility was reviewed or changed inside predefined safe homepage controls.",
  },
  {
    id: "LOG-0003",
    time: "Yesterday 18:12",
    timestamp: "2026-05-02 18:12",
    actor: "Admin",
    area: "HumanAgents",
    action: "Approved HumanAgent profile",
    severity: "Tracked",
    status: "Recorded",
    immutable: true,
    details:
      "A HumanAgent profile approval action was recorded for agent management and payout accountability.",
  },
  {
    id: "LOG-0004",
    time: "Yesterday 16:44",
    timestamp: "2026-05-02 16:44",
    actor: "Admin",
    area: "Services",
    action: "Updated service draft",
    severity: "Tracked",
    status: "Recorded",
    immutable: true,
    details:
      "A business service draft was updated. This action affects service setup but does not alter StayFinder core branding.",
  },
  {
    id: "LOG-0005",
    time: "Yesterday 15:20",
    timestamp: "2026-05-02 15:20",
    actor: "Admin",
    area: "Property Listings",
    action: "Updated property dimension",
    severity: "Tracked",
    status: "Recorded",
    immutable: true,
    details:
      "A property dimension or listing field was updated through the admin/property control system.",
  },
  {
    id: "LOG-0006",
    time: "Yesterday 14:55",
    timestamp: "2026-05-02 14:55",
    actor: "Admin",
    area: "Modules",
    action: "Opened module controls",
    severity: "Info",
    status: "Recorded",
    immutable: true,
    details:
      "Admin opened module controls to review advanced admin sections and available business expansion modules.",
  },
] as const;
// PLATFORM_VISION_START

export const platformMoatCards = [
  {
    title: "AI-Standardized Property Intake",
    status: "Core Moat",
    description:
      "The strongest advantage is not generic AI search. The moat is clean structured property intake controlled by AI before listings become trusted and searchable.",
    points: [
      "Messy input becomes structured listing data",
      "Better listing data improves search quality",
      "Better search improves customer trust",
      "Better trust improves lead conversion",
    ],
  },
  {
    title: "Real Estate Operating System",
    status: "Strategic Direction",
    description:
      "StayFinder should evolve into a controlled real estate business operating platform, not just a listing website with AI decoration.",
    points: [
      "Listings",
      "Leads",
      "Agents",
      "Services",
      "Media quality",
      "Business intelligence",
    ],
  },
  {
    title: "Protected Business Expansion",
    status: "Builder-Controlled",
    description:
      "The business owner can expand services and control business variables, but cannot destroy the core identity, color system, or real estate platform structure.",
    points: [
      "Business variables allowed",
      "Core brand identity protected",
      "Template switching belongs to builder layer",
      "Audit logs track important admin actions",
    ],
  },
] as const;

export const aiListingQualityGate = [
  {
    title: "Required Listing Fields",
    status: "Core Check",
    description:
      "AI should check whether each listing has the minimum required property data before it becomes trusted/search-ready.",
    checks: [
      "Property title",
      "Location",
      "City/locality",
      "Price",
      "Property type",
      "Availability status",
      "Bedrooms",
      "Bathrooms",
      "Area",
    ],
  },
  {
    title: "Structured Room Details",
    status: "Quality Check",
    description:
      "Listings should move toward room-by-room structure instead of vague descriptions.",
    checks: [
      "Bedroom details",
      "Bathroom details",
      "Living room details",
      "Kitchen details",
      "Balcony/terrace/garden if applicable",
      "Furnishing status",
      "Property age",
    ],
  },
  {
    title: "Trust & Search Readiness",
    status: "Verification Check",
    description:
      "The system should detect weak listings before they reduce search quality or customer trust.",
    checks: [
      "Location accuracy",
      "Price consistency",
      "Duplicate listing risk",
      "Missing trust markers",
      "Incomplete owner/contact details",
      "Search/filter compatibility",
    ],
  },
] as const;

export const mediaStandards = [
  {
    title: "Required Property Photos",
    status: "Future Standard",
    description:
      "Each property should eventually follow a minimum media checklist so customers see every listing from a consistent perspective.",
    items: [
      "Front exterior photo",
      "Entrance photo",
      "Living room photo",
      "Bedroom photos",
      "Bathroom photos",
      "Kitchen photo",
      "Balcony/terrace/garden photo if applicable",
      "Road/access photo if applicable",
      "Building/common area photo if applicable",
    ],
  },
  {
    title: "Walkthrough Video",
    status: "Future Standard",
    description:
      "A short walkthrough video should help verify the property and reduce fake or low-quality listings.",
    items: [
      "Entrance visible",
      "Main rooms covered",
      "Bathroom/kitchen shown",
      "Lighting is usable",
      "Video is not too shaky",
      "Optional neighborhood/context video",
    ],
  },
  {
    title: "AI Media Warnings",
    status: "AI Prompt Layer",
    description:
      "AI should prompt users when required media is missing or poor quality.",
    items: [
      "Bathroom image missing",
      "Kitchen image appears too dark",
      "No exterior image uploaded",
      "Video walkthrough does not show entrance",
      "Property location needs map confirmation",
    ],
  },
] as const;

export const roleBasedAICopilots = [
  {
    role: "Customer AI",
    purpose: "Help customers search, compare, shortlist, and understand properties.",
    permissions: [
      "Read verified listings",
      "Interpret customer requirements",
      "Suggest shortlists",
      "Explain locality and budget fit",
    ],
  },
  {
    role: "Property Owner AI",
    purpose: "Help owners create complete, structured, media-ready listings.",
    permissions: [
      "Guide listing creation",
      "Prompt missing fields",
      "Check media checklist",
      "Suggest pricing review",
    ],
  },
  {
    role: "HumanAgent AI",
    purpose: "Support field agents with leads, verification, local mapping, and sales workflows.",
    permissions: [
      "View assigned leads",
      "Guide property verification",
      "Support lead follow-up",
      "Show assigned services only",
    ],
  },
  {
    role: "Admin AI",
    purpose: "Assist admins with listing quality, lead analytics, fraud detection, and search/filter tuning.",
    permissions: [
      "Review listing quality",
      "Flag suspicious activity",
      "Analyze leads",
      "Suggest search/filter improvements",
    ],
  },
  {
    role: "Vendor AI",
    purpose: "Help vendors respond to service leads and manage quotation/support workflows.",
    permissions: [
      "View assigned service requests",
      "Support quote preparation",
      "Track workflow status",
      "Cannot access unrelated admin data",
    ],
  },
  {
    role: "Super Admin / Builder AI",
    purpose: "Support platform expansion, module planning, audit review, and template-level control.",
    permissions: [
      "Review modules",
      "Plan expansion",
      "Access builder-level controls",
      "Review audit systems",
    ],
  },
] as const;

export const adminPermissionRoles = [
  {
    role: "Super Admin / Builder",
    access: "Full platform and builder-level controls",
    lockedAreas: [],
  },
  {
    role: "Business Owner",
    access: "Business operations, listings, leads, services, and safe homepage controls",
    lockedAreas: [
      "Core visual identity",
      "Template switching",
      "Immutable audit-log editing",
    ],
  },
  {
    role: "Staff Admin",
    access: "Day-to-day listing, lead, and service operations",
    lockedAreas: [
      "Builder controls",
      "Brand identity",
      "Permission architecture",
    ],
  },
  {
    role: "Listing Manager",
    access: "Listing quality, property data, and media checklist workflow",
    lockedAreas: [
      "Service module publishing",
      "HumanAgent payouts",
      "Master builder controls",
    ],
  },
  {
    role: "HumanAgent",
    access: "Assigned leads, assigned services, referral tracking, and field workflows",
    lockedAreas: [
      "Master Control Room",
      "Brand controls",
      "Global listing database edits",
      "Audit-log editing",
    ],
  },
  {
    role: "Vendor / Partner",
    access: "Assigned service requests and workflow updates",
    lockedAreas: [
      "Property database",
      "Admin analytics",
      "Brand controls",
      "Other vendor data",
    ],
  },
  {
    role: "Viewer / Analyst",
    access: "Read-only dashboards and reports",
    lockedAreas: [
      "Create/edit/delete actions",
      "Payouts",
      "Permission controls",
    ],
  },
] as const;

// PLATFORM_VISION_END


