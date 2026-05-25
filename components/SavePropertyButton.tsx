"use client";

import { useEffect, useState } from "react";

type Props = {
  propertyId: number;
};

export default function SavePropertyButton({ propertyId }: Props) {
  const [isSaved, setIsSaved] = useState(false);

  useEffect(() => {
    const check = () => {
      const saved = JSON.parse(localStorage.getItem("favorites") || "[]");
      setIsSaved(saved.includes(propertyId));
    };

    check();

    window.addEventListener("favoritesUpdated", check);
    return () => window.removeEventListener("favoritesUpdated", check);
  }, [propertyId]);

  const toggleSave = () => {
    const saved = JSON.parse(localStorage.getItem("favorites") || "[]");

    let updated;

    if (saved.includes(propertyId)) {
      updated = saved.filter((id: number) => id !== propertyId);
      setIsSaved(false);
    } else {
      updated = [...saved, propertyId];
      setIsSaved(true);
    }

    localStorage.setItem("favorites", JSON.stringify(updated));

    window.dispatchEvent(new Event("favoritesUpdated"));
  };

  return (
    <button
      onClick={toggleSave}
      className="mt-3 w-full rounded-lg border px-4 py-2 hover:bg-gray-100"
    >
      {isSaved ? "Saved ❤️" : "Save Property"}
    </button>
  );
}