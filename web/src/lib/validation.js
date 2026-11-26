export const emailRe = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
export const phoneRe = /^\+7 7\d{2} \d{3} \d{2} \d{2}$/;
export const iinRe = /^\d{12}$/;

export function isEmail(value) {
  return emailRe.test(String(value || "").trim());
}

export function isPhone(value) {
  return phoneRe.test(String(value || "").trim());
}

export function isIin(value) {
  return iinRe.test(String(value || "").trim());
}

export function isPositiveInt(value, min, max) {
  const raw = String(value ?? "").trim();
  if (!raw || raw.includes(".") || raw.includes(",")) return null;
  const n = Number(raw);
  if (!Number.isInteger(n) || n < min || n > max) return null;
  return n;
}

export function isOrderDate(value) {
  if (!value) return false;
  const d = new Date(`${value}T00:00:00`);
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  const max = new Date(today);
  max.setDate(max.getDate() + 30);
  return d >= today && d <= max;
}

export function formatTenge(n) {
  const x = Math.round(Number(n) || 0);
  return `${String(x).replace(/\B(?=(\d{3})+(?!\d))/g, " ")} ₸`;
}

export function maskPhone(raw) {
  const original = String(raw || "");
  let digits = original.replace(/\D/g, "");
  const hadCountry = /^\s*(\+7|8)/.test(original);
  if (digits.startsWith("8") && digits.length >= 11) digits = digits.slice(1);
  else if (hadCountry && digits.startsWith("7")) digits = digits.slice(1);
  else if (digits.length === 11 && digits.startsWith("7")) digits = digits.slice(1);
  digits = digits.slice(0, 10);
  let out = "+7";
  if (digits.length > 0) out += ` ${digits.slice(0, 3)}`;
  if (digits.length > 3) out += ` ${digits.slice(3, 6)}`;
  if (digits.length > 6) out += ` ${digits.slice(6, 8)}`;
  if (digits.length > 8) out += ` ${digits.slice(8, 10)}`;
  return out;
}
