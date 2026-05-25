"use client";

import { useEffect, useMemo, useState } from "react";
import PropertyCard from "@/components/PropertyCard";
import { properties, propertyTypes } from "@/data/properties";
import type { Property } from "@/data/properties";

const STORAGE_KEY = "stayfinder_admin_properties";
const PROMPT_SEARCH_EVENT = "stayfinder-prompt-search";

function getPriceNumber(price: string) {
  return Number(price.replace(/[^\d]/g, ""));
}

function normalizeText(value: string) {
  return value.toLowerCase().replace(/[\s\-_/&]+/g, "");
}

function extractBedroomCount(query: string) {
  const compactQuery = normalizeText(query);
  const match = compactQuery.match(/([1-9])(?:bhk|bed|bedroom|bedrooms)/);

  if (!match) {
    return null;
  }

  return Number(match[1]);
}

function detectPropertyType(query: string) {
  const lowerQuery = query.toLowerCase();

  if (
    lowerQuery.includes("b&b") ||
    lowerQuery.includes("bnb") ||
    lowerQuery.includes("bed and breakfast")
  ) {
    return "Bed and Breakfast / B&B";
  }

  const matchedType = propertyTypes.find((type) =>
    lowerQuery.includes(type.toLowerCase())
  );

  return matchedType || null;
}

function hasAmenity(property: Property, amenity: string) {
  return property.amenities?.some(
    (item) => item.toLowerCase() === amenity.toLowerCase()
  );
}

function hasNearby(property: Property, nearby: string) {
  return property.nearby?.some(
    (item) => item.toLowerCase() === nearby.toLowerCase()
  );
}

function smartSearchMatches(property: Property, query: string) {
  const cleanQuery = query.trim();

  if (!cleanQuery) {
    return true;
  }

  const lowerQuery = cleanQuery.toLowerCase();
  const compactQuery = normalizeText(cleanQuery);

  const searchableText = `
    ${property.title}
    ${property.location}
    ${property.city}
    ${property.type}
    ${property.purpose}
    ${property.price}
    ${property.area}
    ${property.bedrooms}bhk
    ${property.bedrooms} bedroom
    ${property.furnishingStatus}
    ${property.tenantType}
    ${property.genderPreference}
    ${property.foodPreference}
    ${property.amenities?.join(" ")}
    ${property.nearby?.join(" ")}
    ${property.description}
  `.toLowerCase();

  const compactSearchableText = normalizeText(searchableText);

  const bedroomIntent = extractBedroomCount(cleanQuery);
  const typeIntent = detectPropertyType(cleanQuery);

  if (bedroomIntent && property.bedrooms !== bedroomIntent) {
    return false;
  }

  if (typeIntent && property.type !== typeIntent) {
    return false;
  }

  if (
    (lowerQuery.includes("pet") || lowerQuery.includes("pets")) &&
    !property.petsAllowed
  ) {
    return false;
  }

  if (
    (lowerQuery.includes("couple") || lowerQuery.includes("couples")) &&
    !property.couplesAllowed
  ) {
    return false;
  }

  if (lowerQuery.includes("wifi") && !hasAmenity(property, "Wifi")) {
    return false;
  }

  if (lowerQuery.includes("parking") && !hasAmenity(property, "Parking")) {
    return false;
  }

  if (lowerQuery.includes("school") && !hasNearby(property, "School")) {
    return false;
  }

  if (lowerQuery.includes("college") && !hasNearby(property, "College")) {
    return false;
  }

  if (lowerQuery.includes("hospital") && !hasNearby(property, "Hospital")) {
    return false;
  }

  if (lowerQuery.includes("beach") && !hasNearby(property, "Beach")) {
    return false;
  }

  if (
    lowerQuery.includes("student") &&
    !["Students", "Any"].includes(property.tenantType)
  ) {
    return false;
  }

  if (
    lowerQuery.includes("family") &&
    !["Family", "Any"].includes(property.tenantType)
  ) {
    return false;
  }

  if (
    lowerQuery.includes("ladies") &&
    !["Ladies", "Any"].includes(property.genderPreference)
  ) {
    return false;
  }

  if (
    lowerQuery.includes("gents") &&
    !["Gents", "Any"].includes(property.genderPreference)
  ) {
    return false;
  }

  if (
    lowerQuery.includes("veg") &&
    !["Veg Only", "Any", "Meals Included", "Breakfast Included"].includes(
      property.foodPreference
    )
  ) {
    return false;
  }

  if (
    lowerQuery.includes("sale") &&
    property.purpose.toLowerCase() !== "sale"
  ) {
    return false;
  }

  if (
    (lowerQuery.includes("rent") || lowerQuery.includes("rental")) &&
    property.purpose.toLowerCase() !== "rent"
  ) {
    return false;
  }

  const hasRecognizedIntent = Boolean(
    bedroomIntent ||
      typeIntent ||
      lowerQuery.includes("pet") ||
      lowerQuery.includes("wifi") ||
      lowerQuery.includes("school") ||
      lowerQuery.includes("college") ||
      lowerQuery.includes("hospital") ||
      lowerQuery.includes("beach") ||
      lowerQuery.includes("family") ||
      lowerQuery.includes("student") ||
      lowerQuery.includes("ladies") ||
      lowerQuery.includes("gents") ||
      lowerQuery.includes("veg") ||
      lowerQuery.includes("sale") ||
      lowerQuery.includes("rent")
  );

  if (hasRecognizedIntent) {
    return true;
  }

  return (
    searchableText.includes(lowerQuery) ||
    compactSearchableText.includes(compactQuery)
  );
}

