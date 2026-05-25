"use client";

import { useState } from "react";
import { properties } from "@/data/properties";
import Link from "next/link";

export default function Listings() {
  const [filter, setFilter] = useState("All");
  const [city, setCity] = useState("All");
  const [radius, setRadius] = useState(50);

  const types = ["All", "Flat", "Office", "Land", "PG", "Rental", "Sub-lease"];
  const cities = ["All", ...new Set(properties.map((p) => p.city))];

  function getDistance(lat1: number, lon1: number, lat2: number, lon2: number) {
    const R = 6371;
    const dLat = ((lat2 - lat1) * Math.PI) / 180;
    const dLon = ((lon2 - lon1) * Math.PI) / 180;

    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos((lat1 * Math.PI) / 180) *
        Math.cos((lat2 * Math.PI) / 180) *
        Math.sin(dLon / 2) *
        Math.sin(dLon / 2);

    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  const selectedCityCoords =
    city === "All" ? null : properties.find((p) => p.city === city);

  const filteredProperties = properties.filter((p) => {
    const typeMatch = filter === "All" || p.type === filter;

    if (!selectedCityCoords) return typeMatch;

    const distance = getDistance(
      selectedCityCoords.lat,
      selectedCityCoords.lng,
      p.lat,
      p.lng
    );

    return typeMatch && distance <= radius;
  });

  return (
    <section className="p-6">
      <h2 className="text-2xl font-bold mb-4">Featured Properties</h2>

      {/* City + Radius */}
      <div className="flex gap-4 mb-6 flex-wrap items-center">
        <select
          value={city}
          onChange={(e) => setCity(e.target.value)}
          className="border p-2 rounded"
        >
          {cities.map((c) => (
            <option key={c}>{c}</option>
          ))}
        </select>

        <div>
          <label className="mr-2">Radius: {radius} km</label>
          <input
            type="range"
            min="5"
            max="100"
            value={radius}
            onChange={(e) => setRadius(Number(e.target.value))}
          />
        </div>
      </div>

      {/* Type Filters */}
      <div className="flex gap-3 mb-6 flex-wrap">
        {types.map((type) => (
          <button
            key={type}
            onClick={() => setFilter(type)}
            className={`px-4 py-2 rounded border ${
              filter === type ? "bg-black text-white" : "bg-white"
            }`}
          >
            {type}
          </button>
        ))}
      </div>

      {/* Listings */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {filteredProperties.map((property) => (
          <Link
            href={`/properties/${property.id}`}
            key={property.id}
            className="rounded-xl overflow-hidden border shadow hover:shadow-lg transition"
          >
            <img
              src={property.image}
              alt={property.title}
              className="h-48 w-full object-cover"
            />

            <div className="p-4 space-y-2">
              <p className="text-sm text-gray-500">{property.type}</p>
              <h3 className="font-bold">{property.title}</h3>
              <p>{property.location}</p>
              <p className="font-semibold">{property.price}</p>
            </div>
          </Link>
        ))}
      </div>
    </section>
  );
}