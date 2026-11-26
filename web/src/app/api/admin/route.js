import { NextResponse } from "next/server";
import { getUser, hashPassword } from "@/lib/auth";
import { sql } from "@/lib/db";

async function requireAdmin() {
  const user = await getUser();
  if (!user || user.role !== "Admin") return null;
  return user;
}

export async function GET() {
  if (!(await requireAdmin())) return NextResponse.json({ error: "auth" }, { status: 401 });
  const one = async (q) => (await sql(q))[0];
  const stats = {
    orders: (await one("SELECT COUNT(*)::int AS n FROM orders")).n,
    products: (await one("SELECT COUNT(*)::int AS n FROM products")).n,
    waiting: (await one("SELECT COUNT(*)::int AS n FROM queue_tickets WHERE status = 'Күтуде' AND created_at::date = CURRENT_DATE")).n,
    completed: (await one("SELECT COUNT(*)::int AS n FROM orders WHERE status = 'Аяқталды'")).n,
    todayOrders: (await one("SELECT COUNT(*)::int AS n FROM orders WHERE created_at::date = CURRENT_DATE")).n,
    todayRevenue: (await one("SELECT COALESCE(SUM(total_price),0) AS n FROM orders WHERE created_at::date = CURRENT_DATE")).n,
    todayQueue: (await one("SELECT COUNT(*)::int AS n FROM queue_tickets WHERE created_at::date = CURRENT_DATE")).n,
    todayDone: (await one("SELECT COUNT(*)::int AS n FROM queue_tickets WHERE created_at::date = CURRENT_DATE AND status = 'Аяқталды'")).n,
  };
  const products = await sql("SELECT product_id, name, category, price, stock, description, image_url, status FROM products ORDER BY product_id");
  const categories = await sql("SELECT category_id, name, description FROM categories ORDER BY name");
  const services = await sql("SELECT service_id, service_code, service_name, is_active FROM services ORDER BY service_code");
  const operators = await sql("SELECT operator_id, full_name, login, role FROM operators ORDER BY operator_id");
  const windows = await sql(
    `SELECT w.window_id, w.window_number, s.service_name, w.is_active
     FROM service_windows w JOIN services s ON s.service_id = w.service_id ORDER BY w.window_number`,
  );
  const orders = await sql(
    `SELECT o.order_id, c.full_name, o.product_category, o.quantity, o.delivery_method, o.order_date, o.total_price, o.status
     FROM orders o JOIN customers c ON c.customer_id = o.customer_id ORDER BY o.order_id DESC`,
  );
  const queue = await sql(
    `SELECT qt.ticket_number, c.full_name, s.service_name, qt.status
     FROM queue_tickets qt
     JOIN customers c ON c.customer_id = qt.customer_id
     JOIN services s ON s.service_id = qt.service_id
     WHERE qt.created_at::date = CURRENT_DATE
     ORDER BY qt.created_at DESC`,
  );
  return NextResponse.json({ stats, products, categories, services, operators, windows, orders, queue });
}

export async function POST(req) {
  if (!(await requireAdmin())) return NextResponse.json({ error: "auth" }, { status: 401 });
  const body = await req.json();
  const a = body.action;
  if (a === "saveProduct") {
    const p = body.product || {};
    if (p.product_id) {
      await sql(
        `UPDATE products SET name=$1, category=$2, price=$3, stock=$4, description=$5, image_url=$6, status=$7 WHERE product_id=$8`,
        [p.name, p.category, p.price, p.stock, p.description, p.image_url, p.status || "Белсенді", p.product_id],
      );
      return NextResponse.json({ message: "Тауар жаңартылды." });
    }
    await sql(
      `INSERT INTO products (name, category, price, stock, description, image_url, status) VALUES ($1,$2,$3,$4,$5,$6,$7)`,
      [p.name, p.category, p.price, p.stock, p.description || "", p.image_url || "", p.status || "Белсенді"],
    );
    return NextResponse.json({ message: "Жаңа тауар қосылды." });
  }
  if (a === "deleteProduct") {
    await sql("DELETE FROM products WHERE product_id = $1", [body.id]);
    return NextResponse.json({ message: "Тауар жойылды." });
  }
  if (a === "addCategory") {
    await sql("INSERT INTO categories (name, description, is_active) VALUES ($1,$2,TRUE)", [body.name, body.description || ""]);
    return NextResponse.json({ message: "Санат қосылды." });
  }
  if (a === "deleteCategory") {
    await sql("DELETE FROM categories WHERE category_id = $1", [body.id]);
    return NextResponse.json({ message: "Санат жойылды." });
  }
  if (a === "addService") {
    await sql("INSERT INTO services (service_code, service_name, is_active) VALUES ($1,$2,TRUE)", [(body.code || "").toUpperCase(), body.name]);
    return NextResponse.json({ message: "Қызмет қосылды." });
  }
  if (a === "addOperator") {
    await sql(
      `INSERT INTO operators (full_name, login, password_hash, role, is_active) VALUES ($1,$2,$3,$4,TRUE)`,
      [body.fullName, body.login, hashPassword(body.password || "Operator123!"), body.role || "Operator"],
    );
    return NextResponse.json({ message: "Оператор қосылды. Құпиясөз хэшпен сақталды." });
  }
  if (a === "deleteOperator") {
    await sql("DELETE FROM operators WHERE operator_id = $1", [body.id]);
    return NextResponse.json({ message: "Оператор жойылды." });
  }
  if (a === "addWindow") {
    await sql("INSERT INTO service_windows (window_number, service_id, is_active) VALUES ($1,$2,TRUE)", [Number(body.number), Number(body.serviceId)]);
    return NextResponse.json({ message: "Терезе қосылды." });
  }
  return NextResponse.json({ error: "Белгісіз әрекет" }, { status: 400 });
}
