"use client";

import { useEffect, useState } from "react";

export default function OperatorPage() {
  const [data, setData] = useState(null);
  const [message, setMessage] = useState("");

  async function load() {
    const res = await fetch("/api/operator", { cache: "no-store" });
    if (res.status === 401) {
      window.location.href = "/login";
      return;
    }
    setData(await res.json());
  }

  useEffect(() => {
    load();
  }, []);

  async function action(type, ticketId) {
    const res = await fetch("/api/operator", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ type, ticketId }),
    });
    const json = await res.json();
    setMessage(json.message || "");
    load();
  }

  if (!data) return <div className="section container">Жүктелуде…</div>;

  return (
    <>
      <div className="page-hero">
        <div className="container">
          <div className="kicker">Оператор</div>
          <h1>Оператор панелі</h1>
          <p>
            {data.user?.full_name} · Қызмет: {data.serviceName} · Терезе {data.windowNumber}
          </p>
        </div>
      </div>
      <section className="section">
        <div className="container">
          <div className="card-actions" style={{ marginBottom: 16 }}>
            <button className="btn btn-primary" onClick={() => action("next")}>Келесіні шақыру</button>
            <button className="btn btn-outline" onClick={load}>Жаңарту</button>
          </div>
          {message ? <div className="success-box">{message}</div> : null}
          <div className="table-wrap panel">
            <table className="asp-grid">
              <thead>
                <tr>
                  <th>Нөмір</th>
                  <th>Клиент</th>
                  <th>Қызмет</th>
                  <th>Уақыты</th>
                  <th>Мәртебесі</th>
                  <th>Ақпарат</th>
                  <th>Әрекет</th>
                </tr>
              </thead>
              <tbody>
                {(data.rows || []).length === 0 ? (
                  <tr><td colSpan={7}>Бүгінгі күні осы қызмет бойынша кезек жоқ.</td></tr>
                ) : (
                  data.rows.map((r) => (
                    <tr key={r.ticket_id}>
                      <td>{r.ticket_number}</td>
                      <td>{r.full_name}</td>
                      <td>{r.service_name}</td>
                      <td>{new Date(r.created_at).toLocaleTimeString("kk-KZ", { hour: "2-digit", minute: "2-digit" })}</td>
                      <td>{r.status}</td>
                      <td>{r.product_info}</td>
                      <td>
                        <button className="btn btn-small btn-outline" onClick={() => action("start", r.ticket_id)}>Бастау</button>
                        <button className="btn btn-small btn-primary" onClick={() => action("complete", r.ticket_id)}>Аяқтау</button>
                        <button className="btn btn-small btn-outline" onClick={() => action("absent", r.ticket_id)}>Келмеді</button>
                        <button className="btn btn-small btn-danger" onClick={() => { if (confirm("Кезекті болдырмауға сенімдісіз бе?")) action("cancel", r.ticket_id); }}>Болдырмау</button>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </section>
    </>
  );
}
