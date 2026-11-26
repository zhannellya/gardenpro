"use client";

import { useState } from "react";

export default function Calculator() {
  const [qty, setQty] = useState("");
  const [error, setError] = useState("");
  const [total, setTotal] = useState("—");
  const [loading, setLoading] = useState(false);

  async function calc(e) {
    e.preventDefault();
    const value = qty.trim();
    if (!/^[1-9]\d*$/.test(value)) {
      setTotal("—");
      if (value === "") setError("Санын енгізіңіз.");
      else if (value === "0" || value.startsWith("-")) setError("Саны 1-ден кем болмауы керек.");
      else setError("Тек бүтін сан енгізіңіз (мысалы, 1, 2, 3).");
      return;
    }
    setError("");
    setLoading(true);
    const res = await fetch("/api/calc", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ quantity: value }),
    });
    const data = await res.json();
    setLoading(false);
    if (!data.ok) {
      setError(data.error);
      setTotal("—");
      return;
    }
    setTotal(data.total);
  }

  return (
    <aside className="panel calc-card" style={{ padding: 0 }}>
      <img src="/images/products/rose-seedling.jpg" alt="Раушан көшеті" />
      <div className="calc-body">
        <div className="kicker">AJAX есептеуіш</div>
        <h3>Раушан көшеті</h3>
        <p>Бір дана бағасы: <strong>7 500 ₸</strong></p>
        <form onSubmit={calc}>
          <label>Саны</label>
          <input
            className={error ? "is-invalid" : qty ? "is-valid" : ""}
            type="text"
            value={qty}
            onChange={(e) => setQty(e.target.value)}
          />
          <span className="field-error">{error}</span>
          <button className="btn btn-primary btn-block" style={{ marginTop: 12 }} type="submit">
            Есептеу
          </button>
        </form>
        {loading ? <div className="progress-label">Есептелуде…</div> : null}
        <div style={{ marginTop: 14 }}>Жалпы құны</div>
        <div className="total-lg">{total}</div>
      </div>
    </aside>
  );
}
