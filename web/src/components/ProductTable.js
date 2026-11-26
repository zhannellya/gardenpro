import Link from "next/link";
import { formatTenge } from "@/lib/validation";

export default function ProductTable({ rows, total, page, selected, query }) {
  const pages = Math.max(1, Math.ceil(total / 5));
  const qs = new URLSearchParams(
    Object.fromEntries(Object.entries(query).map(([k, v]) => [k, String(v ?? "")])),
  );
  function href(extra) {
    const p = new URLSearchParams(qs);
    Object.entries(extra).forEach(([k, v]) => p.set(k, String(v)));
    return `/products?${p.toString()}`;
  }
  return (
    <div className="table-wrap panel">
      <table className="asp-grid">
        <thead>
          <tr>
            <th></th>
            <th>№</th>
            <th>Атауы</th>
            <th>Санаты</th>
            <th>Бағасы (₸)</th>
            <th>Қоры</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r) => (
            <tr key={r.product_id} className={selected === r.product_id ? "gv-selected" : ""}>
              <td>
                <Link href={href({ select: r.product_id, page })}>Таңдау</Link>
              </td>
              <td>{r.product_id}</td>
              <td>{r.name}</td>
              <td>{r.category}</td>
              <td>{formatTenge(r.price)}</td>
              <td>{r.stock}</td>
            </tr>
          ))}
        </tbody>
      </table>
      <div className="pager">
        {Array.from({ length: pages }, (_, i) => i + 1).map((n) => (
          <Link key={n} href={href({ page: n, select: selected || "" })}>{n}</Link>
        ))}
      </div>
    </div>
  );
}
