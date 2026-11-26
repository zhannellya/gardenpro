import Link from "next/link";
import { sql } from "@/lib/db";
import { formatTenge } from "@/lib/validation";
import AddToCartButton from "@/components/AddToCartButton";

export default async function HomePage() {
  const products = await sql(
    `SELECT product_id, name, category, price, stock, description, image_url
     FROM products WHERE status = 'Белсенді' ORDER BY stock DESC, product_id LIMIT 4`,
  );
  const reviews = await sql(
    `SELECT author_name, city, rating, comment FROM reviews WHERE is_visible = TRUE`,
  );

  return (
    <>
      <section className="hero" style={{ backgroundImage: "url(/images/hero-garden.jpg)" }}>
        <div className="container hero-content">
          <div className="eyebrow">GardenPro · Қазақстан</div>
          <h1>Бақшаңызға қажеттінің бәрі — бір жерде!</h1>
          <p>
            GardenPro — гүлдер, көшеттер, бақша құралдары, топырақ пен тыңайтқыштарды
            сататын заманауи интернет-дүкен. Біз сапалы өнімді қолжетімді бағамен жеткіземіз.
          </p>
          <div className="hero-actions">
            <Link className="btn btn-primary" href="/products">Тауарларды қарау</Link>
            <Link className="btn btn-ghost" href="/order">Тапсырыс беру</Link>
          </div>
        </div>
      </section>

      <section className="section">
        <div className="container">
          <div className="section-head">
            <div>
              <div className="kicker">Санаттар</div>
              <h2>Танымал санаттар</h2>
            </div>
          </div>
          <div className="grid-4">
            {[
              ["Гүлдер", "/images/cat-flowers.jpg"],
              ["Көшеттер", "/images/cat-seedlings.jpg"],
              ["Бақша құралдары", "/images/cat-tools.jpg"],
              ["Топырақ және тыңайтқыштар", "/images/cat-soil.jpg"],
            ].map(([name, img]) => (
              <Link key={name} className="category-card" href={`/products?category=${encodeURIComponent(name)}`}>
                <img src={img} alt={name} />
                <span>{name}</span>
              </Link>
            ))}
          </div>
        </div>
      </section>

      <section className="section" style={{ paddingTop: 0 }}>
        <div className="container">
          <div className="section-head">
            <div>
              <div className="kicker">Үздік таңдау</div>
              <h2>Танымал тауарлар</h2>
            </div>
            <Link className="btn btn-outline" href="/products">Барлығын көру</Link>
          </div>
          <div className="grid-4">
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
        </div>
      </section>

      <section className="section" style={{ paddingTop: 0 }}>
        <div className="container">
          <div className="section-head">
            <div>
              <div className="kicker">Арнайы ұсыныс</div>
              <h2>Арнайы ұсыныстар</h2>
            </div>
          </div>
          <div className="grid-3">
            <article className="offer-card">
              <img src="/images/products/rose.jpg" alt="Раушан" />
              <div className="overlay"><span className="badge">−15%</span><h3>Раушан гүлдері жиынтығы</h3></div>
            </article>
            <article className="offer-card">
              <img src="/images/products/apple-tree.jpg" alt="Көшет" />
              <div className="overlay"><span className="badge">Көктем</span><h3>Жеміс ағашы көшеттері</h3></div>
            </article>
            <article className="offer-card">
              <img src="/images/products/drip-irrigation.jpg" alt="Суару" />
              <div className="overlay"><span className="badge">Жинақ</span><h3>Тамшылатып суару</h3></div>
            </article>
          </div>
        </div>
      </section>

      <section className="section" style={{ paddingTop: 0 }}>
        <div className="container">
          <div className="section-head"><div><div className="kicker">Неге біз</div><h2>Артықшылықтарымыз</h2></div></div>
          <div className="grid-4">
            <div className="info-card"><div className="info-icon">🌿</div><h3>Сапалы өнім</h3><p>Тексерілген жеткізушілерден.</p></div>
            <div className="info-card"><div className="info-icon">₸</div><h3>Қолжетімді баға</h3><p>Ашық баға, теңгемен есептеу.</p></div>
            <div className="info-card"><div className="info-icon">🚚</div><h3>Жылдам жеткізу</h3><p>Курьер, пошта және өзін-өзі алу.</p></div>
            <div className="info-card"><div className="info-icon">🤝</div><h3>Сенімді қызмет</h3><p>Кеңес, кезек және қайтару.</p></div>
          </div>
        </div>
      </section>

      <section className="section" style={{ paddingTop: 0 }}>
        <div className="container">
          <div className="section-head"><div><div className="kicker">Пікірлер</div><h2>Клиенттердің пікірі</h2></div></div>
          <div className="grid-4">
            {reviews.map((r) => (
              <article className="review-card" key={r.author_name}>
                <div className="stars">{"★".repeat(r.rating)}{"☆".repeat(5 - r.rating)}</div>
                <p>{r.comment}</p>
                <div className="review-meta">{r.author_name} · {r.city}</div>
              </article>
            ))}
          </div>
        </div>
      </section>
    </>
  );
}
