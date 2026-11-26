import Link from "next/link";

export default function Footer() {
  return (
    <footer className="site-footer">
      <div className="container footer-grid">
        <div>
          <h3>GardenPro</h3>
          <p>Гүлдер, көшеттер, бақша құралдары, топырақ пен тыңайтқыштар — бәрі бір жерде.</p>
          <div className="socials">
            <a href="https://instagram.com" target="_blank" rel="noreferrer">Ig</a>
            <a href="https://facebook.com" target="_blank" rel="noreferrer">Fb</a>
            <a href="https://wa.me/77071234567" target="_blank" rel="noreferrer">Wa</a>
          </div>
        </div>
        <div>
          <h3>Беттер</h3>
          <p><Link href="/products">Тауарлар</Link></p>
          <p><Link href="/order">Тапсырыс беру</Link></p>
          <p><Link href="/queue">Электронды кезек</Link></p>
          <p><Link href="/queue-board">Кезек таблосы</Link></p>
        </div>
        <div>
          <h3>Қызметкерлер</h3>
          <p><Link href="/login">Жүйеге кіру</Link></p>
          <p><Link href="/operator">Оператор панелі</Link></p>
          <p><Link href="/admin">Әкімші панелі</Link></p>
        </div>
        <div>
          <h3>Байланыс</h3>
          <p>Алматы, Абай даңғылы 150</p>
          <p>+7 727 123 45 67</p>
          <p>info@gardenpro.kz</p>
          <p>Дс–Сб: 09:00–19:00</p>
        </div>
      </div>
      <div className="container copy">© {new Date().getFullYear()} GardenPro. Барлық құқықтар қорғалған.</div>
    </footer>
  );
}
