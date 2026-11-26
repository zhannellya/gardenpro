"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useState } from "react";
import { formatTenge } from "@/lib/validation";

const links = [
  { href: "/", label: "Басты бет" },
  { href: "/products", label: "Тауарлар" },
  { href: "/order", label: "Тапсырыс беру" },
  { href: "/queue", label: "Электронды кезек" },
  { href: "/queue-board", label: "Кезек таблосы" },
  { href: "/contact", label: "Байланыс" },
];

export default function Header({ user, cart }) {
  const pathname = usePathname();
  const [open, setOpen] = useState(false);
  const [cartOpen, setCartOpen] = useState(false);
  const count = (cart || []).reduce((s, i) => s + i.quantity, 0);

  return (
    <header className="site-header">
      <div className="container header-inner">
        <Link className="brand" href="/">
          <img src="/images/logo.svg" alt="GardenPro" />
          <span>GardenPro</span>
        </Link>
        <button type="button" className="icon-btn nav-toggle" onClick={() => setOpen(!open)}>
          ☰
        </button>
        <nav className={`main-nav${open ? " open" : ""}`}>
          {links.map((l) => (
            <Link key={l.href} href={l.href} className={pathname === l.href ? "active" : ""}>
              {l.label}
            </Link>
          ))}
        </nav>
        <div className="header-actions">
          <form className="search-box" action="/products" method="get">
            <input name="q" placeholder="Іздеу..." />
            <button type="submit">Іздеу</button>
          </form>
          <div className={`cart-wrap${cartOpen ? " open" : ""}`}>
            <button type="button" className="icon-btn cart-toggle" onClick={() => setCartOpen(!cartOpen)}>
              🛒
              <span className="cart-count">{count}</span>
            </button>
            <div className="cart-panel">
              {(cart || []).length === 0 ? (
                <div className="cart-empty">Себет бос</div>
              ) : (
                cart.map((item) => (
                  <div className="cart-item" key={item.productId}>
                    <img src={item.imageUrl} alt="" />
                    <div>
                      <strong>{item.name}</strong>
                      <br />
                      {item.quantity} × {formatTenge(item.price)}
                    </div>
                  </div>
                ))
              )}
              <Link className="btn btn-primary btn-small btn-block" href="/order">
                Тапсырыс беру
              </Link>
            </div>
          </div>
          {user ? (
            <>
              <span className="user-chip">{user.full_name}</span>
              {user.role === "Admin" ? (
                <Link className="btn btn-outline btn-small" href="/admin">
                  Әкімші
                </Link>
              ) : (
                <Link className="btn btn-outline btn-small" href="/operator">
                  Оператор
                </Link>
              )}
              <form action="/api/logout" method="post">
                <button className="btn btn-outline btn-small" type="submit">
                  Шығу
                </button>
              </form>
            </>
          ) : (
            <Link className="btn btn-outline btn-small" href="/login">
              Кіру
            </Link>
          )}
        </div>
      </div>
    </header>
  );
}
