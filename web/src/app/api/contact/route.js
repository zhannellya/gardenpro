import { NextResponse } from "next/server";
import { sql } from "@/lib/db";
import { isEmail } from "@/lib/validation";

export async function POST(req) {
  const body = await req.json();
  if (!body.name?.trim() || !isEmail(body.email) || !body.body?.trim()) {
    return NextResponse.json({ ok: false, error: "Міндетті өрістерді толтырыңыз." });
  }
  await sql(
    `INSERT INTO contact_messages (full_name, email, phone, subject, body)
     VALUES ($1,$2,$3,$4,$5)`,
    [body.name.trim(), body.email.trim(), body.phone || "", body.subject || "", body.body.trim()],
  );
  return NextResponse.json({ ok: true });
}
