import { sql } from "./db";

export async function findOrCreateCustomer({ fullName, iin = "", phone, email }) {
  const found = await sql(
    `SELECT customer_id FROM customers
     WHERE ($1 <> '' AND iin = $1) OR email = $2 OR phone = $3
     LIMIT 1`,
    [iin || "", email, phone],
  );
  if (found[0]) {
    await sql(
      `UPDATE customers
       SET full_name = $1, phone = $2, email = $3,
           iin = CASE WHEN $4 = '' THEN iin ELSE $4 END
       WHERE customer_id = $5`,
      [fullName, phone, email, iin || "", found[0].customer_id],
    );
    return found[0].customer_id;
  }
  const inserted = await sql(
    `INSERT INTO customers (full_name, iin, phone, email)
     VALUES ($1, NULLIF($2, ''), $3, $4)
     RETURNING customer_id`,
    [fullName, iin || "", phone, email],
  );
  return inserted[0].customer_id;
}

export async function createTicket({ customerId, serviceId, productInfo, comment }) {
  const svc = await sql(
    "SELECT service_code FROM services WHERE service_id = $1 AND is_active = TRUE",
    [serviceId],
  );
  if (!svc[0]) throw new Error("service");
  const maxRows = await sql(
    `SELECT COALESCE(MAX(CAST(substring(ticket_number from '[0-9]+$') AS INT)), 0) + 1 AS next
     FROM queue_tickets
     WHERE service_id = $1 AND created_at::date = CURRENT_DATE`,
    [serviceId],
  );
  const next = Number(maxRows[0].next);
  const ticketNumber = `${svc[0].service_code}-${String(next).padStart(3, "0")}`;
  await sql(
    `INSERT INTO queue_tickets (ticket_number, customer_id, service_id, status, product_info, comment)
     VALUES ($1, $2, $3, 'Күтуде', $4, $5)`,
    [ticketNumber, customerId, serviceId, productInfo || "", comment || ""],
  );
  const ticket = await sql(
    `SELECT qt.ticket_number, qt.status, qt.created_at, c.full_name, s.service_name
     FROM queue_tickets qt
     JOIN customers c ON c.customer_id = qt.customer_id
     JOIN services s ON s.service_id = qt.service_id
     WHERE qt.ticket_number = $1 AND qt.created_at::date = CURRENT_DATE
     ORDER BY qt.ticket_id DESC LIMIT 1`,
    [ticketNumber],
  );
  return ticket[0];
}

export async function boardData() {
  const current = await sql(
    `SELECT qt.ticket_number, sw.window_number, s.service_name
     FROM queue_tickets qt
     LEFT JOIN service_windows sw ON sw.window_id = qt.window_id
     JOIN services s ON s.service_id = qt.service_id
     WHERE qt.created_at::date = CURRENT_DATE
       AND qt.status IN ('Шақырылды', 'Қызмет көрсетілуде')
     ORDER BY CASE qt.status WHEN 'Қызмет көрсетілуде' THEN 0 ELSE 1 END, qt.called_at DESC
     LIMIT 1`,
  );
  const waiting = await sql(
    `SELECT COUNT(*)::int AS n FROM queue_tickets
     WHERE created_at::date = CURRENT_DATE AND status = 'Күтуде'`,
  );
  const next = await sql(
    `SELECT qt.ticket_number, c.full_name, s.service_name
     FROM queue_tickets qt
     JOIN customers c ON c.customer_id = qt.customer_id
     JOIN services s ON s.service_id = qt.service_id
     WHERE qt.created_at::date = CURRENT_DATE AND qt.status = 'Күтуде'
     ORDER BY qt.created_at
     LIMIT 4`,
  );
  return {
    now: current[0] || null,
    waiting: waiting[0]?.n || 0,
    next,
    time: new Date().toISOString(),
  };
}
