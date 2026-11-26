"use client";

import { useState } from "react";
import { isEmail, isIin, isPhone, maskPhone } from "@/lib/validation";
import Link from "next/link";

export default function QueueForm() {
  const [form, setForm] = useState({
    fullName: "",
    iin: "",
    phone: "",
    email: "",
    service: "",
    productInfo: "",
    comment: "",
  });
  const [ticket, setTicket] = useState(null);
  const [error, setError] = useState("");

  function set(name, value) {
    setForm((f) => ({ ...f, [name]: value }));
  }

  async function submit(e) {
    e.preventDefault();
    if (form.fullName.trim().length < 3) return setError("Аты-жөнін енгізіңіз.");
    if (!isIin(form.iin)) return setError("ЖСН дәл 12 цифрдан тұруы керек.");
    if (!isPhone(form.phone)) return setError("Пішімі: +7 701 123 45 67");
    if (!isEmail(form.email)) return setError("Email пішімі дұрыс емес.");
    if (!form.service) return setError("Қызметті таңдаңыз.");
    if (!form.productInfo.trim()) return setError("Тауар/тапсырыс туралы жазыңыз.");
    setError("");
    const res = await fetch("/api/queue", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(form),
    });
    const data = await res.json();
    if (!data.ok) return setError(data.error || "Қате");
    setTicket(data.ticket);
  }

  return (
    <div className="grid-2">
      <form className="form-card" onSubmit={submit}>
        {error ? <div className="error-box">{error}</div> : null}
        <div className="form-grid">
          <div className="full">
            <label>Аты-жөні</label>
            <input value={form.fullName} onChange={(e) => set("fullName", e.target.value)} />
          </div>
          <div>
            <label>ЖСН (12 цифр)</label>
            <input maxLength={12} value={form.iin} onChange={(e) => set("iin", e.target.value.replace(/\D/g, "").slice(0, 12))} />
          </div>
          <div>
            <label>Телефон</label>
            <input type="text" value={form.phone} placeholder="+7 701 123 45 67" onFocus={() => { if (!form.phone) set("phone", "+7 "); }} onChange={(e) => set("phone", maskPhone(e.target.value))} />
          </div>
          <div>
            <label>Email</label>
            <input value={form.email} onChange={(e) => set("email", e.target.value)} />
          </div>
          <div className="full">
            <label>Қызмет түрі</label>
            <select value={form.service} onChange={(e) => set("service", e.target.value)}>
              <option value="">Таңдаңыз</option>
              <option value="1">Гүлдер мен көшеттер бойынша кеңес (A)</option>
              <option value="1">Бақша құралдарын таңдау (A)</option>
              <option value="2">Тапсырысты алып кету (B)</option>
              <option value="3">Өнімді қайтару (C)</option>
              <option value="4">Жеткізу мәселелері (D)</option>
            </select>
          </div>
          <div className="full">
            <label>Тауар немесе тапсырыс туралы ақпарат</label>
            <input value={form.productInfo} onChange={(e) => set("productInfo", e.target.value)} />
          </div>
          <div className="full">
            <label>Пікір</label>
            <textarea value={form.comment} onChange={(e) => set("comment", e.target.value)} />
          </div>
        </div>
        <button className="btn btn-primary" style={{ marginTop: 16 }} type="submit">Кезек нөмірін алу</button>
      </form>
      <aside>
        {ticket ? (
          <div className="summary-box">
            <div className="kicker" style={{ color: "#c4a35a" }}>Сіздің нөміріңіз</div>
            <div className="ticket-xl" style={{ fontSize: "4.2rem" }}>{ticket.ticket_number}</div>
            <dl>
              <dt>Клиент</dt><dd>{ticket.full_name}</dd>
              <dt>Қызмет</dt><dd>{ticket.service_name}</dd>
              <dt>Тіркелген уақыты</dt><dd>{new Date(ticket.created_at).toLocaleString("kk-KZ")}</dd>
              <dt>Қазіргі мәртебесі</dt><dd>{ticket.status}</dd>
            </dl>
            <Link className="btn btn-ghost" href="/queue-board">Таблоны ашу</Link>
          </div>
        ) : (
          <div className="panel">
            <h3>Қызмет кодтары</h3>
            <p>A — Кеңес беру<br />B — Тапсырысты алу<br />C — Өнімді қайтару<br />D — Жеткізу мәселесі</p>
          </div>
        )}
      </aside>
    </div>
  );
}
