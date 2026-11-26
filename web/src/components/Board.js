"use client";

import { useEffect, useState } from "react";

export default function Board() {
  const [data, setData] = useState(null);

  async function load() {
    const res = await fetch("/api/queue-board", { cache: "no-store" });
    setData(await res.json());
  }

  useEffect(() => {
    load();
    const id = setInterval(load, 3000);
    return () => clearInterval(id);
  }, []);

  const now = data?.now;
  const next = data?.next || [];
  const clock = data?.time ? new Date(data.time).toLocaleString("kk-KZ") : "";

  return (
    <>
      <div className="board-clock">{clock}</div>
      <div className="now-serving">
        <div className="label">Қазір шақырылуда</div>
        <div className="ticket-xl">{now?.ticket_number || "—"}</div>
        <div className="window-xl">Терезе {now?.window_number || "—"}</div>
        <div className="waiting-count">
          Күтіп тұрған клиенттер: <strong>{data?.waiting ?? 0}</strong>
        </div>
      </div>
      <h2 style={{ color: "#dcedc8" }}>Келесі клиенттер</h2>
      {next.length === 0 ? (
        <div className="details-empty" style={{ background: "#10261b", color: "#a5d6a7" }}>
          Қазір күтіп тұрған келесі клиент жоқ.
        </div>
      ) : (
        <div className="next-list">
          {next.map((n) => (
            <div className="next-item" key={n.ticket_number}>
              <strong>{n.ticket_number}</strong>
              {n.full_name}
              <br />
              {n.service_name}
            </div>
          ))}
        </div>
      )}
    </>
  );
}
