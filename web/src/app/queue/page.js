import QueueForm from "@/components/QueueForm";

export default function QueuePage() {
  return (
    <>
      <div className="page-hero">
        <div className="container">
          <div className="kicker">Кезек</div>
          <h1>Электронды кезек алу</h1>
          <p>Нөмір күн сайын әр қызмет үшін 001-ден басталады және қайталанбайды.</p>
        </div>
      </div>
      <section className="section">
        <div className="container">
          <QueueForm />
        </div>
      </section>
    </>
  );
}
