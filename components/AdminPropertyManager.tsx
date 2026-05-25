"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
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

const STORAGE_KEY = "stayfinder_admin_properties";
const UPDATE_EVENT = "stayfinder-properties-updated";

function normalizeProperty(property: Partial<Property>): Property {
  return {
    id: property.id || Date.now(),
    title: property.title || "Untitled Property",
    location: property.location || "Location not specified",
    city: property.city || "Unknown",
    price: property.price || "₹0/month",
    type: property.type || "Flat",
    purpose: property.purpose || "Rent",
    deposit: property.deposit || "Not specified",
    maintenance: property.maintenance || "Not specified",
    furnishingStatus: property.furnishingStatus || "Unfurnished",
    availableFrom: property.availableFrom || "Immediate",
    lat: property.lat || 0,
    lng: property.lng || 0,
    bedrooms: property.bedrooms || 0,
    bathrooms: property.bathrooms || 0,
    livingRoom: property.livingRoom || 0,
    kitchen: property.kitchen || 0,
    balcony: property.balcony || 0,
    gardenArea: property.gardenArea || 0,
    terraceArea: property.terraceArea || 0,
    parking: property.parking || 0,
    floorNumber: property.floorNumber || 0,
    totalFloors: property.totalFloors || 0,
    image: property.image || "/property1.jpg",
    area: property.area || "0 sq.ft",
    status: property.status || "Available",
    description: property.description || "No description added.",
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

export default function AdminPropertyManager() {
  const [savedProperties, setSavedProperties] = useState<Property[]>([]);
  const [editingId, setEditingId] = useState<number | null>(null);
  const [editData, setEditData] = useState<Property | null>(null);

  function loadSavedProperties() {
    const savedData = localStorage.getItem(STORAGE_KEY);

    if (!savedData) {
      setSavedProperties([]);
      return;
    }

    try {
      const parsedData = JSON.parse(savedData);

      if (!Array.isArray(parsedData)) {
        setSavedProperties([]);
        return;
      }

      const normalizedProperties = parsedData.map((property) =>
        normalizeProperty(property)
      );

      setSavedProperties(normalizedProperties);
    } catch {
      setSavedProperties([]);
    }
  }

  function saveProperties(updatedProperties: Property[]) {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(updatedProperties));
    setSavedProperties(updatedProperties);
    window.dispatchEvent(new Event(UPDATE_EVENT));
  }

  useEffect(() => {
    loadSavedProperties();

    function handleUpdate() {
      loadSavedProperties();
    }

    window.addEventListener(UPDATE_EVENT, handleUpdate);
    window.addEventListener("storage", handleUpdate);

    return () => {
      window.removeEventListener(UPDATE_EVENT, handleUpdate);
      window.removeEventListener("storage", handleUpdate);
    };
  }, []);

  function startEditing(property: Property) {
    setEditingId(property.id);
    setEditData({ ...property });
  }

  function cancelEditing() {
    setEditingId(null);
    setEditData(null);
  }

  function updateEditField(
    field: keyof Property,
    value: string | number | boolean | string[]
  ) {
    if (!editData) return;

    setEditData({
      ...editData,
      [field]: value,
    });
  }

  function toggleArrayField(field: "amenities" | "nearby", value: string) {
    if (!editData) return;

    const currentValues = editData[field];

    if (currentValues.includes(value)) {
      updateEditField(
        field,
        currentValues.filter((item) => item !== value)
      );
      return;
    }

    updateEditField(field, [...currentValues, value]);
  }

  function saveEditedProperty() {
    if (!editData) return;

    const updatedProperties = savedProperties.map((property) =>
      property.id === editData.id ? normalizeProperty(editData) : property
    );

    saveProperties(updatedProperties);
    setEditingId(null);
    setEditData(null);
  }

  function deleteProperty(propertyId: number) {
    const updatedProperties = savedProperties.filter(
      (property) => property.id !== propertyId
    );

    saveProperties(updatedProperties);

    if (editingId === propertyId) {
      setEditingId(null);
      setEditData(null);
    }
  }

  function clearAllProperties() {
    const confirmed = window.confirm(
      "Delete all demo-added properties? Static dummy properties will remain."
    );

    if (!confirmed) return;

    localStorage.removeItem(STORAGE_KEY);
    setSavedProperties([]);
    setEditingId(null);
    setEditData(null);
    window.dispatchEvent(new Event(UPDATE_EVENT));
  }

  const visibleCount = savedProperties.filter((p) => p.isVisible).length;
  const featuredCount = savedProperties.filter((p) => p.isFeatured).length;
  const verifiedCount = savedProperties.filter((p) => p.isVerified).length;

  return (
    <div className="bg-white rounded-2xl shadow-lg p-6">
      <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">
            Manage Demo Properties
          </h2>

          <p className="text-gray-600 mt-1">
            This section shows properties saved from the admin form.
          </p>
        </div>

        <button
          onClick={clearAllProperties}
          disabled={savedProperties.length === 0}
          className="border border-red-300 text-red-600 font-semibold px-5 py-2 rounded-lg hover:bg-red-50 transition disabled:opacity-40 disabled:cursor-not-allowed"
        >
          Clear All Demo Properties
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mt-6">
        <div className="bg-blue-50 border border-blue-100 rounded-xl p-4">
          <p className="text-sm text-blue-700">Demo Properties</p>
          <p className="text-3xl font-bold text-blue-900 mt-1">
            {savedProperties.length}
          </p>
        </div>

        <div className="bg-green-50 border border-green-100 rounded-xl p-4">
          <p className="text-sm text-green-700">Visible</p>
          <p className="text-3xl font-bold text-green-900 mt-1">
            {visibleCount}
          </p>
        </div>

        <div className="bg-yellow-50 border border-yellow-100 rounded-xl p-4">
          <p className="text-sm text-yellow-700">Featured</p>
          <p className="text-3xl font-bold text-yellow-900 mt-1">
            {featuredCount}
          </p>
        </div>

        <div className="bg-purple-50 border border-purple-100 rounded-xl p-4">
          <p className="text-sm text-purple-700">Verified</p>
          <p className="text-3xl font-bold text-purple-900 mt-1">
            {verifiedCount}
          </p>
        </div>
      </div>

      <div className="mt-6">
        {savedProperties.length === 0 ? (
          <div className="border border-dashed border-gray-300 rounded-xl p-8 text-center">
            <h3 className="text-xl font-bold text-gray-900">
              No demo properties added yet
            </h3>

            <p className="text-gray-500 mt-2">
              Add a property using the form above. It will appear here.
            </p>
          </div>
        ) : (
          <div className="space-y-4">
            {savedProperties.map((property) => {
              const isEditing = editingId === property.id && editData;

              return (
                <div
                  key={property.id}
                  className={`border rounded-xl p-4 ${
                    property.isVisible
                      ? "border-gray-200"
                      : "border-red-200 bg-red-50"
                  }`}
                >
                  {!isEditing ? (
                    <div className="flex flex-col md:flex-row gap-4 md:items-center md:justify-between">
                      <div className="flex gap-4">
                        <img
                          src={property.image}
                          alt={property.title}
                          className="w-24 h-24 object-cover rounded-lg bg-gray-100"
                        />

                        <div>
                          <div className="flex flex-wrap gap-2">
                            {!property.isVisible && (
                              <span className="bg-red-100 text-red-700 text-xs font-semibold px-2 py-1 rounded-full">
                                Hidden
                              </span>
                            )}

                            {property.isFeatured && (
                              <span className="bg-yellow-100 text-yellow-800 text-xs font-semibold px-2 py-1 rounded-full">
                                Featured
                              </span>
                            )}

                            {property.isVerified && (
                              <span className="bg-blue-100 text-blue-700 text-xs font-semibold px-2 py-1 rounded-full">
                                Verified
                              </span>
                            )}
                          </div>

                          <h3 className="font-bold text-gray-900 mt-2">
                            {property.title}
                          </h3>

                          <p className="text-gray-500 text-sm mt-1">
                            {property.location}
                          </p>

                          <p className="text-green-600 font-semibold mt-1">
                            {property.price}
                          </p>

                          <div className="flex flex-wrap gap-3 text-sm text-gray-600 mt-2">
                            <span>{property.purpose}</span>
                            <span>{property.type}</span>
                            <span>{property.bedrooms} Beds</span>
                            <span>{property.bathrooms} Baths</span>
                            <span>{property.area}</span>
                          </div>
                        </div>
                      </div>

                      <div className="flex gap-3 flex-wrap">
                        <Link
                          href={`/property/${property.id}`}
                          className="bg-blue-600 text-white font-semibold px-4 py-2 rounded-lg hover:bg-blue-700 transition"
                        >
                          View
                        </Link>

                        <button
                          onClick={() => startEditing(property)}
                          className="border border-gray-300 text-gray-800 font-semibold px-4 py-2 rounded-lg hover:bg-gray-100 transition"
                        >
                          Edit
                        </button>

                        <button
                          onClick={() => deleteProperty(property.id)}
                          className="border border-red-300 text-red-600 font-semibold px-4 py-2 rounded-lg hover:bg-red-50 transition"
                        >
                          Delete
                        </button>
                      </div>
                    </div>
                  ) : (
                    <div className="space-y-6">
                      <h3 className="text-xl font-bold text-gray-900">
                        Edit Property
                      </h3>

                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <input
                          type="text"
                          value={editData.title}
                          onChange={(event) =>
                            updateEditField("title", event.target.value)
                          }
                          placeholder="Property title"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.location}
                          onChange={(event) =>
                            updateEditField("location", event.target.value)
                          }
                          placeholder="Location"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.city}
                          onChange={(event) =>
                            updateEditField("city", event.target.value)
                          }
                          placeholder="City"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.price}
                          onChange={(event) =>
                            updateEditField("price", event.target.value)
                          }
                          placeholder="Price"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <select
                          value={editData.type}
                          onChange={(event) =>
                            updateEditField("type", event.target.value)
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {propertyTypes.map((typeName) => (
                            <option key={typeName}>{typeName}</option>
                          ))}
                        </select>

                        <select
                          value={editData.purpose}
                          onChange={(event) =>
                            updateEditField("purpose", event.target.value)
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {purposeOptions.map((purpose) => (
                            <option key={purpose}>{purpose}</option>
                          ))}
                        </select>

                        <select
                          value={editData.status}
                          onChange={(event) =>
                            updateEditField("status", event.target.value)
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {statusOptions.map((status) => (
                            <option key={status}>{status}</option>
                          ))}
                        </select>

                        <select
                          value={editData.furnishingStatus}
                          onChange={(event) =>
                            updateEditField(
                              "furnishingStatus",
                              event.target.value
                            )
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {furnishingOptions.map((option) => (
                            <option key={option}>{option}</option>
                          ))}
                        </select>

                        <input
                          type="text"
                          value={editData.deposit}
                          onChange={(event) =>
                            updateEditField("deposit", event.target.value)
                          }
                          placeholder="Deposit"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.maintenance}
                          onChange={(event) =>
                            updateEditField("maintenance", event.target.value)
                          }
                          placeholder="Maintenance"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.availableFrom}
                          onChange={(event) =>
                            updateEditField(
                              "availableFrom",
                              event.target.value
                            )
                          }
                          placeholder="Available from"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.area}
                          onChange={(event) =>
                            updateEditField("area", event.target.value)
                          }
                          placeholder="Area"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="text"
                          value={editData.image}
                          onChange={(event) =>
                            updateEditField("image", event.target.value)
                          }
                          placeholder="/property1.jpg"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />
                      </div>

                      <div className="grid grid-cols-2 md:grid-cols-6 gap-4">
                        <input
                          type="number"
                          min="0"
                          value={editData.bedrooms}
                          onChange={(event) =>
                            updateEditField(
                              "bedrooms",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Beds"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="number"
                          min="0"
                          value={editData.bathrooms}
                          onChange={(event) =>
                            updateEditField(
                              "bathrooms",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Baths"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="number"
                          min="0"
                          value={editData.livingRoom}
                          onChange={(event) =>
                            updateEditField(
                              "livingRoom",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Living"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="number"
                          min="0"
                          value={editData.kitchen}
                          onChange={(event) =>
                            updateEditField(
                              "kitchen",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Kitchen"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="number"
                          min="0"
                          value={editData.balcony}
                          onChange={(event) =>
                            updateEditField(
                              "balcony",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Balcony"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />

                        <input
                          type="number"
                          min="0"
                          value={editData.parking}
                          onChange={(event) =>
                            updateEditField(
                              "parking",
                              Number(event.target.value)
                            )
                          }
                          placeholder="Parking"
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        />
                      </div>

                      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                        <select
                          value={editData.tenantType}
                          onChange={(event) =>
                            updateEditField("tenantType", event.target.value)
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {tenantTypeOptions.map((option) => (
                            <option key={option}>{option}</option>
                          ))}
                        </select>

                        <select
                          value={editData.genderPreference}
                          onChange={(event) =>
                            updateEditField(
                              "genderPreference",
                              event.target.value
                            )
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {genderPreferenceOptions.map((option) => (
                            <option key={option}>{option}</option>
                          ))}
                        </select>

                        <select
                          value={editData.foodPreference}
                          onChange={(event) =>
                            updateEditField(
                              "foodPreference",
                              event.target.value
                            )
                          }
                          className="border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                        >
                          {foodPreferenceOptions.map((option) => (
                            <option key={option}>{option}</option>
                          ))}
                        </select>
                      </div>

                      <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.petsAllowed}
                            onChange={(event) =>
                              updateEditField(
                                "petsAllowed",
                                event.target.checked
                              )
                            }
                          />
                          Pets Allowed
                        </label>

                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.couplesAllowed}
                            onChange={(event) =>
                              updateEditField(
                                "couplesAllowed",
                                event.target.checked
                              )
                            }
                          />
                          Couples Allowed
                        </label>

                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.companyLeaseAllowed}
                            onChange={(event) =>
                              updateEditField(
                                "companyLeaseAllowed",
                                event.target.checked
                              )
                            }
                          />
                          Company Lease Allowed
                        </label>

                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.isVisible}
                            onChange={(event) =>
                              updateEditField(
                                "isVisible",
                                event.target.checked
                              )
                            }
                          />
                          Visible
                        </label>

                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.isFeatured}
                            onChange={(event) =>
                              updateEditField(
                                "isFeatured",
                                event.target.checked
                              )
                            }
                          />
                          Featured
                        </label>

                        <label className="flex gap-2 items-center">
                          <input
                            type="checkbox"
                            checked={editData.isVerified}
                            onChange={(event) =>
                              updateEditField(
                                "isVerified",
                                event.target.checked
                              )
                            }
                          />
                          Verified
                        </label>
                      </div>

                      <div>
                        <h4 className="font-bold text-gray-900 mb-3">
                          Amenities
                        </h4>

                        <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
                          {amenityOptions.map((amenity) => (
                            <label
                              key={amenity}
                              className="flex gap-2 items-center"
                            >
                              <input
                                type="checkbox"
                                checked={editData.amenities.includes(amenity)}
                                onChange={() =>
                                  toggleArrayField("amenities", amenity)
                                }
                              />
                              {amenity}
                            </label>
                          ))}
                        </div>
                      </div>

                      <div>
                        <h4 className="font-bold text-gray-900 mb-3">
                          Nearby
                        </h4>

                        <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
                          {nearbyOptions.map((nearbyItem) => (
                            <label
                              key={nearbyItem}
                              className="flex gap-2 items-center"
                            >
                              <input
                                type="checkbox"
                                checked={editData.nearby.includes(nearbyItem)}
                                onChange={() =>
                                  toggleArrayField("nearby", nearbyItem)
                                }
                              />
                              {nearbyItem}
                            </label>
                          ))}
                        </div>
                      </div>

                      <textarea
                        rows={4}
                        value={editData.description}
                        onChange={(event) =>
                          updateEditField("description", event.target.value)
                        }
                        placeholder="Description"
                        className="w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
                      />

                      <div className="flex gap-3">
                        <button
                          onClick={saveEditedProperty}
                          className="bg-blue-600 text-white font-semibold px-5 py-2 rounded-lg hover:bg-blue-700 transition"
                        >
                          Save Changes
                        </button>

                        <button
                          onClick={cancelEditing}
                          className="border border-gray-300 text-gray-800 font-semibold px-5 py-2 rounded-lg hover:bg-gray-100 transition"
                        >
                          Cancel
                        </button>
                      </div>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>

      <p className="text-xs text-gray-500 mt-5">
        This manager controls only demo-added properties from localStorage.
      </p>
    </div>
  );
}