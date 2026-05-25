"use client";

import Link from "next/link";
import { useState } from "react";
import type { Property } from "@/data/properties";

export default function PropertyActionBox({ property }: { property: Property }) {
  const [saved, setSaved] = useState(false);

  const enquiryLink = `/?property=${encodeURIComponent(
    property.title
  )}#contact`;

  return (
    <div className="bg-white shadow-lg rounded-xl p-6 sticky top-24">
      <p className="text-gray-500 text-sm">{property.purpose} Price</p>

      <p className="text-3xl font-bold text-green-600 mt-1">
        {property.price}
      </p>

      <p className="text-sm text-gray-500 mt-1">
        Deposit: {property.deposit}
      </p>

      <p className="text-sm text-gray-500 mt-1">
        Maintenance: {property.maintenance}
      </p>

      <div className="border-t border-gray-200 my-5" />

      <div className="space-y-3 text-sm text-gray-700">
        <div className="flex justify-between">
          <span>Status</span>
          <span className="font-semibold text-green-600">
            {property.status}
          </span>
        </div>

        <div className="flex justify-between">
          <span>City</span>
          <span className="font-semibold">{property.city}</span>
        </div>

        <div className="flex justify-between">
          <span>Property Type</span>
          <span className="font-semibold text-right">{property.type}</span>
        </div>

        <div className="flex justify-between">
          <span>Furnishing</span>
          <span className="font-semibold text-right">
            {property.furnishingStatus}
          </span>
        </div>

        <div className="flex justify-between">
          <span>Available</span>
          <span className="font-semibold text-right">
            {property.availableFrom}
          </span>
        </div>

        <div className="flex justify-between">
          <span>Verified</span>
          <span className="font-semibold text-right">
            {property.isVerified ? "Yes" : "No"}
          </span>
        </div>
      </div>

      <Link
        href={enquiryLink}
        className="block w-full text-center bg-blue-600 text-white font-semibold py-3 rounded-lg mt-6 hover:bg-blue-700 transition"
      >
        Enquire Now
      </Link>

      <button
        onClick={() => setSaved(!saved)}
        className={`w-full border font-semibold py-3 rounded-lg mt-3 transition ${
          saved
            ? "bg-green-100 border-green-300 text-green-700"
            : "border-gray-300 text-gray-800 hover:bg-gray-100"
        }`}
      >
        {saved ? "Saved" : "Save Property"}
      </button>

      <p className="text-xs text-gray-500 mt-4 text-center">
        Save is demo-only for now. Backend saving will be added later.
      </p>
    </div>
  );
}