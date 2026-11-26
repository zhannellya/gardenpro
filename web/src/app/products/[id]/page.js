import Link from "next/link";
import { notFound } from "next/navigation";
import { sql } from "@/lib/db";
import { formatTenge } from "@/lib/validation";
import AddToCartButton from "@/components/AddToCartButton";

export default async function ProductDetailsPage({ params }) {
  const rows = await sql(
    `SELECT product_id, name, category, price, stock, description, image_url
     FROM products WHERE product_id = $1`,
    [params.id],
  );
  const p = rows[0];
  if (!p) notFound();
  return (
    <>
      <div className="page-hero">
        <div className="container">
          <Link href="/products">← Каталогқа қайту</Link>
          <h1>{p.name}</h1>
        </div>
      </div>
      <section className="section">
        <div className="container">
          <div className="product-details">
            <img src={p.image_url} alt={p.name} />
            <div className="info">
              <span className="badge">{p.category}</span>
              <h2>{p.name}</h2>
              <div className="price">{formatTenge(p.price)}</div>
              <div className="stock">Қор: {p.stock} дана</div>
              <p>{p.description}</p>
              <AddToCartButton product={p} />
              <Link className="btn btn-outline" href="/order">Тапсырыс беру</Link>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}
