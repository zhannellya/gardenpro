import { NextResponse } from "next/server";
import { getCart, saveCart } from "@/lib/auth";

export async function POST(req) {
  const item = await req.json();
  const cart = getCart();
  const existing = cart.find((x) => x.productId === item.productId);
  if (existing) existing.quantity += item.quantity || 1;
  else cart.push({ ...item, quantity: item.quantity || 1 });
  saveCart(cart);
  return NextResponse.json({ ok: true, count: cart.reduce((s, i) => s + i.quantity, 0) });
}
