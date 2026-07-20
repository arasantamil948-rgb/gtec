-- ============================================================
-- GTEC College Pure Veg Canteen — MySQL Schema for Profreehost
-- Import via phpMyAdmin: Select DB → Import → Upload this file
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+05:30";

-- ──────────────────────────────────────────────────────────
-- Table: users
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `users` (
  `id`            VARCHAR(36)  NOT NULL,
  `name`          VARCHAR(100) NOT NULL,
  `email`         VARCHAR(150) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role`          ENUM('student','admin') NOT NULL DEFAULT 'student',
  `department`    VARCHAR(50)  DEFAULT NULL,
  `year`          VARCHAR(20)  DEFAULT NULL,
  `section`       VARCHAR(10)  DEFAULT NULL,
  `fcm_token`     TEXT         DEFAULT NULL,
  `is_active`     BOOLEAN      NOT NULL DEFAULT TRUE,
  `created_at`    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: canteen_status
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `canteen_status` (
  `id`                INT          NOT NULL AUTO_INCREMENT,
  `is_open`           BOOLEAN      NOT NULL DEFAULT TRUE,
  `busyness`          ENUM('low','moderate','high','packed') NOT NULL DEFAULT 'low',
  `broadcast_message` TEXT         DEFAULT NULL,
  `updated_at`        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: menu_categories
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `menu_categories` (
  `id`            VARCHAR(36)  NOT NULL,
  `name`          VARCHAR(100) NOT NULL,
  `display_order` INT          NOT NULL DEFAULT 0,
  `icon_emoji`    VARCHAR(20)  DEFAULT '🍽️',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: menu_items  (NO price column — per project rules)
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `menu_items` (
  `id`           VARCHAR(36)  NOT NULL,
  `category_id`  VARCHAR(36)  NOT NULL,
  `name`         VARCHAR(150) NOT NULL,
  `description`  TEXT         DEFAULT NULL,
  `image_url`    TEXT         DEFAULT NULL,
  `is_veg`       BOOLEAN      NOT NULL DEFAULT TRUE,
  `dietary_tag`  ENUM('veg','vegan') NOT NULL DEFAULT 'veg',
  `availability` ENUM('available','limited','sold_out') NOT NULL DEFAULT 'available',
  `avg_rating`   DECIMAL(3,2) NOT NULL DEFAULT 0.00,
  `rating_count` INT          NOT NULL DEFAULT 0,
  `is_active`    BOOLEAN      NOT NULL DEFAULT TRUE,
  `created_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_menu_items_category` (`category_id`),
  CONSTRAINT `fk_menu_items_category` FOREIGN KEY (`category_id`) REFERENCES `menu_categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: reviews
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `reviews` (
  `id`          VARCHAR(36)  NOT NULL,
  `item_id`     VARCHAR(36)  NOT NULL,
  `user_id`     VARCHAR(36)  NOT NULL,
  `rating`      TINYINT      NOT NULL CHECK (`rating` BETWEEN 1 AND 5),
  `comment`     TEXT         DEFAULT NULL,
  `is_approved` BOOLEAN      NOT NULL DEFAULT FALSE,
  `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_reviews_item` (`item_id`),
  KEY `idx_reviews_user` (`user_id`),
  CONSTRAINT `fk_reviews_item` FOREIGN KEY (`item_id`) REFERENCES `menu_items` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: favourites
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `favourites` (
  `user_id` VARCHAR(36) NOT NULL,
  `item_id` VARCHAR(36) NOT NULL,
  PRIMARY KEY (`user_id`, `item_id`),
  CONSTRAINT `fk_fav_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fav_item` FOREIGN KEY (`item_id`) REFERENCES `menu_items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: notifications
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `notifications` (
  `id`         VARCHAR(36)  NOT NULL,
  `user_id`    VARCHAR(36)  DEFAULT NULL,
  `title`      VARCHAR(200) NOT NULL,
  `body`       TEXT         NOT NULL,
  `type`       VARCHAR(50)  DEFAULT 'general',
  `data`       JSON         DEFAULT NULL,
  `is_read`    BOOLEAN      NOT NULL DEFAULT FALSE,
  `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ──────────────────────────────────────────────────────────
-- Table: polling_tracker (Engine for near-real-time polling)
-- ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `polling_tracker` (
  `id`          INT          NOT NULL AUTO_INCREMENT,
  `entity_type` VARCHAR(50)  NOT NULL COMMENT 'menu_item | canteen_status | review',
  `entity_id`   VARCHAR(36)  DEFAULT NULL,
  `changed_at`  TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `idx_polling_changed_at` (`changed_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- SEED DATA
-- ============================================================

-- Default canteen status
INSERT INTO `canteen_status` (`id`, `is_open`, `busyness`, `broadcast_message`) VALUES
(1, TRUE, 'low', 'Welcome to GTEC Pure Veg Canteen! 🌿 Serving fresh meals daily.');

-- Default admin user — password: Admin@123
-- (generated via: password_hash('Admin@123', PASSWORD_BCRYPT, ['cost'=>12]))
INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `department`) VALUES
('admin-gtec-0001-0000-000000000001', 'GTEC Admin', 'admin@gtec.ac.in',
 '$2y$12$6T.mYkxLqMZZvBb3HnWHCOqbJVL0C/WHtxsANn.X4bM2qIMmJmKZe',
 'admin', 'Administration');

-- Categories
INSERT INTO `menu_categories` (`id`, `name`, `display_order`, `icon_emoji`) VALUES
('cat-bkfst-000000000000000000000001', 'Breakfast',      1, '🌅'),
('cat-rice-0000000000000000000000002', 'Rice & Gravies',  2, '🍛'),
('cat-bread-000000000000000000000003', 'Breads & Rotis',  3, '🫓'),
('cat-snack-000000000000000000000004', 'Snacks & Sides',  4, '🧆'),
('cat-drink-000000000000000000000005', 'Drinks & Soups',  5, '🥤'),
('cat-dsert-000000000000000000000006', 'Desserts',        6, '🍮');

-- ── Breakfast ─────────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00001-000000000000000000000001','cat-bkfst-000000000000000000000001',
 'Idli Sambar','Soft steamed rice cakes with piping hot sambar and coconut chutney. A South Indian classic.',
 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=400&h=300&fit=crop',TRUE,'veg','available',4.50,128),
('itm-00002-000000000000000000000002','cat-bkfst-000000000000000000000001',
 'Masala Dosa','Crispy golden crepe filled with spiced potato masala, served with sambar and three chutneys.',
 'https://images.unsplash.com/photo-1630383249896-424e482df921?w=400&h=300&fit=crop',TRUE,'vegan','available',4.70,215),
('itm-00003-000000000000000000000003','cat-bkfst-000000000000000000000001',
 'Pongal','Creamy rice-lentil porridge tempered with ghee, cumin, pepper and cashews.',
 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=400&h=300&fit=crop',TRUE,'veg','available',4.30,87),
('itm-00004-000000000000000000000004','cat-bkfst-000000000000000000000001',
 'Upma','Savory semolina cooked with vegetables, mustard seeds and curry leaves.',
 'https://images.unsplash.com/photo-1606491956689-2ea866880c84?w=400&h=300&fit=crop',TRUE,'vegan','available',4.00,63),
('itm-00005-000000000000000000000005','cat-bkfst-000000000000000000000001',
 'Poha','Flattened rice tossed with mustard, turmeric, onion, and green chilli. Topped with sev.',
 'https://images.unsplash.com/photo-1645177628172-a94c1f96e6db?w=400&h=300&fit=crop',TRUE,'vegan','available',4.20,74);

-- ── Rice & Gravies ────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00006-000000000000000000000006','cat-rice-0000000000000000000000002',
 'Sambar Rice','Fluffy steamed rice mixed with tangy lentil sambar loaded with vegetables. Soul of Tamil Nadu.',
 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=400&h=300&fit=crop',TRUE,'vegan','available',4.60,302),
('itm-00007-000000000000000000000007','cat-rice-0000000000000000000000002',
 'Curd Rice','Creamy rice blended with fresh yogurt, tempered with mustard and dried red chillies.',
 'https://images.unsplash.com/photo-1567188040759-fb8a254b4a23?w=400&h=300&fit=crop',TRUE,'veg','available',4.40,189),
('itm-00008-000000000000000000000008','cat-rice-0000000000000000000000002',
 'Vegetable Biryani','Fragrant basmati rice with seasonal vegetables, whole spices and saffron. Served with raita.',
 'https://images.unsplash.com/photo-1563379091339-03246963d96b?w=400&h=300&fit=crop',TRUE,'veg','available',4.80,421),
('itm-00009-000000000000000000000009','cat-rice-0000000000000000000000002',
 'Dal Tadka','Creamy yellow lentils slow-cooked with tomatoes, finished with smoky ghee tadka.',
 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=400&h=300&fit=crop',TRUE,'veg','available',4.50,156),
('itm-00010-000000000000000000000010','cat-rice-0000000000000000000000002',
 'Rasam Rice','Steamed rice with pepper-tamarind rasam soup — a digestive powerhouse from South India.',
 'https://images.unsplash.com/photo-1596797038530-2c107229654b?w=400&h=300&fit=crop',TRUE,'vegan','available',4.30,98),
('itm-00011-000000000000000000000011','cat-rice-0000000000000000000000002',
 'Paneer Butter Masala','Soft paneer cubes in rich, creamy tomato-cashew gravy with aromatic spices.',
 'https://images.unsplash.com/photo-1588166524941-3bf61a9c41db?w=400&h=300&fit=crop',TRUE,'veg','available',4.75,347);

-- ── Breads & Rotis ────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00012-000000000000000000000012','cat-bread-000000000000000000000003',
 'Chapati (2 pcs)','Soft whole-wheat flatbreads cooked on tawa with ghee. Served with sabzi of the day.',
 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=400&h=300&fit=crop',TRUE,'veg','available',4.20,145),
('itm-00013-000000000000000000000013','cat-bread-000000000000000000000003',
 'Aloo Paratha','Layered wheat bread stuffed with spiced mashed potatoes. Served with pickle and curd.',
 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=400&h=300&fit=crop',TRUE,'veg','available',4.60,231),
('itm-00014-000000000000000000000014','cat-bread-000000000000000000000003',
 'Puri Bhaji','Deep-fried golden wheat puffs served with spiced potato-tomato curry.',
 'https://images.unsplash.com/photo-1605191007029-0f795c1e5b26?w=400&h=300&fit=crop',TRUE,'vegan','available',4.40,178);

-- ── Snacks & Sides ────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00015-000000000000000000000015','cat-snack-000000000000000000000004',
 'Vada (2 pcs)','Crispy fried lentil doughnuts served with coconut chutney and sambar.',
 'https://images.unsplash.com/photo-1614777735433-e22e74a0ef1f?w=400&h=300&fit=crop',TRUE,'vegan','available',4.50,192),
('itm-00016-000000000000000000000016','cat-snack-000000000000000000000004',
 'Gobi Manchurian','Crispy cauliflower in tangy Indo-Chinese sauce with spring onions and bell peppers.',
 'https://images.unsplash.com/photo-1645177628172-a94c1f96e6db?w=400&h=300&fit=crop',TRUE,'vegan','available',4.65,284),
('itm-00017-000000000000000000000017','cat-snack-000000000000000000000004',
 'Samosa (2 pcs)','Flaky pastry filled with spiced potatoes and peas. With mint chutney and tamarind dip.',
 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=400&h=300&fit=crop',TRUE,'vegan','available',4.35,167),
('itm-00018-000000000000000000000018','cat-snack-000000000000000000000004',
 'Pakora Platter','Assorted vegetable fritters — onion, potato, paneer — fried in spiced chickpea batter.',
 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?w=400&h=300&fit=crop',TRUE,'vegan','limited',4.25,113);

-- ── Drinks & Soups ────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00019-000000000000000000000019','cat-drink-000000000000000000000005',
 'Masala Chai','Strong CTC tea brewed with ginger, cardamom and lemongrass. Served piping hot.',
 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?w=400&h=300&fit=crop',TRUE,'veg','available',4.80,512),
('itm-00020-000000000000000000000020','cat-drink-000000000000000000000005',
 'Fresh Lime Soda','Freshly squeezed lime with sweet or salted soda water. Refreshing and light.',
 'https://images.unsplash.com/photo-1514362545857-3bc16c4c7d1b?w=400&h=300&fit=crop',TRUE,'vegan','available',4.40,198),
('itm-00021-000000000000000000000021','cat-drink-000000000000000000000005',
 'Tomato Soup','Thick, creamy tomato soup with fresh herbs. Served with toasted bread croutons.',
 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=400&h=300&fit=crop',TRUE,'veg','available',4.30,89),
('itm-00022-000000000000000000000022','cat-drink-000000000000000000000005',
 'Buttermilk (Chaas)','Chilled spiced yogurt drink with cumin, salt and fresh coriander. Natural probiotic coolant.',
 'https://images.unsplash.com/photo-1570197788417-0e82375c9371?w=400&h=300&fit=crop',TRUE,'veg','available',4.55,143);

-- ── Desserts ──────────────────────────────────────────────
INSERT INTO `menu_items`
  (`id`,`category_id`,`name`,`description`,`image_url`,`is_veg`,`dietary_tag`,`availability`,`avg_rating`,`rating_count`)
VALUES
('itm-00023-000000000000000000000023','cat-dsert-000000000000000000000006',
 'Gulab Jamun (2 pcs)','Soft milk-solid dumplings soaked in rose-cardamom sugar syrup.',
 'https://images.unsplash.com/photo-1635270938056-2c394bf0d434?w=400&h=300&fit=crop',TRUE,'veg','available',4.70,276),
('itm-00024-000000000000000000000024','cat-dsert-000000000000000000000006',
 'Kheer','Creamy slow-cooked rice pudding with saffron, cardamom, almonds and pistachios.',
 'https://images.unsplash.com/photo-1590301157284-5c0a4bc4e19b?w=400&h=300&fit=crop',TRUE,'veg','available',4.60,201),
('itm-00025-000000000000000000000025','cat-dsert-000000000000000000000006',
 'Suji Halwa','Semolina slow-cooked in ghee with sugar, saffron and dry fruits. Rich and warming.',
 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400&h=300&fit=crop',TRUE,'veg','limited',4.45,134);

-- Seed polling tracker
INSERT INTO `polling_tracker` (`entity_type`, `entity_id`) VALUES ('canteen_status', '1');

COMMIT;
