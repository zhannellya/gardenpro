import { NextResponse } from "next/server";
import { createSession, verifyPassword } from "@/lib/auth";
import { sql } from "@/lib/db";

export async function POST(req) {
  const { login, password } = await req.json();
  if (!login || !password) {
    return NextResponse.json({ ok: false, error: "Логин мен құпиясөзді енгізіңіз." });
  }
  const rows = await sql(
    "SELECT operator_id, password_hash, role FROM operators WHERE login = $1 AND is_active = TRUE",
    [login.trim()],
  );
  if (!rows[0] || !verifyPassword(password, rows[0].password_hash)) {
    return NextResponse.json({ ok: false, error: "Логин немесе құпиясөз қате." });
  }
  await createSession(rows[0].operator_id);
  return NextResponse.json({ ok: true, role: rows[0].role });
}
