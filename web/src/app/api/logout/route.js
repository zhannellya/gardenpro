import { NextResponse } from "next/server";
import { destroySession } from "@/lib/auth";

export async function POST(req) {
  await destroySession();
  const host = req.headers.get("host") || "127.0.0.1:3000";
  const proto = req.headers.get("x-forwarded-proto") || "http";
  return NextResponse.redirect(`${proto}://${host}/`, 303);
}
