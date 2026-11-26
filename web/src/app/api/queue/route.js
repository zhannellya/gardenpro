import { NextResponse } from "next/server";
import { createTicket, findOrCreateCustomer } from "@/lib/queue";
import { isEmail, isIin, isPhone } from "@/lib/validation";

export async function POST(req) {
  const body = await req.json();
  if (!body.fullName?.trim() || !isIin(body.iin) || !isPhone(body.phone) || !isEmail(body.email) || !body.service || !body.productInfo?.trim()) {
    return NextResponse.json({ ok: false, error: "Барлық міндетті өрістерді толтырыңыз." });
  }
  const serviceId = Number(body.service);
  const customerId = await findOrCreateCustomer({
    fullName: body.fullName.trim(),
    iin: body.iin.trim(),
    phone: body.phone.trim(),
    email: body.email.trim(),
  });
  const ticket = await createTicket({
    customerId,
    serviceId,
    productInfo: body.productInfo.trim(),
    comment: body.comment || "",
  });
  return NextResponse.json({ ok: true, ticket });
}
