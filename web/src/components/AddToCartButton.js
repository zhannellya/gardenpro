"use client";

import { useState } from "react";

export default function AddToCartButton({ product }) {
  const [done, setDone] = useState(false);
  async function add() {
    await fetch("/api/cart", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        productId: product.product_id,
        name: product.name,
        price: Number(product.price),
        imageUrl: product.image_url,
        quantity: 1,
      }),
    });
    setDone(true);
    setTimeout(() => window.location.reload(), 250);
  }
  return (
    <button type="button" className="btn btn-primary btn-small" onClick={add}>
      {done ? "Қосылды" : "Себетке қосу"}
    </button>
  );
}