function normalizeSavedProperty(property: Property): Property {
  return {
    ...property,
    purpose: property.purpose || "Rent",
    deposit: property.deposit || "Not specified",
    maintenance: property.maintenance || "Not specified",
    furnishingStatus: property.furnishingStatus || "Unfurnished",
    availableFrom: property.availableFrom || "Not specified",
    kitchen: property.kitchen || 0,
    parking: property.parking || 0,
    floorNumber: property.floorNumber || 0,
    totalFloors: property.totalFloors || 0,
    tenantType: property.tenantType || "Any",
    genderPreference: property.genderPreference || "Any",
    foodPreference: property.foodPreference || "Any",
    petsAllowed: property.petsAllowed || false,
    couplesAllowed: property.couplesAllowed || false,
    companyLeaseAllowed: property.companyLeaseAllowed || false,
    amenities: property.amenities || [],
    nearby: property.nearby || [],
    isVisible: property.isVisible !== false,
    isFeatured: property.isFeatured || false,
    isVerified: property.isVerified || false,
  };
}

export default function PropertyList() {
  const [allProperties, setAllProperties] = useState<Property[]>(properties);
  const [search, setSearch] = useState("");
  const [city, setCity] = useState("All");
  const [type, setType] = useState("All");
  const [priceRange, setPriceRange] = useState("All");

  useEffect(() => {
    const savedData = localStorage.getItem(STORAGE_KEY);

    if (savedData) {
      try {
        const savedProperties = JSON.parse(savedData) as Property[];
        const normalizedSavedProperties =
          savedProperties.map(normalizeSavedProperty);

        setAllProperties([...properties, ...normalizedSavedProperties]);
      } catch {
        setAllProperties(properties);
      }
    }

    const params = new URLSearchParams(window.location.search);
    const queryFromUrl = params.get("q");

    if (queryFromUrl) {
      setSearch(queryFromUrl);
    }

    function handlePromptSearch(event: Event) {
      const customEvent = event as CustomEvent<{ query: string }>;

      if (customEvent.detail?.query) {
        setSearch(customEvent.detail.query);
      }
    }

    window.addEventListener(PROMPT_SEARCH_EVENT, handlePromptSearch);

    return () => {
      window.removeEventListener(PROMPT_SEARCH_EVENT, handlePromptSearch);
    };
  }, []);

  const visibleProperties = useMemo(() => {
    return allProperties.filter((property) => property.isVisible !== false);
  }, [allProperties]);

  const cities = useMemo(() => {
    return [
      "All",
      ...Array.from(new Set(visibleProperties.map((p) => p.city))),
    ];
  }, [visibleProperties]);

  const filteredProperties = useMemo(() => {
    return visibleProperties.filter((property) => {
      const matchesSearch = smartSearchMatches(property, search);

      const matchesCity = city === "All" || property.city === city;
      const matchesType = type === "All" || property.type === type;

      const priceNumber = getPriceNumber(property.price);

      const matchesPrice =
        priceRange === "All" ||
        (priceRange === "Under ₹20,000" && priceNumber < 20000) ||
        (priceRange === "₹20,000 - ₹50,000" &&
          priceNumber >= 20000 &&
          priceNumber <= 50000) ||
        (priceRange === "Above ₹50,000" && priceNumber > 50000);

      return matchesSearch && matchesCity && matchesType && matchesPrice;
    });
  }, [visibleProperties, search, city, type, priceRange]);

  function clearFilters() {
    setSearch("");
    setCity("All");
    setType("All");
    setPriceRange("All");

    window.history.pushState(null, "", "/#properties");
  }

  return (
    <section>
      <div className="bg-white rounded-xl shadow-md p-4 mb-6">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          <input
            type="text"
            placeholder="Search by city, type, or property"
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
          />

          <select
            value={city}
            onChange={(event) => setCity(event.target.value)}
            className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
          >
            {cities.map((cityName) => (
              <option key={cityName} value={cityName}>
                {cityName}
              </option>
            ))}
          </select>

          <select
            value={type}
            onChange={(event) => setType(event.target.value)}
            className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option>All</option>

            {propertyTypes.map((typeName) => (
              <option key={typeName} value={typeName}>
                {typeName}
              </option>
            ))}
          </select>

          <select
            value={priceRange}
            onChange={(event) => setPriceRange(event.target.value)}
            className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
          >
            <option>All</option>
            <option>Under ₹20,000</option>
            <option>₹20,000 - ₹50,000</option>
            <option>Above ₹50,000</option>
          </select>
        </div>

        <div className="flex justify-between items-center mt-4">
          <p className="text-gray-600">
            Showing {filteredProperties.length} of {visibleProperties.length}{" "}
            properties
          </p>

          <button
            onClick={clearFilters}
            className="text-blue-600 font-medium hover:underline"
          >
            Clear filters
          </button>
        </div>
      </div>

      {filteredProperties.length === 0 ? (
        <div className="bg-white rounded-xl shadow-md p-8 text-center">
          <h2 className="text-xl font-bold text-gray-900">
            No properties found
          </h2>

          <p className="text-gray-500 mt-2">
            Try changing your search or filters.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredProperties.map((property) => (
            <PropertyCard key={property.id} property={property} />
          ))}
        </div>
      )}
    </section>
  );
}