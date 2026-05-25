import Link from "next/link";
import type { Property } from "@/data/properties";

export default function PropertyCard({ property }: { property: Property }) {
  return (
    <Link href={`/property/${property.id}`}>
      <div className="bg-white rounded-xl shadow-md overflow-hidden cursor-pointer hover:shadow-xl transition">
        <img
          src={property.image}
          alt={property.title}
          className="w-full h-56 object-cover"
        />

        <div className="p-4">
          <div className="flex justify-between items-start gap-3">
            <h2 className="text-xl font-bold text-gray-900">
              {property.title}
            </h2>

            <span className="text-sm bg-green-100 text-green-700 px-2 py-1 rounded">
              {property.status}
            </span>
          </div>

          <p className="text-gray-500 mt-1">{property.location}</p>

          <p className="text-blue-600 font-semibold text-lg mt-3">
            {property.price}
          </p>

          <div className="flex gap-4 text-sm text-gray-600 mt-3 flex-wrap">
            <span>{property.bedrooms} Beds</span>
            <span>{property.bathrooms} Baths</span>
            <span>{property.area}</span>
          </div>
        </div>
      </div>
    </Link>
  );
}