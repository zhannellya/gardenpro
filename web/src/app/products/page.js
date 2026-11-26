import Link from "next/link";
import { sql } from "@/lib/db";
import { formatTenge } from "@/lib/validation";
import AddToCartButton from "@/components/AddToCartButton";
import Calculator from "@/components/Calculator";
import ProductTable from "@/components/ProductTable";

export default async function ProductsPage({ searchParams }) {
  const category = searchParams.category || "";
  const q = searchParams.q || "";
  const min = Number(searchParams.min || 0);
  const max = Number(searchParams.max || 100000);
  const sort = searchParams.sort || "name";
  const selected = Number(searchParams.select || 0);
  const page = Math.max(1, Number(searchParams.page || 1));

  let products = await sql(
    `SELECT product_id, name, category, price, stock, description, image_url, status
     FROM products
     WHERE status = 'Белсенді'
       AND ($1 = '' OR category = $1)
       AND ($2 = '' OR name ILIKE '%' || $2 || '%' OR description ILIKE '%' || $2 || '%')
       AND price >= $3 AND price <= $4`,
    [category, q, min, max],
  );
  products = [...products].sort((a, b) => {
    if (sort === "price_asc") return Number(a.price) - Number(b.price);
    if (sort === "price_desc") return Number(b.price) - Number(a.price);
    return String(a.name).localeCompare(String(b.name), "kk");
  });

  const pageSize = 5;
  const paged = products.slice((page - 1) * pageSize, page * pageSize);
  const selectedProduct = products.find((p) => p.product_id === selected) || null;

  return (
    <>
      <div className="page-hero">
        <div className="container">
          <div className="kicker">Каталог</div>
          <h1>Барлық тауарлар</h1>
          <p>Гүлдер, көшеттер, құралдар және тыңайтқыштар. Сүзгі, іздеу және бағаны есептеу.</p>
        </div>
      </div>
      <section className="section">
        <div className="container catalog-layout">
          <div>
            <form className="panel filters" method="get">
              <div>
                <label>Санат</label>
                <select name="category" defaultValue={category}>
                  <option value="">Барлық санаттар</option>
                  <option>Гүлдер</option>
                  <option>Көшеттер</option>
                  <option>Бақша құралдары</option>
                  <option>Топырақ және тыңайтқыштар</option>
                </select>
              </div>
              <div>
                <label>Іздеу</label>
                <input name="q" defaultValue={q} />
              </div>
              <div>
                <label>Мин. баға</label>
                <input name="min" type="number" defaultValue={min || 0} />
              </div>
              <div>
                <label>Макс. баға</label>
                <input name="max" type="number" defaultValue={max || 100000} />
              </div>
              <div>
                <label>Сұрыптау</label>
                <select name="sort" defaultValue={sort}>
                  <option value="name">Атауы</option>
                  <option value="price_asc">Бағасы: арзан</option>
                  <option value="price_desc">Бағасы: қымбат</option>
                </select>
              </div>
              <div>
                <button className="btn btn-primary" type="submit">Сүзгілеу</button>
              </div>
            </form>

            {products.length === 0 ? (
              <div className="details-empty">Сүзгіге сай тауар табылмады.</div>
            ) : (
              <div className="grid-3">
                {products.map((p) => (
                  <article className="product-card" key={p.product_id}>
                    <div className="thumb"><img src={p.image_url} alt={p.name} /></div>
                    <div className="product-body">
                      <span className="badge">{p.category}</span>
                      <h3>{p.name}</h3>
                      <div className="price">{formatTenge(p.price)}</div>
                      <div className="stock">Қор: {p.stock} дана</div>
                      <p>{p.description}</p>
                      <div className="card-actions">
                        <Link className="btn btn-outline btn-small" href={`/products/${p.product_id}`}>Толығырақ</Link>
                        <AddToCartButton product={p} />
                      </div>
                    </div>
                  </article>
                ))}
              </div>
            )}

            <h2 style={{ marginTop: 40 }}>Кесте түріндегі каталог</h2>
            <p>GridView және DetailsView үлгісі: 5 жазба / бет, сұрыптау, таңдау.</p>
            <ProductTable
              rows={paged}
              total={products.length}
              page={page}
              selected={selected}
              query={{ category, q, min, max, sort }}
            />
            {selectedProduct ? (
              <div className="panel" style={{ marginTop: 16 }}>
                <h3>Тауардың толық мәліметі</h3>
                <p><b>Тауар ID:</b> {selectedProduct.product_id}</p>
                <p><b>Тауар атауы:</b> {selectedProduct.name}</p>
                <p><b>Санаты:</b> {selectedProduct.category}</p>
                <p><b>Бағасы:</b> {formatTenge(selectedProduct.price)}</p>
                <p><b>Қоры:</b> {selectedProduct.stock}</p>
                <p><b>Сипаттамасы:</b> {selectedProduct.description}</p>
              </div>
            ) : (
              <div className="details-empty">Толық мәліметті көру үшін тауарды таңдаңыз.</div>
            )}
          </div>
          <Calculator />
        </div>
      </section>
    </>
  );
}
