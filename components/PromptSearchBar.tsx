"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

const PROMPT_SEARCH_EVENT = "stayfinder-prompt-search";

function isListingIntent(prompt: string) {
  const text = prompt.toLowerCase();

  return (
    text.includes("list my") ||
    text.includes("add my") ||
    text.includes("post my") ||
    text.includes("sell my") ||
    text.includes("rent out") ||
    text.includes("create listing") ||
    text.includes("make a listing")
  );
}

export default function PromptSearchBar() {
  const router = useRouter();
  const [prompt, setPrompt] = useState("");

  function handleSearch() {
    const cleanPrompt = prompt.trim();

    if (!cleanPrompt) {
      return;
    }

    if (isListingIntent(cleanPrompt)) {
      router.push(`/demo-listing?prompt=${encodeURIComponent(cleanPrompt)}`);
      return;
    }

    window.dispatchEvent(
      new CustomEvent(PROMPT_SEARCH_EVENT, {
        detail: {
          query: cleanPrompt,
        },
      })
    );

    window.history.pushState(
      null,
      "",
      `/?q=${encodeURIComponent(cleanPrompt)}#properties`
    );

    document.getElementById("properties")?.scrollIntoView({
      behavior: "smooth",
      block: "start",
    });
  }

  function useExample(example: string) {
    setPrompt(example);

    window.dispatchEvent(
      new CustomEvent(PROMPT_SEARCH_EVENT, {
        detail: {
          query: example,
        },
      })
    );

    window.history.pushState(null, "", `/?q=${encodeURIComponent(example)}#properties`);

    document.getElementById("properties")?.scrollIntoView({
      behavior: "smooth",
      block: "start",
    });
  }

  return (
    <section className="bg-blue-50 border border-blue-100 rounded-2xl p-5 md:p-6 mb-8">
      <div className="max-w-4xl">
        <p className="text-blue-700 font-semibold">
          Not sure what to search for?
        </p>

        <h2 className="text-2xl md:text-3xl font-bold text-gray-900 mt-1">
          Just tell us what youâ€™re looking for.
        </h2>

        <p className="text-gray-600 mt-2">
          Type naturally. Example: 2BHK in Panaji, villa in Goa, studio for
          students, PG for ladies with wifi.
        </p>
      </div>

      <div className="mt-5 flex flex-col md:flex-row gap-3">
        <input
          type="text"
          value={prompt}
          onChange={(event) => setPrompt(event.target.value)}
          onKeyDown={(event) => {
            if (event.key === "Enter") {
              handleSearch();
            }
          }}
          placeholder="Search: 2BHK in Sakchi, rent under 20000, land in Mango..."
          className="flex-1 border border-gray-300 rounded-xl px-4 py-3 outline-none focus:ring-2 focus:ring-blue-500 bg-white"
        />

        <button
          onClick={handleSearch}
          className="bg-blue-600 text-white font-semibold px-6 py-3 rounded-xl hover:bg-blue-700 transition"
        >
          Find Matches
        </button>
      </div>

      <div className="flex flex-wrap gap-2 mt-4">
        {[
          "2BHK in Panaji",
          "Villa in Goa",
          "Studio for students",
          "B&B near beach",
          "I want to list my flat in Mapusa",
        ].map((example) => (
          <button
            key={example}
            onClick={() => useExample(example)}
            className="text-sm bg-white border border-blue-200 text-blue-700 px-3 py-1.5 rounded-full hover:bg-blue-100 transition"
          >
            {example}
          </button>
        ))}
      </div>

      <p className="text-xs text-gray-500 mt-4">
        Basic prompt search works now. AI-powered understanding will be added
        later through API.
      </p>
    </section>
  );
}
