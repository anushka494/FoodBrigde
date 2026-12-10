CREATE DATABASE IF NOT EXISTS food_redistribution_db;

USE food_redistribution_db;
CREATE TABLE IF NOT EXISTS restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    location VARCHAR(150),
    contact VARCHAR(15)
);
CREATE TABLE IF NOT EXISTS ngos (
    ngo_id INT AUTO_INCREMENT PRIMARY KEY,
    ngo_name VARCHAR(100) NOT NULL,
    location VARCHAR(150),
    contact VARCHAR(15)
);
CREATE TABLE IF NOT EXISTS food_listings (
    food_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    food_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL,
    expiry_time DATETIME,
    status VARCHAR(20) DEFAULT 'Available',
    FOREIGN KEY (restaurant_id)
    REFERENCES restaurants(restaurant_id)
);
CREATE TABLE IF NOT EXISTS donations (
    donation_id INT AUTO_INCREMENT PRIMARY KEY,
    food_id INT NOT NULL UNIQUE,
    ngo_id INT NOT NULL,
    donation_date DATE,
    donation_status VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (food_id)
    REFERENCES food_listings(food_id),
    FOREIGN KEY (ngo_id)
    REFERENCES ngos(ngo_id)
);
SHOW TABLES;
INSERT INTO restaurants
(restaurant_name, location, contact)
SELECT 'Green Leaf Restaurant', 'Nagpur', '9876543210'
WHERE NOT EXISTS (
    SELECT 1 FROM restaurants
    WHERE restaurant_name = 'Green Leaf Restaurant'
);

INSERT INTO restaurants
(restaurant_name, location, contact)
SELECT 'Food Corner', 'Wardha Road', '9876543211'
WHERE NOT EXISTS (
    SELECT 1 FROM restaurants
    WHERE restaurant_name = 'Food Corner'
);

INSERT INTO restaurants
(restaurant_name, location, contact)
SELECT 'Spice Garden', 'Dharampeth', '9876543212'
WHERE NOT EXISTS (
    SELECT 1 FROM restaurants
    WHERE restaurant_name = 'Spice Garden'
);

INSERT INTO restaurants
(restaurant_name, location, contact)
SELECT 'Urban Kitchen', 'Sitabuldi', '9876543213'
WHERE NOT EXISTS (
    SELECT 1 FROM restaurants
    WHERE restaurant_name = 'Urban Kitchen'
);

INSERT INTO restaurants
(restaurant_name, location, contact)
SELECT 'Royal Treat', 'Manish Nagar', '9876543214'
WHERE NOT EXISTS (
    SELECT 1 FROM restaurants
    WHERE restaurant_name = 'Royal Treat'
);
SELECT * FROM restaurants;
INSERT INTO ngos
(ngo_name, location, contact)
SELECT 'Helping Hands NGO', 'Nagpur', '8765432101'
WHERE NOT EXISTS (
    SELECT 1 FROM ngos
    WHERE ngo_name = 'Helping Hands NGO'
);

INSERT INTO ngos
(ngo_name, location, contact)
SELECT 'Hope Foundation', 'Dharampeth', '8765432102'
WHERE NOT EXISTS (
    SELECT 1 FROM ngos
    WHERE ngo_name = 'Hope Foundation'
);

INSERT INTO ngos
(ngo_name, location, contact)
SELECT 'Food For All', 'Sitabuldi', '8765432103'
WHERE NOT EXISTS (
    SELECT 1 FROM ngos
    WHERE ngo_name = 'Food For All'
);
SELECT * FROM ngos;
INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Vegetable Rice', 20, '2026-12-11 20:00:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Green Leaf Restaurant'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Vegetable Rice'
);

INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Chapati and Dal', 15, '2026-12-11 19:00:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Green Leaf Restaurant'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Chapati and Dal'
);

INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Veg Sandwich', 10, '2026-12-11 18:30:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Food Corner'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Veg Sandwich'
);

INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Paneer Curry', 25, '2026-12-11 20:30:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Spice Garden'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Paneer Curry'
);

INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Fresh Bread', 30, '2026-12-11 21:00:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Urban Kitchen'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Fresh Bread'
);

INSERT INTO food_listings
(restaurant_id, food_name, quantity, expiry_time, status)
SELECT restaurant_id, 'Rice and Curry', 18, '2026-12-11 19:30:00', 'Available'
FROM restaurants
WHERE restaurant_name = 'Royal Treat'
AND NOT EXISTS (
    SELECT 1 FROM food_listings WHERE food_name = 'Rice and Curry'
);
SELECT * FROM food_listings;
SELECT * FROM donations;
SELECT food_id, food_name, status
FROM food_listings;
SELECT
    d.donation_id,
    f.food_name,
    r.restaurant_name,
    n.ngo_name,
    d.donation_date,
    d.donation_status
FROM donations d
JOIN food_listings f
    ON d.food_id = f.food_id
JOIN restaurants r
    ON f.restaurant_id = r.restaurant_id
JOIN ngos n
    ON d.ngo_id = n.ngo_id;
    SELECT COUNT(*) AS total_food_listings
FROM food_listings;
SELECT COUNT(*) AS total_donations
FROM donations;
SELECT COUNT(*) AS available_food_items
FROM food_listings
WHERE status = 'Available';
SELECT
    n.ngo_name,
    COUNT(d.donation_id) AS total_donations
FROM ngos n
LEFT JOIN donations d
    ON n.ngo_id = d.ngo_id
GROUP BY n.ngo_id, n.ngo_name;
SELECT
    r.restaurant_name,
    SUM(f.quantity) AS total_food_quantity
FROM restaurants r
JOIN food_listings f
    ON r.restaurant_id = f.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name;