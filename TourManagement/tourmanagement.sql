-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Máy chủ: 127.0.0.1
-- Thời gian đã tạo: Th12 11, 2026 lúc 09:33 AM
-- Phiên bản máy phục vụ: 10.4.32-MariaDB
-- Phiên bản PHP: 8.1.25

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Cơ sở dữ liệu: `tourmanagement`
--

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `bookings`
--

CREATE TABLE `bookings` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `tour_id` int(11) NOT NULL,
  `booking_date` datetime DEFAULT current_timestamp(),
  `num_people` int(11) NOT NULL,
  `total_price` decimal(15,2) NOT NULL,
  `note` text DEFAULT NULL,
  `status` enum('PENDING','CONFIRMED','CANCELLED','COMPLETED') NOT NULL DEFAULT 'PENDING'
) ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `categories`
--

INSERT INTO `categories` (`id`, `name`, `description`) VALUES
(1, 'Du lịch biển', 'Các tour tham quan và nghỉ dưỡng tại những bãi biển đẹp.'),
(2, 'Nghỉ dưỡng', 'Các chuyến du lịch nghỉ dưỡng tại resort và khu du lịch.'),
(3, 'Khám phá văn hóa', 'Các tour khám phá di tích lịch sử và văn hóa địa phương.'),
(4, 'Du lịch sinh thái', 'Các chuyến tham quan thiên nhiên và trải nghiệm sinh thái.');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `reviews`
--

CREATE TABLE `reviews` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `tour_id` int(11) NOT NULL,
  `rating` int(11) NOT NULL,
  `comment` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ;

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `tours`
--

CREATE TABLE `tours` (
  `id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `destination` varchar(150) NOT NULL,
  `departure_location` varchar(150) NOT NULL,
  `duration` varchar(50) NOT NULL,
  `price` decimal(15,2) NOT NULL,
  `max_slots` int(11) NOT NULL,
  `available_slots` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `status` enum('OPEN','CLOSED') NOT NULL DEFAULT 'OPEN'
) ;

--
-- Đang đổ dữ liệu cho bảng `tours`
--

INSERT INTO `tours` (`id`, `category_id`, `title`, `destination`, `departure_location`, `duration`, `price`, `max_slots`, `available_slots`, `start_date`, `image_url`, `description`, `status`) VALUES
(1, 1, 'Khám phá Đà Nẵng - Hội An', 'Đà Nẵng - Hội An', 'Đà Nẵng', '3 ngày 2 đêm', 3500000.00, 30, 30, '2027-01-15', 'https://images.unsplash.com/photo-1530789253388-582c481c54b0', 'Tham quan Bà Nà Hills, biển Mỹ Khê và phố cổ Hội An.', 'OPEN'),
(2, 1, 'Du lịch biển Nha Trang', 'Nha Trang', 'Đà Nẵng', '4 ngày 3 đêm', 4500000.00, 25, 25, '2027-02-10', 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e', 'Trải nghiệm biển xanh, đảo đẹp và các hoạt động vui chơi.', 'OPEN'),
(3, 2, 'Nghỉ dưỡng Đà Lạt', 'Đà Lạt', 'Đà Nẵng', '3 ngày 2 đêm', 3200000.00, 20, 20, '2027-03-05', 'https://images.unsplash.com/photo-1470770841072-f978cf4d019e', 'Khám phá thành phố ngàn hoa và nghỉ dưỡng giữa thiên nhiên.', 'OPEN'),
(4, 3, 'Khám phá cố đô Huế', 'Huế', 'Đà Nẵng', '2 ngày 1 đêm', 1800000.00, 30, 30, '2027-01-25', 'https://images.unsplash.com/photo-1528127269322-539801943592', 'Tham quan Đại Nội, lăng Khải Định và chùa Thiên Mụ.', 'OPEN'),
(5, 4, 'Khám phá rừng quốc gia Phong Nha', 'Quảng Bình', 'Đà Nẵng', '3 ngày 2 đêm', 2900000.00, 20, 20, '2027-04-12', 'https://images.unsplash.com/photo-1472396961693-142e6e269027', 'Trải nghiệm thiên nhiên và khám phá hệ thống hang động.', 'OPEN');

-- --------------------------------------------------------

--
-- Cấu trúc bảng cho bảng `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `role` enum('ADMIN','CUSTOMER') NOT NULL DEFAULT 'CUSTOMER',
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Đang đổ dữ liệu cho bảng `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `full_name`, `email`, `phone`, `role`, `created_at`) VALUES
(1, 'admin', 'admin123', 'Quản trị viên', 'admin@tourmanagement.vn', '0905000001', 'ADMIN', '2026-12-11 15:32:28'),
(2, 'nguyenvana', '123456', 'Nguyễn Văn An', 'nguyenvana@gmail.com', '0905123456', 'CUSTOMER', '2026-12-11 15:32:28'),
(3, 'tranthib', '123456', 'Trần Thị Bình', 'tranthib@gmail.com', '0915123456', 'CUSTOMER', '2026-12-11 15:32:28');

--
-- Chỉ mục cho các bảng đã đổ
--

--
-- Chỉ mục cho bảng `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_bookings_user` (`user_id`),
  ADD KEY `idx_bookings_tour` (`tour_id`),
  ADD KEY `idx_bookings_status` (`status`),
  ADD KEY `idx_bookings_date` (`booking_date`);

--
-- Chỉ mục cho bảng `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Chỉ mục cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_tour_review` (`user_id`,`tour_id`),
  ADD KEY `idx_reviews_tour` (`tour_id`);

--
-- Chỉ mục cho bảng `tours`
--
ALTER TABLE `tours`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_tours_category` (`category_id`),
  ADD KEY `idx_tours_destination` (`destination`),
  ADD KEY `idx_tours_start_date` (`start_date`),
  ADD KEY `idx_tours_status` (`status`);

--
-- Chỉ mục cho bảng `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT cho các bảng đã đổ
--

--
-- AUTO_INCREMENT cho bảng `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT cho bảng `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `tours`
--
ALTER TABLE `tours`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT cho bảng `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Các ràng buộc cho các bảng đã đổ
--

--
-- Các ràng buộc cho bảng `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `fk_bookings_tours` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`),
  ADD CONSTRAINT `fk_bookings_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Các ràng buộc cho bảng `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `fk_reviews_tours` FOREIGN KEY (`tour_id`) REFERENCES `tours` (`id`),
  ADD CONSTRAINT `fk_reviews_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Các ràng buộc cho bảng `tours`
--
ALTER TABLE `tours`
  ADD CONSTRAINT `fk_tours_categories` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
