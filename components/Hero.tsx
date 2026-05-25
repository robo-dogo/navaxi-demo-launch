export default function Hero() {
  return (
    <div className="h-[60vh] bg-gray-200 flex flex-col justify-center items-center">
      <h1 className="text-4xl font-bold mb-4">
        Find Your Perfect Space
      </h1>
      <input
        type="text"
        placeholder="Search location..."
        className="p-3 w-1/2 rounded shadow"
      />
    </div>
  );
}