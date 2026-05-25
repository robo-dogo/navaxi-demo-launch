export type ListingJourneyDimension =
  | "Property"
  | "Build Project"
  | "Hotel"
  | "B&B"
  | "PG / Hostel"
  | "Service";

export type ListingJourneyInputType =
  | "agreement"
  | "optionCards"
  | "text"
  | "textarea"
  | "select"
  | "number"
  | "counterGroup"
  | "switchGroup"
  | "mediaUpload"
  | "review"
  | "supportAction";

export type ListingJourneyMediaKind = "image" | "video" | "document" | "map" | "icon";

export type ListingJourneyDisplayAsset = {
  kind: ListingJourneyMediaKind;
  label: string;
  src?: string;
  icon?: string;
  alt?: string;
};

export type ListingJourneyField = {
  id: string;
  label: string;
  type: ListingJourneyInputType;
  required?: boolean;
  placeholder?: string;
  options?: string[];
  icon?: string;
  helperText?: string;
  whyThisMatters?: string;
  accepts?: ListingJourneyMediaKind[];
  allowAttachmentInput?: boolean;
  allowDragDrop?: boolean;
  requiresUserLabel?: boolean;
  minimumCount?: number;
  recommendedCount?: number;
  displayAssets?: ListingJourneyDisplayAsset[];
};

export type ListingJourneyStage = {
  id: string;
  short: string;
  title: string;
  intent: string;
  icon: string;
  compactPrompt: string;
  botPrompt: string;
  whyThisStageMatters: string;
  fields: ListingJourneyField[];
};

export type ListingJourneySchema = {
  id: string;
  title: string;
  version: string;
  dimensions: ListingJourneyDimension[];
  stages: ListingJourneyStage[];
  mediaPolicy: {
    minimumImages: number;
    recommendedImages: number;
    recommendedVideo: boolean;
    requiredLabels: boolean;
    allowedKinds: ListingJourneyMediaKind[];
    userGuidance: string;
    uploadPrompt: string;
    labelPrompt: string;
  };
  finalReview: {
    title: string;
    description: string;
    legalTermsPlaceholder: string;
    confirmText: string;
  };
};

