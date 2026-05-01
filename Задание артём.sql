
DROP DATABASE IF EXISTS tour_agency_v3;
CREATE DATABASE tour_agency_v3 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tour_agency_v3;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS tours;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20),
    registered_at DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE tours (
    tour_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    country VARCHAR(80) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CONSTRAINT chk_tour_price CHECK (price > 0),
    CONSTRAINT chk_tour_dates CHECK (end_date >= start_date)
);

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    tour_id INT NOT NULL,
    booking_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    persons_count INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_persons_count CHECK (persons_count > 0),
    CONSTRAINT chk_booking_status CHECK (status IN ('new', 'confirmed', 'cancelled')),
    CONSTRAINT fk_bookings_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id) ON DELETE CASCADE,
    CONSTRAINT fk_bookings_tour FOREIGN KEY (tour_id)
        REFERENCES tours(tour_id) ON DELETE RESTRICT
);

CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    payment_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    amount DECIMAL(10,2) NOT NULL,
    method VARCHAR(20) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_payment_amount CHECK (amount > 0),
    CONSTRAINT chk_payment_method CHECK (method IN ('card', 'cash', 'transfer')),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('paid', 'pending', 'refunded')),
    CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id)
        REFERENCES bookings(booking_id) ON DELETE CASCADE
);

INSERT INTO customers (full_name, email, phone, registered_at) VALUES
('Виктория Смирнова', 'v.smirnova@mail.com', '+79981110011', '2026-01-11'),
('Кирилл Наумов', 'k.naumov@mail.com', '+79982220022', '2026-01-29'),
('Людмила Трофимова', 'l.trofimova@mail.com', '+79983330033', '2026-02-14'),
('Глеб Степанов', 'g.stepanov@mail.com', '+79984440044', '2026-03-03'),
('Яна Егорова', 'y.egorova@mail.com', '+79985550055', '2026-03-19'),
('Руслан Савельев', 'r.saveliev@mail.com', '+79986660066', '2026-04-01'),
('Инна Богданова', 'i.bogdanova@mail.com', '+79987770077', '2026-04-16');

INSERT INTO tours (title, country, price, start_date, end_date) VALUES
('Баку экспресс', 'Азербайджан', 41000.00, '2026-06-10', '2026-06-14'),
('Балийские каникулы', 'Индонезия', 149000.00, '2026-09-01', '2026-09-11'),
('Альпы и озера', 'Швейцария', 132000.00, '2026-07-05', '2026-07-13'),
('Казань уикенд', 'Россия', 28000.00, '2026-06-20', '2026-06-22'),
('Марокко: города и пустыня', 'Марокко', 99000.00, '2026-08-03', '2026-08-12');

INSERT INTO bookings (customer_id, tour_id, booking_date, persons_count, status) VALUES
(1, 2, '2026-05-10', 2, 'confirmed'),
(2, 4, '2026-05-11', 3, 'confirmed'),
(3, 1, '2026-05-12', 1, 'new'),
(4, 3, '2026-05-12', 2, 'confirmed'),
(5, 5, '2026-05-13', 1, 'cancelled'),
(6, 2, '2026-05-14', 1, 'new'),
(7, 4, '2026-05-14', 2, 'confirmed'),
(2, 1, '2026-05-15', 1, 'confirmed');

INSERT INTO payments (booking_id, payment_date, amount, method, payment_status) VALUES
(1, '2026-05-10', 180000.00, 'transfer', 'paid'),
(2, '2026-05-11', 50000.00, 'card', 'paid'),
(3, '2026-05-12', 5000.00, 'cash', 'pending'),
(4, '2026-05-12', 130000.00, 'card', 'paid'),
(5, '2026-05-13', 12000.00, 'cash', 'refunded'),
(6, '2026-05-14', 20000.00, 'transfer', 'pending'),
(7, '2026-05-14', 30000.00, 'card', 'paid'),
(8, '2026-05-15', 41000.00, 'card', 'paid');

SELECT SUM(amount) AS total_paid_amount
FROM payments
WHERE payment_status = 'paid';

SELECT
    c.full_name,
    t.title AS tour_title,
    b.persons_count,
    b.status AS booking_status
FROM bookings b
JOIN customers c ON c.customer_id = b.customer_id
JOIN tours t ON t.tour_id = b.tour_id
ORDER BY c.full_name;

SELECT
    t.title AS tour_title,
    COUNT(b.booking_id) AS bookings_count
FROM tours t
LEFT JOIN bookings b ON b.tour_id = t.tour_id
GROUP BY t.title
ORDER BY bookings_count DESC, t.title;

SELECT
    c.full_name,
    SUM(p.amount) AS customer_total_paid
FROM customers c
JOIN bookings b ON b.customer_id = c.customer_id
JOIN payments p ON p.booking_id = b.booking_id
GROUP BY c.full_name
HAVING SUM(p.amount) > (
    SELECT AVG(amount) FROM payments
)
ORDER BY customer_total_paid DESC;

SELECT
    b.booking_id,
    c.full_name,
    t.title AS tour_title,
    IFNULL(SUM(p.amount), 0) AS paid_sum,
    t.price * b.persons_count AS total_cost,
    CASE
        WHEN IFNULL(SUM(p.amount), 0) = 0 THEN 'Не оплачено'
        WHEN IFNULL(SUM(p.amount), 0) < t.price * b.persons_count THEN 'Частично оплачено'
        ELSE 'Оплачено полностью'
    END AS payment_level
FROM bookings b
JOIN customers c ON c.customer_id = b.customer_id
JOIN tours t ON t.tour_id = b.tour_id
LEFT JOIN payments p ON p.booking_id = b.booking_id AND p.payment_status <> 'refunded'
GROUP BY b.booking_id, c.full_name, t.title, t.price, b.persons_count
ORDER BY b.booking_id;
