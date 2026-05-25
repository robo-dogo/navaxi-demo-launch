"use client";

import { usePathname } from "next/navigation";

export default function Footer() {
  const pathname = usePathname();

  if (pathname?.startsWith("/list-property")) {
    return null;
  }

  return (
    <footer className="bg-gray-900 text-white mt-12">
      <div className="max-w-6xl mx-auto px-6 py-8">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div>
            <h2 className="text-xl font-bold">Navaxi</h2>

            <p className="text-gray-300 mt-2">
              Website under construction
            </p>
          </div>

          <div>
            <h3 className="font-semibold">Contact</h3>

            <p className="text-gray-300 mt-2">
              Contact details: Not available at the moment
            </p>
          </div>

          <div>
            <h3 className="font-semibold">Locations</h3>

            <p className="text-gray-300 mt-2">
              Locations: Jamshedpur, Goa, Kolkata, Dubai & Kuwait
            </p>
          </div>
        </div>

        <p className="text-gray-400 text-sm mt-8">
          © 2026 Navaxi. All rights reserved.
        </p>
      </div>
    </footer>
  );
}