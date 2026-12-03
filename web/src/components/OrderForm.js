"use client";

import { useMemo, useState } from "react";
import { isEmail, isOrderDate, isPhone, isPositiveInt, maskPhone } from "@/lib/validation";

function todayIso() {
  const d = new Date();
  return d.toISOString().slice(0, 10);
}

export default function OrderForm() {
  const [form, setForm] = useState({
    fullName: "",
    email: "",
    phone: "",
    category: "",
    quantity: "1",
    delivery: "",
    gift: false,
    express: false,
    sms: false,
    date: todayIso(),
  });
  const [summary, setSummary] = useState(null);
  const [success, setSuccess] = useState(false);
  const [error, setError] = useState("");

  function set(name, value) {
    setForm((f) => ({ ...f, [name]: value }));
  }

  const borders = useMemo(
    () => ({
      fullName: form.fullName.trim().length >= 3,
      email: isEmail(form.email),
      phone: isPhone(form.phone),
      quantity: isPositiveInt(form.quantity, 1, 20) != null,
      date: isOrderDate(form.date),
    }),
    [form],
  );

  function validate() {
    if (!borders.fullName) return "Аты-жөнін енгізіңіз.";
    if (!borders.email) return "Email пішімі дұрыс емес.";
    if (!borders.phone) return "Қазақстан пішімі: +7 701 123 45 67";
    if (!form.category) return "Санатты таңдаңыз.";
    if (!borders.quantity) return "Саны 1 мен 20 арасындағы бүтін сан болуы керек.";
    if (!form.delivery) return "Жеткізу тәсілін таңдаңыз.";
    if (!borders.date) return "Күн бүгіннен бастап 30 күн ішінде болуы керек.";
    return "";
  }

  function extras() {
    const list = [];
    if (form.gift) list.push("Сыйлық қаптамасы");
    if (form.express) list.push("Жедел жеткізу");
    if (form.sms) list.push("SMS-хабарлама");
    return list;
  }

  async function post(save) {
    setSuccess(false);
    const msg = validate();
    if (msg) {
      setError(msg);
      return;
    }
    setError("");
    const res = await fetch("/api/order", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ ...form, save }),
    });
    const data = await res.json();
    if (!data.ok) {
      setError(data.error || "Қате");
      return;
    }
    setSummary(data.summary);
    if (save) setSuccess(true);
    requestAnimationFrame(() => {
      const el = document.querySelector(".success-box") || document.querySelector(".summary-box");
      el?.scrollIntoView({ behavior: "smooth", block: "start" });
    });
  }

  function clear() {
    setForm({
      fullName: "",
      email: "",
      phone: "",
      category: "",
      quantity: "1",
      delivery: "",
      gift: false,
      express: false,
      sms: false,
      date: todayIso(),
    });
    setSummary(null);
    setSuccess(false);
    setError("");
  }

  return (
    <div className="grid-2">
      <div className="form-card">
        {success ? <div className="success-box">Тапсырысыңыз сәтті қабылданды!</div> : null}
        {error ? <div className="error-box">{error}</div> : null}
        <div className="form-grid">
          <div className="full">
            <label>Клиенттің аты-жөні</label>
            <input className={form.fullName ? (borders.fullName ? "is-valid" : "is-invalid") : ""} value={form.fullName} onChange={(e) => set("fullName", e.target.value)} />
          </div>
          <div>
            <label>Email</label>
            <input className={form.email ? (borders.email ? "is-valid" : "is-invalid") : ""} value={form.email} onChange={(e) => set("email", e.target.value)} />
          </div>
          <div>
            <label>Телефон нөмірі</label>
            <input
              className={form.phone ? (borders.phone ? "is-valid" : "is-invalid") : ""}
              value={form.phone}
              placeholder="+7 701 123 45 67"
              type="text"
              onFocus={() => { if (!form.phone) set("phone", "+7 "); }}
              onChange={(e) => set("phone", maskPhone(e.target.value))}
            />
          </div>
          <div>
            <label>Тауар санаты</label>
            <select value={form.category} onChange={(e) => set("category", e.target.value)}>
              <option value="">Таңдаңыз</option>
              <option>Гүлдер</option>
              <option>Көшеттер</option>
              <option>Бақша құралдары</option>
              <option>Топырақ және тыңайтқыштар</option>
            </select>
          </div>
          <div>
            <label>Тауар саны (1–20)</label>
            <input className={form.quantity ? (borders.quantity ? "is-valid" : "is-invalid") : ""} value={form.quantity} onChange={(e) => set("quantity", e.target.value)} />
          </div>
          <div className="full">
            <label>Жеткізу тәсілі</label>
            {["Курьер", "Пошта", "Өзі алып кету"].map((d) => (
              <label key={d} style={{ fontWeight: 600 }}>
                <input type="radio" name="delivery" checked={form.delivery === d} onChange={() => set("delivery", d)} /> {d}
              </label>
            ))}
          </div>
          <div className="full checkbox-row">
            <label>Қосымша қызметтер</label>
            <label><input type="checkbox" checked={form.gift} onChange={(e) => set("gift", e.target.checked)} /> Сыйлық қаптамасы (+1 000 ₸)</label>
            <label><input type="checkbox" checked={form.express} onChange={(e) => set("express", e.target.checked)} /> Жедел жеткізу (+2 500 ₸)</label>
            <label><input type="checkbox" checked={form.sms} onChange={(e) => set("sms", e.target.checked)} /> SMS-хабарлама (+200 ₸)</label>
          </div>
          <div>
            <label>Тапсырыс күні</label>
            <input type="date" className={form.date ? (borders.date ? "is-valid" : "is-invalid") : ""} value={form.date} onChange={(e) => set("date", e.target.value)} />
          </div>
        </div>
        <div className="card-actions" style={{ marginTop: 18 }}>
          <button className="btn btn-outline" type="button" onClick={() => post(false)}>Құнын есептеу</button>
          <button className="btn btn-primary" type="button" onClick={() => post(true)}>Тапсырыс беру</button>
          <button className="btn btn-outline" type="button" onClick={clear}>Тазарту</button>
        </div>
      </div>
      <aside>
        <div className="summary-box">
          <h3>Тапсырыс қорытындысы</h3>
          <dl>
            <dt>Клиент</dt><dd>{summary?.name || "—"}</dd>
            <dt>Тауар санаты</dt><dd>{summary?.category || "—"}</dd>
            <dt>Саны</dt><dd>{summary?.quantity || "—"}</dd>
            <dt>Жеткізу тәсілі</dt><dd>{summary?.delivery || "—"}</dd>
            <dt>Тапсырыс күні</dt><dd>{summary?.date || "—"}</dd>
            <dt>Қосымша қызметтер</dt><dd>{summary?.extras || "—"}</dd>
            <dt>Жалпы құны</dt><dd style={{ fontSize: "1.6rem", color: "#c4a35a" }}>{summary?.total || "—"}</dd>
          </dl>
        </div>
      </aside>
    </div>
  );
}
