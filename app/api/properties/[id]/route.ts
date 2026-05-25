import { NextResponse } from "next/server";
import { properties } from "@/data/properties";

type RouteProps = {
  params: Promise<{
    id: string;
  }>;
};

export async function GET(
  request: Request,
  { params }: RouteProps
) {
  const { id } = await params;

  const property = properties.find((p) => p.id === Number(id));

  if (!property) {
    return NextResponse.json(
      { error: "Property not found" },
      { status: 404 }
    );
  }

  return NextResponse.json(property);
}