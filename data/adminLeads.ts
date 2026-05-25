export type LeadStatus = "New" | "Contacted" | "Assigned" | "Closed" | "Review";
export type LeadPriority = "High" | "Medium" | "Low";

export type AdminLead = {
  id: string;
  customerName: string;
  phone: string;
  source: string;
  interest: string;
  city: string;
  assignedTo: string;
  destination: string;
  status: LeadStatus;
  priority: LeadPriority;
  createdAt: string;
  notes: string;
};

export const adminLeads: AdminLead[] = [
  {
    id: "LEAD-001",
    customerName: "Rahul Singh",
    phone: "+91 98765 10001",
    source: "Property detail page",
    interest: "2BHK rental in Sakchi",
    city: "Jamshedpur",
    assignedTo: "Owner",
    destination: "Owner WhatsApp + Admin Inbox",
    status: "New",
    priority: "High",
    createdAt: "Today 11:20",
    notes:
      "Customer wants a 2BHK rental near Sakchi with parking and quick visit availability.",
  },
  {
    id: "LEAD-002",
    customerName: "Priya Kumari",
    phone: "+91 98765 10002",
    source: "Homepage service section",
    interest: "Rental Agreement Help",
    city: "Jamshedpur",
    assignedTo: "Farhan Khan",
    destination: "Legal documentation partner",
    status: "Assigned",
    priority: "High",
    createdAt: "Today 10:55",
    notes:
      "Agreement support request. Needs owner/tenant agreement documentation guidance.",
  },
  {
    id: "LEAD-003",
    customerName: "Ankit Roy",
    phone: "+91 98765 10003",
    source: "Service page",
    interest: "Furniture Rental",
    city: "Jamshedpur",
    assignedTo: "Riya Verma",
    destination: "Furniture partner queue",
    status: "Contacted",
    priority: "Medium",
    createdAt: "Yesterday 18:30",
    notes:
      "Interested in bed, wardrobe, study table, and sofa rental package for 6 months.",
  },
  {
    id: "LEAD-004",
    customerName: "Neha Sharma",
    phone: "+91 98765 10004",
    source: "Property inquiry",
    interest: "PG for women with Wi-Fi",
    city: "Jamshedpur",
    assignedTo: "Admin Review",
    destination: "Admin Inbox",
    status: "Review",
    priority: "Medium",
    createdAt: "Yesterday 16:15",
    notes:
      "Needs PG filtering by women-only, Wi-Fi, food preference, and sharing type.",
  },
  {
    id: "LEAD-005",
    customerName: "Vikram Mehta",
    phone: "+91 98765 10005",
    source: "Property visit request",
    interest: "Site visit coordination",
    city: "Jamshedpur",
    assignedTo: "Amit Sharma",
    destination: "HumanAgent Queue",
    status: "Assigned",
    priority: "High",
    createdAt: "Yesterday 14:40",
    notes:
      "Potential paid/assisted visit lead. HumanAgent can coordinate property visit timing.",
  },
];