"use client";

import DemoWorkspaceNav from "@/components/DemoWorkspaceNav";

import { useEffect, useMemo, useRef, useState, type RefObject } from "react";
import {
  addProfileIntent,
  createAccountWithEmail,
  getCurrentSessionUser,
  getProfileByUserId,
  requestPasswordResetForEmail,
  signInWithEmail,
  signOutAccount,
  upsertProfileForUser,
  type AccountIntent,
  type AccountProfile,
} from "@/lib/accountProfileStore";
import { recordDemoEvent, type DemoPosterType } from "@/lib/demoVault";
import { getSupabaseBrowserClient } from "@/lib/supabaseBrowserClient";
import { type ListingRow } from "@/lib/listingStore";

type Intent = AccountIntent;
type Profile = AccountProfile;

type AccountStep = "signin" | "intent" | "details" | "workspace";

const intentCards: Array<{
  id: Intent;
  title: string;
  helper: string;
  href?: string;
}> = [
  { id: "find_property", title: "Find Property", helper: "Browse, save, review, and request help." },
  { id: "list_property", title: "List / Sell", helper: "Post property leads and keep them organized." },
  { id: "get_work_done", title: "Get Work Done", helper: "Request property-related services and support." },
  { id: "offer_services", title: "Offer Services", helper: "Offer skills or services with the same account." },
  {
    id: "join_consultant",
    title: "Join as Consultant",
    helper: "Consultant workspace for leads, posting, and field tasks.",
    href: "/consultant-workspace",
  },
  { id: "build_project", title: "Build a Project", helper: "Plan and run project workspaces.", href: "/build-project" },
];

function actorTypeFromProfile(profile: Profile): DemoPosterType {
  if (profile.capabilities.includes("admin") || profile.is_admin) return "admin";
  if (profile.capabilities.includes("consultant") || profile.consultant_status !== "none") return "consultant";
  return "regular";
}

function intentTitle(intent: Intent) {
  return intentCards.find((card) => card.id === intent)?.title || intent;
}

function InfoCard({
  title,
  helper,
  items,
}: {
  title: string;
  helper: string;
  items: string[];
}) {
  return (
    <section className="rounded-[1.5rem] bg-white p-4 shadow-sm ring-1 ring-slate-200">
      <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">{title}</p>
      <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">{helper}</p>
      <div className="mt-4 grid gap-2">
        {items.map((item) => (
          <div
            key={item}
            className="rounded-[1rem] bg-slate-50 px-3 py-2 text-sm font-bold text-slate-700 ring-1 ring-slate-100"
          >
            {item}
          </div>
        ))}
      </div>
    </section>
  );
}

function ListingStatusBadge({ status }: { status?: string }) {
  let label = "Admin verification pending";
  let colorClass = "bg-amber-50 text-amber-700 ring-amber-100";

  if (status === "in_review") {
    label = "Admin review in progress";
    colorClass = "bg-blue-50 text-blue-700 ring-blue-100";
  } else if (status === "needs_update") {
    label = "Needs update";
    colorClass = "bg-rose-50 text-rose-700 ring-rose-100";
  } else if (status === "approved") {
    label = "Admin approved";
    colorClass = "bg-emerald-50 text-emerald-700 ring-emerald-100";
  } else if (status === "rejected") {
    label = "Not approved";
    colorClass = "bg-slate-100 text-slate-600 ring-slate-200";
  }

  return (
    <span className={`rounded-full px-2 py-0.5 text-[10px] font-black uppercase tracking-wider ring-1 ${colorClass}`}>
      {label}
    </span>
  );
}

const LOCAL_SAVED_KEY_V1 = "navaxi.savedProperties.v1";
const LOCAL_SAVED_KEY_LEGACY = "navaxi-demo-saved-listings";
const LOCAL_LIKED_KEY_V1 = "navaxi.likedProperties.v1";

function isVideoSrc(src: unknown): boolean {
  if (!src || typeof src !== "string") return false;
  const clean = src.trim().toLowerCase();
  if (clean.startsWith("data:video/")) return true;
  if (clean.startsWith("video/")) return true;
  const videoExtensions = [".mp4", ".webm", ".mov", ".m4v"];
  if (videoExtensions.some((ext) => clean.endsWith(ext))) return true;
  return false;
}

