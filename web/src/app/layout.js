import Header from "@/components/Header";
import Footer from "@/components/Footer";
import { getCart, getUser } from "@/lib/auth";
import "./globals.css";

export const metadata = {
  title: "GardenPro — бақша дүкені",
  description: "Гүлдер, көшеттер және бақша тауарлары",
};

export default async function RootLayout({ children }) {
  const user = await getUser();
  const cart = getCart();
  return (
    <html lang="kk">
      <head>
        <link rel="icon" href="/images/favicon.svg" type="image/svg+xml" />
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="" />
        <link
          href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@600;700&family=Manrope:wght@400;500;600;700;800&display=swap"
          rel="stylesheet"
        />
      </head>
      <body>
        <Header user={user} cart={cart} />
        <main className="master-main">{children}</main>
        <Footer />
      </body>
    </html>
  );
}
