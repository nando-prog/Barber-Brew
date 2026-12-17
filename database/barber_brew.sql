-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: Dec 17, 2026 at 09:42 AM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `barber_brew`
--

-- --------------------------------------------------------

--
-- Table structure for table `barber_profiles`
--

CREATE TABLE `barber_profiles` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `bio` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `experience_years` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `is_available` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `barber_profiles`
--

INSERT INTO `barber_profiles` (`id`, `user_id`, `bio`, `experience_years`, `is_available`) VALUES
(1, 2, 'Barber untuk pengujian sistem Barber & Brew.', 2, 1);

-- --------------------------------------------------------

--
-- Table structure for table `barber_working_hours`
--

CREATE TABLE `barber_working_hours` (
  `id` bigint UNSIGNED NOT NULL,
  `barber_id` bigint UNSIGNED NOT NULL,
  `weekday` tinyint UNSIGNED NOT NULL COMMENT '1=Senin ... 7=Minggu',
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `is_day_off` tinyint(1) NOT NULL DEFAULT '0'
) ;

--
-- Dumping data for table `barber_working_hours`
--

INSERT INTO `barber_working_hours` (`id`, `barber_id`, `weekday`, `start_time`, `end_time`, `is_day_off`) VALUES
(1, 1, 1, '09:00:00', '17:00:00', 0),
(2, 1, 2, '09:00:00', '17:00:00', 0),
(3, 1, 3, '09:00:00', '17:00:00', 0),
(4, 1, 4, '09:00:00', '17:00:00', 0),
(5, 1, 5, '09:00:00', '17:00:00', 0),
(6, 1, 6, '09:00:00', '17:00:00', 0);

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` bigint UNSIGNED NOT NULL,
  `customer_id` bigint UNSIGNED NOT NULL,
  `barber_id` bigint UNSIGNED NOT NULL,
  `service_id` bigint UNSIGNED NOT NULL,
  `booking_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `service_price_snapshot` decimal(12,2) NOT NULL,
  `status` enum('pending','confirmed','in_progress','completed','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `customer_note` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`id`, `customer_id`, `barber_id`, `service_id`, `booking_date`, `start_time`, `end_time`, `service_price_snapshot`, `status`, `customer_note`, `created_at`) VALUES
(1, 1, 1, 1, '2026-11-18', '10:00:00', '10:30:00', '50000.00', 'completed', 'Uji reservasi Barber & Brew', '2026-11-17 08:36:32'),
(3, 5, 1, 1, '2026-11-23', '10:01:00', '10:31:00', '50000.00', 'completed', 'Cepak', '2026-11-21 12:23:52'),
(4, 5, 1, 6, '2026-11-30', '10:10:00', '11:10:00', '100000.00', 'pending', 'Jangan sampai pendek kali bang, soalnya kalo terlalu pendek nanti jingkrak rambutnya.', '2026-11-24 09:59:39'),
(5, 5, 1, 2, '2026-12-02', '10:05:00', '10:50:00', '85000.00', 'cancelled', 'Rapikan dikit bang', '2026-11-24 10:10:20'),
(6, 5, 1, 6, '2026-12-15', '15:56:00', '16:56:00', '100000.00', 'pending', 'Tambah pijit bang', '2026-11-24 10:11:12'),
(7, 5, 1, 1, '2026-11-25', '10:00:00', '10:30:00', '50000.00', 'in_progress', 'Atas panjang dikit bang', '2026-11-24 10:25:32');

-- --------------------------------------------------------

--
-- Table structure for table `cafe_categories`
--

CREATE TABLE `cafe_categories` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cafe_categories`
--

INSERT INTO `cafe_categories` (`id`, `name`) VALUES
(1, 'Coffee'),
(5, 'Food'),
(2, 'Non Coffee'),
(4, 'Pastry'),
(3, 'Snack');

-- --------------------------------------------------------

--
-- Table structure for table `cafe_products`
--

CREATE TABLE `cafe_products` (
  `id` bigint UNSIGNED NOT NULL,
  `category_id` bigint UNSIGNED NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `price` decimal(12,2) NOT NULL,
  `stock` int UNSIGNED NOT NULL DEFAULT '0',
  `is_available` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cafe_products`
--

INSERT INTO `cafe_products` (`id`, `category_id`, `name`, `description`, `price`, `stock`, `is_available`, `created_at`) VALUES
(1, 1, 'Americano', 'Espresso dengan air.', '25000.00', 27, 1, '2026-11-15 07:32:04'),
(2, 1, 'Cafe Latte', 'Espresso dengan steamed milk.', '30000.00', 39, 1, '2026-11-15 07:32:04'),
(3, 1, 'Mocha', 'Kopi dan cokelat.', '32000.00', 29, 1, '2026-11-15 07:32:04'),
(4, 2, 'Matcha Latte', 'Matcha dengan susu.', '30000.00', 25, 1, '2026-11-15 07:32:04'),
(5, 2, 'Lemon Tea', 'Teh lemon segar.', '20000.00', 30, 1, '2026-11-15 07:32:04'),
(6, 3, 'Butter Croissant', 'Pastry renyah.', '22000.00', 19, 1, '2026-11-15 07:32:04'),
(7, 1, 'Kopi Susu Gula Aren', NULL, '26000.00', 40, 1, '2026-11-24 10:03:59'),
(8, 1, 'Caramel Macchiato', NULL, '34000.00', 30, 1, '2026-11-24 10:03:59'),
(9, 1, 'Cappuccino', NULL, '28000.00', 35, 1, '2026-11-24 10:03:59'),
(10, 2, 'Chocolate Signature', NULL, '28000.00', 30, 1, '2026-11-24 10:03:59'),
(11, 2, 'Red Velvet Latte', NULL, '30000.00', 25, 1, '2026-11-24 10:03:59'),
(12, 2, 'Lychee Tea', NULL, '22000.00', 30, 1, '2026-11-24 10:03:59'),
(13, 4, 'Almond Croissant', NULL, '28000.00', 20, 1, '2026-11-24 10:03:59'),
(14, 4, 'Pain au Chocolat', NULL, '26000.00', 20, 1, '2026-11-24 10:03:59'),
(15, 4, 'Cinnamon Roll', NULL, '25000.00', 18, 1, '2026-11-24 10:03:59'),
(16, 4, 'Cheese Danish', NULL, '27000.00', 15, 1, '2026-11-24 10:03:59'),
(17, 5, 'Chicken Katsu Rice Bowl', NULL, '38000.00', 20, 1, '2026-11-24 10:03:59'),
(18, 5, 'Beef Blackpepper Rice Bowl', NULL, '42000.00', 18, 1, '2026-11-24 10:03:59'),
(19, 5, 'Spaghetti Carbonara', NULL, '36000.00', 15, 1, '2026-11-24 10:03:59'),
(20, 5, 'French Fries & Sausage', NULL, '25000.00', 25, 1, '2026-11-24 10:03:59');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` bigint UNSIGNED NOT NULL,
  `order_code` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_id` bigint UNSIGNED NOT NULL,
  `booking_id` bigint UNSIGNED DEFAULT NULL,
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` enum('awaiting_payment','paid','processing','completed','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'awaiting_payment',
  `payment_status` enum('pending','paid','failed','refunded') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `order_code`, `customer_id`, `booking_id`, `subtotal`, `total`, `status`, `payment_status`, `created_at`) VALUES
(1, 'BB26111674E561', 1, NULL, '72000.00', '72000.00', 'paid', 'paid', '2026-11-16 14:30:09'),
(2, 'BB2611170F5C2A', 1, 1, '50000.00', '50000.00', 'completed', 'paid', '2026-11-17 08:36:32'),
(4, 'BB2611219E7D2C', 5, 3, '82000.00', '82000.00', 'completed', 'paid', '2026-11-21 12:23:52'),
(5, 'BB26112476CCC4', 5, 4, '100000.00', '100000.00', 'awaiting_payment', 'pending', '2026-11-24 09:59:39'),
(6, 'BB261124F4FB60', 5, 5, '659000.00', '659000.00', 'cancelled', 'failed', '2026-11-24 10:10:20'),
(7, 'BB2611242E7318', 5, 6, '350000.00', '350000.00', 'awaiting_payment', 'pending', '2026-11-24 10:11:12'),
(8, 'BB2611242B1D01', 5, 7, '105000.00', '105000.00', 'processing', 'paid', '2026-11-24 10:25:32');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` bigint UNSIGNED NOT NULL,
  `order_id` bigint UNSIGNED NOT NULL,
  `item_type` enum('service','cafe_product') COLLATE utf8mb4_unicode_ci NOT NULL,
  `service_id` bigint UNSIGNED DEFAULT NULL,
  `product_id` bigint UNSIGNED DEFAULT NULL,
  `item_name_snapshot` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `quantity` smallint UNSIGNED NOT NULL DEFAULT '1',
  `line_total` decimal(12,2) NOT NULL
) ;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `item_type`, `service_id`, `product_id`, `item_name_snapshot`, `unit_price`, `quantity`, `line_total`) VALUES
(1, 1, 'cafe_product', NULL, 1, 'Americano', '25000.00', 2, '50000.00'),
(2, 1, 'cafe_product', NULL, 6, 'Butter Croissant', '22000.00', 1, '22000.00'),
(3, 2, 'service', 1, NULL, 'Haircut Classic', '50000.00', 1, '50000.00'),
(5, 4, 'service', 1, NULL, 'Haircut Classic', '50000.00', 1, '50000.00'),
(6, 4, 'cafe_product', NULL, 3, 'Mocha', '32000.00', 1, '32000.00'),
(7, 5, 'service', 6, NULL, 'Premium Package', '100000.00', 1, '100000.00'),
(8, 6, 'service', 2, NULL, 'Haircut + Shave', '85000.00', 1, '85000.00'),
(9, 6, 'cafe_product', NULL, 1, 'Americano', '25000.00', 1, '25000.00'),
(10, 6, 'cafe_product', NULL, 2, 'Cafe Latte', '30000.00', 1, '30000.00'),
(11, 6, 'cafe_product', NULL, 3, 'Mocha', '32000.00', 1, '32000.00'),
(12, 6, 'cafe_product', NULL, 4, 'Matcha Latte', '30000.00', 1, '30000.00'),
(13, 6, 'cafe_product', NULL, 5, 'Lemon Tea', '20000.00', 1, '20000.00'),
(14, 6, 'cafe_product', NULL, 6, 'Butter Croissant', '22000.00', 1, '22000.00'),
(15, 6, 'cafe_product', NULL, 7, 'Kopi Susu Gula Aren', '26000.00', 1, '26000.00'),
(16, 6, 'cafe_product', NULL, 8, 'Caramel Macchiato', '34000.00', 1, '34000.00'),
(17, 6, 'cafe_product', NULL, 9, 'Cappuccino', '28000.00', 1, '28000.00'),
(18, 6, 'cafe_product', NULL, 10, 'Chocolate Signature', '28000.00', 1, '28000.00'),
(19, 6, 'cafe_product', NULL, 11, 'Red Velvet Latte', '30000.00', 1, '30000.00'),
(20, 6, 'cafe_product', NULL, 12, 'Lychee Tea', '22000.00', 1, '22000.00'),
(21, 6, 'cafe_product', NULL, 13, 'Almond Croissant', '28000.00', 1, '28000.00'),
(22, 6, 'cafe_product', NULL, 14, 'Pain au Chocolat', '26000.00', 1, '26000.00'),
(23, 6, 'cafe_product', NULL, 15, 'Cinnamon Roll', '25000.00', 1, '25000.00'),
(24, 6, 'cafe_product', NULL, 16, 'Cheese Danish', '27000.00', 1, '27000.00'),
(25, 6, 'cafe_product', NULL, 17, 'Chicken Katsu Rice Bowl', '38000.00', 1, '38000.00'),
(26, 6, 'cafe_product', NULL, 18, 'Beef Blackpepper Rice Bowl', '42000.00', 1, '42000.00'),
(27, 6, 'cafe_product', NULL, 19, 'Spaghetti Carbonara', '36000.00', 1, '36000.00'),
(28, 6, 'cafe_product', NULL, 20, 'French Fries & Sausage', '25000.00', 1, '25000.00'),
(29, 7, 'service', 6, NULL, 'Premium Package', '100000.00', 1, '100000.00'),
(30, 7, 'cafe_product', NULL, 1, 'Americano', '25000.00', 10, '250000.00'),
(31, 8, 'service', 1, NULL, 'Haircut Classic', '50000.00', 1, '50000.00'),
(32, 8, 'cafe_product', NULL, 1, 'Americano', '25000.00', 1, '25000.00'),
(33, 8, 'cafe_product', NULL, 2, 'Cafe Latte', '30000.00', 1, '30000.00');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` bigint UNSIGNED NOT NULL,
  `order_id` bigint UNSIGNED NOT NULL,
  `method` enum('cash','transfer','qris') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'cash',
  `amount` decimal(12,2) NOT NULL,
  `status` enum('pending','paid','failed','refunded') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `reference_code` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `order_id`, `method`, `amount`, `status`, `reference_code`, `paid_at`, `created_at`) VALUES
(1, 1, 'cash', '72000.00', 'paid', NULL, '2026-11-16 21:32:16', '2026-11-16 14:30:09'),
(2, 2, 'cash', '50000.00', 'paid', NULL, '2026-11-17 15:38:11', '2026-11-17 08:36:32'),
(4, 4, 'cash', '82000.00', 'paid', NULL, '2026-11-23 01:10:03', '2026-11-21 12:23:52'),
(5, 5, 'cash', '100000.00', 'pending', NULL, NULL, '2026-11-24 09:59:39'),
(6, 6, 'cash', '659000.00', 'failed', NULL, NULL, '2026-11-24 10:10:20'),
(7, 7, 'cash', '350000.00', 'pending', NULL, NULL, '2026-11-24 10:11:12'),
(8, 8, 'cash', '105000.00', 'paid', NULL, '2026-11-24 17:31:49', '2026-11-24 10:25:32');

-- --------------------------------------------------------

--
-- Table structure for table `services`
--

CREATE TABLE `services` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `price` decimal(12,2) NOT NULL,
  `duration_minutes` smallint UNSIGNED NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `services`
--

INSERT INTO `services` (`id`, `name`, `description`, `price`, `duration_minutes`, `is_active`, `created_at`) VALUES
(1, 'Haircut Classic', 'Potongan rambut pria modern dengan finishing styling.', '50000.00', 30, 1, '2026-11-15 07:32:03'),
(2, 'Haircut + Shave', 'Potong rambut dan cukur jenggot.', '85000.00', 45, 1, '2026-11-15 07:32:03'),
(3, 'Hair Wash', 'Cuci rambut dan pijatan ringan.', '30000.00', 15, 1, '2026-11-15 07:32:03'),
(4, 'Beard Trim', 'Merapikan jenggot.', '35000.00', 20, 1, '2026-11-15 07:32:03'),
(5, 'Hair Styling', 'Finishing styling.', '25000.00', 15, 1, '2026-11-15 07:32:03'),
(6, 'Premium Package', 'Haircut, hair wash, dan styling.', '100000.00', 60, 1, '2026-11-15 07:32:03');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(25) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','barber','customer') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'customer',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password_hash`, `role`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Fernando Test', 'fernando.test@example.com', '081234567890', '$2y$10$PzB3lWH5WTR4hWnhaykS4O.CBDbD/gOg92lwrUT.o0QBWEl6MefAW', 'customer', 1, '2026-11-16 13:42:56', '2026-11-16 13:42:56'),
(2, 'Barber Test', 'barber.test@example.com', '081234567891', '$2y$10$Mt42iI3DjwZam4bomUhmO.aoOQTXD.dErYaS68yjQoyey1AbWHNty', 'barber', 1, '2026-11-16 14:02:51', '2026-11-16 14:02:51'),
(3, 'Admin Test', 'admin.test@example.com', '081234567892', '$2y$10$Zly2rRugRFz6uw7sqvArF.Tm1svqJHSffKGtuxFCfAK3SS4p4X7XS', 'admin', 1, '2026-11-16 14:10:05', '2026-11-16 14:10:05'),
(5, 'Fernan', 'fernanlutfhi@gmail.com', '07896754564', '$2y$10$oG8Y4CiymElDBnV948x0uu1.G1ZkiTgkgxSo35LOLJha/iVuRAko2', 'customer', 1, '2026-11-21 12:22:57', '2026-11-21 12:22:57');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `barber_profiles`
--
ALTER TABLE `barber_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `barber_working_hours`
--
ALTER TABLE `barber_working_hours`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_barber_weekday` (`barber_id`,`weekday`);

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_booking_customer` (`customer_id`),
  ADD KEY `fk_booking_service` (`service_id`),
  ADD KEY `idx_booking_slot` (`barber_id`,`booking_date`,`start_time`,`end_time`,`status`);

--
-- Indexes for table `cafe_categories`
--
ALTER TABLE `cafe_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `cafe_products`
--
ALTER TABLE `cafe_products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_product_category` (`category_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `order_code` (`order_code`),
  ADD UNIQUE KEY `booking_id` (`booking_id`),
  ADD KEY `fk_order_customer` (`customer_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_item_order` (`order_id`),
  ADD KEY `fk_item_service` (`service_id`),
  ADD KEY `fk_item_product` (`product_id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_payment_order` (`order_id`);

--
-- Indexes for table `services`
--
ALTER TABLE `services`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `barber_profiles`
--
ALTER TABLE `barber_profiles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `barber_working_hours`
--
ALTER TABLE `barber_working_hours`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `cafe_categories`
--
ALTER TABLE `cafe_categories`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `cafe_products`
--
ALTER TABLE `cafe_products`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `services`
--
ALTER TABLE `services`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `barber_profiles`
--
ALTER TABLE `barber_profiles`
  ADD CONSTRAINT `fk_barber_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `barber_working_hours`
--
ALTER TABLE `barber_working_hours`
  ADD CONSTRAINT `fk_hours_barber` FOREIGN KEY (`barber_id`) REFERENCES `barber_profiles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `fk_booking_barber` FOREIGN KEY (`barber_id`) REFERENCES `barber_profiles` (`id`),
  ADD CONSTRAINT `fk_booking_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `fk_booking_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`);

--
-- Constraints for table `cafe_products`
--
ALTER TABLE `cafe_products`
  ADD CONSTRAINT `fk_product_category` FOREIGN KEY (`category_id`) REFERENCES `cafe_categories` (`id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `fk_order_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `fk_order_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `fk_item_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_item_product` FOREIGN KEY (`product_id`) REFERENCES `cafe_products` (`id`),
  ADD CONSTRAINT `fk_item_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `fk_payment_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE RESTRICT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
