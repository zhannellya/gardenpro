import { NextResponse } from "next/server";
import { findOrCreateCustomer } from "@/lib/queue";
import { formatTenge, isEmail, isOrderDate, isPhone, isPositiveInt } from "@/lib/validation";
import { sql } from "@/lib/db";

export async function POST(req) {
  const body = await req.json();
  const qty = isPositiveInt(body.quantity, 1, 20);
  if (!body.fullName?.trim() || !isEmail(body.email) || !isPhone(body.phone) || !body.category || !qty || !body.delivery || !isOrderDate(body.date)) {
    return NextResponse.json({ ok: false, error: "Міндетті өрістерді дұрыс толтырыңыз." });
  }
  let total = qty * 10000;
  if (body.gift) total += 1000;
  if (body.express) total += 2500;
  if (body.sms) total += 200;
  const extras = [];
  if (body.gift) extras.push("Сыйлық қаптамасы");
  if (body.express) extras.push("Жедел жеткізу");
  if (body.sms) extras.push("SMS-хабарлама");
  const summary = {
    name: body.fullName.trim(),
    category: body.category,
    quantity: qty,
    delivery: body.delivery,
    date: body.date,
    extras: extras.length ? extras.join(", ") : "Жоқ",
    total: formatTenge(total),
  };
  if (body.save) {
    const customerId = await findOrCreateCustomer({
      fullName: body.fullName.trim(),
      phone: body.phone.trim(),
      email: body.email.trim(),
    });
    await sql(
      `INSERT INTO orders (customer_id, product_category, quantity, delivery_method, gift_wrapping, express_delivery, sms_notification, order_date, total_price, status)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,'Жаңа')`,
      [customerId, body.category, qty, body.delivery, !!body.gift, !!body.express, !!body.sms, body.date, total],
    );
  }
  return NextResponse.json({ ok: true, summary });
}
