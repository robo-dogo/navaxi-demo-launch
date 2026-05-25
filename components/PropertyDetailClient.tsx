"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { properties } from "@/data/properties";
import type { Property } from "@/data/properties";
import PropertyActionBox from "@/components/PropertyActionBox";

const STORAGE_KEY = "stayfinder_admin_properties";

export default function PropertyDetailClient({
  propertyId,
}: {
  propertyId: string;
}) {
  const [property, setProperty] = useState<Property | null>(() => {
    return properties.find((p) => p.id === Number(propertyId)) || null;
  });

  const [loaded, setLoaded] = useState(false);

  useEffect(() => {
    const staticProperty = properties.find((p) => p.id === Number(propertyId));

    if (staticProperty) {
      setProperty(staticProperty);
      setLoaded(true);
      return;
    }

    const savedData = localStorage.getItem(STORAGE_KEY);

    if (!savedData) {
      setLoaded(true);
      return;
    }

    try {
      const savedProperties = JSON.parse(savedData) as Property[];
      const savedProperty =
        savedProperties.find((p) => p.id === Number(propertyId)) || null;

      setProperty(savedProperty);
    } catch {
      setProperty(null);
    }

    setLoaded(true);
  }, [propertyId]);

  if (!loaded) {
    return (
      <main className="p-6 max-w-5xl mx-auto">
        <h1 className="text-2xl font-bold">Loading property...</h1>
      </main>
    );
  }

  if (!property) {
    return (
      <main className="p-6 max-w-5xl mx-auto">
        <h1 className="text-2xl font-bold">Property not found</h1>

        <Link
          href="/"
          className="inline-block mt-4 text-blue-600 font-medium hover:underline"
        >
          Back to home
        </Link>
      </main>
    );
  }

  return (
    <main className="p-6 max-w-6xl mx-auto">
      <Link
        href="/#properties"
        className="inline-block mb-4 text-blue-600 font-medium hover:underline"
      >
        ← Back to properties
      </Link>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
        <section className="lg:col-span-2">
          <img
            src={property.image}
            alt={property.title}
            className="w-full h-80 object-cover rounded-xl"
          />

          <div className="mt-4 flex flex-col md:flex-row md:justify-between md:items-center gap-3">
            <div>
              <h1 className="text-3xl font-bold text-gray-900">
                {property.title}
              </h1>

              <p className="text-gray-500 mt-1">{property.location}</p>
            </div>

            <p className="text-2xl text-green-600 font-semibold">
              {property.price}
            </p>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mt-6">
            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Bedrooms</p>
              <p className="font-bold">{property.bedrooms}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Bathrooms</p>
              <p className="font-bold">{property.bathrooms}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Area</p>
              <p className="font-bold">{property.area}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Type</p>
              <p className="font-bold">{property.type}</p>
            </div>
          </div>

          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mt-4">
            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Living Room</p>
              <p className="font-bold">{property.livingRoom}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Balcony</p>
              <p className="font-bold">{property.balcony}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Garden</p>
              <p className="font-bold">{property.gardenArea}</p>
            </div>

            <div className="bg-white shadow rounded-lg p-4">
              <p className="text-gray-500 text-sm">Terrace</p>
              <p className="font-bold">{property.terraceArea}</p>
            </div>
          </div>

          <div className="mt-8 bg-white shadow rounded-xl p-6">
            <h2 className="text-2xl font-semibold">Description</h2>

            <p className="text-gray-700 mt-2 leading-relaxed">
              {property.description}
            </p>
          </div>
        </section>

        <aside className="lg:col-span-1">
          <PropertyActionBox property={property} />
        </aside>
      </div>
    </main>
  );
}