"use client";

import { useState } from "react";
import { isEmail, maskPhone } from "@/lib/validation";

export default function ContactPage() {
  const [form, setForm] = useState({ name: "", email: "", phone: "", subject: "", body: "" });
  const [ok, setOk] = useState(false);
  const [error, setError] = useState("");

  async function submit(e) {
    e.preventDefault();
    if (form.name.trim().length < 3) return setError("Аты-жөнін енгізіңіз.");
    if (!isEmail(form.email)) return setError("Email пішімі дұрыс емес.");
    if (!form.body.trim()) return setError("Хабарлама жазыңыз.");
    const res = await fetch("/api/contact", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(form),
    });
    const data = await res.json();
    if (!data.ok) return setError(data.error || "Қате");
    setOk(true);
    setError("");
    setForm({ name: "", email: "", phone: "", subject: "", body: "" });
  }

  return (
    <>
      <div className="page-hero">
        <div className="container">
          <h1>Байланыс</h1>
          <p>Сұрағыңыз болса, хабарлама қалдырыңыз.</p>
        </div>
      </div>
      <section className="section">
        <div className="container grid-2">
          <form className="form-card" onSubmit={submit}>
            {ok ? <div className="success-box">Хабарламаңыз жіберілді. Рақмет!</div> : null}
            {error ? <div className="error-box">{error}</div> : null}
            <div className="form-grid">
              <div>
                <label>Аты-жөні</label>
                <input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} />
              </div>
              <div>
                <label>Email</label>
                <input value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} />
              </div>
              <div>
                <label>Телефон</label>
                <input value={form.phone} onChange={(e) => setForm({ ...form, phone: maskPhone(e.target.value) })} />
              </div>
              <div>
                <label>Тақырып</label>
                <input value={form.subject} onChange={(e) => setForm({ ...form, subject: e.target.value })} />
              </div>
              <div className="full">
                <label>Хабарлама</label>
                <textarea value={form.body} onChange={(e) => setForm({ ...form, body: e.target.value })} />
              </div>
            </div>
            <button className="btn btn-primary" style={{ marginTop: 14 }} type="submit">Жіберу</button>
          </form>
          <aside className="panel">
            <h3>GardenPro дүкені</h3>
            <p>Алматы, Абай даңғылы 150</p>
            <p>Телефон: +7 727 123 45 67</p>
            <p>Email: info@gardenpro.kz</p>
            <p>Жұмыс уақыты: дүйсенбі–сенбі, 09:00–19:00</p>
          </aside>
        </div>
      </section>
    </>
  );
}