export const listingJourneySchema: ListingJourneySchema = {
  id: "stayfinder-listing-intake-v1",
  title: "StayFinder Listing Intake Journey",
  version: "1.0.0",
  dimensions: ["Property", "Build Project", "Hotel", "B&B", "PG / Hostel", "Service"],
  mediaPolicy: {
    minimumImages: 2,
    recommendedImages: 5,
    recommendedVideo: true,
    requiredLabels: true,
    allowedKinds: ["image", "video", "document", "map"],
    userGuidance:
      "Minimum 2 clear images are required. 5 images are highly recommended. Add a short label to every image or video so verification, search, and customer understanding improve.",
    uploadPrompt:
      "Upload or attach listing media. Start with exterior/front view and one clear interior or main-service proof image. Add more images if available.",
    labelPrompt:
      "Please label each uploaded image or video. Example: Exterior front, bedroom, bathroom, kitchen, access road, menu, service proof, license, or walkthrough.",
  },
  finalReview: {
    title: "Final Listing Review",
    description:
      "Review the complete listing before submission. This page can later generate the user email copy, admin record, verification record, and legal/contract agreement.",
    legalTermsPlaceholder:
      "Legal terms, owner/platform agreement, HumanAgent terms, buyer/customer terms, and final consent text will appear here.",
    confirmText:
      "I confirm the listing information is accurate and understand it will be approved only after Human Verification.",
  },
  stages: [
    {
      id: "agreement",
      short: "Agree",
      title: "Human Verification Agreement",
      intent: "Get listing approval consent before intake starts.",
      icon: "shield",
      compactPrompt: "Accept Human Verification to continue.",
      botPrompt:
        "All listings are approved only after Human Verification. Do you accept this listing protocol?",
      whyThisStageMatters:
        "This protects customers, owners, agents, service providers, and the platform from false or low-quality listings.",
      fields: [
        {
          id: "agreementAccepted",
          label: "I accept Human Verification",
          type: "agreement",
          required: true,
          icon: "shield",
          whyThisMatters:
            "Without this consent, the platform cannot treat the listing as verification-ready.",
        },
      ],
    },
    {
      id: "dimension",
      short: "Dimension",
      title: "Business Dimension",
      intent: "Select the major listing dimension.",
      icon: "grid",
      compactPrompt: "Choose the listing dimension.",
      botPrompt:
        "What are you listing? Choose Property, Build Project, Hotel, B&B, PG / Hostel, or Service.",
      whyThisStageMatters:
        "The dimension controls the fields, verification checklist, search filters, and final listing template.",
      fields: [
        {
          id: "dimension",
          label: "Dimension",
          type: "optionCards",
          required: true,
          icon: "grid",
          options: ["Property", "Build Project", "Hotel", "B&B", "PG / Hostel", "Service"],
          whyThisMatters:
            "Choosing the right dimension keeps the rest of the form relevant and avoids wrong verification logic.",
        },
      ],
    },
    {
      id: "purpose",
      short: "Purpose",
      title: "Purpose and Listing Path",
      intent: "Choose the action or availability path.",
      icon: "tag",
      compactPrompt: "Choose the purpose.",
      botPrompt:
        "What is the purpose of this listing? You can select a button or type the number shown beside an option.",
      whyThisStageMatters:
        "Purpose changes pricing, visibility, search behavior, and what a customer expects from the listing.",
      fields: [
        {
          id: "purpose",
          label: "Purpose",
          type: "optionCards",
          required: true,
          icon: "tag",
          whyThisMatters:
            "A rental, sale, short stay, build project, or service listing needs different business rules.",
        },
      ],
    },
    {
      id: "subcategory",
      short: "Subcat",
      title: "Subcategory",
      intent: "Capture the subtype inside the dimension.",
      icon: "map",
      compactPrompt: "Choose a subcategory.",
      botPrompt:
        "Choose the subcategory. This decides the exact verification checklist and listing template.",
      whyThisStageMatters:
        "Subcategory tells the system which details are required and prevents customers from seeing unclear listings.",
      fields: [
        {
          id: "subcategory",
          label: "Subcategory",
          type: "optionCards",
          required: true,
          icon: "map",
          whyThisMatters:
            "This tells us which verification checklist, pricing logic, media standards, and search filters apply.",
        },
        {
          id: "subcategorySupport",
          label: "Not on the list? Get in touch",
          type: "supportAction",
          icon: "phone",
          helperText:
            "If your listing type is missing, support can create or route the correct listing path.",
        },
      ],
    },
    {
      id: "location",
      short: "Location",
      title: "City and Listing Type",
      intent: "Collect core location and listing category data.",
      icon: "home",
      compactPrompt: "Add city and type.",
      botPrompt:
        "Tell us the city, location, listing type, status, and map/location information.",
      whyThisStageMatters:
        "Location and type are the foundation of search, verification, customer trust, and local matching.",
      fields: [
        {
          id: "city",
          label: "City",
          type: "text",
          required: true,
          placeholder: "Example: Goa, Mapusa, Panaji",
          icon: "map",
          whyThisMatters:
            "City connects your listing to local search, service routing, and HumanAgent assignment.",
        },
        {
          id: "type",
          label: "Type",
          type: "select",
          required: true,
          icon: "home",
          whyThisMatters:
            "Type helps customers quickly understand what kind of property, stay, project, or service this is.",
        },
      ],
    },
    {
      id: "details",
      short: "Details",
      title: "Vital Listing Details",
      intent: "Collect title, address, legal status, price, and required basics.",
      icon: "text",
      compactPrompt: "Add vital details.",
      botPrompt:
        "Now add the core details customers and verification teams need to understand the listing.",
      whyThisStageMatters:
        "Vital details reduce back-and-forth and make the listing ready for search, verification, and final review.",
      fields: [
        {
          id: "title",
          label: "Listing title",
          type: "text",
          required: true,
          placeholder: "Example: 2BHK near school with parking",
          icon: "text",
          whyThisMatters:
            "A clear title improves customer understanding and search result quality.",
        },
        {
          id: "location",
          label: "Location / locality",
          type: "text",
          required: true,
          icon: "map",
          whyThisMatters:
            "Locality helps users compare distance, access, and neighborhood suitability.",
        },
        {
          id: "googlePin",
          label: "Google pin / map link",
          type: "text",
          required: true,
          icon: "map",
          whyThisMatters:
            "A map pin helps prevent fake or misleading listings and improves location accuracy.",
        },
      ],
    },
    {
      id: "spatial",
      short: "Space",
      title: "Spatial Information",
      intent: "Capture rooms, counters, size, and physical features.",
      icon: "grid",
      compactPrompt: "Add room and space details.",
      botPrompt:
        "Add room counts and spatial details. You can tap counters or type numbers.",
      whyThisStageMatters:
        "Spatial information helps customers filter listings and helps verification teams check completeness.",
      fields: [
        {
          id: "counts",
          label: "Room and space counters",
          type: "counterGroup",
          icon: "grid",
          whyThisMatters:
            "Counters make the listing searchable by bedrooms, bathrooms, rooms, beds, or service capacity.",
        },
      ],
    },
    {
      id: "features",
      short: "Features",
      title: "Feature Switchboard",
      intent: "Capture amenities, facilities, and service features.",
      icon: "check",
      compactPrompt: "Toggle available features.",
      botPrompt:
        "Select the available features. You can tap switches or type numbers separated by commas.",
      whyThisStageMatters:
        "Features help customers find listings that match their actual needs.",
      fields: [
        {
          id: "features",
          label: "Feature switches",
          type: "switchGroup",
          icon: "check",
          whyThisMatters:
            "Feature switches power filters, recommendations, and customer expectation matching.",
        },
      ],
    },
    {
      id: "media",
      short: "Media",
      title: "Media and Visual Proof",
      intent: "Collect images, video, labels, and visual verification material.",
      icon: "image",
      compactPrompt: "Upload and label media.",
      botPrompt:
        "Upload at least 2 clear images. 5 images are highly recommended. Label every image or video.",
      whyThisStageMatters:
        "Media quality is central to trust, verification, search readiness, and lead conversion.",
      fields: [
        {
          id: "mediaUploads",
          label: "Images and videos",
          type: "mediaUpload",
          required: true,
          icon: "image",
          accepts: ["image", "video"],
          allowAttachmentInput: true,
          allowDragDrop: true,
          requiresUserLabel: true,
          minimumCount: 2,
          recommendedCount: 5,
          helperText:
            "Minimum 2 images required. 5 highly recommended. Add labels such as Exterior, Bedroom, Bathroom, Kitchen, Access road, Service proof, or Walkthrough.",
          whyThisMatters:
            "Labeled media allows the platform to understand what each upload shows and helps Human Verification move faster.",
          displayAssets: [
            { kind: "icon", label: "Exterior", icon: "home" },
            { kind: "icon", label: "Interior", icon: "image" },
            { kind: "icon", label: "Map/access", icon: "map" },
            { kind: "video", label: "Walkthrough video", icon: "image" },
          ],
        },
      ],
    },
    {
      id: "context",
      short: "Context",
      title: "Description and Local Context",
      intent: "Capture natural-language listing context and exceptions.",
      icon: "text",
      compactPrompt: "Add description and context.",
      botPrompt:
        "Describe the listing in normal language and add local context or exceptions.",
      whyThisStageMatters:
        "Context explains details that fields alone cannot capture, especially local or unusual conditions.",
      fields: [
        {
          id: "description",
          label: "Description",
          type: "textarea",
          icon: "text",
          whyThisMatters:
            "A human-readable description improves trust and helps AI/HumanAgent review the listing.",
        },
        {
          id: "localContext",
          label: "Local context / exception notes",
          type: "textarea",
          icon: "text",
          whyThisMatters:
            "Local exceptions help the platform avoid rejecting valid listings because of unusual conditions.",
        },
      ],
    },
    {
      id: "legal",
      short: "Legal",
      title: "Legal and Local Formalities",
      intent: "Capture legal note, ownership context, and verification risk.",
      icon: "shield",
      compactPrompt: "Add legal context.",
      botPrompt:
        "Add anything important about ownership, permissions, society rules, tax, license, or disputes.",
      whyThisStageMatters:
        "Legal context protects the business, users, owners, and platform from unsafe or misleading listings.",
      fields: [
        {
          id: "legalNote",
          label: "Legal note",
          type: "textarea",
          icon: "shield",
          whyThisMatters:
            "Unknown legal status can still be submitted, but it must be marked for Human Verification.",
        },
      ],
    },
    {
      id: "contact",
      short: "Contact",
      title: "Contact and Assistance",
      intent: "Collect owner, manager, provider, or HumanAgent contact details.",
      icon: "phone",
      compactPrompt: "Add contact details.",
      botPrompt:
        "Who should the platform contact for verification, support, or follow-up?",
      whyThisStageMatters:
        "A verified contact enables HumanAgent follow-up and prevents abandoned or unreachable listings.",
      fields: [
        {
          id: "contactName",
          label: "Contact name",
          type: "text",
          required: true,
          icon: "phone",
          whyThisMatters:
            "The verification team needs a real contact person for follow-up.",
        },
        {
          id: "contactPhone",
          label: "Phone / WhatsApp",
          type: "text",
          required: true,
          icon: "phone",
          whyThisMatters:
            "Phone or WhatsApp is needed for practical verification and owner/support communication.",
        },
      ],
    },
    {
      id: "review",
      short: "Review",
      title: "Review and Verification",
      intent: "Show missing information, explain why it matters, and prepare final review.",
      icon: "check",
      compactPrompt: "Review missing info and submit.",
      botPrompt:
        "Review the listing. Missing items will explain why they matter and what to do next.",
      whyThisStageMatters:
        "The review stage prevents incomplete listings from entering the platform silently.",
      fields: [
        {
          id: "reviewChecklist",
          label: "Verification checklist",
          type: "review",
          icon: "check",
          whyThisMatters:
            "This explains what is missing, why it matters, and whether HumanAgent or support help is needed.",
        },
      ],
    },
  ],
};

export function getListingJourneyStage(stageId: string) {
  return listingJourneySchema.stages.find((stage) => stage.id === stageId);
}

export function getRequiredListingJourneyFields() {
  return listingJourneySchema.stages.flatMap((stage) =>
    stage.fields
      .filter((field) => field.required)
      .map((field) => ({
        stageId: stage.id,
        stageTitle: stage.title,
        fieldId: field.id,
        label: field.label,
        whyThisMatters: field.whyThisMatters || stage.whyThisStageMatters,
      }))
  );
}

export function getMediaUploadPolicy() {
  return listingJourneySchema.mediaPolicy;
}