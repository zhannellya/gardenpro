import crypto from "node:crypto";
import { cookies } from "next/headers";
import { sql } from "./db";

const COOKIE = "gp_session";

export function hashPassword(password) {
  const salt = crypto.randomBytes(16);
  const hash = crypto.pbkdf2Sync(password, salt, 10000, 32, "sha256");
  return `${salt.toString("base64")}:${hash.toString("base64")}`;
}

export function verifyPassword(password, stored) {
  if (!password || !stored || !stored.includes(":")) return false;
  const [saltB64, hashB64] = stored.split(":");
  const salt = Buffer.from(saltB64, "base64");
  const expected = Buffer.from(hashB64, "base64");
  const actual = crypto.pbkdf2Sync(password, salt, 10000, 32, "sha256");
  if (expected.length !== actual.length) return false;
  return crypto.timingSafeEqual(expected, actual);
}

export async function createSession(operatorId) {
  const token = crypto.randomBytes(32).toString("hex");
  await sql(
    "INSERT INTO sessions (token, operator_id, expires_at) VALUES ($1, $2, NOW() + INTERVAL '12 hours')",
    [token, operatorId],
  );
  cookies().set(COOKIE, token, {
    httpOnly: true,
    sameSite: "lax",
    path: "/",
    maxAge: 60 * 60 * 12,
  });
}

export async function destroySession() {
  const token = cookies().get(COOKIE)?.value;
  if (token) {
    await sql("DELETE FROM sessions WHERE token = $1", [token]);
  }
  cookies().set(COOKIE, "", { httpOnly: true, path: "/", maxAge: 0 });
}

export async function getUser() {
  const token = cookies().get(COOKIE)?.value;
  if (!token) return null;
  const rows = await sql(
    `SELECT o.operator_id, o.full_name, o.login, o.role, o.service_id, o.window_id
     FROM sessions s
     JOIN operators o ON o.operator_id = s.operator_id
     WHERE s.token = $1 AND s.expires_at > NOW() AND o.is_active = TRUE`,
    [token],
  );
  return rows[0] || null;
}

export function getCart() {
  try {
    const raw = cookies().get("gp_cart")?.value;
    return raw ? JSON.parse(raw) : [];
  } catch {
    return [];
  }
}

export function saveCart(items) {
  cookies().set("gp_cart", JSON.stringify(items), {
    path: "/",
    sameSite: "lax",
    maxAge: 60 * 60 * 24 * 14,
  });
}

export function cartCount(items) {
  return items.reduce((sum, item) => sum + item.quantity, 0);
}
