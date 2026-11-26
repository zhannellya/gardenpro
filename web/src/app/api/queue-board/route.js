import { NextResponse } from "next/server";
import { boardData } from "@/lib/queue";

export async function GET() {
  return NextResponse.json(await boardData());
}
