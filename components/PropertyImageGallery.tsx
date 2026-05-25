"use client";

import { useState } from "react";

type PropertyImageGalleryProps = {
  title: string;
  images: string[];
};

export default function PropertyImageGallery({
  title,
  images,
}: PropertyImageGalleryProps) {
  const [selectedImage, setSelectedImage] = useState(images[0]);

  return (
    <>
      <div className="overflow-hidden rounded-xl">
        <img
          src={selectedImage}
          alt={title}
          className="h-96 w-full object-cover"
        />
      </div>

      <div className="mt-3 flex gap-3">
        {images.map((img, index) => (
          <img
            key={index}
            src={img}
            alt={`${title} image ${index + 1}`}
            onClick={() => setSelectedImage(img)}
            className={`h-20 w-28 cursor-pointer rounded-lg border object-cover ${
              selectedImage === img ? "border-blue-600" : ""
            }`}
          />
        ))}
      </div>
    </>
  );
}