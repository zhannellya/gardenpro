"use client";

import { useEffect, useState } from "react";

const menus = [
  ["dash", "Статистика"],
  ["products", "Тауарлар"],
  ["categories", "Санаттар"],
  ["services", "Қызметтер"],
  ["operators", "Операторлар"],
  ["windows", "Терезелер"],
  ["orders", "Тапсырыстар"],
  ["queue", "Кезек"],
];

export default function AdminPage() {
  const [tab, setTab] = useState("dash");
  const [data, setData] = useState(null);
  const [msg, setMsg] = useState("");
  const [product, setProduct] = useState({ name: "", category: "", price: "", stock: "", description: "", image_url: "/images/products/tulip.jpg", status: "Белсенді", product_id: "" });

  async function load() {
    const res = await fetch("/api/admin", { cache: "no-store" });
    if (res.status === 401) {
      window.location.href = "/login";
      return;
    }
    setData(await res.json());
  }

  useEffect(() => { load(); }, []);

  async function post(payload) {
    const res = await fetch("/api/admin", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });
    const json = await res.json();
    setMsg(json.message || json.error || "");
    await load();
  }

  if (!data) return <div className="section container">Жүктелуде…</div>;
  const s = data.stats || {};

  return (
    <>
      <div className="page-hero">
        <div className="container">
          <div className="kicker">Әкімші</div>
          <h1>Әкімші панелі</h1>
        </div>
      </div>
      <section className="section">
        <div className="container admin-layout">
          <aside className="panel side-nav">
            {menus.map(([id, label]) => (
              <button key={id} className={tab === id ? "active" : ""} type="button" onClick={() => setTab(id)}>{label}</button>
            ))}
          </aside>
          <div>
            {msg ? <div className="success-box">{msg}</div> : null}
            {tab === "dash" && (
              <>
                <div className="dash-grid">
                  <div className="stat-card">Тапсырыстар<b>{s.orders}</b></div>
                  <div className="stat-card">Тауарлар<b>{s.products}</b></div>
                  <div className="stat-card">Күтіп тұрғандар<b>{s.waiting}</b></div>
                  <div className="stat-card">Аяқталған тапсырыстар<b>{s.completed}</b></div>
                </div>
                <h3>Бүгінгі статистика</h3>
                <div className="dash-grid">
                  <div className="stat-card">Бүгінгі тапсырыс<b>{s.todayOrders}</b></div>
                  <div className="stat-card">Бүгінгі кіріс<b>{Number(s.todayRevenue || 0).toLocaleString("kk-KZ")} ₸</b></div>
                  <div className="stat-card">Бүгінгі кезек<b>{s.todayQueue}</b></div>
                  <div className="stat-card">Аяқталған кезек<b>{s.todayDone}</b></div>
                </div>
              </>
            )}
            {tab === "products" && (
              <>
                <h2>Тауарларды басқару</h2>
                <div className="form-grid panel">
                  <div><label>Атауы</label><input value={product.name} onChange={(e) => setProduct({ ...product, name: e.target.value })} /></div>
                  <div>
                    <label>Санат</label>
                    <select value={product.category} onChange={(e) => setProduct({ ...product, category: e.target.value })}>
                      <option value="">Таңдаңыз</option>
                      {(data.categories || []).map((c) => <option key={c.category_id}>{c.name}</option>)}
                    </select>
                  </div>
                  <div><label>Бағасы</label><input value={product.price} onChange={(e) => setProduct({ ...product, price: e.target.value })} /></div>
                  <div><label>Қор</label><input value={product.stock} onChange={(e) => setProduct({ ...product, stock: e.target.value })} /></div>
                  <div className="full"><label>Сипаттамасы</label><textarea value={product.description} onChange={(e) => setProduct({ ...product, description: e.target.value })} /></div>
                  <div className="full">
                    <button className="btn btn-primary" type="button" onClick={() => post({ action: "saveProduct", product })}>Тауарды сақтау</button>
                  </div>
                </div>
                <table className="asp-grid">
                  <thead><tr><th>ID</th><th>Атауы</th><th>Санаты</th><th>Бағасы</th><th>Қоры</th><th></th></tr></thead>
                  <tbody>
                    {(data.products || []).map((p) => (
                      <tr key={p.product_id}>
                        <td>{p.product_id}</td><td>{p.name}</td><td>{p.category}</td><td>{Number(p.price).toLocaleString("kk-KZ")}</td><td>{p.stock}</td>
                        <td>
                          <button type="button" onClick={() => setProduct(p)}>Өңдеу</button>
                          {" | "}
                          <button type="button" onClick={() => { if (confirm("Тауарды жоюға сенімдісіз бе?")) post({ action: "deleteProduct", id: p.product_id }); }}>Жою</button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </>
            )}
            {tab === "categories" && (
              <AdminSimple title="Санаттар" rows={data.categories} cols={[["category_id","ID"],["name","Атауы"],["description","Сипаттамасы"]]} addFields={[["name","Атауы"],["description","Сипаттамасы"]]} actionAdd="addCategory" actionDel="deleteCategory" idKey="category_id" onPost={post} />
            )}
            {tab === "services" && (
              <AdminSimple title="Қызметтер" rows={data.services} cols={[["service_id","ID"],["service_code","Код"],["service_name","Атауы"]]} addFields={[["code","Код"],["name","Атауы"]]} actionAdd="addService" idKey="service_id" onPost={post} />
            )}
            {tab === "operators" && (
              <AdminSimple title="Операторлар" rows={data.operators} cols={[["operator_id","ID"],["full_name","Аты-жөні"],["login","Логин"],["role","Рөл"]]} addFields={[["fullName","Аты-жөні"],["login","Логин"],["password","Құпиясөз"]]} actionAdd="addOperator" actionDel="deleteOperator" idKey="operator_id" onPost={post} extra={{ role: "Operator" }} />
            )}
            {tab === "windows" && (
              <AdminSimple title="Терезелер" rows={data.windows} cols={[["window_id","ID"],["window_number","Нөмір"],["service_name","Қызмет"]]} addFields={[["number","Терезе нөмірі"],["serviceId","Қызмет ID"]]} actionAdd="addWindow" idKey="window_id" onPost={post} />
            )}
            {tab === "orders" && (
              <>
                <h2>Тапсырыстар</h2>
                <table className="asp-grid">
                  <thead><tr><th>ID</th><th>Клиент</th><th>Санат</th><th>Саны</th><th>Жеткізу</th><th>Құны</th><th>Мәртебесі</th></tr></thead>
                  <tbody>
                    {(data.orders || []).map((o) => (
                      <tr key={o.order_id}>
                        <td>{o.order_id}</td><td>{o.full_name}</td><td>{o.product_category}</td><td>{o.quantity}</td><td>{o.delivery_method}</td><td>{Number(o.total_price).toLocaleString("kk-KZ")} ₸</td><td>{o.status}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </>
            )}
            {tab === "queue" && (
              <>
                <h2>Кезек жазбалары</h2>
                <table className="asp-grid">
                  <thead><tr><th>Нөмір</th><th>Клиент</th><th>Қызмет</th><th>Мәртебесі</th></tr></thead>
                  <tbody>
                    {(data.queue || []).map((q) => (
                      <tr key={q.ticket_number + q.full_name}>
                        <td>{q.ticket_number}</td><td>{q.full_name}</td><td>{q.service_name}</td><td>{q.status}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </>
            )}
          </div>
        </div>
      </section>
    </>
  );
}

function AdminSimple({ title, rows, cols, addFields, actionAdd, actionDel, idKey, onPost, extra = {} }) {
  const [form, setForm] = useState({});
  return (
    <>
      <h2>{title}</h2>
      <div className="form-grid panel">
        {addFields.map(([key, label]) => (
          <div key={key}>
            <label>{label}</label>
            <input value={form[key] || ""} onChange={(e) => setForm({ ...form, [key]: e.target.value })} />
          </div>
        ))}
        <div className="full">
          <button className="btn btn-primary" type="button" onClick={() => onPost({ action: actionAdd, ...form, ...extra })}>Қосу</button>
        </div>
      </div>
      <table className="asp-grid">
        <thead><tr>{cols.map(([_, h]) => <th key={h}>{h}</th>)}{actionDel ? <th></th> : null}</tr></thead>
        <tbody>
          {(rows || []).map((r) => (
            <tr key={r[idKey]}>
              {cols.map(([k]) => <td key={k}>{String(r[k] ?? "")}</td>)}
              {actionDel ? <td><button type="button" onClick={() => onPost({ action: actionDel, id: r[idKey] })}>Жою</button></td> : null}
            </tr>
          ))}
        </tbody>
      </table>
    </>
  );
}
