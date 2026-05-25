"use client";

import { useEffect, useState } from "react";

export default function ContactSection() {
  const [submitted, setSubmitted] = useState(false);
  const [propertyInterest, setPropertyInterest] = useState("");

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const selectedProperty = params.get("property");

    if (selectedProperty) {
      setPropertyInterest(selectedProperty);
    }
  }, []);

  function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setSubmitted(true);
  }

  return (
    <section id="contact" className="scroll-mt-24 mt-16">
      <div className="bg-white rounded-2xl shadow-lg p-6 md:p-8">
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <div>
            <p className="text-blue-600 font-semibold">Contact StayFinder</p>

            <h2 className="text-3xl font-bold text-gray-900 mt-2">
              Enquire About a Property
            </h2>

            <p className="text-gray-600 mt-3 leading-relaxed">
              Send us your details and the property you are interested in. This
              form is currently frontend-only. Backend saving will be added in a
              later phase.
            </p>

            <div className="mt-6 space-y-3 text-gray-700">
              <p>
                <span className="font-semibold">Email:</span>{" "}
                contact@stayfinder.com
              </p>

              <p>
                <span className="font-semibold">Phone:</span> +91 98765 43210
              </p>

              <p>
                <span className="font-semibold">Service Area:</span> Goa
              </p>
            </div>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-gray-700">
                Full Name
              </label>

              <input
                type="text"
                required
                placeholder="Enter your name"
                className="mt-1 w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700">
                Phone Number
              </label>

              <input
                type="tel"
                required
                placeholder="Enter your phone number"
                className="mt-1 w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700">
                Email
              </label>

              <input
                type="email"
                placeholder="Enter your email"
                className="mt-1 w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700">
                Property Interest
              </label>

              <input
                type="text"
                value={propertyInterest}
                onChange={(event) => setPropertyInterest(event.target.value)}
                placeholder="Example: Modern 2BHK Apartment"
                className="mt-1 w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700">
                Message
              </label>

              <textarea
                rows={4}
                placeholder="Tell us what you are looking for"
                className="mt-1 w-full border border-gray-300 rounded-lg px-4 py-2 outline-none focus:ring-2 focus:ring-blue-500"
              />
            </div>

            <button
              type="submit"
              className="w-full bg-blue-600 text-white font-semibold py-3 rounded-lg hover:bg-blue-700 transition"
            >
              Send Enquiry
            </button>

            {submitted && (
              <p className="text-green-600 font-medium text-center">
                Enquiry submitted in demo mode. Backend saving will be added
                later.
              </p>
            )}
          </form>
        </div>
      </div>
    </section>
  );
}