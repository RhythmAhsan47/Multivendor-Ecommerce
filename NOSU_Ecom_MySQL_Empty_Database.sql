-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Sep 09, 2026 at 11:58 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ecommerce_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `addresses`
--

CREATE TABLE `addresses` (
  `address_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `address_line` varchar(255) NOT NULL,
  `city` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `admin_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `admin_audit_log`
--

CREATE TABLE `admin_audit_log` (
  `log_id` bigint(20) NOT NULL,
  `admin_id` int(11) NOT NULL,
  `action` varchar(100) NOT NULL,
  `target_type` varchar(50) NOT NULL,
  `target_id` int(11) DEFAULT NULL,
  `details` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `buyers`
--

CREATE TABLE `buyers` (
  `buyer_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `carts`
--

CREATE TABLE `carts` (
  `cart_id` int(11) NOT NULL,
  `buyer_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `cart_items`
--

CREATE TABLE `cart_items` (
  `cart_item_id` int(11) NOT NULL,
  `cart_id` int(11) NOT NULL,
  `seller_product_id` int(11) NOT NULL,
  `variant_id` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `coupons`
--

CREATE TABLE `coupons` (
  `coupon_id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL,
  `discount_type` enum('percentage','fixed') NOT NULL,
  `discount_value` decimal(10,2) NOT NULL,
  `min_order_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `usage_limit` int(11) DEFAULT NULL,
  `used_count` int(11) NOT NULL DEFAULT 0,
  `expires_at` datetime DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `seller_id` int(11) DEFAULT NULL,
  `seller_product_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.



-- --------------------------------------------------------

--
-- Table structure for table `coupon_usages`
--

CREATE TABLE `coupon_usages` (
  `usage_id` bigint(20) NOT NULL,
  `coupon_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `used_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Synchronize cached coupon usage counters from the authoritative usage table.
UPDATE coupons c SET c.used_count=(SELECT COUNT(*) FROM coupon_usages u WHERE u.coupon_id=c.coupon_id);

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `message_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `receiver_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Stand-in structure for view `messages_details_view`
-- (See below for the actual view)
--
CREATE TABLE `messages_details_view` (
`message_id` int(11)
,`sender_id` int(11)
,`receiver_id` int(11)
,`message` text
,`sent_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `message_conversations`
-- (See below for the actual view)
--
CREATE TABLE `message_conversations` (
`message_id` int(11)
,`sender_id` int(11)
,`receiver_id` int(11)
,`message` text
,`is_read` tinyint(1)
,`created_at` timestamp
,`user_one` int(11)
,`user_two` int(11)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `message_details`
-- (See below for the actual view)
--
CREATE TABLE `message_details` (
`message_id` int(11)
,`sender_id` int(11)
,`receiver_id` int(11)
,`message` text
,`is_read` tinyint(1)
,`created_at` timestamp
,`sender_name` varchar(100)
);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `notification_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(150) DEFAULT NULL,
  `message` text NOT NULL,
  `type` varchar(30) NOT NULL DEFAULT 'info',
  `link` varchar(255) DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `order_number` varchar(40) DEFAULT NULL,
  `buyer_id` int(11) NOT NULL,
  `address_id` int(11) NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  `subtotal_price` decimal(10,2) DEFAULT NULL,
  `discount_total` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` varchar(30) DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


--
-- Triggers `orders`
--
DELIMITER $$
CREATE TRIGGER `update_payment_after_delivery` AFTER UPDATE ON `orders` FOR EACH ROW BEGIN
    IF NEW.status = 'Delivered' AND OLD.status <> 'Delivered' THEN
        UPDATE `payments`
        SET `status` = 'Completed'
        WHERE `order_id` = NEW.order_id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `order_coupons`
--

CREATE TABLE `order_coupons` (
  `order_coupon_id` bigint(20) NOT NULL,
  `order_id` int(11) NOT NULL,
  `coupon_id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL,
  `discount_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `eligible_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Stand-in structure for view `order_details_view`
-- (See below for the actual view)
--
CREATE TABLE `order_details_view` (
`order_id` int(11)
,`buyer_id` int(11)
,`address_id` int(11)
,`total_price` decimal(10,2)
,`status` varchar(30)
,`created_at` timestamp
,`payment_method` varchar(50)
,`transaction_id` varchar(100)
,`payment_status` varchar(30)
);

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `seller_product_id` int(11) NOT NULL,
  `variant_id` int(11) DEFAULT NULL,
  `variant_name` varchar(180) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `discount_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `coupon_id` int(11) DEFAULT NULL,
  `item_status` varchar(30) NOT NULL DEFAULT 'Pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


--
-- Triggers `order_items`
--
DELIMITER $$
CREATE TRIGGER `reduce_product_stock_after_order` AFTER INSERT ON `order_items` FOR EACH ROW BEGIN
    UPDATE `seller_products`
    SET `stock` = GREATEST(`stock` - NEW.quantity, 0)
    WHERE `seller_product_id` = NEW.seller_product_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_order_status_after_item_delivery` AFTER UPDATE ON `order_items` FOR EACH ROW BEGIN
    IF NEW.item_status = 'Delivered' AND OLD.item_status <> 'Delivered' THEN
        IF NOT EXISTS (
            SELECT 1 FROM `order_items`
            WHERE `order_id` = NEW.order_id
              AND `item_status` <> 'Delivered'
        ) THEN
            UPDATE `orders`
            SET `status` = 'Delivered'
            WHERE `order_id` = NEW.order_id AND `status` NOT IN ('Cancelled','Returned');
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `order_items_details_view`
-- (See below for the actual view)
--
CREATE TABLE `order_items_details_view` (
`order_item_id` int(11)
,`order_id` int(11)
,`seller_product_id` int(11)
,`quantity` int(11)
,`price` decimal(10,2)
,`product_id` int(11)
,`product_name` varchar(150)
,`seller_id` int(11)
,`shop_name` varchar(100)
);

-- --------------------------------------------------------

--
-- Table structure for table `order_status_history`
--

CREATE TABLE `order_status_history` (
  `history_id` bigint(20) NOT NULL,
  `order_id` int(11) NOT NULL,
  `status` varchar(30) NOT NULL,
  `changed_by` int(11) DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE `password_resets` (
  `reset_id` bigint(20) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token_hash` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `payment_method` varchar(50) NOT NULL,
  `transaction_id` varchar(100) DEFAULT NULL,
  `status` varchar(30) DEFAULT 'Pending',
  `paid_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Stand-in structure for view `pending_seller_order_items`
-- (See below for the actual view)
--
CREATE TABLE `pending_seller_order_items` (
`order_item_id` int(11)
,`order_id` int(11)
,`seller_product_id` int(11)
,`item_status` enum('Pending','Delivered')
,`seller_id` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `product_name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `sku` varchar(80) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Stand-in structure for view `product_details_view`
-- (See below for the actual view)
--
CREATE TABLE `product_details_view` (
`product_id` int(11)
,`product_name` varchar(150)
,`description` text
,`category_name` varchar(100)
,`seller_product_id` int(11)
,`price` decimal(10,2)
,`stock` int(11)
,`shop_name` varchar(100)
);

-- --------------------------------------------------------

--
-- Table structure for table `product_images`
--

CREATE TABLE `product_images` (
  `image_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `image_path` varchar(255) NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `review_id` int(11) NOT NULL,
  `buyer_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `rating` int(11) NOT NULL,
  `comment` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `sellers`
--

CREATE TABLE `sellers` (
  `seller_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `shop_name` varchar(100) NOT NULL,
  `is_approved` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_delivered_orders_view`
-- (See below for the actual view)
--
CREATE TABLE `seller_delivered_orders_view` (
`seller_id` int(11)
,`delivered_count` bigint(21)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_delivered_products_view`
-- (See below for the actual view)
--
CREATE TABLE `seller_delivered_products_view` (
`order_item_id` int(11)
,`order_id` int(11)
,`quantity` int(11)
,`price` decimal(10,2)
,`seller_id` int(11)
,`product_id` int(11)
,`product_name` varchar(150)
,`rating` int(11)
,`comment` text
,`review_created_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_message_customers`
-- (See below for the actual view)
--
CREATE TABLE `seller_message_customers` (
`user_id` int(11)
,`name` varchar(100)
,`email` varchar(100)
,`last_message` mediumtext
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_pending_orders_view`
-- (See below for the actual view)
--
CREATE TABLE `seller_pending_orders_view` (
`seller_id` int(11)
,`pending_count` bigint(21)
);

-- --------------------------------------------------------

--
-- Table structure for table `seller_products`
--

CREATE TABLE `seller_products` (
  `seller_product_id` int(11) NOT NULL,
  `seller_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `stock` int(11) DEFAULT 0,
  `status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `sku` varchar(80) DEFAULT NULL,
  `sale_price` decimal(10,2) DEFAULT NULL,
  `discount_percent` decimal(5,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


--
-- Triggers `seller_products`
--
DELIMITER $$
CREATE TRIGGER `seller_product_update_history` AFTER UPDATE ON `seller_products` FOR EACH ROW BEGIN
    IF NOT (OLD.price <=> NEW.price)
       OR NOT (OLD.stock <=> NEW.stock)
       OR NOT (OLD.sale_price <=> NEW.sale_price) THEN
        INSERT INTO `seller_product_update_history`
            (`seller_product_id`, `old_price`, `new_price`, `old_stock`, `new_stock`)
        VALUES
            (OLD.seller_product_id, OLD.price, NEW.price, OLD.stock, NEW.stock);
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_product_count_view`
-- (See below for the actual view)
--
CREATE TABLE `seller_product_count_view` (
`seller_id` int(11)
,`product_count` bigint(21)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_product_details`
-- (See below for the actual view)
--
CREATE TABLE `seller_product_details` (
`seller_product_id` int(11)
,`seller_id` int(11)
,`product_id` int(11)
,`category_id` int(11)
,`product_name` varchar(150)
,`description` text
,`price` decimal(10,2)
,`stock` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `seller_product_update_history`
--

CREATE TABLE `seller_product_update_history` (
  `history_id` int(11) NOT NULL,
  `seller_product_id` int(11) NOT NULL,
  `old_price` decimal(10,2) DEFAULT NULL,
  `new_price` decimal(10,2) DEFAULT NULL,
  `old_stock` int(11) DEFAULT NULL,
  `new_stock` int(11) DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Stand-in structure for view `seller_total_sales_view`
-- (See below for the actual view)
--
CREATE TABLE `seller_total_sales_view` (
`seller_id` int(11)
,`total_sales` decimal(42,2)
);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `status` varchar(30) DEFAULT 'Active',
  `is_verified` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
--

-- Data intentionally omitted: this database starts empty.


-- --------------------------------------------------------

--
-- Table structure for table `wishlist`
--

CREATE TABLE `wishlist` (
  `wishlist_id` int(11) NOT NULL,
  `buyer_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Structure for view `messages_details_view`
--
DROP TABLE IF EXISTS `messages_details_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `messages_details_view`  AS SELECT `m`.`message_id` AS `message_id`, `m`.`sender_id` AS `sender_id`, `m`.`receiver_id` AS `receiver_id`, `m`.`message` AS `message`, `m`.`sent_at` AS `sent_at` FROM `messages` AS `m` ;

-- --------------------------------------------------------

--
-- Structure for view `message_conversations`
--
DROP TABLE IF EXISTS `message_conversations`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `message_conversations`  AS SELECT `m`.`message_id` AS `message_id`, `m`.`sender_id` AS `sender_id`, `m`.`receiver_id` AS `receiver_id`, `m`.`message` AS `message`, `m`.`is_read` AS `is_read`, `m`.`created_at` AS `created_at`, CASE WHEN `m`.`sender_id` < `m`.`receiver_id` THEN `m`.`sender_id` ELSE `m`.`receiver_id` END AS `user_one`, CASE WHEN `m`.`sender_id` < `m`.`receiver_id` THEN `m`.`receiver_id` ELSE `m`.`sender_id` END AS `user_two` FROM `messages` AS `m` ;

-- --------------------------------------------------------

--
-- Structure for view `message_details`
--
DROP TABLE IF EXISTS `message_details`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `message_details`  AS SELECT `m`.`message_id` AS `message_id`, `m`.`sender_id` AS `sender_id`, `m`.`receiver_id` AS `receiver_id`, `m`.`message` AS `message`, `m`.`is_read` AS `is_read`, `m`.`created_at` AS `created_at`, `u`.`name` AS `sender_name` FROM (`messages` `m` join `users` `u` on(`u`.`user_id` = `m`.`sender_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `order_details_view`
--
DROP TABLE IF EXISTS `order_details_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `order_details_view`  AS SELECT `orders`.`order_id` AS `order_id`, `orders`.`buyer_id` AS `buyer_id`, `orders`.`address_id` AS `address_id`, `orders`.`total_price` AS `total_price`, `orders`.`status` AS `status`, `orders`.`created_at` AS `created_at`, `payments`.`payment_method` AS `payment_method`, `payments`.`transaction_id` AS `transaction_id`, `payments`.`status` AS `payment_status` FROM (`orders` left join `payments` on(`orders`.`order_id` = `payments`.`order_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `order_items_details_view`
--
DROP TABLE IF EXISTS `order_items_details_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `order_items_details_view`  AS SELECT `order_items`.`order_item_id` AS `order_item_id`, `order_items`.`order_id` AS `order_id`, `order_items`.`seller_product_id` AS `seller_product_id`, `order_items`.`quantity` AS `quantity`, `order_items`.`price` AS `price`, `products`.`product_id` AS `product_id`, `products`.`product_name` AS `product_name`, `sellers`.`seller_id` AS `seller_id`, `sellers`.`shop_name` AS `shop_name` FROM (((`order_items` join `seller_products` on(`order_items`.`seller_product_id` = `seller_products`.`seller_product_id`)) join `products` on(`seller_products`.`product_id` = `products`.`product_id`)) join `sellers` on(`seller_products`.`seller_id` = `sellers`.`seller_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `pending_seller_order_items`
--
DROP TABLE IF EXISTS `pending_seller_order_items`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `pending_seller_order_items`  AS SELECT `oi`.`order_item_id` AS `order_item_id`, `oi`.`order_id` AS `order_id`, `oi`.`seller_product_id` AS `seller_product_id`, `oi`.`item_status` AS `item_status`, `sp`.`seller_id` AS `seller_id` FROM (`order_items` `oi` join `seller_products` `sp` on(`oi`.`seller_product_id` = `sp`.`seller_product_id`)) WHERE `oi`.`item_status` = 'Pending' ;

-- --------------------------------------------------------

--
-- Structure for view `product_details_view`
--
DROP TABLE IF EXISTS `product_details_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `product_details_view`  AS SELECT `products`.`product_id` AS `product_id`, `products`.`product_name` AS `product_name`, `products`.`description` AS `description`, `categories`.`category_name` AS `category_name`, `seller_products`.`seller_product_id` AS `seller_product_id`, `seller_products`.`price` AS `price`, `seller_products`.`stock` AS `stock`, `sellers`.`shop_name` AS `shop_name` FROM (((`products` join `categories` on(`products`.`category_id` = `categories`.`category_id`)) join `seller_products` on(`products`.`product_id` = `seller_products`.`product_id`)) join `sellers` on(`seller_products`.`seller_id` = `sellers`.`seller_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `seller_delivered_orders_view`
--
DROP TABLE IF EXISTS `seller_delivered_orders_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_delivered_orders_view`  AS SELECT `sp`.`seller_id` AS `seller_id`, count(distinct `oi`.`order_id`) AS `delivered_count` FROM ((`seller_products` `sp` join `order_items` `oi` on(`sp`.`seller_product_id` = `oi`.`seller_product_id`)) join `orders` `o` on(`oi`.`order_id` = `o`.`order_id`)) WHERE `oi`.`item_status` = 'Delivered' GROUP BY `sp`.`seller_id` ;

-- --------------------------------------------------------

--
-- Structure for view `seller_delivered_products_view`
--
DROP TABLE IF EXISTS `seller_delivered_products_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_delivered_products_view`  AS SELECT `order_items`.`order_item_id` AS `order_item_id`, `order_items`.`order_id` AS `order_id`, `order_items`.`quantity` AS `quantity`, `order_items`.`price` AS `price`, `seller_products`.`seller_id` AS `seller_id`, `products`.`product_id` AS `product_id`, `products`.`product_name` AS `product_name`, `reviews`.`rating` AS `rating`, `reviews`.`comment` AS `comment`, `reviews`.`created_at` AS `review_created_at` FROM (((`order_items` join `seller_products` on(`order_items`.`seller_product_id` = `seller_products`.`seller_product_id`)) join `products` on(`seller_products`.`product_id` = `products`.`product_id`)) left join `reviews` on(`reviews`.`order_id` = `order_items`.`order_id` and `reviews`.`product_id` = `products`.`product_id` and `reviews`.`buyer_id` = (select `orders`.`buyer_id` from `orders` where `orders`.`order_id` = `order_items`.`order_id`))) ;

-- --------------------------------------------------------

--
-- Structure for view `seller_message_customers`
--
DROP TABLE IF EXISTS `seller_message_customers`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_message_customers`  AS SELECT `u`.`user_id` AS `user_id`, `u`.`name` AS `name`, `u`.`email` AS `email`, (select `m`.`message` from `messages` `m` where `m`.`sender_id` = `u`.`user_id` and `m`.`receiver_id` = `u`.`user_id` or `m`.`sender_id` = `u`.`user_id` order by `m`.`created_at` desc limit 1) AS `last_message` FROM `users` AS `u` ;

-- --------------------------------------------------------

--
-- Structure for view `seller_pending_orders_view`
--
DROP TABLE IF EXISTS `seller_pending_orders_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_pending_orders_view`  AS SELECT `sp`.`seller_id` AS `seller_id`, count(distinct `oi`.`order_id`) AS `pending_count` FROM ((`seller_products` `sp` join `order_items` `oi` on(`sp`.`seller_product_id` = `oi`.`seller_product_id`)) join `orders` `o` on(`oi`.`order_id` = `o`.`order_id`)) WHERE `oi`.`item_status` = 'Pending' GROUP BY `sp`.`seller_id` ;

-- --------------------------------------------------------

--
-- Structure for view `seller_product_count_view`
--
DROP TABLE IF EXISTS `seller_product_count_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_product_count_view`  AS SELECT `seller_products`.`seller_id` AS `seller_id`, count(0) AS `product_count` FROM `seller_products` GROUP BY `seller_products`.`seller_id` ;

-- --------------------------------------------------------

--
-- Structure for view `seller_product_details`
--
DROP TABLE IF EXISTS `seller_product_details`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_product_details`  AS SELECT `sp`.`seller_product_id` AS `seller_product_id`, `sp`.`seller_id` AS `seller_id`, `p`.`product_id` AS `product_id`, `p`.`category_id` AS `category_id`, `p`.`product_name` AS `product_name`, `p`.`description` AS `description`, `sp`.`price` AS `price`, `sp`.`stock` AS `stock` FROM (`seller_products` `sp` join `products` `p` on(`sp`.`product_id` = `p`.`product_id`)) ;

-- --------------------------------------------------------

--
-- Structure for view `seller_total_sales_view`
--
DROP TABLE IF EXISTS `seller_total_sales_view`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY INVOKER VIEW `seller_total_sales_view`  AS SELECT `sp`.`seller_id` AS `seller_id`, coalesce(sum(`oi`.`price` * `oi`.`quantity`),0) AS `total_sales` FROM (`order_items` `oi` join `seller_products` `sp` on(`oi`.`seller_product_id` = `sp`.`seller_product_id`)) WHERE `oi`.`item_status` = 'Delivered' GROUP BY `sp`.`seller_id` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `addresses`
--
ALTER TABLE `addresses`
  ADD PRIMARY KEY (`address_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`admin_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `admin_audit_log`
--
ALTER TABLE `admin_audit_log`
  ADD PRIMARY KEY (`log_id`),
  ADD KEY `admin_id` (`admin_id`),
  ADD KEY `target_type` (`target_type`),
  ADD KEY `target_id` (`target_id`),
  ADD KEY `created_at` (`created_at`);

--
-- Indexes for table `buyers`
--
ALTER TABLE `buyers`
  ADD PRIMARY KEY (`buyer_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `carts`
--
ALTER TABLE `carts`
  ADD PRIMARY KEY (`cart_id`),
  ADD UNIQUE KEY `buyer_id` (`buyer_id`);

--
-- Indexes for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD PRIMARY KEY (`cart_item_id`),
  ADD UNIQUE KEY `cart_id` (`cart_id`,`seller_product_id`),
  ADD KEY `seller_product_id` (`seller_product_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `category_name` (`category_name`);

--
-- Indexes for table `coupons`
--
ALTER TABLE `coupons`
  ADD PRIMARY KEY (`coupon_id`),
  ADD UNIQUE KEY `code` (`code`),
  ADD KEY `expires_at` (`expires_at`),
  ADD KEY `seller_id` (`seller_id`),
  ADD KEY `seller_product_id` (`seller_product_id`);

--
-- Indexes for table `coupon_usages`
--
ALTER TABLE `coupon_usages`
  ADD PRIMARY KEY (`usage_id`),
  ADD UNIQUE KEY `uq_coupon_user_order` (`coupon_id`,`user_id`,`order_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `coupon_id` (`coupon_id`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`message_id`),
  ADD KEY `sender_id` (`sender_id`),
  ADD KEY `receiver_id` (`receiver_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`notification_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD UNIQUE KEY `uq_orders_order_number` (`order_number`),
  ADD KEY `buyer_id` (`buyer_id`),
  ADD KEY `address_id` (`address_id`);

--
-- Indexes for table `order_coupons`
--
ALTER TABLE `order_coupons`
  ADD PRIMARY KEY (`order_coupon_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `coupon_id` (`coupon_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `seller_product_id` (`seller_product_id`);

--
-- Indexes for table `order_status_history`
--
ALTER TABLE `order_status_history`
  ADD PRIMARY KEY (`history_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `changed_by` (`changed_by`);

--
-- Indexes for table `password_resets`
--
ALTER TABLE `password_resets`
  ADD PRIMARY KEY (`reset_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `expires_at` (`expires_at`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`),
  ADD UNIQUE KEY `order_id` (`order_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `product_images`
--
ALTER TABLE `product_images`
  ADD PRIMARY KEY (`image_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `is_primary` (`is_primary`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD KEY `buyer_id` (`buyer_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `order_id` (`order_id`);

--
-- Indexes for table `sellers`
--
ALTER TABLE `sellers`
  ADD PRIMARY KEY (`seller_id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `seller_products`
--
ALTER TABLE `seller_products`
  ADD PRIMARY KEY (`seller_product_id`),
  ADD UNIQUE KEY `seller_id` (`seller_id`,`product_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `seller_product_update_history`
--
ALTER TABLE `seller_product_update_history`
  ADD PRIMARY KEY (`history_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD PRIMARY KEY (`wishlist_id`),
  ADD UNIQUE KEY `buyer_id` (`buyer_id`,`product_id`),
  ADD KEY `product_id` (`product_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `addresses`
--
ALTER TABLE `addresses`
  MODIFY `address_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `admin_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `admin_audit_log`
--
ALTER TABLE `admin_audit_log`
  MODIFY `log_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `buyers`
--
ALTER TABLE `buyers`
  MODIFY `buyer_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `carts`
--
ALTER TABLE `carts`
  MODIFY `cart_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cart_items`
--
ALTER TABLE `cart_items`
  MODIFY `cart_item_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `coupons`
--
ALTER TABLE `coupons`
  MODIFY `coupon_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `coupon_usages`
--
ALTER TABLE `coupon_usages`
  MODIFY `usage_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `message_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `notification_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `order_coupons`
--
ALTER TABLE `order_coupons`
  MODIFY `order_coupon_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `order_status_history`
--
ALTER TABLE `order_status_history`
  MODIFY `history_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `password_resets`
--
ALTER TABLE `password_resets`
  MODIFY `reset_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_images`
--
ALTER TABLE `product_images`
  MODIFY `image_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `review_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sellers`
--
ALTER TABLE `sellers`
  MODIFY `seller_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `seller_products`
--
ALTER TABLE `seller_products`
  MODIFY `seller_product_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `seller_product_update_history`
--
ALTER TABLE `seller_product_update_history`
  MODIFY `history_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `wishlist`
--
ALTER TABLE `wishlist`
  MODIFY `wishlist_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `addresses`
--
ALTER TABLE `addresses`
  ADD CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `buyers`
--
ALTER TABLE `buyers`
  ADD CONSTRAINT `buyers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `carts`
--
ALTER TABLE `carts`
  ADD CONSTRAINT `carts_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`buyer_id`);

--
-- Constraints for table `cart_items`
--
ALTER TABLE `cart_items`
  ADD CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`cart_id`),
  ADD CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`seller_product_id`) REFERENCES `seller_products` (`seller_product_id`);

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`),
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`buyer_id`),
  ADD CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`address_id`) REFERENCES `addresses` (`address_id`);

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`seller_product_id`) REFERENCES `seller_products` (`seller_product_id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`);

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`);

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`buyer_id`),
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  ADD CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`);

--
-- Constraints for table `sellers`
--
ALTER TABLE `sellers`
  ADD CONSTRAINT `sellers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `seller_products`
--
ALTER TABLE `seller_products`
  ADD CONSTRAINT `seller_products_ibfk_1` FOREIGN KEY (`seller_id`) REFERENCES `sellers` (`seller_id`),
  ADD CONSTRAINT `seller_products_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);

--
-- Constraints for table `wishlist`
--
ALTER TABLE `wishlist`
  ADD CONSTRAINT `wishlist_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`buyer_id`),
  ADD CONSTRAINT `wishlist_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;


-- ============================================================
-- NOSU ECOM V7 MARKETPLACE UPGRADE
-- ============================================================
CREATE TABLE IF NOT EXISTS variant_change_log (log_id BIGINT AUTO_INCREMENT PRIMARY KEY,variant_id INT NULL,seller_product_id INT NOT NULL,seller_id INT NOT NULL,actor_user_id INT NULL,action VARCHAR(30) NOT NULL,old_data TEXT NULL,new_data TEXT NULL,created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,INDEX(variant_id),INDEX(seller_product_id),INDEX(seller_id),INDEX(created_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS product_variants (
  variant_id INT AUTO_INCREMENT PRIMARY KEY,
  seller_product_id INT NOT NULL,
  variant_name VARCHAR(180) NOT NULL,
  attributes_json TEXT NULL,
  sku VARCHAR(80) NULL,
  price DECIMAL(10,2) NULL,
  sale_price DECIMAL(10,2) NULL,
  stock INT NOT NULL DEFAULT 0,
  image_path VARCHAR(255) NULL,
  status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX(seller_product_id), INDEX(status)
) ENGINE=InnoDB;
DELIMITER $$
CREATE TRIGGER `reduce_variant_stock_after_order` AFTER INSERT ON `order_items` FOR EACH ROW BEGIN
    IF NEW.variant_id IS NOT NULL AND NEW.variant_id > 0 THEN
        UPDATE `product_variants` SET `stock` = GREATEST(`stock` - NEW.quantity, 0) WHERE `variant_id` = NEW.variant_id AND `seller_product_id` = NEW.seller_product_id;
        UPDATE `seller_products` SET `stock` = (SELECT COALESCE(SUM(`stock`),0) FROM `product_variants` WHERE `seller_product_id` = NEW.seller_product_id AND `status`='Active') WHERE `seller_product_id` = NEW.seller_product_id;
    END IF;
END
$$
DELIMITER ;
CREATE TABLE IF NOT EXISTS review_helpful (
  helpful_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  review_id INT NOT NULL,
  user_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_review_helpful(review_id,user_id),
  INDEX(review_id), INDEX(user_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_views (
  view_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  product_id INT NOT NULL,
  user_id INT NULL,
  session_key VARCHAR(100) NULL,
  viewed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX(product_id), INDEX(user_id), INDEX(viewed_at)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS shipping_methods (
  shipping_method_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  description VARCHAR(255) NULL,
  price DECIMAL(10,2) NOT NULL DEFAULT 0,
  free_over DECIMAL(10,2) NULL,
  eta_min INT NOT NULL DEFAULT 2,
  eta_max INT NOT NULL DEFAULT 5,
  active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_shipping (
  order_shipping_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  shipping_method_id INT NULL,
  shipping_fee DECIMAL(10,2) NOT NULL DEFAULT 0,
  tracking_number VARCHAR(100) NULL,
  estimated_from DATE NULL,
  estimated_to DATE NULL,
  carrier VARCHAR(100) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_order_shipping(order_id), INDEX(tracking_number)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS returns_refunds (
  return_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  order_item_id INT NULL,
  buyer_id INT NOT NULL,
  seller_id INT NULL,
  reason VARCHAR(255) NOT NULL,
  details TEXT NULL,
  status ENUM('Requested','Approved','Rejected','Received','Refunded') NOT NULL DEFAULT 'Requested',
  refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
  admin_note TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX(order_id), INDEX(buyer_id), INDEX(seller_id), INDEX(status)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS seller_payouts (
  payout_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  seller_id INT NOT NULL,
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  gross_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  commission_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  refund_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  net_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
  status ENUM('Pending','Processing','Paid','Cancelled') NOT NULL DEFAULT 'Pending',
  paid_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX(seller_id), INDEX(status)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS flash_sales (
  flash_sale_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(150) NOT NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME NOT NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX(starts_at), INDEX(ends_at), INDEX(active)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS flash_sale_items (
  flash_sale_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  flash_sale_id INT NOT NULL,
  seller_product_id INT NOT NULL,
  sale_price DECIMAL(10,2) NOT NULL,
  stock_limit INT NULL,
  INDEX(flash_sale_id), INDEX(seller_product_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS loyalty_accounts (
  loyalty_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL UNIQUE,
  points INT NOT NULL DEFAULT 0,
  lifetime_points INT NOT NULL DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX(points)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS loyalty_transactions (
  loyalty_transaction_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  points INT NOT NULL,
  reason VARCHAR(150) NOT NULL,
  order_id INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX(user_id), INDEX(order_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS seller_follows (
  follow_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  buyer_id INT NOT NULL,
  seller_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_seller_follow(buyer_id,seller_id), INDEX(seller_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS product_comparisons (
  comparison_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  session_key VARCHAR(100) NULL,
  product_id INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_compare(user_id,session_key,product_id), INDEX(product_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS site_settings (
  setting_key VARCHAR(80) PRIMARY KEY,
  setting_value TEXT NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;
INSERT IGNORE INTO shipping_methods(name,description,price,free_over,eta_min,eta_max) VALUES
('Standard Delivery','Reliable nationwide delivery',80,2000,3,5),
('Express Delivery','Priority delivery',150,5000,1,2),
('Pickup','Seller pickup option',0,NULL,0,1);
INSERT IGNORE INTO site_settings(setting_key,setting_value) VALUES
('platform_commission','5'),('free_shipping_threshold','2000'),('low_stock_threshold','5');

-- NOSU V7.8 product variant ordering compatibility
ALTER TABLE cart_items ADD COLUMN IF NOT EXISTS variant_id INT NULL AFTER seller_product_id;
ALTER TABLE order_items ADD COLUMN IF NOT EXISTS variant_id INT NULL AFTER seller_product_id;
ALTER TABLE order_items ADD COLUMN IF NOT EXISTS variant_name VARCHAR(180) NULL AFTER variant_id;
ALTER TABLE order_items MODIFY COLUMN item_status VARCHAR(30) NOT NULL DEFAULT 'Pending';


-- Flask app compatibility tables
CREATE TABLE IF NOT EXISTS app_categories (id INT NOT NULL PRIMARY KEY, name VARCHAR(255) NOT NULL UNIQUE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_users (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255) NOT NULL, email VARCHAR(320) NOT NULL UNIQUE, password_hash VARCHAR(255) NOT NULL, role VARCHAR(20) NOT NULL DEFAULT 'customer', active TINYINT NOT NULL DEFAULT 1, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_sellers (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL UNIQUE, shop_name VARCHAR(255) NOT NULL, approved TINYINT NOT NULL DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_products (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, category_id INT NULL, name VARCHAR(255) NOT NULL, description TEXT, sku VARCHAR(100), price DECIMAL(12,2) NOT NULL DEFAULT 0, sale_price DECIMAL(12,2) NULL, stock INT NOT NULL DEFAULT 0, image TEXT, seller_name VARCHAR(255) NOT NULL DEFAULT 'NOSU Marketplace Seller', seller_id INT NULL, active TINYINT NOT NULL DEFAULT 1, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(category_id), INDEX(active)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_orders (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL, order_number VARCHAR(100) NOT NULL UNIQUE, recipient VARCHAR(255) NOT NULL, phone VARCHAR(50) NOT NULL, address TEXT NOT NULL, city VARCHAR(150) NOT NULL, total DECIMAL(12,2) NOT NULL, status VARCHAR(50) NOT NULL DEFAULT 'Pending', payment_method VARCHAR(100) NOT NULL DEFAULT 'Cash on delivery', created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(user_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_order_items (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, order_id INT NOT NULL, product_id INT NULL, product_name VARCHAR(255) NOT NULL, quantity INT NOT NULL, unit_price DECIMAL(12,2) NOT NULL, INDEX(order_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_wishlist (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL, product_id INT NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, UNIQUE KEY uq_app_wishlist(user_id,product_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_reviews (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL, product_id INT NOT NULL, rating TINYINT NOT NULL, comment TEXT, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(product_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Compatibility data copied from the original NOSU database into tables used by the Flask format.
INSERT IGNORE INTO app_categories (id,name) SELECT category_id,category_name FROM categories;
INSERT IGNORE INTO app_users (id,name,email,password_hash,role,active,created_at)
SELECT u.user_id,u.name,u.email,u.password,
CASE WHEN EXISTS(SELECT 1 FROM sellers s WHERE s.user_id=u.user_id) THEN 'seller'
     WHEN EXISTS(SELECT 1 FROM admins a WHERE a.email=u.email) THEN 'admin' ELSE 'customer' END,
CASE WHEN LOWER(COALESCE(u.status,'Active'))='active' THEN 1 ELSE 0 END,u.created_at FROM users u;
INSERT IGNORE INTO app_sellers (id,user_id,shop_name,approved,created_at)
SELECT s.seller_id,s.user_id,s.shop_name,CASE WHEN COALESCE(s.is_approved,0)=1 THEN 1 ELSE 0 END,u.created_at
FROM sellers s JOIN users u ON u.user_id=s.user_id;
INSERT IGNORE INTO app_products (id,category_id,name,description,sku,price,sale_price,stock,image,seller_name,seller_id,active,created_at)
SELECT sp.seller_product_id,p.category_id,p.product_name,p.description,COALESCE(sp.sku,p.sku),sp.price,sp.sale_price,COALESCE(sp.stock,0),
COALESCE((SELECT pi.image_path FROM product_images pi WHERE pi.product_id=p.product_id LIMIT 1),''),s.shop_name,s.seller_id,
CASE WHEN p.status='Active' AND sp.status='Active' THEN 1 ELSE 0 END,CURRENT_TIMESTAMP
FROM seller_products sp JOIN products p ON p.product_id=sp.product_id JOIN sellers s ON s.seller_id=sp.seller_id;
INSERT IGNORE INTO app_wishlist (user_id,product_id,created_at)
SELECT w.buyer_id,sp.seller_product_id,w.created_at FROM wishlist w JOIN seller_products sp ON sp.product_id=w.product_id;
INSERT IGNORE INTO app_reviews (user_id,product_id,rating,comment,created_at)
SELECT r.buyer_id,sp.seller_product_id,r.rating,r.comment,r.created_at FROM reviews r JOIN seller_products sp ON sp.product_id=r.product_id;
INSERT IGNORE INTO app_orders (id,user_id,order_number,recipient,phone,address,city,total,status,payment_method,created_at)
SELECT o.order_id,b.user_id,COALESCE(o.order_number,CONCAT('NOSU-',LPAD(o.order_id,8,'0'))),u.name,
COALESCE(a.phone,''),COALESCE(a.address_line,''),COALESCE(a.city,''),o.total_price,o.status,
COALESCE((SELECT pay.payment_method FROM payments pay WHERE pay.order_id=o.order_id LIMIT 1),'Cash on delivery'),o.created_at
FROM orders o JOIN buyers b ON b.buyer_id=o.buyer_id JOIN users u ON u.user_id=b.user_id
LEFT JOIN addresses a ON a.address_id=o.address_id;
INSERT IGNORE INTO app_order_items (id,order_id,product_id,product_name,quantity,unit_price)
SELECT oi.order_item_id,oi.order_id,sp.seller_product_id,p.product_name,oi.quantity,oi.price
FROM order_items oi JOIN seller_products sp ON sp.seller_product_id=oi.seller_product_id
JOIN products p ON p.product_id=sp.product_id;


-- Flask admin management tables (empty by default)
CREATE TABLE IF NOT EXISTS app_product_variants (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, product_id INT NOT NULL, name VARCHAR(180) NOT NULL, sku VARCHAR(100) NULL, price DECIMAL(12,2) NOT NULL DEFAULT 0, stock INT NOT NULL DEFAULT 0, active TINYINT NOT NULL DEFAULT 1, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(product_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_coupons (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, code VARCHAR(60) NOT NULL UNIQUE, discount_type VARCHAR(20) NOT NULL DEFAULT 'percentage', discount_value DECIMAL(12,2) NOT NULL DEFAULT 0, product_id INT NULL, active TINYINT NOT NULL DEFAULT 1, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(product_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_messages (id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, sender_id INT NOT NULL, receiver_id INT NOT NULL, message TEXT NOT NULL, is_read TINYINT NOT NULL DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(sender_id), INDEX(receiver_id)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS app_admin_audit (id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY, admin_id INT NOT NULL, action VARCHAR(100) NOT NULL, target_type VARCHAR(50) NOT NULL, target_id INT NULL, details TEXT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(created_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS app_variant_activity (id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY, variant_id INT NULL, product_id INT NOT NULL, action VARCHAR(30) NOT NULL, details TEXT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, INDEX(product_id), INDEX(created_at)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
