"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";

export default function LoginPage() {
  const [login, setLogin] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const router = useRouter();

  async function submit(e) {
    e.preventDefault();
    const res = await fetch("/api/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ login, password }),
    });
    const data = await res.json();
    if (!data.ok) {
      setError(data.error);
      return;
    }
    router.push(data.role === "Admin" ? "/admin" : "/operator");
    router.refresh();
  }

  return (
    <>
      <div className="page-hero">
        <div className="container">
          <h1>Жүйеге кіру</h1>
          <p>Әкімші мен оператор панеліне кіру.</p>
        </div>
      </div>
      <section className="section">
        <div className="container" style={{ maxWidth: 480 }}>
          <form className="form-card" onSubmit={submit}>
            {error ? <div className="error-box">{error}</div> : null}
            <label>Логин</label>
            <input type="text" value={login} onChange={(e) => setLogin(e.target.value)} />
            <div style={{ height: 12 }} />
            <label>Құпиясөз</label>
            <input type="password" value={password} onChange={(e) => setPassword(e.target.value)} />
            <button className="btn btn-primary btn-block" style={{ marginTop: 18 }} type="submit">
              Кіру
            </button>
            <p className="stock" style={{ marginTop: 16 }}>
              Әкімші: <code>admin</code> / <code>GardenPro2026!</code>
              <br />
              Оператор A: <code>operatorA</code> / <code>Operator123!</code>
            </p>
          </form>
        </div>
      </section>
    </>
  );
}
