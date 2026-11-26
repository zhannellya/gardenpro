import OrderForm from "@/components/OrderForm";

export default function OrderPage() {
  return (
    <>
      <div className="page-hero">
        <div className="container">
          <div className="kicker">Тапсырыс</div>
          <h1>Тапсырыс беру</h1>
          <p>Бір өнімнің бағасы — 10 000 ₸. Қосымша қызметтер бөлек есептеледі.</p>
        </div>
      </div>
      <section className="section">
        <div className="container">
          <OrderForm />
        </div>
      </section>
    </>
  );
}
