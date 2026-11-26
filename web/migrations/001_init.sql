CREATE TABLE IF NOT EXISTS categories (
  category_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS products (
  product_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC(12,2) NOT NULL,
  stock INT NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT,
  status TEXT NOT NULL DEFAULT 'Белсенді'
);

CREATE TABLE IF NOT EXISTS customers (
  customer_id SERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  iin TEXT,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  product_category TEXT NOT NULL,
  quantity INT NOT NULL,
  delivery_method TEXT NOT NULL,
  gift_wrapping BOOLEAN NOT NULL DEFAULT FALSE,
  express_delivery BOOLEAN NOT NULL DEFAULT FALSE,
  sms_notification BOOLEAN NOT NULL DEFAULT FALSE,
  order_date DATE NOT NULL,
  total_price NUMERIC(12,2) NOT NULL,
  status TEXT NOT NULL DEFAULT 'Жаңа',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS services (
  service_id SERIAL PRIMARY KEY,
  service_code TEXT NOT NULL UNIQUE,
  service_name TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS service_windows (
  window_id SERIAL PRIMARY KEY,
  window_number INT NOT NULL UNIQUE,
  service_id INT NOT NULL REFERENCES services(service_id),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS operators (
  operator_id SERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  login TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  service_id INT REFERENCES services(service_id),
  role TEXT NOT NULL DEFAULT 'Operator',
  window_id INT REFERENCES service_windows(window_id),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS queue_tickets (
  ticket_id SERIAL PRIMARY KEY,
  ticket_number TEXT NOT NULL,
  customer_id INT NOT NULL REFERENCES customers(customer_id),
  service_id INT NOT NULL REFERENCES services(service_id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ticket_date DATE NOT NULL DEFAULT CURRENT_DATE,
  called_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  status TEXT NOT NULL DEFAULT 'Күтуде',
  window_id INT REFERENCES service_windows(window_id),
  product_info TEXT,
  comment TEXT
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_queue_day_service_number
  ON queue_tickets (service_id, ticket_date, ticket_number);

CREATE TABLE IF NOT EXISTS contact_messages (
  message_id SERIAL PRIMARY KEY,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  subject TEXT,
  body TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reviews (
  review_id SERIAL PRIMARY KEY,
  author_name TEXT NOT NULL,
  city TEXT,
  rating INT NOT NULL,
  comment TEXT NOT NULL,
  is_visible BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS sessions (
  token TEXT PRIMARY KEY,
  operator_id INT NOT NULL REFERENCES operators(operator_id),
  expires_at TIMESTAMPTZ NOT NULL
);

INSERT INTO categories (name, description, image_url) VALUES
('Гүлдер', 'Үй және бақша гүлдері', '/images/cat-flowers.jpg'),
('Көшеттер', 'Жеміс ағаштары мен жидек көшеттері', '/images/cat-seedlings.jpg'),
('Бақша құралдары', 'Күрек, қайшы, суарғыш және басқа құралдар', '/images/cat-tools.jpg'),
('Топырақ және тыңайтқыштар', 'Құнарлы топырақ, тыңайтқыштар мен тұқымдар', '/images/cat-soil.jpg');

INSERT INTO products (name, category, price, stock, description, image_url, status) VALUES
('Қызғалдақ көшеті', 'Гүлдер', 2500, 45, 'Қызыл және қызғылт қызғалдақ көшеті. Көктемгі бақшаны әдемі етеді.', '/images/products/tulip.jpg', 'Белсенді'),
('Раушан гүлі', 'Гүлдер', 8500, 30, 'Хош иісті қызыл раушан. Кесілген гүл ретінде және бақшада өсіруге жарамды.', '/images/products/rose.jpg', 'Белсенді'),
('Орхидея', 'Гүлдер', 12000, 18, 'Элегантті күлгін орхидея. Үй ішінде өсіруге ыңғайлы, ұзақ гүлдейді.', '/images/products/orchid.jpg', 'Белсенді'),
('Алма ағашының көшеті', 'Көшеттер', 6500, 22, 'Қазақстан климатына бейімделген алма көшеті. 2–3 жылдан кейін жеміс береді.', '/images/products/apple-tree.jpg', 'Белсенді'),
('Құлпынай көшеті', 'Көшеттер', 1800, 80, 'Тәтті құлпынай көшеті. Ашық топырақта және жылыжайда өсіруге болады.', '/images/products/strawberry.jpg', 'Белсенді'),
('Бақша күрегі', 'Бақша құралдары', 4500, 35, 'Ағаш сапты берік бақша күрегі. Топырақ қазуға және көшет отырғызуға арналған.', '/images/products/shovel.jpg', 'Белсенді'),
('Су құятын ыдыс', 'Бақша құралдары', 3200, 40, '8 литрлік металл суарғыш. Гүлдер мен көшеттерді біркелкі суаруға ыңғайлы.', '/images/products/watering-can.jpg', 'Белсенді'),
('Бақша қайшысы', 'Бақша құралдары', 2800, 50, 'Кәсіби кескіш қайшы. Бұтақтар мен гүл сабақтарын ұқыпты кесуге арналған.', '/images/products/shears.jpg', 'Белсенді'),
('Құнарлы топырақ', 'Топырақ және тыңайтқыштар', 1500, 100, '20 кг құнарлы бақша топырағы. Көшет отырғызуға және гүл құмыраларына жарамды.', '/images/products/soil.jpg', 'Белсенді'),
('Органикалық тыңайтқыш', 'Топырақ және тыңайтқыштар', 2200, 75, 'Табиғи құрамды тыңайтқыш. Өсімдіктің өсуін күшейтеді.', '/images/products/fertilizer.jpg', 'Белсенді'),
('Гүл тұқымдары', 'Топырақ және тыңайтқыштар', 900, 120, 'Аралас гүл тұқымдарының жиынтығы. Балкон мен бақшаға арналған.', '/images/products/seeds.jpg', 'Белсенді'),
('Тамшылатып суару жинағы', 'Бақша құралдары', 15500, 15, 'Толық тамшылатып суару жинағы: түтіктер, тамшылатқыштар және қосқыштар.', '/images/products/drip-irrigation.jpg', 'Белсенді'),
('Лаванда көшеті', 'Гүлдер', 3900, 28, 'Хош иісті лаванда көшеті. Құрғақшылыққа төзімді.', '/images/products/lavender.jpg', 'Белсенді'),
('Бақша қолғабы', 'Бақша құралдары', 1600, 60, 'Ыңғайлы жасыл бақша қолғабы. Қолды топырақ пен тікенектен қорғайды.', '/images/products/gloves.jpg', 'Белсенді'),
('Раушан көшеті', 'Көшеттер', 7500, 26, 'Бақшаға арналған раушан көшеті. Бір түптің бағасы 7 500 ₸.', '/images/products/rose-seedling.jpg', 'Белсенді'),
('Күнбағыс көшеті', 'Көшеттер', 1200, 55, 'Ашық сары күнбағыс көшеті. Балабақша мен саяжайға қолайлы.', '/images/products/sunflower.jpg', 'Белсенді');

INSERT INTO services (service_code, service_name) VALUES
('A', 'Кеңес беру'),
('B', 'Тапсырысты алу'),
('C', 'Өнімді қайтару'),
('D', 'Жеткізу мәселесі');

INSERT INTO service_windows (window_number, service_id) VALUES
(1, 1), (2, 2), (3, 3), (4, 4);

INSERT INTO operators (full_name, login, password_hash, service_id, role, window_id) VALUES
('Бас әкімші', 'admin', 'obLD1OX2BxgpOktcbX6PkA==:aim8CQez6gnt1JtxhPdUPuth+vQgzbNxNxVMg7Vfui0=', NULL, 'Admin', NULL),
('Айгүл Нұрланова', 'operatorA', 'EREREREREREREREREREREQ==:rK6SCZkMNEZ0PK+ZSHKSBdKFWq9bb9q7sBUvhGrL4Ug=', 1, 'Operator', 1),
('Ерлан Сейітов', 'operatorB', 'IiIiIiIiIiIiIiIiIiIiIg==:VOMYo/uq+vEfFzAYNWKoD70bCol969up94EvoYAJV40=', 2, 'Operator', 2),
('Дана Қасымова', 'operatorC', 'MzMzMzMzMzMzMzMzMzMzMw==:Tq5m3C74th2/zxm7KmviN26gSZXGqhyj9RQWfh0PoSI=', 3, 'Operator', 3),
('Нұрбол Әлімов', 'operatorD', 'RERERERERERERERERERERA==:WX5Qzff9HO1Q3c5nY6clRSVPdMkZeazSy/cM4kjblUk=', 4, 'Operator', 4);

INSERT INTO customers (full_name, iin, phone, email) VALUES
('Аружан Берікқызы', '010101350123', '+7 701 111 22 33', 'aruzhan@example.kz'),
('Мұрат Қасымов', '850505300077', '+7 702 222 33 44', 'murat@example.kz'),
('Салтанат Ермек', '920202400088', '+7 705 333 44 55', 'saltanat@example.kz'),
('Нұрлан Жұмабек', '880808300099', '+7 707 444 55 66', 'nurlan@example.kz'),
('Әлия Сәрсен', '950505450111', '+7 747 555 66 77', 'aliya@example.kz');

INSERT INTO orders (customer_id, product_category, quantity, delivery_method, gift_wrapping, express_delivery, sms_notification, order_date, total_price, status)
VALUES
(1, 'Гүлдер', 2, 'Курьер', TRUE, FALSE, TRUE, CURRENT_DATE, 21200, 'Аяқталды'),
(2, 'Көшеттер', 1, 'Өзі алып кету', FALSE, FALSE, FALSE, CURRENT_DATE, 10000, 'Жаңа'),
(3, 'Бақша құралдары', 3, 'Пошта', FALSE, TRUE, TRUE, CURRENT_DATE + 1, 32700, 'Орындалуда'),
(4, 'Топырақ және тыңайтқыштар', 2, 'Курьер', TRUE, TRUE, FALSE, CURRENT_DATE, 23500, 'Жаңа');

INSERT INTO queue_tickets (ticket_number, customer_id, service_id, created_at, called_at, completed_at, status, window_id, product_info, comment)
VALUES
('A-001', 1, 1, NOW() - INTERVAL '50 minutes', NOW() - INTERVAL '20 minutes', NOW() - INTERVAL '5 minutes', 'Аяқталды', 1, 'Орхидея', 'Күтім бойынша кеңес'),
('A-002', 2, 1, NOW() - INTERVAL '25 minutes', NOW() - INTERVAL '3 minutes', NULL, 'Шақырылды', 1, 'Раушан көшеті', ''),
('A-003', 3, 1, NOW() - INTERVAL '12 minutes', NULL, NULL, 'Күтуде', NULL, 'Қызғалдақ', ''),
('B-001', 4, 2, NOW() - INTERVAL '18 minutes', NULL, NULL, 'Күтуде', NULL, 'Тапсырыс №2', 'Өзі алып кету'),
('C-001', 5, 3, NOW() - INTERVAL '8 minutes', NULL, NULL, 'Күтуде', NULL, 'Бақша қайшысы', 'Ауыстыру'),
('D-001', 1, 4, NOW() - INTERVAL '6 minutes', NULL, NULL, 'Күтуде', NULL, 'Тапсырыс №1', 'Жеткізу уақыты');

INSERT INTO reviews (author_name, city, rating, comment) VALUES
('Аружан Б.', 'Алматы', 5, 'Көшеттер сапалы, жеткізу тез болды. Раушандарым әдемі гүлдеді!'),
('Мұрат Қ.', 'Астана', 5, 'Бақша құралдары берік, бағасы қолжетімді. GardenPro-ға рақмет.'),
('Салтанат Е.', 'Шымкент', 4, 'Орхидеяны сатып алдым, қаптамасы ұқыпты. Кеңес те пайдалы болды.'),
('Нұрлан Ж.', 'Қарағанды', 5, 'Электронды кезек ыңғайлы, күту аз. Құралдарды тез алып кеттім.');
