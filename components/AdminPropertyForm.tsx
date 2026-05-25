"use client";

import Link from "next/link";
import { useState } from "react";
import type { FormEvent } from "react";
import type { Property } from "@/data/properties";
import {
  amenityOptions,
  foodPreferenceOptions,
  furnishingOptions,
  genderPreferenceOptions,
  nearbyOptions,
  propertyTypes,
  purposeOptions,
  statusOptions,
  tenantTypeOptions,
} from "@/data/properties";

type PropertyFormState = {
  title: string;
  location: string;
  city: string;
  price: string;
  type: string;
  purpose: string;
  deposit: string;
  maintenance: string;
  furnishingStatus: string;
  availableFrom: string;
  bedrooms: string;
  bathrooms: string;
  livingRoom: string;
  kitchen: string;
  balcony: string;
  gardenArea: string;
  terraceArea: string;
  parking: string;
  floorNumber: string;
  totalFloors: string;
  area: string;
  image: string;
  status: string;
  description: string;
  tenantType: string;
  genderPreference: string;
  foodPreference: string;
  petsAllowed: boolean;
  couplesAllowed: boolean;
  companyLeaseAllowed: boolean;
  amenities: string[];
  nearby: string[];
  isVisible: boolean;
  isFeatured: boolean;
  isVerified: boolean;
};

const STORAGE_KEY = "stayfinder_admin_properties";
const UPDATE_EVENT = "stayfinder-properties-updated";

const initialFormState: PropertyFormState = {
  title: "",
  location: "",
  city: "",
  price: "",
  type: "Flat",
  purpose: "Rent",
  deposit: "",
  maintenance: "",
  furnishingStatus: "Unfurnished",
  availableFrom: "Immediate",
  bedrooms: "",
  bathrooms: "",
  livingRoom: "",
  kitchen: "",
  balcony: "",
  gardenArea: "",
  terraceArea: "",
  parking: "",
  floorNumber: "",
  totalFloors: "",
  area: "",
  image: "/property1.jpg",
  status: "Available",
  description: "",
  tenantType: "Any",
  genderPreference: "Any",
  foodPreference: "Any",
  petsAllowed: false,
  couplesAllowed: false,
  companyLeaseAllowed: false,
  amenities: [],
  nearby: [],
  isVisible: true,
  isFeatured: false,
  isVerified: false,
};

