import { NextResponse } from "next/server";
import { getUser } from "@/lib/auth";
import { sql } from "@/lib/db";

async function requireStaff() {
  const user = await getUser();
  if (!user) return null;
  return user;
}

export async function GET() {
  const user = await requireStaff();
  if (!user) return NextResponse.json({ error: "auth" }, { status: 401 });
  const serviceId = user.role === "Admin" ? 1 : user.service_id;
  const rows = await sql(
    `SELECT qt.ticket_id, qt.ticket_number, c.full_name, s.service_name, qt.created_at, qt.status, qt.product_info
     FROM queue_tickets qt
     JOIN customers c ON c.customer_id = qt.customer_id
     JOIN services s ON s.service_id = qt.service_id
     WHERE qt.service_id = $1
       AND qt.created_at::date = CURRENT_DATE
       AND qt.status IN ('Күтуде', 'Шақырылды', 'Қызмет көрсетілуде')
     ORDER BY CASE qt.status WHEN 'Қызмет көрсетілуде' THEN 0 WHEN 'Шақырылды' THEN 1 ELSE 2 END, qt.created_at`,
    [serviceId],
  );
  const svc = await sql("SELECT service_name FROM services WHERE service_id = $1", [serviceId]);
  const win = user.window_id
    ? await sql("SELECT window_number FROM service_windows WHERE window_id = $1", [user.window_id])
    : [];
  return NextResponse.json({
    user,
    rows,
    serviceName: svc[0]?.service_name || "—",
    windowNumber: win[0]?.window_number || "—",
  });
}

export async function POST(req) {
  const user = await requireStaff();
  if (!user) return NextResponse.json({ error: "auth" }, { status: 401 });
  const body = await req.json();
  const serviceId = user.role === "Admin" ? 1 : user.service_id;
  const windowId = user.window_id || null;

  if (body.type === "next") {
    const next = await sql(
      `SELECT ticket_id FROM queue_tickets
       WHERE service_id = $1 AND created_at::date = CURRENT_DATE AND status = 'Күтуде'
       ORDER BY created_at LIMIT 1`,
      [serviceId],
    );
    if (!next[0]) return NextResponse.json({ message: "Күтіп тұрған клиент жоқ." });
    await sql(
      `UPDATE queue_tickets SET status = 'Шақырылды', called_at = COALESCE(called_at, NOW()), window_id = COALESCE($2, window_id)
       WHERE ticket_id = $1`,
      [next[0].ticket_id, windowId],
    );
    return NextResponse.json({ message: "Келесі клиент шақырылды." });
  }

  const map = {
    start: "Қызмет көрсетілуде",
    complete: "Аяқталды",
    absent: "Келмеді",
    cancel: "Болдырылмады",
  };
  const status = map[body.type];
  if (!status || !body.ticketId) return NextResponse.json({ message: "Қате әрекет" });
  await sql(
    `UPDATE queue_tickets
     SET status = $1,
         called_at = CASE WHEN $1 IN ('Шақырылды', 'Қызмет көрсетілуде') AND called_at IS NULL THEN NOW() ELSE called_at END,
         completed_at = CASE WHEN $1 IN ('Аяқталды', 'Келмеді', 'Болдырылмады') THEN NOW() ELSE completed_at END,
         window_id = COALESCE($3, window_id)
     WHERE ticket_id = $2`,
    [status, body.ticketId, windowId],
  );
  return NextResponse.json({ message: "Мәртебесі жаңартылды." });
}