export default function DemoAccountsPage() {
  const [searchIntent, setSearchIntent] = useState<Intent | null>(null);
  const [step, setStep] = useState<AccountStep>("signin");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [name, setName] = useState("");
  const [phone, setPhone] = useState("");
  const [intents, setIntents] = useState<Intent[]>([]);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [authUser, setAuthUser] = useState<any>(null);
  const [message, setMessage] = useState("Sign in or create an account.");
  const [isBusy, setIsBusy] = useState(false);
  const [nextRoute, setNextRoute] = useState<string | null>(null);

  // My Listings state
  const [listings, setListings] = useState<ListingRow[]>([]);
  const [isLoadingListings, setIsLoadingListings] = useState(false);
  const [listingsError, setListingsError] = useState<string | null>(null);

  // Saved Properties state
  const [savedListings, setSavedListings] = useState<any[]>([]);
  const [isLoadingSaved, setIsLoadingSaved] = useState(false);

  // Liked Properties state
  const [likedListings, setLikedListings] = useState<any[]>([]);
  const [isLoadingLiked, setIsLoadingLiked] = useState(false);

  // Dashboard state
  const [isMyListingsOpen, setIsMyListingsOpen] = useState(false);
  const [isSavedPropertiesOpen, setIsSavedPropertiesOpen] = useState(false);
  const [isLikedPropertiesOpen, setIsLikedPropertiesOpen] = useState(false);
  const [isInboxOpen, setIsInboxOpen] = useState(false);
  const [isBulkUploadOpen, setIsBulkUploadOpen] = useState(false);
  const [isPerformanceOpen, setIsPerformanceOpen] = useState(false);
  const [isAdminMessageOpen, setIsAdminMessageOpen] = useState(false);
  const [expandedListingId, setExpandedListingId] = useState<string | null>(null);
  const [mediaUploadState, setMediaUploadState] = useState<{
    listingId: string | null;
    isUploading: boolean;
  }>({ listingId: null, isUploading: false });
  const [pendingDeleteId, setPendingDeleteId] = useState<string | null>(null);
  const [cardImageIndexes, setCardImageIndexes] = useState<Record<string, number>>({});
  const [constructionPopup, setConstructionPopup] = useState<{
    show: boolean;
    type: "admin" | "account";
  }>({ show: false, type: "admin" });

  // Message to Admin / Support state
  const [adminNote, setAdminNote] = useState("");
  const [isRecording, setIsRecording] = useState(false);
  const [audioUrl, setAudioUrl] = useState<string | null>(null);
  const [recordingTime, setRecordingTime] = useState(0);
  const [isMediaSupported, setIsMediaSupported] = useState(true);
  const mediaRecorderRef = useRef<MediaRecorder | null>(null);
  const chunksRef = useRef<Blob[]>([]);
  const timerRef = useRef<NodeJS.Timeout | null>(null);

  useEffect(() => {
    setIsMediaSupported(typeof window !== "undefined" && !!window.MediaRecorder);
  }, []);

  useEffect(() => {
    if (typeof window === "undefined") return;
    const params = new URLSearchParams(window.location.search);
    const intentParam = params.get("intent") as Intent | null;
    const nextParam = params.get("next")?.trim();
    if (intentParam && intentCards.some((card) => card.id === intentParam)) {
      setSearchIntent(intentParam);
    }
    if (nextParam?.startsWith("/")) {
      setNextRoute(nextParam);
    }
  }, []);

  useEffect(() => {
    if (searchIntent && intentCards.some((card) => card.id === searchIntent)) {
      setIntents((current) => (current.includes(searchIntent) ? current : [...current, searchIntent]));
      setStep("intent");
      setMessage(`${intentTitle(searchIntent)} selected. Continue account setup.`);
    }
  }, [searchIntent]);

  useEffect(() => {
    let active = true;

    async function bootstrap() {
      try {
        const user = await getCurrentSessionUser();
        if (!active || !user) return;

        setAuthUser(user);

        const existingProfile = await getProfileByUserId(user.id);
        if (!active || !existingProfile) return;

        setProfile(existingProfile);
        setName(existingProfile.full_name);
        setEmail(existingProfile.email);
        setPhone(existingProfile.phone);
        setIntents(existingProfile.intents);
        setStep("workspace");
        setMessage(`${existingProfile.full_name || "Account"} workspace restored.`);

        recordDemoEvent("workspace_opened", {
          actorName: existingProfile.full_name,
          actorType: actorTypeFromProfile(existingProfile),
          sourcePage: "demo-accounts",
          meta: {
            restored: true,
            activeIntent: existingProfile.active_intent,
          },
        });
      } catch (error) {
        console.error("Account bootstrap/session restore failed:", error);
        if (active) {
          setMessage("Sign in or create an account.");
        }
      }
    }

    bootstrap();

    return () => {
      active = false;
    };
  }, []);

  // Fetch listings for profile
  useEffect(() => {
    const p = profile;
    if (!p) return;

    let active = true;

    async function fetchListings() {
      if (!p) return;
      setIsLoadingListings(true);
      setListingsError(null);

      try {
        const supabase = getSupabaseBrowserClient();
        const { data, error } = await supabase
          .from("listings")
          .select("*")
          .or(`user_id.eq.${p.auth_user_id},submitter_email.eq.${p.email}`)
          .order("created_at", { ascending: false });

        if (!active) return;

        if (error) {
          console.error("Fetch listings error:", error);
          setListingsError("Could not load listings right now.");
          return;
        }

        setListings(data || []);
      } catch (err) {
        console.error("Fetch listings exception:", err);
        if (active) setListingsError("Could not load listings right now.");
      } finally {
        if (active) setIsLoadingListings(false);
      }
    }

    fetchListings();

    return () => {
      active = false;
    };
  }, [profile]);

  // Fetch saved properties for profile
  useEffect(() => {
    const p = profile;
    if (!p) return;

    let active = true;

    async function fetchSaved() {
      if (!p) return;
      setIsLoadingSaved(true);

      try {
        const userKey = p.auth_user_id || p.email || "guest";
        const raw = window.localStorage.getItem(LOCAL_SAVED_KEY_V1);
        const parsed = raw ? JSON.parse(raw) : {};
        const savedIds = parsed[userKey] || [];

        if (savedIds.length === 0) {
          setSavedListings([]);
          return;
        }

        const supabase = getSupabaseBrowserClient();
        const { data, error } = await supabase
          .from("listings")
          .select("*")
          .in("id", savedIds);

        if (!active) return;

        if (error) {
          console.error("Fetch saved listings error:", error);
          return;
        }

        setSavedListings(data || []);
      } catch (err) {
        console.error("Fetch saved listings exception:", err);
      } finally {
        if (active) setIsLoadingSaved(false);
      }
    }

    fetchSaved();

    return () => {
      active = false;
    };
  }, [profile]);

  // Fetch liked properties for profile
  useEffect(() => {
    const p = profile;
    if (!p) return;

    let active = true;

    async function fetchLiked() {
      if (!p) return;
      setIsLoadingLiked(true);

      try {
        const userKey = p.auth_user_id || p.email || "guest";
        const raw = window.localStorage.getItem(LOCAL_LIKED_KEY_V1);
        const parsed = raw ? JSON.parse(raw) : {};
        const likedIds = parsed[userKey] || [];

        if (likedIds.length === 0) {
          setLikedListings([]);
          return;
        }

        const supabase = getSupabaseBrowserClient();
        const { data, error } = await supabase
          .from("listings")
          .select("*")
          .in("id", likedIds);

        if (!active) return;

        if (error) {
          console.error("Fetch liked listings error:", error);
          return;
        }

        setLikedListings(data || []);
      } catch (err) {
        console.error("Fetch liked listings exception:", err);
      } finally {
        if (active) setIsLoadingLiked(false);
      }
    }

    fetchLiked();

    return () => {
      active = false;
    };
  }, [profile]);

  async function deleteListing(id: string) {
    if (!profile) return;

    try {
      const supabase = getSupabaseBrowserClient();
      const { error } = await supabase
        .from("listings")
        .delete()
        .eq("id", id)
        .or(`user_id.eq.${profile.auth_user_id},submitter_email.eq.${profile.email}`);

      if (error) {
        console.error("Delete listing error:", error);
        setMessage("Could not delete listing. Please try again.");
        return;
      }

      setListings(current => current.filter(l => l.id !== id));
      setExpandedListingId(null);
      setPendingDeleteId(null);
      setMessage("Listing deleted successfully.");
      window.setTimeout(() => setMessage(""), 3000);
    } catch (err) {
      console.error("Delete listing exception:", err);
      setMessage("Could not delete listing. Please try again.");
    }
  }

  async function removeSavedProperty(id: string) {
    if (!profile) return;
    
    setSavedListings(current => current.filter(l => l.id !== id));

    try {
      const userKey = profile.auth_user_id || profile.email || "guest";
      const raw = window.localStorage.getItem(LOCAL_SAVED_KEY_V1);
      const parsed = raw ? JSON.parse(raw) : {};
      const savedIds = parsed[userKey] || [];
      const nextIds = savedIds.filter((sid: string) => sid !== id);
      parsed[userKey] = nextIds;
      
      window.localStorage.setItem(LOCAL_SAVED_KEY_V1, JSON.stringify(parsed));
    } catch (err) {
      console.error("Remove saved property error:", err);
    }
  }

  async function removeLikedProperty(id: string) {
    if (!profile) return;

    setLikedListings(current => current.filter(l => l.id !== id));

    try {
      const userKey = profile.auth_user_id || profile.email || "guest";
      const raw = window.localStorage.getItem(LOCAL_LIKED_KEY_V1);
      const parsed = raw ? JSON.parse(raw) : {};
      const likedIds = parsed[userKey] || [];
      const nextIds = likedIds.filter((sid: string) => sid !== id);
      parsed[userKey] = nextIds;

      window.localStorage.setItem(LOCAL_LIKED_KEY_V1, JSON.stringify(parsed));
    } catch (err) {
      console.error("Remove liked property error:", err);
    }
  }

  async function handleQuickAddMedia(listing: ListingRow, files: FileList | null) {
    if (!files || files.length === 0) return;
    
    setMediaUploadState({ listingId: listing.id, isUploading: true });
    setMessage("Uploading media...");

    try {
      const supabase = getSupabaseBrowserClient();
      const newMediaItems = [];

      for (let i = 0; i < files.length; i++) {
        const file = files[i];
        const timestamp = Date.now();
        const type = file.type.startsWith("video/") ? "video" : "image";
        const storagePath = `listings/${listing.id}/${type}s/${timestamp}-${file.name.replace(/[^a-zA-Z0-9.-]/g, "")}`;

        const { error: uploadError } = await supabase.storage
          .from("property-media")
          .upload(storagePath, file);

        if (uploadError) throw uploadError;

        const { data: urlData } = supabase.storage
          .from("property-media")
          .getPublicUrl(storagePath);

        newMediaItems.push({
          type,
          storagePath,
          publicUrl: urlData.publicUrl,
          name: file.name,
          mimeType: file.type,
          sizeBytes: file.size
        });
      }

      const snapshot = (listing.listing_snapshot || {}) as Record<string, any>;
      const currentMedia = snapshot.media || { items: [] };
      const updatedSnapshot = {
        ...snapshot,
        media: {
          ...currentMedia,
          items: [...(currentMedia.items || []), ...newMediaItems]
        }
      };

      const { error: updateError } = await supabase
        .from("listings")
        .update({ listing_snapshot: updatedSnapshot })
        .eq("id", listing.id);

      if (updateError) throw updateError;

      setListings(current => current.map(l => l.id === listing.id ? { ...l, listing_snapshot: updatedSnapshot } : l));
      setMessage("Media added successfully.");
    } catch (err) {
      console.error("Upload error:", err);
      setMessage("Failed to add media. Please try again.");
    } finally {
      setMediaUploadState({ listingId: null, isUploading: false });
      window.setTimeout(() => setMessage(""), 3000);
    }
  }
  const intentLabel = useMemo(() => {
    return intents.map((intent) => intentTitle(intent)).join(", ");
  }, [intents]);

  function toggleIntent(intent: Intent) {
    setIntents((current) =>
      current.includes(intent) ? current.filter((item) => item !== intent) : [...current, intent]
    );
  }

  async function handleSignIn() {
    if (!email.trim() || !password.trim()) {
      setMessage("Enter email and password to sign in.");
      return;
    }

    setIsBusy(true);

    try {
      const signInData = await signInWithEmail({ email: email.trim(), password });
      const user = signInData.user;

      if (!user) {
        setMessage("Sign-in did not return a user. Please retry.");
        return;
      }

      setAuthUser(user);

      let existingProfile = await getProfileByUserId(user.id);

      if (!existingProfile) {
        existingProfile = await upsertProfileForUser(user, {
          full_name: (user.user_metadata?.full_name as string) || name.trim() || "Navaxi User",
          email: user.email || email.trim(),
          phone: (user.user_metadata?.phone as string) || phone.trim(),
          active_intent: "find_property",
          intents: ["find_property"],
          capabilities: [],
          is_admin: false,
          consultant_status: "none",
        });
      }

      setProfile(existingProfile);
      setIntents(existingProfile.intents);
      setName(existingProfile.full_name);
      setPhone(existingProfile.phone);
      setStep("workspace");
      setMessage("Signed in successfully.");

      if (nextRoute) {
        window.location.assign(nextRoute);
        return;
      }

      recordDemoEvent("workspace_opened", {
        actorName: existingProfile.full_name,
        actorType: actorTypeFromProfile(existingProfile),
        sourcePage: "demo-accounts",
        meta: {
          restored: false,
          activeIntent: existingProfile.active_intent,
        },
      });
    } catch (error) {
      const fallback = "Sign-in failed. Check credentials and Supabase auth setup.";
      setMessage(error instanceof Error ? error.message || fallback : fallback);
    } finally {
      setIsBusy(false);
    }
  }

  function startCreateAccount() {
    setConstructionPopup({ show: true, type: "account" });

    recordDemoEvent("account_created", {
      actorName: "Visitor",
      actorType: "unknown",
      sourcePage: "demo-accounts",
      meta: {
        stage: "started_blocked",
      },
    });
  }

  function continueToDetails() {
    if (intents.length === 0) {
      setMessage("Choose at least one intent first.");
      return;
    }

    setStep("details");
    setMessage("Intent selected. Add account details.");
  }

  async function finishCreateAccount() {
    const authRedirect =
      typeof window !== "undefined" ? `${window.location.origin}/auth/callback` : undefined;

    if (!name.trim()) {
      setMessage("Add full name.");
      return;
    }

    if (!email.trim()) {
      setMessage("Add email address.");
      return;
    }

    if (!password.trim()) {
      setMessage("Add password.");
      return;
    }

    if (intents.length === 0) {
      setStep("intent");
      setMessage("Choose at least one intent first.");
      return;
    }

    setIsBusy(true);

    try {
      const signUpData = await createAccountWithEmail({
        email: email.trim(),
        password,
        fullName: name.trim(),
        phone: phone.trim(),
        emailRedirectTo: authRedirect,
      });

      const createdUser = signUpData.user;

      if (!createdUser) {
        setMessage("Account created successfully. Please check your email to verify your account. You can continue after verification.");
        setStep("signin");
        return;
      }

      setAuthUser(createdUser);

      const nextProfile = await upsertProfileForUser(createdUser, {
        full_name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        active_intent: intents[0],
        intents,
        capabilities: intents.includes("join_consultant") ? ["consultant"] : [],
        is_admin: false,
        consultant_status: intents.includes("join_consultant") ? "requested" : "none",
      });

      setProfile(nextProfile);
      setStep("workspace");
      setMessage("Account created successfully.");

      if (nextRoute) {
        window.location.assign(nextRoute);
        return;
      }

      recordDemoEvent("account_created", {
        actorName: nextProfile.full_name,
        actorType: actorTypeFromProfile(nextProfile),
        sourcePage: "demo-accounts",
        meta: {
          stage: "completed",
          activeIntent: nextProfile.active_intent,
          intents: nextProfile.intents.join(","),
        },
      });
    } catch (error) {
      const fallback = "Account creation failed. Check Supabase auth configuration.";
      setMessage(error instanceof Error ? error.message || fallback : fallback);
    } finally {
      setIsBusy(false);
    }
  }

  async function handleForgotPassword() {
    const authRedirect =
      typeof window !== "undefined" ? `${window.location.origin}/auth/callback` : undefined;

    if (!email.trim()) {
      setMessage("Enter your email to reset password.");
      return;
    }

    setIsBusy(true);

    try {
      await requestPasswordResetForEmail({
        email: email.trim(),
        redirectTo: authRedirect,
      });
      setMessage("Password reset email sent. Please check your inbox.");
    } catch (error) {
      const fallback = "Password reset request failed. Check Supabase auth configuration.";
      setMessage(error instanceof Error ? error.message || fallback : fallback);
    } finally {
      setIsBusy(false);
    }
  }

  function createAccountHref() {
    const intent = searchIntent ? `intent=${encodeURIComponent(searchIntent)}` : "";
    const next = nextRoute ? `next=${encodeURIComponent(nextRoute)}` : "";
    const query = [intent, next].filter(Boolean).join("&");
    return `/create-account${query ? `?${query}` : ""}`;
  }

  async function activateIntent(intent: Intent) {
    if (!profile) return;

    setIsBusy(true);

    try {
      const nextProfile = await addProfileIntent(profile.auth_user_id, intent);
      setProfile(nextProfile);
      setIntents(nextProfile.intents);
      setMessage(`${intentTitle(intent)} is now active. You can switch intents anytime.`);

      recordDemoEvent("workspace_opened", {
        actorName: nextProfile.full_name,
        actorType: actorTypeFromProfile(nextProfile),
        sourcePage: "demo-accounts",
        meta: {
          restored: false,
          activeIntent: nextProfile.active_intent,
          intents: nextProfile.intents.join(","),
        },
      });
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Could not switch intent right now.");
    } finally {
      setIsBusy(false);
    }
  }

  async function handleSignOut() {
    setIsBusy(true);

    try {
      await signOutAccount();
      setProfile(null);
      setStep("signin");
      setIntents([]);
      setPassword("");
      setExpandedListingId(null);
      setMessage("Signed out successfully.");
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Sign out failed.");
    } finally {
      setIsBusy(false);
    }
  }

  function renderWorkspaceCard(listing: any, context: "my-listings" | "saved" | "liked") {
    const snapshot = (listing.listing_snapshot || {}) as Record<string, any>;
    const isExpanded = context === "my-listings" && expandedListingId === listing.id;

    const titleText = listing.title || "Untitled listing";
    const priceText = listing.price ? `₹ ${listing.price}` : "Price on request";
    const locationText = listing.locality || listing.city || "Location not provided";
    const areaText = snapshot.area || (snapshot.counts && snapshot.counts["Total area"]) || "Area not provided";

    // BHK logic
    const bhkSource = snapshot.subcategory || snapshot.type || "";
    const bhkMatch = bhkSource.match(/\d+/);
    const bhkText = bhkMatch ? `${bhkMatch[0]} BHK` : "Property";

    // Media logic - validate and prioritize
    const rawPreviews = snapshot.media?.imagePreviews || snapshot.imagePreviews;
    const rawImages = snapshot.images || [];
    
    // Extract metadata items if they exist
    const storageItems = snapshot.media?.items || [];
    const storageUrls = Array.isArray(storageItems) ? storageItems.map((item: any) => item.publicUrl).filter(Boolean) : [];

    const legacyImages = (Array.isArray(rawPreviews) && rawPreviews.length > 0
      ? rawPreviews
      : (Array.isArray(rawImages) ? rawImages : [])).filter((src: string) => src && !src.startsWith("blob:")); // Exclude dead blobs
      
    // Combine storage URLs and legacy images, removing duplicates
    const mediaItems = Array.from(new Set([...storageUrls, ...legacyImages]));
    
    const currentIndex = cardImageIndexes[listing.id] || 0;
    const hasMedia = mediaItems.length > 0;
    const coverMedia = hasMedia ? mediaItems[currentIndex % mediaItems.length] : "";
    const hasMultipleMedia = mediaItems.length > 1;

    const handleNextMedia = (e: React.MouseEvent) => {
      e.stopPropagation();
      setCardImageIndexes(prev => ({
        ...prev,
        [listing.id]: (currentIndex + 1) % mediaItems.length
      }));
    };

    const handlePrevMedia = (e: React.MouseEvent) => {
      e.stopPropagation();
      setCardImageIndexes(prev => ({
        ...prev,
        [listing.id]: (currentIndex - 1 + mediaItems.length) % mediaItems.length
      }));
    };

    // Comprehensive Emoji mapping from listing journey
    const fullEmojiMap: Record<string, string> = {
      // Space Details
      Bedrooms: "🛏️",
      Bathrooms: "🚿",
      Balcony: "🌇",
      Kitchen: "🥣",
      "Living Room": "🛋️",
      Garden: "🌹",
      Terrace: "☀️",
      Parking: "🚗",
      Floors: "🧱",
      "Store Room": "📦",
      "Total floors": "🏢",
      Units: "🔢",
      Rooms: "🏠",
      "Work Zones": "💼",
      "Total Rooms": "🏢",
      "Available Rooms": "🔑",
      Beds: "🛌",
      "Attached Bathrooms": "🚿",
      "Common Bathrooms": "🛁",
      "AC Rooms": "❄️",
      "Dining Capacity": "🍽️",
      "Shared Spaces": "🤝",
      "Kitchen Access": "👨‍🍳",
      "Outdoor Area": "🌲",
      "Study Area": "📚",
      // Features
      Lift: "🛗",
      "Power Backup": "🔋",
      Security: "🛡️",
      CCTV: "📹",
      "Water Supply": "💧",
      "Wi-Fi": "📶",
      "Pet Friendly": "🐾",
      "Kids Friendly": "👶",
      "Wheelchair Access": "♿",
      AC: "❄️",
      "Near School": "🏫",
      "Near Hospital": "🏥",
      "Public Transport": "🚌",
      "Architect Needed": "📐",
      "Contractor Needed": "👷",
      "Interior Needed": "🛋️",
      "Material Supply Needed": "🏗️",
      "Legal Permission Help": "⚖️",
      "Vastu Preference": "🧘",
      "Eco Friendly": "🌿",
      "Solar Ready": "☀️",
      "Rainwater Harvesting": "🌧️",
      "Smart Home": "🏠",
      "Project Management Needed": "📋",
      TV: "📺",
      Housekeeping: "🧹",
      Laundry: "🧺",
      Meals: "🍽️",
      "Hot Water": "♨️",
      Reception: "🛎️",
      "Family Friendly": "👨‍👩‍👧‍👦",
      Breakfast: "🍳",
      "Private Room": "🔑",
      "Host On Property": "🏠",
      Warden: "👮",
      "Students Allowed": "🎓",
      "Professionals Allowed": "💼",
      "Women Only": "👩",
      "Men Only": "👨",
    };

    const counts = snapshot.counts || {};
    const features = snapshot.features || {};

    // Extract all relevant icons
    const allIcons: Array<{ key: string, emoji: string, count?: number }> = [];

    // 1. Process counts (Space Details)
    Object.entries(counts).forEach(([label, value]) => {
      if (typeof value === "number" && value > 0 && fullEmojiMap[label]) {
        allIcons.push({ key: label, emoji: fullEmojiMap[label], count: value });
      }
    });

    // 2. Process features
    Object.entries(features).forEach(([label, value]) => {
      if (value === true && fullEmojiMap[label]) {
        // Avoid duplicates if already in counts (like Parking)
        if (!allIcons.some(i => i.key === label)) {
          allIcons.push({ key: label, emoji: fullEmojiMap[label] });
        }
      }
    });

    // Fallback defaults if no icons found
    if (allIcons.length === 0) {
      allIcons.push({ key: "Bedrooms", emoji: "🛏️", count: 2 });
      allIcons.push({ key: "Bathrooms", emoji: "🚿", count: 2 });
    }

    return (
      <div
        key={listing.id}
        className="w-full min-w-full max-w-full shrink-0 snap-center px-2"
      >
        <div
          className="group relative w-full max-w-[420px] mx-auto rounded-[1.65rem] bg-white shadow-xl ring-1 ring-slate-200"
        >
          <div
            className={`relative aspect-[4/5] sm:aspect-[3/4] overflow-visible ${context === "my-listings" ? "cursor-pointer" : ""}`}
            onClick={() => context === "my-listings" ? setExpandedListingId(isExpanded ? null : listing.id) : undefined}
          >
          {/* Inner Image Wrapper for rounding and clipping */}
          <div className="absolute inset-0 overflow-hidden rounded-t-[1.65rem] bg-slate-900">
            {coverMedia ? (
              isVideoSrc(coverMedia) ? (
                <video
                  src={coverMedia}
                  muted
                  playsInline
                  loop
                  autoPlay
                  preload="metadata"
                  controls={false}
                  className="h-full w-full object-cover transition-transform duration-700 group-hover:scale-105"
                />
              ) : (
                <img 
                  src={coverMedia} 
                  alt={titleText} 
                  className="h-full w-full object-cover transition-transform duration-700 group-hover:scale-105" 
                  onError={(e) => {
                    const target = e.target as HTMLImageElement;
                    target.style.display = "none";
                    target.onerror = null;
                  }}
                />
              )
            ) : (
              <div className="flex h-full w-full items-center justify-center opacity-10">
                <svg viewBox="0 0 24 24" className="h-24 w-24 text-white" fill="none" stroke="currentColor" strokeWidth="1.5">
                  <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
                  <polyline points="9 22 9 12 15 12 15 22" />
                </svg>
              </div>
            )}
            <div className="absolute inset-0 bg-gradient-to-b from-slate-950/35 via-transparent to-slate-950/85" />

            {/* Inner Image Arrows */}
            {hasMultipleMedia && (
              <>
                <button
                  type="button"
                  className="absolute left-2 top-1/2 z-40 grid h-8 w-8 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                  onClick={handlePrevMedia}
                  aria-label="Previous image"
                >
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M15.5 4.5 8 12l7.5 7.5" />
                  </svg>
                </button>
                <button
                  type="button"
                  className="absolute right-2 top-1/2 z-40 grid h-8 w-8 -translate-y-1/2 place-items-center rounded-full bg-slate-950/45 text-white shadow-xl ring-1 ring-white/25 backdrop-blur transition hover:bg-slate-950/65 active:scale-95"
                  onClick={handleNextMedia}
                  aria-label="Next image"
                >
                  <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M8.5 4.5 16 12l-7.5 7.5" />
                  </svg>
                </button>
              </>
            )}

            {/* Image Dots */}
            {hasMultipleMedia && (
              <div className="absolute bottom-4 left-1/2 z-30 flex -translate-x-1/2 gap-1.5">
                {mediaItems.map((_, i) => (
                  <div
                    key={i}
                    className={`h-1.5 rounded-full transition-all duration-300 ${
                      i === currentIndex ? "w-5 bg-white shadow-[0_0_8px_rgba(255,255,255,0.8)]" : "w-1.5 bg-white/40"
                    }`}
                  />
                ))}
              </div>
            )}

            {/* Price Badge */}
            <div className="absolute right-0 top-0 z-20 text-right">
              <div className="inline-grid justify-items-end rounded-bl-2xl bg-blue-700/60 px-3 py-2 shadow-xl backdrop-blur-sm">
                <p className="max-w-[8rem] truncate text-sm font-black leading-none text-yellow-300 drop-shadow-md">{priceText}</p>
                <p className="mt-1 text-xs font-black leading-none text-white drop-shadow-md">{bhkText}</p>
              </div>
            </div>

            {/* Location Badge */}
            <div className="absolute bottom-0 left-0 z-20 max-w-[65%] rounded-tr-2xl bg-slate-950/60 px-4 py-3 shadow-xl backdrop-blur-sm">
              <p className="line-clamp-1 text-[10px] font-black uppercase tracking-widest text-white/70">{areaText}</p>
              <p className="mt-1 line-clamp-1 text-base font-black leading-tight text-white">{locationText}</p>
            </div>

            {/* Icons Overlay - Floating style, wrapping allowed */}
            <div className="absolute bottom-3 right-3 z-20 flex flex-wrap-reverse justify-end gap-2 max-w-[160px]">
              {allIcons.map((item) => (
                <div 
                  key={item.key} 
                  className="relative flex items-center justify-center p-1"
                  title={item.key}
                >
                  <span className="text-xl drop-shadow-[0_2px_4px_rgba(0,0,0,0.8)]">
                    {item.emoji}
                  </span>
                  {item.count !== undefined && item.count > 0 && (
                    <span className="ml-0.5 text-[11px] font-black text-white drop-shadow-[0_1px_2px_rgba(0,0,0,1)]">
                      {item.count}
                    </span>
                  )}
                </div>
              ))}
            </div>
          </div>
        </div>

        <div className="p-4 rounded-b-[1.65rem]">
          {context === "my-listings" ? (
            <>
              <div className="flex items-center justify-between">
                <ListingStatusBadge status={listing.admin_verification_status} />
                <button
                  onClick={() => setExpandedListingId(isExpanded ? null : listing.id)}
                  className="text-[10px] font-black uppercase tracking-wider text-slate-400 hover:text-slate-600 transition-colors"
                >
                  {isExpanded ? "Close" : "Details"}
                </button>
              </div>
              <h4 className="mt-2 truncate text-base font-black text-slate-950">{titleText}</h4>
            </>
          ) : (
            <>
              <h4 className="line-clamp-1 text-xs font-black uppercase tracking-tight text-slate-950">
                {titleText}
              </h4>
              <div className="mt-4 flex items-center gap-2">
                <button
                  onClick={() => window.location.assign(`/demo-view?listingId=${listing.id}`)}
                  className="flex-1 rounded-xl bg-emerald-500 py-2 text-[10px] font-black uppercase tracking-widest text-white shadow-sm transition hover:bg-emerald-600 active:scale-95"
                >
                  View Full Post
                </button>
                <button
                  onClick={() => context === "saved" ? removeSavedProperty(listing.id) : removeLikedProperty(listing.id)}
                  className="grid h-9 w-9 place-items-center rounded-xl bg-slate-50 text-slate-400 ring-1 ring-slate-200 transition hover:bg-rose-50 hover:text-rose-500 active:scale-95"
                  title={context === "saved" ? "Remove from saved" : "Remove from liked"}
                >
                  <svg viewBox="0 0 24 24" className="h-4.5 w-4.5" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2M10 11v6M14 11v6" />
                  </svg>
                </button>
              </div>
            </>
          )}
        </div>
      </div>
      </div>
    );
  }

  function renderListingDetails(listing: ListingRow) {
    const snapshot = (listing.listing_snapshot || {}) as Record<string, any>;
    const detailRows = [
      { label: "City", value: listing.city },
      { label: "Locality", value: listing.locality },
      { label: "Category", value: listing.category },
      { label: "Purpose", value: listing.purpose },
      { label: "Price", value: listing.price ? `₹ ${listing.price}` : "Price on request" },
      { label: "Status", value: listing.listing_status },
    ];

    return (
      <div className="mt-4 animate-in slide-in-from-top-2 duration-300 rounded-[1.5rem] bg-slate-50 p-5 ring-1 ring-slate-200">
        <div className="flex items-center justify-between mb-4">
          <h3 className="text-lg font-black tracking-tight">Listing Summary</h3>
          <button
            onClick={() => setExpandedListingId(null)}
            className="rounded-full bg-white p-2 shadow-sm ring-1 ring-slate-200 hover:bg-slate-50"
          >
            <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
              <path d="M18 6L6 18M6 6l12 12" />
            </svg>
          </button>
        </div>

        <div className="grid grid-cols-2 gap-3 md:grid-cols-3">
          {detailRows.map((row) => (
            <div key={row.label} className="rounded-2xl bg-white p-3 shadow-sm ring-1 ring-slate-100">
              <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">{row.label}</p>
              <p className="mt-1 text-sm font-black text-slate-950">{row.value || "Not specified"}</p>
            </div>
          ))}
        </div>

        {snapshot.description && (
          <div className="mt-4 rounded-2xl bg-white p-4 shadow-sm ring-1 ring-slate-100">
            <p className="text-[10px] font-black uppercase tracking-[0.18em] text-slate-400">Description</p>
            <p className="mt-2 text-sm font-semibold leading-relaxed text-slate-600">{snapshot.description}</p>
          </div>
        )}

        <div className="mt-5">
          {pendingDeleteId === listing.id ? (
            <div className="rounded-2xl bg-rose-50 p-4 ring-1 ring-rose-200 animate-in fade-in zoom-in-95 duration-200">
              <p className="text-sm font-black text-rose-900">Are you sure you want to delete this listing?</p>
              <p className="text-xs font-semibold text-rose-700 mt-1">This cannot be reversed.</p>
              <div className="mt-4 flex flex-wrap gap-2">
                <button
                  onClick={() => setPendingDeleteId(null)}
                  className="rounded-full bg-white px-4 py-2 text-xs font-black text-slate-600 ring-1 ring-slate-200 shadow-sm transition hover:bg-slate-50"
                >
                  Cancel
                </button>
                <button
                  onClick={() => deleteListing(listing.id)}
                  className="rounded-full bg-rose-600 px-4 py-2 text-xs font-black text-white shadow-sm transition hover:bg-rose-700"
                >
                  Delete permanently
                </button>
              </div>
            </div>
          ) : (
            <div className="relative">
              <div className="flex flex-wrap gap-2 pr-10">
                <button
                  onClick={() => window.location.assign(`/demo-view?listingId=${listing.id}`)}
                  className="rounded-full bg-slate-950 px-4 py-2.5 text-[10px] font-black uppercase tracking-wider text-white shadow-sm transition hover:bg-slate-800 active:scale-95"
                >
                  View
                </button>
                <button
                  onClick={() => window.location.assign(`/list-property?editListingId=${listing.id}`)}
                  className="rounded-full bg-white px-4 py-2.5 text-[10px] font-black uppercase tracking-wider text-slate-950 ring-1 ring-slate-200 shadow-sm transition hover:bg-slate-50 active:scale-95"
                >
                  Edit
                </button>
                <label className="cursor-pointer rounded-full bg-emerald-50 px-4 py-2.5 text-[10px] font-black uppercase tracking-wider text-emerald-700 ring-1 ring-emerald-200 shadow-sm transition hover:bg-emerald-100 active:scale-95">
                  {mediaUploadState.isUploading && mediaUploadState.listingId === listing.id ? "Adding..." : "Add Media"}
                  <input
                    type="file"
                    multiple
                    accept="image/*,video/*"
                    className="hidden"
                    onChange={(e) => handleQuickAddMedia(listing, e.target.files)}
                    disabled={mediaUploadState.isUploading}
                  />
                </label>
              </div>
              
              <button
                onClick={() => setPendingDeleteId(listing.id)}
                className="absolute right-0 top-0 grid h-9 w-9 place-items-center rounded-full bg-rose-50 text-rose-500 ring-1 ring-rose-200 shadow-sm transition hover:bg-rose-100 active:scale-95"
                title="Delete Listing"
              >
                🗑️
              </button>
            </div>
          )}
        </div>
      </div>
    );
  }

  // Ref for carousel scrolling
  const myListingsRef = useRef<HTMLDivElement>(null);
  const savedPropertiesRef = useRef<HTMLDivElement>(null);
  const likedPropertiesRef = useRef<HTMLDivElement>(null);

  const scrollCarousel = (ref: RefObject<HTMLDivElement | null>, direction: -1 | 1) => {
    if (ref.current) {
      const amount = ref.current.clientWidth;
      ref.current.scrollBy({ left: amount * direction, behavior: "smooth" });
    }
  };

  // Recording & Support helpers
  const startRecording = async () => {
    if (!isMediaSupported) return;
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      const recorder = new MediaRecorder(stream);
      mediaRecorderRef.current = recorder;
      chunksRef.current = [];

      recorder.ondataavailable = (e) => {
        if (e.data.size > 0) chunksRef.current.push(e.data);
      };

      recorder.onstop = () => {
        const blob = new Blob(chunksRef.current, { type: "audio/webm" });
        const url = URL.createObjectURL(blob);
        setAudioUrl(url);
        stream.getTracks().forEach(track => track.stop());
      };

      recorder.start();
      setIsRecording(true);
      setRecordingTime(0);
      timerRef.current = setInterval(() => {
        setRecordingTime(prev => prev + 1);
      }, 1000);
    } catch (err) {
      console.error("Recording error:", err);
      setMessage("Could not access microphone. Please check permissions.");
    }
  };

  const stopRecording = () => {
    if (mediaRecorderRef.current && isRecording) {
      mediaRecorderRef.current.stop();
      setIsRecording(false);
      if (timerRef.current) clearInterval(timerRef.current);
    }
  };

  const clearRecording = () => {
    if (audioUrl) {
      URL.revokeObjectURL(audioUrl);
      setAudioUrl(null);
    }
    setRecordingTime(0);
  };

  const handleSendMessage = () => {
    if (!adminNote.trim() && !audioUrl) {
      setMessage("Please add a note or record a voice message first.");
      return;
    }
    // Simulation per P4 rules
    setMessage("Message prepared for admin. Delivery will be connected soon.");
    setAdminNote("");
    clearRecording();
  };

  const formatTime = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, '0')}`;
  };

  return (
    <main className="min-h-screen bg-slate-100 px-0 pb-20 text-slate-950 sm:px-4 sm:py-6 overflow-x-hidden">
      {step !== "workspace" && <DemoWorkspaceNav />}
      <section className={step === "workspace" ? "mx-auto w-full max-w-[430px] min-w-0" : "mx-auto max-w-7xl min-w-0"}>
        {(step === "intent" || step === "details") && (
          <div className="mx-4 rounded-[2rem] bg-slate-950 p-5 text-white shadow-xl sm:mx-0">
            <p className="text-[11px] font-black uppercase tracking-[0.24em] text-emerald-300">
              Navaxi AI Account Foundation
            </p>

            <h1 className="mt-3 text-3xl font-black tracking-tight md:text-5xl">
              One Human Account, Flexible Intents
            </h1>

            <p className="mt-3 max-w-3xl text-sm font-semibold leading-6 text-white/65">
              One login, one identity. Switch between find, list, services, consultant, and build intents
              without creating a new account type.
            </p>

            <div className="mt-5 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={startCreateAccount}
                className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
                disabled={isBusy}
              >
                Create Account Journey
              </button>

              <a
                href="/demo-vault"
                className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
              >
                Open Demo Vault
              </a>

              <a
                href="/shellpage"
                className="rounded-full bg-white/10 px-4 py-2 text-xs font-black text-white ring-1 ring-white/15"
              >
                Open Shellpage
              </a>
            </div>

            <p className="mt-4 rounded-2xl bg-white/8 px-4 py-3 text-sm font-semibold text-white/75 ring-1 ring-white/10">
              {message}
            </p>
          </div>
        )}

        {step === "signin" && (
          <section className="flex min-h-[75vh] flex-col items-center justify-center py-4 px-4 sm:px-0">
            <div className="w-full max-w-[400px] rounded-[2.5rem] bg-white p-8 shadow-2xl shadow-slate-200 ring-1 ring-slate-200 sm:p-10">
              <p className="text-center text-xs font-semibold text-slate-500">
                This website is under construction.
              </p>

              <h2 className="mt-3 text-center text-3xl font-black tracking-tight">Enter Navaxi</h2>

              <div className="mt-8 grid gap-3">
                <input
                  value={email}
                  onChange={(event) => setEmail(event.target.value)}
                  placeholder="Email"
                  className="rounded-[1.25rem] border border-slate-200 bg-slate-50 px-5 py-4 text-sm font-bold outline-none focus:border-emerald-400"
                />

                <input
                  value={password}
                  onChange={(event) => setPassword(event.target.value)}
                  placeholder="Password"
                  type="password"
                  className="rounded-[1.25rem] border border-slate-200 bg-slate-50 px-5 py-4 text-sm font-bold outline-none focus:border-emerald-400"
                />

                {message && (
                  <div className="my-1 rounded-2xl bg-slate-50 px-4 py-3 text-sm font-semibold text-slate-600 ring-1 ring-slate-100">
                    {message}
                  </div>
                )}

                <button
                  type="button"
                  onClick={handleSignIn}
                  className="mt-2 rounded-full bg-slate-950 px-5 py-4 text-sm font-black text-white shadow-md shadow-slate-950/20 transition hover:-translate-y-0.5 hover:bg-slate-900 hover:shadow-lg hover:shadow-slate-950/25 focus:outline-none focus:ring-2 focus:ring-slate-950 focus:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-60 disabled:hover:translate-y-0"
                  disabled={isBusy}
                >
                  Sign in
                </button>

                <button
                  type="button"
                  onClick={startCreateAccount}
                  className="rounded-full bg-emerald-400 px-5 py-4 text-center text-sm font-black text-slate-950 transition active:scale-95"
                >
                  Create account
                </button>

                <button
                  type="button"
                  onClick={handleForgotPassword}
                  className="rounded-full bg-white px-5 py-4 text-sm font-black text-slate-950 ring-1 ring-slate-200"
                  disabled={isBusy}
                >
                  Forgot password?
                </button>

                <button
                  type="button"
                  onClick={() => setMessage("Contact support for access help.")}
                  className="mt-2 text-center text-xs font-bold text-slate-400 transition hover:text-slate-600"
                >
                  Having trouble? Contact us
                </button>
              </div>
            </div>
          </section>
        )}

        {step === "intent" && (
          <section className="mx-4 mt-5 rounded-[2rem] bg-white p-5 shadow-sm ring-1 ring-slate-200 sm:mx-0">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Create account
            </p>

            <h2 className="mt-2 text-2xl font-black">What brings you to Navaxi?</h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
              Choose one or more intents. You can switch or add more later.
            </p>

            <div className="mt-5 grid gap-3 md:grid-cols-2 lg:grid-cols-3">
              {intentCards.map((card) => {
                const active = intents.includes(card.id);

                return (
                  <button
                    key={card.id}
                    type="button"
                    onClick={() => toggleIntent(card.id)}
                    className={`rounded-[1.5rem] p-4 text-left ring-1 transition ${
                      active
                        ? "bg-slate-950 text-white ring-slate-950"
                        : "bg-slate-50 text-slate-950 ring-slate-200 hover:bg-white"
                    }`}
                  >
                    <p className="text-base font-black">{card.title}</p>
                    <p
                      className={`mt-2 text-sm font-semibold leading-6 ${
                        active ? "text-white/65" : "text-slate-500"
                      }`}
                    >
                      {card.helper}
                    </p>
                  </button>
                );
              })}
            </div>

            <div className="mt-5 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={continueToDetails}
                className="rounded-full bg-emerald-400 px-5 py-3 text-sm font-black text-slate-950"
                disabled={isBusy}
              >
                Continue
              </button>

              <button
                type="button"
                onClick={() => {
                  setStep("signin");
                  setMessage("Returned to sign-in.");
                }}
                className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
                disabled={isBusy}
              >
                Back
              </button>
            </div>
          </section>
        )}

        {step === "details" && (
          <section className="mx-4 mt-5 rounded-[2rem] bg-white p-5 shadow-sm ring-1 ring-slate-200 sm:mx-0">
            <p className="text-[10px] font-black uppercase tracking-[0.2em] text-emerald-600">
              Basic details
            </p>

            <h2 className="mt-2 text-2xl font-black">Set up your account</h2>

            <p className="mt-2 text-sm font-semibold leading-6 text-slate-500">
              Selected intents: {intentLabel || "No intent selected yet"}.
            </p>

            <div className="mt-5 grid gap-3 md:grid-cols-2">
              <input
                value={name}
                onChange={(event) => setName(event.target.value)}
                placeholder="Full name"
                className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
              />

              <input
                value={phone}
                onChange={(event) => setPhone(event.target.value)}
                placeholder="Phone number"
                className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
              />

              <input
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                placeholder="Email"
                className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
              />

              <input
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                placeholder="Password"
                type="password"
                className="rounded-[1rem] border border-slate-200 bg-slate-50 px-4 py-3 text-sm font-bold outline-none focus:border-emerald-400"
              />
            </div>

            <div className="mt-5 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={finishCreateAccount}
                className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white"
                disabled={isBusy}
              >
                Open workspace
              </button>

              <button
                type="button"
                onClick={() => {
                  setStep("intent");
                  setMessage("Returned to intent selection.");
                }}
                className="rounded-full bg-white px-5 py-3 text-sm font-black text-slate-950 ring-1 ring-slate-200"
                disabled={isBusy}
              >
                Back
              </button>
            </div>
          </section>
        )}

        {step === "workspace" && profile && (
          <div className="grid gap-5">
            <section className="bg-white p-4 shadow-sm ring-1 ring-slate-200 sm:rounded-[1.5rem]">
              <div className="flex flex-col gap-4">
                <div>
                  <h2 className="text-xl font-black tracking-tight">
                    {authUser?.user_metadata?.display_name || 
                     authUser?.user_metadata?.first_name || 
                     (profile.email ? profile.email.split('@')[0] : null) || 
                     "Navaxi user"}
                  </h2>
                  <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs font-semibold text-slate-500">
                    <span>{profile.email}</span>
                    {(authUser?.user_metadata?.phone || profile.phone) && (
                      <>
                        <span className="hidden h-1 w-1 rounded-full bg-slate-300 sm:block" />
                        <span>{authUser?.user_metadata?.phone || profile.phone}</span>
                      </>
                    )}
                    {authUser?.user_metadata?.provider_type && (
                      <>
                        <span className="hidden h-1 w-1 rounded-full bg-slate-300 sm:block" />
                        <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-black uppercase tracking-wider text-slate-600 ring-1 ring-slate-200">
                          {authUser.user_metadata.provider_type}
                        </span>
                      </>
                    )}
                  </div>
                </div>

                  <div className="flex flex-wrap items-center gap-2">
                  <button
                    type="button"
                    onClick={() => {
                      setMessage("This feature will be available soon.");
                      window.setTimeout(() => setMessage(""), 3000);
                    }}
                    className="flex items-center gap-2 rounded-full bg-emerald-50 px-4 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100 transition hover:bg-emerald-100"
                  >
                    <span>💼</span>
                    <span>Join as Consultant</span>
                  </button>

                  <button
                    type="button"
                    onClick={handleSignOut}
                    className="rounded-full bg-slate-50 px-4 py-2 text-xs font-black text-slate-600 ring-1 ring-slate-200 transition hover:bg-red-50 hover:text-red-600 hover:ring-red-200"
                    disabled={isBusy}
                  >
                    Sign Out
                  </button>
                </div>
              </div>

              {message && (
                <div className="mt-4 rounded-xl bg-slate-50 px-3 py-2 text-[11px] font-bold text-slate-600 ring-1 ring-slate-100">
                  {message}
                </div>
              )}
            </section>

            {/* Dashboard Intent Grid */}
            <section className="grid grid-cols-3 gap-2 px-2">
              {[
                { id: "list_property", title: "List Property", icon: "📝", href: "/list-property" },
                { id: "browse_properties", title: "Browse Properties", icon: "🔎", href: "/demo-view" },
                { id: "support", title: "Support", icon: "📞", action: () => setMessage("Support desk coming soon.") },
                { id: "get_work", title: "Get Work", icon: "🛠️", label: "Soon" },
                { id: "offer_service", title: "Offer Service", icon: "🤝", label: "Soon" },
                { id: "other", title: "Other", icon: "✨", label: "Soon" },
              ].map((card) => {
                const handleClick = () => {
                  if (card.href) {
                    window.location.assign(card.href);
                    return;
                  }
                  if (card.action) {
                    card.action();
                    return;
                  }
                };

                return (
                  <button
                    key={card.id}
                    type="button"
                    onClick={handleClick}
                    className="flex aspect-square flex-col items-center justify-center rounded-[1.5rem] bg-white p-2 text-center shadow-sm ring-1 ring-slate-200 transition hover:-translate-y-1 hover:bg-slate-50 active:scale-95"
                    disabled={isBusy}
                  >
                    <span className="text-2xl sm:text-3xl">{card.icon}</span>
                    <span className="mt-2 text-xs font-black uppercase tracking-tight leading-tight">
                      {card.title}
                    </span>
                    {card.label && (
                      <span className="mt-1 rounded-full bg-slate-100 px-1.5 py-0.5 text-[8px] font-black uppercase text-slate-400 ring-1 ring-slate-200">
                        {card.label}
                      </span>
                    )}
                  </button>
                );
              })}
            </section>

            {/* My Listings Collapsible */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[2rem] min-w-0 overflow-hidden">
              <div className="flex items-center justify-between px-4 py-1">
                <button
                  onClick={() => setIsMyListingsOpen(!isMyListingsOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">My Listings</h3>
                  <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-black text-slate-500">
                    {listings.length}
                  </span>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isMyListingsOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>
                
                {isMyListingsOpen && listings.length > 0 && (
                  <div className="flex gap-1.5">
                    <button
                      onClick={() => scrollCarousel(myListingsRef, -1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M15 18l-6-6 6-6" />
                      </svg>
                    </button>
                    <button
                      onClick={() => scrollCarousel(myListingsRef, 1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M9 18l6-6-6-6" />
                      </svg>
                    </button>
                  </div>
                )}
              </div>

              {isMyListingsOpen && (() => {
                const submittedListings = listings.filter(l => l.listing_status !== "draft");
                const draftListings = listings.filter(l => l.listing_status === "draft");
                
                return (
                  <div className="mt-2 border-t border-slate-50 py-4">
                    {isLoadingListings && (
                      <div className="py-10 text-center">
                        <div className="inline-block h-5 w-5 animate-spin rounded-full border-2 border-emerald-500 border-t-transparent"></div>
                      </div>
                    )}

                    {!isLoadingListings && listings.length === 0 && (
                      <div className="px-4 py-8 text-center">
                        <p className="text-sm font-semibold text-slate-400">No listings yet.</p>
                        <a href="/list-property" className="mt-3 inline-block text-xs font-black text-emerald-600 underline underline-offset-4">
                          Post your first listing
                        </a>
                      </div>
                    )}

                    {!isLoadingListings && draftListings.length > 0 && (
                      <div className="px-4 pb-6">
                        <h4 className="mb-3 text-xs font-black uppercase tracking-widest text-slate-400">Saved Drafts</h4>
                        <div className="flex flex-col gap-3">
                          {draftListings.map(draft => (
                            <div key={draft.id} className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 rounded-2xl bg-amber-50/50 p-4 ring-1 ring-amber-100/50">
                              <div>
                                <p className="font-bold text-slate-900">{draft.title || "Untitled Draft"}</p>
                                <p className="mt-1 text-xs text-slate-500">
                                  {draft.city || "Unknown City"}{draft.locality ? `, ${draft.locality}` : ""}
                                </p>
                              </div>
                              <div className="flex items-center gap-2">
                                <button 
                                  onClick={() => window.location.assign(`/list-property?editListingId=${draft.id}`)}
                                  className="rounded-xl bg-white px-4 py-2 text-[10px] font-black uppercase tracking-widest text-emerald-600 shadow-sm ring-1 ring-slate-200 transition hover:bg-emerald-50"
                                >
                                  Resume Draft
                                </button>
                                <button 
                                  onClick={async () => {
                                    if(confirm("Delete this draft?")) {
                                      const supabase = getSupabaseBrowserClient();
                                      await supabase.from("listings").delete().eq("id", draft.id);
                                      setListings(listings.filter(l => l.id !== draft.id));
                                    }
                                  }}
                                  className="rounded-xl bg-white px-4 py-2 text-[10px] font-black uppercase tracking-widest text-red-600 shadow-sm ring-1 ring-slate-200 transition hover:bg-red-50"
                                >
                                  Delete
                                </button>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}

                    {!isLoadingListings && submittedListings.length > 0 && (
                      <div className="w-full max-w-full min-w-0 overflow-hidden">
                        <div
                          ref={myListingsRef}
                          className="flex w-full max-w-full snap-x snap-mandatory gap-0 overflow-x-auto px-0 pb-6 pt-2 no-scrollbar min-w-0 overscroll-x-contain"
                        >
                          {submittedListings.map(l => renderWorkspaceCard(l, "my-listings"))}
                        </div>
                      </div>
                    )}
                    {expandedListingId && submittedListings.find(l => l.id === expandedListingId) && (
                      <div className="mt-4 px-4">
                        {renderListingDetails(submittedListings.find(l => l.id === expandedListingId)!)}
                      </div>
                    )}
                  </div>
                );
              })()}
            </section>

            {/* Saved Properties Collapsible */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[2rem] min-w-0 overflow-hidden">
              <div className="flex items-center justify-between px-4 py-1">
                <button
                  onClick={() => setIsSavedPropertiesOpen(!isSavedPropertiesOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Saved Properties</h3>
                  <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-black text-slate-500">
                    {savedListings.length}
                  </span>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isSavedPropertiesOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>

                {isSavedPropertiesOpen && savedListings.length > 0 && (
                  <div className="flex gap-1.5">
                    <button
                      onClick={() => scrollCarousel(savedPropertiesRef, -1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M15 18l-6-6 6-6" />
                      </svg>
                    </button>
                    <button
                      onClick={() => scrollCarousel(savedPropertiesRef, 1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M9 18l6-6-6-6" />
                      </svg>
                    </button>
                  </div>
                )}
              </div>

              {isSavedPropertiesOpen && (
                <div className="mt-2 border-t border-slate-50 py-4">
                  {isLoadingSaved && (
                    <div className="py-10 text-center">
                      <div className="inline-block h-5 w-5 animate-spin rounded-full border-2 border-emerald-500 border-t-transparent"></div>
                    </div>
                  )}

                  {!isLoadingSaved && savedListings.length === 0 && (
                    <div className="px-4 py-8 text-center">
                      <div className="relative h-[240px] w-full max-w-[340px] mx-auto flex flex-col items-center justify-center rounded-[1.65rem] bg-slate-50 ring-1 ring-slate-200 border-2 border-dashed border-slate-200">
                        <span className="text-3xl">⭐</span>
                        <p className="mt-3 text-sm font-semibold text-slate-500">No saved properties yet.</p>
                        <a
                          href="/demo-view"
                          className="mt-3 inline-block rounded-full bg-emerald-50 px-4 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100"
                        >
                          Browse properties
                        </a>
                      </div>
                    </div>
                  )}

                  {!isLoadingSaved && savedListings.length > 0 && (
                    <div className="w-full max-w-full min-w-0 overflow-hidden">
                      <div 
                        ref={savedPropertiesRef}
                        className="flex w-full max-w-full snap-x snap-mandatory gap-0 overflow-x-auto px-0 pb-6 pt-2 no-scrollbar min-w-0 overscroll-x-contain"
                      >
                        {savedListings.map(l => renderWorkspaceCard(l, "saved"))}
                      </div>
                    </div>
                  )}
                </div>
              )}
            </section>

            {/* Liked Properties Collapsible */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[2rem] min-w-0 overflow-hidden">
              <div className="flex items-center justify-between px-4 py-1">
                <button
                  onClick={() => setIsLikedPropertiesOpen(!isLikedPropertiesOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Liked Properties</h3>
                  <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-black text-slate-500">
                    {likedListings.length}
                  </span>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isLikedPropertiesOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>

                {isLikedPropertiesOpen && likedListings.length > 0 && (
                  <div className="flex gap-1.5">
                    <button
                      onClick={() => scrollCarousel(likedPropertiesRef, -1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M15 18l-6-6 6-6" />
                      </svg>
                    </button>
                    <button
                      onClick={() => scrollCarousel(likedPropertiesRef, 1)}
                      className="grid h-8 w-8 place-items-center rounded-full bg-slate-50 text-slate-900 ring-1 ring-slate-200 shadow-sm"
                    >
                      <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M9 18l6-6-6-6" />
                      </svg>
                    </button>
                  </div>
                )}
              </div>

              {isLikedPropertiesOpen && (
                <div className="mt-2 border-t border-slate-50 py-4">
                  {isLoadingLiked && (
                    <div className="py-10 text-center">
                      <div className="inline-block h-5 w-5 animate-spin rounded-full border-2 border-emerald-500 border-t-transparent"></div>
                    </div>
                  )}

                  {!isLoadingLiked && likedListings.length === 0 && (
                    <div className="px-4 py-8 text-center">
                      <div className="relative h-[240px] w-full max-w-[340px] mx-auto flex flex-col items-center justify-center rounded-[1.65rem] bg-slate-50 ring-1 ring-slate-200 border-2 border-dashed border-slate-200">
                        <span className="text-3xl">❤️</span>
                        <p className="mt-3 text-sm font-semibold text-slate-500">No liked properties yet.</p>
                        <a
                          href="/demo-view"
                          className="mt-3 inline-block rounded-full bg-emerald-50 px-4 py-2 text-xs font-black text-emerald-700 ring-1 ring-emerald-100"
                        >
                          Browse properties
                        </a>
                      </div>
                    </div>
                  )}

                  {!isLoadingLiked && likedListings.length > 0 && (
                    <div className="w-full max-w-full min-w-0 overflow-hidden">
                      <div
                        ref={likedPropertiesRef}
                        className="flex w-full max-w-full snap-x snap-mandatory gap-0 overflow-x-auto px-0 pb-6 pt-2 no-scrollbar min-w-0 overscroll-x-contain"
                      >
                        {likedListings.map(l => renderWorkspaceCard(l, "liked"))}
                      </div>
                    </div>
                  )}
                </div>
              )}
            </section>

            {/* Inbox Section */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[1.5rem]">
              <div className="px-4 py-1">
                <button
                  onClick={() => setIsInboxOpen(!isInboxOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Inbox</h3>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isInboxOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>
              </div>

              {isInboxOpen && (
                <div className="mt-2 border-t border-slate-50 p-4">
                  <p className="text-xs font-semibold text-slate-500">
                    Messages from Navaxi, listing updates, and verification notes will appear here.
                  </p>
                  <div className="mt-4 flex flex-col items-center justify-center rounded-2xl bg-slate-50 py-8 ring-1 ring-slate-100">
                    <span className="text-2xl opacity-40">📩</span>
                    <p className="mt-2 text-sm font-semibold text-slate-400">No messages yet.</p>
                  </div>
                </div>
              )}
            </section>

            {/* Bulk Upload Section */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[1.5rem]">
              <div className="px-4 py-1">
                <button
                  onClick={() => setIsBulkUploadOpen(!isBulkUploadOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Bulk upload leads</h3>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isBulkUploadOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>
              </div>

              {isBulkUploadOpen && (
                <div className="mt-2 border-t border-slate-50 p-4">
                  <p className="text-xs font-semibold text-slate-500">
                    CSV and JSON lead import will be available here.
                  </p>
                  
                  <div className="mt-4 flex flex-wrap gap-2">
                    {["CSV", "JSON", "Preview", "Validation"].map(tag => (
                      <span key={tag} className="rounded-full bg-slate-50 px-3 py-1 text-[10px] font-black text-slate-400 ring-1 ring-slate-100">
                        {tag}
                      </span>
                    ))}
                  </div>

                  <button
                    disabled
                    className="mt-4 w-full rounded-full bg-slate-50 px-5 py-3 text-sm font-black text-slate-300 ring-1 ring-slate-100 cursor-not-allowed"
                  >
                    Coming soon
                  </button>
                </div>
              )}
            </section>

            {/* Performance Center Section */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[1.5rem]">
              <div className="px-4 py-1">
                <button
                  onClick={() => setIsPerformanceOpen(!isPerformanceOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Performance Center</h3>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isPerformanceOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>
              </div>

              {isPerformanceOpen && (
                <div className="mt-2 border-t border-slate-50 p-4">
                  <p className="text-xs font-semibold text-slate-500">
                    Track listing activity, enquiries, and conversion signals here.
                  </p>

                  <div className="mt-5 grid grid-cols-2 gap-3">
                    {[
                      { label: "Views", icon: "👁️" },
                      { label: "Enquiries", icon: "💬" },
                      { label: "Conversions", icon: "📈" },
                      { label: "Lead quality", icon: "💎" },
                    ].map(metric => (
                      <div key={metric.label} className="rounded-2xl bg-slate-50 p-4 ring-1 ring-slate-100">
                        <span className="text-xl">{metric.icon}</span>
                        <p className="mt-2 text-[10px] font-black uppercase tracking-wider text-slate-400">{metric.label}</p>
                        <p className="mt-1 text-xs font-bold text-slate-300">Soon</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </section>

            {/* Message to Admin Section */}
            <section className="bg-white p-2 shadow-sm ring-1 ring-slate-200 sm:rounded-[1.5rem]">
              <div className="px-4 py-1">
                <button
                  onClick={() => setIsAdminMessageOpen(!isAdminMessageOpen)}
                  className="flex items-center gap-2 py-3"
                >
                  <h3 className="text-lg font-black tracking-tight text-slate-950">Message to admin</h3>
                  <span className={`ml-1 text-slate-400 transition-transform duration-200 ${isAdminMessageOpen ? 'rotate-180' : 'rotate-0'}`}>
                    <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="3.5" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M19 9l-7 7-7-7" />
                    </svg>
                  </span>
                </button>
              </div>

              {isAdminMessageOpen && (
                <div className="mt-2 border-t border-slate-50 p-4">
                  <p className="text-xs font-semibold text-slate-500">
                    Have a listing issue, question, or note? Send it here.
                  </p>
                  
                  <div className="mt-4 grid gap-3">
                    <textarea
                      value={adminNote}
                      onChange={(e) => setAdminNote(e.target.value)}
                      placeholder="Type your message here..."
                      className="min-h-[100px] w-full rounded-2xl border border-slate-200 bg-slate-50 p-4 text-sm font-semibold outline-none focus:border-emerald-400 transition-colors"
                    />

                    <div className="flex flex-wrap items-center gap-3">
                      {!audioUrl ? (
                        <button
                          type="button"
                          onClick={isRecording ? stopRecording : startRecording}
                          className={`flex items-center gap-2 rounded-full px-4 py-2.5 text-xs font-black transition-all ${
                            isRecording 
                              ? "bg-red-500 text-white animate-pulse" 
                              : "bg-slate-100 text-slate-700 hover:bg-slate-200"
                          }`}
                        >
                          <span className="text-base">{isRecording ? "⏹️" : "🎤"}</span>
                          <span>
                            {isRecording ? `Stop (${formatTime(recordingTime)})` : "Record Voice Note"}
                          </span>
                        </button>
                      ) : (
                        <div className="flex w-full flex-col gap-2">
                          <audio src={audioUrl} controls className="h-10 grow" />
                          <button
                            type="button"
                            onClick={clearRecording}
                            className="rounded-full bg-slate-100 px-4 py-2.5 text-xs font-black text-slate-700 hover:bg-red-50 hover:text-red-600 transition-colors"
                          >
                            Delete Note
                          </button>
                        </div>
                      )}

                      {!isMediaSupported && !isRecording && (
                        <p className="text-[10px] font-bold text-rose-500">
                          Voice notes are not supported on this browser yet.
                        </p>
                      )}
                    </div>

                    <button
                      type="button"
                      onClick={handleSendMessage}
                      className="rounded-full bg-slate-950 px-5 py-3 text-sm font-black text-white shadow-sm hover:bg-slate-800 transition-colors"
                    >
                      Send message
                    </button>
                  </div>
                </div>
              )}
            </section>
          </div>
        )}
      </section>

      {/* Under Construction Popup */}
      {constructionPopup.show && (
        <div className="fixed inset-0 z-[2000] flex items-center justify-center bg-slate-900/20 backdrop-blur-sm px-4">
          <div className="w-full max-w-sm rounded-[1.5rem] bg-white p-6 shadow-2xl ring-1 ring-slate-200 animate-in fade-in zoom-in-95 duration-200">
            <h3 className="text-lg font-black tracking-tight text-slate-950">This page is under construction.</h3>
            <p className="mt-2 text-sm font-semibold text-slate-500">
              {constructionPopup.type === "admin" ? "Admin access will be enabled soon." : "Account creation will be enabled soon."}
            </p>
            <button
              onClick={() => setConstructionPopup({ ...constructionPopup, show: false })}
              className="mt-6 w-full rounded-xl bg-slate-950 py-3 text-sm font-black text-white transition active:scale-95 shadow-lg shadow-slate-900/10"
            >
              Understood
            </button>
          </div>
        </div>
      )}
    </main>
  );
}