export default function AdminPropertyForm() {
  const [formData, setFormData] = useState<PropertyFormState>(initialFormState);
  const [submitted, setSubmitted] = useState(false);
  const [createdPropertyId, setCreatedPropertyId] = useState<number | null>(
    null
  );

  function updateField(
    field: keyof PropertyFormState,
    value: string | boolean | string[]
  ) {
    setFormData((currentData) => ({
      ...currentData,
      [field]: value,
    }));

    setSubmitted(false);
    setCreatedPropertyId(null);
  }

  function toggleArrayValue(
    field: "amenities" | "nearby",
    selectedValue: string
  ) {
    const currentValues = formData[field];

    if (currentValues.includes(selectedValue)) {
      updateField(
        field,
        currentValues.filter((value) => value !== selectedValue)
      );
      return;
    }

    updateField(field, [...currentValues, selectedValue]);
  }

  function getSavedProperties() {
    const savedData = localStorage.getItem(STORAGE_KEY);

    if (!savedData) {
      return [];
    }

    try {
      const parsedData = JSON.parse(savedData);

      if (Array.isArray(parsedData)) {
        return parsedData as Property[];
      }

      return [];
    } catch {
      return [];
    }
  }

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    const newProperty: Property = {
      id: Date.now(),
      title: formData.title,
      location: formData.location,
      city: formData.city,
      price: formData.price,
      type: formData.type,
      purpose: formData.purpose,
      deposit: formData.deposit || "Not specified",
      maintenance: formData.maintenance || "Not specified",
      furnishingStatus: formData.furnishingStatus,
      availableFrom: formData.availableFrom,
      lat: 0,
      lng: 0,
      bedrooms: Number(formData.bedrooms) || 0,
      bathrooms: Number(formData.bathrooms) || 0,
      livingRoom: Number(formData.livingRoom) || 0,
      kitchen: Number(formData.kitchen) || 0,
      balcony: Number(formData.balcony) || 0,
      gardenArea: Number(formData.gardenArea) || 0,
      terraceArea: Number(formData.terraceArea) || 0,
      parking: Number(formData.parking) || 0,
      floorNumber: Number(formData.floorNumber) || 0,
      totalFloors: Number(formData.totalFloors) || 0,
      image: formData.image || "/property1.jpg",
      area: formData.area,
      status: formData.status,
      description: formData.description,
      tenantType: formData.tenantType,
      genderPreference: formData.genderPreference,
      foodPreference: formData.foodPreference,
      petsAllowed: formData.petsAllowed,
      couplesAllowed: formData.couplesAllowed,
      companyLeaseAllowed: formData.companyLeaseAllowed,
      amenities: formData.amenities,
      nearby: formData.nearby,
      isVisible: formData.isVisible,
      isFeatured: formData.isFeatured,
      isVerified: formData.isVerified,
    };

    const savedProperties = getSavedProperties();
    const updatedProperties = [...savedProperties, newProperty];

    localStorage.setItem(STORAGE_KEY, JSON.stringify(updatedProperties));
    window.dispatchEvent(new Event(UPDATE_EVENT));

    setCreatedPropertyId(newProperty.id);
    setSubmitted(true);
  }

  function clearForm() {
    setFormData(initialFormState);
    setSubmitted(false);
    setCreatedPropertyId(null);
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
      <section className="lg:col-span-2 bg-white rounded-2xl shadow-lg p-6">
        <h2 className="text-2xl font-bold text-gray-900">
          Add New Property
        </h2>

        <p className="text-gray-600 mt-2">
          This saves the property in browser demo storage. Backend database
          saving will be connected later.
        </p>

        <form onSubmit={handleSubmit} className="mt-6 space-y-6">
          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Basic Details</h3>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <input
                type="text"
                required
                value={formData.title}
                onChange={(event) => updateField("title", event.target.value)}
                placeholder="Property title"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <select
                value={formData.type}
                onChange={(event) => updateField("type", event.target.value)}
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {propertyTypes.map((typeName) => (
                  <option key={typeName}>{typeName}</option>
                ))}
              </select>

              <select
                value={formData.purpose}
                onChange={(event) =>
                  updateField("purpose", event.target.value)
                }
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {purposeOptions.map((purpose) => (
                  <option key={purpose}>{purpose}</option>
                ))}
              </select>

              <select
                value={formData.status}
                onChange={(event) => updateField("status", event.target.value)}
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {statusOptions.map((status) => (
                  <option key={status}>{status}</option>
                ))}
              </select>

              <input
                type="text"
                required
                value={formData.location}
                onChange={(event) =>
                  updateField("location", event.target.value)
                }
                placeholder="Location, example: Panaji, Goa"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="text"
                required
                value={formData.city}
                onChange={(event) => updateField("city", event.target.value)}
                placeholder="City"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Pricing</h3>

            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <input
                type="text"
                required
                value={formData.price}
                onChange={(event) => updateField("price", event.target.value)}
                placeholder="₹28,000/month"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="text"
                value={formData.deposit}
                onChange={(event) =>
                  updateField("deposit", event.target.value)
                }
                placeholder="Deposit"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="text"
                value={formData.maintenance}
                onChange={(event) =>
                  updateField("maintenance", event.target.value)
                }
                placeholder="Maintenance"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="text"
                value={formData.availableFrom}
                onChange={(event) =>
                  updateField("availableFrom", event.target.value)
                }
                placeholder="Available from"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Property Structure</h3>

            <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
              <input
                type="text"
                required
                value={formData.area}
                onChange={(event) => updateField("area", event.target.value)}
                placeholder="Area"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <select
                value={formData.furnishingStatus}
                onChange={(event) =>
                  updateField("furnishingStatus", event.target.value)
                }
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {furnishingOptions.map((option) => (
                  <option key={option}>{option}</option>
                ))}
              </select>

              <input
                type="number"
                min="0"
                value={formData.bedrooms}
                onChange={(event) =>
                  updateField("bedrooms", event.target.value)
                }
                placeholder="Beds"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.bathrooms}
                onChange={(event) =>
                  updateField("bathrooms", event.target.value)
                }
                placeholder="Baths"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.livingRoom}
                onChange={(event) =>
                  updateField("livingRoom", event.target.value)
                }
                placeholder="Living"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.kitchen}
                onChange={(event) =>
                  updateField("kitchen", event.target.value)
                }
                placeholder="Kitchen"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.balcony}
                onChange={(event) =>
                  updateField("balcony", event.target.value)
                }
                placeholder="Balcony"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.gardenArea}
                onChange={(event) =>
                  updateField("gardenArea", event.target.value)
                }
                placeholder="Garden"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.terraceArea}
                onChange={(event) =>
                  updateField("terraceArea", event.target.value)
                }
                placeholder="Terrace"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.parking}
                onChange={(event) =>
                  updateField("parking", event.target.value)
                }
                placeholder="Parking"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.floorNumber}
                onChange={(event) =>
                  updateField("floorNumber", event.target.value)
                }
                placeholder="Floor"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="number"
                min="0"
                value={formData.totalFloors}
                onChange={(event) =>
                  updateField("totalFloors", event.target.value)
                }
                placeholder="Total Floors"
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />

              <input
                type="text"
                value={formData.image}
                onChange={(event) => updateField("image", event.target.value)}
                placeholder="/property1.jpg"
                className="md:col-span-3 border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">
              Tenant Suitability
            </h3>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <select
                value={formData.tenantType}
                onChange={(event) =>
                  updateField("tenantType", event.target.value)
                }
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {tenantTypeOptions.map((option) => (
                  <option key={option}>{option}</option>
                ))}
              </select>

              <select
                value={formData.genderPreference}
                onChange={(event) =>
                  updateField("genderPreference", event.target.value)
                }
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {genderPreferenceOptions.map((option) => (
                  <option key={option}>{option}</option>
                ))}
              </select>

              <select
                value={formData.foodPreference}
                onChange={(event) =>
                  updateField("foodPreference", event.target.value)
                }
                className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              >
                {foodPreferenceOptions.map((option) => (
                  <option key={option}>{option}</option>
                ))}
              </select>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-3 mt-4">
              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.petsAllowed}
                  onChange={(event) =>
                    updateField("petsAllowed", event.target.checked)
                  }
                />
                Pets Allowed
              </label>

              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.couplesAllowed}
                  onChange={(event) =>
                    updateField("couplesAllowed", event.target.checked)
                  }
                />
                Couples Allowed
              </label>

              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.companyLeaseAllowed}
                  onChange={(event) =>
                    updateField("companyLeaseAllowed", event.target.checked)
                  }
                />
                Company Lease Allowed
              </label>
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Amenities</h3>

            <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
              {amenityOptions.map((amenity) => (
                <label key={amenity} className="flex gap-2 items-center">
                  <input
                    type="checkbox"
                    checked={formData.amenities.includes(amenity)}
                    onChange={() => toggleArrayValue("amenities", amenity)}
                  />
                  {amenity}
                </label>
              ))}
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Nearby</h3>

            <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
              {nearbyOptions.map((nearbyItem) => (
                <label key={nearbyItem} className="flex gap-2 items-center">
                  <input
                    type="checkbox"
                    checked={formData.nearby.includes(nearbyItem)}
                    onChange={() => toggleArrayValue("nearby", nearbyItem)}
                  />
                  {nearbyItem}
                </label>
              ))}
            </div>
          </div>

          <div className="border-b border-gray-200 pb-5">
            <h3 className="font-bold text-gray-900 mb-4">Admin Controls</h3>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.isVisible}
                  onChange={(event) =>
                    updateField("isVisible", event.target.checked)
                  }
                />
                Visible on website
              </label>

              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.isFeatured}
                  onChange={(event) =>
                    updateField("isFeatured", event.target.checked)
                  }
                />
                Featured
              </label>

              <label className="flex gap-2 items-center">
                <input
                  type="checkbox"
                  checked={formData.isVerified}
                  onChange={(event) =>
                    updateField("isVerified", event.target.checked)
                  }
                />
                Verified
              </label>
            </div>
          </div>

          <textarea
            required
            rows={5}
            value={formData.description}
            onChange={(event) =>
              updateField("description", event.target.value)
            }
            placeholder="Write a short property description"
            className="w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
          />

          <div className="flex flex-col md:flex-row gap-3">
            <button
              type="submit"
              className="bg-blue-600 text-white font-semibold px-6 py-3 rounded-lg hover:bg-blue-700 transition"
            >
              Save Demo Property
            </button>

            <button
              type="button"
              onClick={clearForm}
              className="border border-gray-300 text-gray-800 font-semibold px-6 py-3 rounded-lg hover:bg-gray-100 transition"
            >
              Clear Form
            </button>
          </div>

          {submitted && createdPropertyId && (
            <div className="bg-green-50 border border-green-200 rounded-lg p-4">
              <p className="text-green-700 font-medium">
                Property saved in demo storage.
              </p>

              <Link
                href={`/property/${createdPropertyId}`}
                className="inline-block mt-2 text-blue-600 font-semibold hover:underline"
              >
                View created property
              </Link>
            </div>
          )}
        </form>
      </section>

      <aside className="lg:col-span-1">
        <div className="bg-white rounded-2xl shadow-lg overflow-hidden sticky top-24">
          <img
            src={formData.image || "/property1.jpg"}
            alt={formData.title || "Property preview"}
            className="w-full h-56 object-cover"
          />

          <div className="p-5">
            <p className="text-sm text-blue-600 font-semibold">
              Admin Preview
            </p>

            <h3 className="text-xl font-bold text-gray-900 mt-2">
              {formData.title || "Property title"}
            </h3>

            <p className="text-gray-500 mt-1">
              {formData.location || "Location"}
            </p>

            <p className="text-green-600 font-bold text-lg mt-3">
              {formData.price || "₹0/month"}
            </p>

            <div className="flex flex-wrap gap-2 text-xs text-gray-700 mt-3">
              <span className="bg-gray-100 px-2 py-1 rounded">
                {formData.purpose}
              </span>

              <span className="bg-gray-100 px-2 py-1 rounded">
                {formData.type}
              </span>

              <span className="bg-gray-100 px-2 py-1 rounded">
                {formData.bedrooms || 0} Beds
              </span>

              <span className="bg-gray-100 px-2 py-1 rounded">
                {formData.area || "0 sq.ft"}
              </span>
            </div>

            <p className="text-gray-700 mt-4 text-sm leading-relaxed">
              {formData.description ||
                "Property description preview will appear here."}
            </p>
          </div>
        </div>
      </aside>
    </div>
  );
}