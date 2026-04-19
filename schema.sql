-- ============================================================
-- MediVault Pharma - Complete Database Schema
-- Matches DataInitializer.java exactly - 240 products
-- Run this entire file in MySQL Workbench
-- ============================================================

CREATE DATABASE IF NOT EXISTS medivault_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE medivault_db;

-- ===== USERS TABLE =====
CREATE TABLE IF NOT EXISTS users (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100)  NOT NULL,
  email         VARCHAR(255)  NOT NULL UNIQUE,
  password      VARCHAR(255)  NOT NULL,
  role          ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER',
  verified      BOOLEAN       NOT NULL DEFAULT FALSE,
  active        BOOLEAN       NOT NULL DEFAULT TRUE,
  phone         VARCHAR(20),
  address       TEXT,
  created_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===== OTP RECORDS TABLE =====
CREATE TABLE IF NOT EXISTS otp_records (
  id               BIGINT AUTO_INCREMENT PRIMARY KEY,
  email            VARCHAR(255) NOT NULL,
  otp              VARCHAR(6)   NOT NULL,
  type             ENUM('REGISTRATION','PASSWORD_RESET') NOT NULL,
  pending_name     VARCHAR(100),
  pending_password VARCHAR(255),
  expires_at       DATETIME     NOT NULL,
  used             BOOLEAN      NOT NULL DEFAULT FALSE,
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_email_type (email, type),
  INDEX idx_expires (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===== PRODUCTS TABLE =====
CREATE TABLE IF NOT EXISTS products (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(255)   NOT NULL,
  description   TEXT,
  price         DECIMAL(10,2)  NOT NULL,
  old_price     DECIMAL(10,2),
  category      VARCHAR(100)   NOT NULL,
  emoji         VARCHAR(10),
  badge         VARCHAR(50),
  image_url     VARCHAR(500),
  stock         INT            NOT NULL DEFAULT 0,
  featured      BOOLEAN        NOT NULL DEFAULT FALSE,
  active        BOOLEAN        NOT NULL DEFAULT TRUE,
  created_at    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_featured (featured),
  FULLTEXT INDEX ft_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===== CART ITEMS TABLE =====
CREATE TABLE IF NOT EXISTS cart_items (
  id          BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id     BIGINT  NOT NULL,
  product_id  BIGINT  NOT NULL,
  quantity    INT     NOT NULL DEFAULT 1,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_product (user_id, product_id),
  FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===== ORDERS TABLE =====
CREATE TABLE IF NOT EXISTS orders (
  id                BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id           BIGINT         NOT NULL,
  order_id          VARCHAR(50)    NOT NULL UNIQUE,
  status            ENUM('CONFIRMED','PROCESSING','SHIPPED','DELIVERED','CANCELLED')
                    NOT NULL DEFAULT 'CONFIRMED',
  subtotal          DECIMAL(10,2)  NOT NULL DEFAULT 0,
  shipping          DECIMAL(10,2)  NOT NULL DEFAULT 0,
  gst               DECIMAL(10,2)  NOT NULL DEFAULT 0,
  cod_fee           DECIMAL(10,2)  NOT NULL DEFAULT 0,
  grand_total       DECIMAL(10,2)  NOT NULL DEFAULT 0,
  delivery_name     VARCHAR(100),
  delivery_phone    VARCHAR(20),
  delivery_email    VARCHAR(255),
  delivery_address  TEXT,
  delivery_city     VARCHAR(100),
  delivery_state    VARCHAR(100),
  delivery_pincode  VARCHAR(10),
  payment_method    VARCHAR(20),
  payment_upi_app   VARCHAR(20),
  payment_upi_id    VARCHAR(100),
  payment_bank      VARCHAR(100),
  items_json        LONGTEXT,
  estimated_delivery VARCHAR(100),
  user_email        VARCHAR(255),
  placed_at         DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  INDEX idx_user_id   (user_id),
  INDEX idx_status    (status),
  INDEX idx_order_id  (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ===== ORDER ITEMS TABLE =====
CREATE TABLE IF NOT EXISTS order_items (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id      BIGINT        NOT NULL,
  product_id    VARCHAR(50),
  product_name  VARCHAR(255)  NOT NULL,
  unit_price    DECIMAL(10,2) NOT NULL,
  qty           INT           NOT NULL,
  total_price   DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- ADMIN USER
-- Login: admin@medivault.in  |  Password: Admin@1234
-- ============================================================
DELETE FROM users WHERE email = 'admin@medivault.in';

INSERT INTO users (name, email, password, role, verified, active, created_at, updated_at)
VALUES (
  'Admin User',
  'admin@medivault.in',
  '$2a$12$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy',
  'ADMIN', TRUE, TRUE, NOW(), NOW()
);

-- ============================================================
-- SEED ALL 240 PRODUCTS - Matching DataInitializer.java exactly
-- ============================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE products;
SET FOREIGN_KEY_CHECKS = 1;

SET SQL_SAFE_UPDATES = 0;

INSERT INTO products (name, description, price, old_price, category, image_url, badge, featured, active, stock) VALUES

-- ════════════ HERBAL (40) ════════════
('Ashwagandha KSM-66 Extract 500mg','Standardized 5% withanolides for stress relief, energy and vitality.',349.00,499.00,'herbal','https://images.pexels.com/photos/3683056/pexels-photo-3683056.jpeg?w=400','Best Seller',TRUE,TRUE,150),
('Turmeric Curcumin 95% + BioPerine','Curcumin with piperine for 20x enhanced bioavailability.',329.00,449.00,'herbal','https://images.pexels.com/photos/2067425/pexels-photo-2067425.jpeg?w=400','Best Seller',TRUE,TRUE,140),
('Triphala Churna 250g','Ayurvedic digestive tonic with Amalaki, Bibhitaki and Haritaki.',129.00,179.00,'herbal','https://images.pexels.com/photos/6157049/pexels-photo-6157049.jpeg?w=400',NULL,FALSE,TRUE,180),
('Brahmi Extract 500mg','Bacopa monnieri for memory, focus and cognitive health.',279.00,379.00,'herbal','https://images.pexels.com/photos/4033148/pexels-photo-4033148.jpeg?w=400','New',TRUE,TRUE,110),
('Moringa Leaf Powder 200g','92 nutrients, 46 antioxidants. Energy and immunity booster.',199.00,269.00,'herbal','https://images.pexels.com/photos/3879495/pexels-photo-3879495.jpeg?w=400',NULL,FALSE,TRUE,160),
('Shatavari Root Extract 500mg','Adaptogen for hormonal balance and reproductive health in women.',299.00,399.00,'herbal','https://images.pexels.com/photos/6157050/pexels-photo-6157050.jpeg?w=400',NULL,FALSE,TRUE,95),
('Giloy (Guduchi) Tablets 500mg','Immunomodulator herb for immunity, fever and inflammation.',149.00,199.00,'herbal','https://images.pexels.com/photos/4110255/pexels-photo-4110255.jpeg?w=400','Sale',FALSE,TRUE,200),
('Neem Capsules 500mg','Pure neem leaf extract for blood purification and skin health.',149.00,199.00,'herbal','https://images.pexels.com/photos/6157048/pexels-photo-6157048.jpeg?w=400',NULL,FALSE,TRUE,175),
('Tulsi Holy Basil Extract 400mg','Sacred adaptogen for stress, respiratory health and immunity.',199.00,259.00,'herbal','https://images.pexels.com/photos/4033165/pexels-photo-4033165.jpeg?w=400',NULL,FALSE,TRUE,130),
('Amla (Indian Gooseberry) Powder 200g','Richest natural Vitamin C source. Hair, skin and immunity support.',159.00,219.00,'herbal','https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?w=400','New',TRUE,TRUE,145),
('Shankhpushpi Syrup 200ml','Memory tonic and brain booster. Reduces anxiety and mental fatigue.',189.00,249.00,'herbal','https://images.pexels.com/photos/3683098/pexels-photo-3683098.jpeg?w=400',NULL,FALSE,TRUE,90),
('Garcinia Cambogia 500mg','HCA extract for appetite suppression and weight management.',249.00,329.00,'herbal','https://images.pexels.com/photos/3942401/pexels-photo-3942401.jpeg?w=400','Sale',TRUE,TRUE,110),
('Boswellia Serrata 400mg','Shallaki extract for joint pain, arthritis and inflammation.',279.00,369.00,'herbal','https://images.pexels.com/photos/4386429/pexels-photo-4386429.jpeg?w=400',NULL,FALSE,TRUE,85),
('Gokshura (Tribulus) Extract 500mg','Traditional male vitality herb for strength and testosterone support.',299.00,399.00,'herbal','https://images.pexels.com/photos/4033156/pexels-photo-4033156.jpeg?w=400',NULL,FALSE,TRUE,120),
('Licorice Root (Mulethi) Extract 300mg','Soothes throat, supports digestion and adrenal function.',169.00,229.00,'herbal','https://images.pexels.com/photos/6157054/pexels-photo-6157054.jpeg?w=400',NULL,FALSE,TRUE,95),
('Punarnava Extract 400mg','Kidney tonic herb that supports urinary health and reduces water retention.',219.00,289.00,'herbal','https://images.pexels.com/photos/4386428/pexels-photo-4386428.jpeg?w=400',NULL,FALSE,TRUE,70),
('Karela (Bitter Melon) Capsules 500mg','Blood sugar management and liver support with bitter gourd extract.',199.00,259.00,'herbal','https://images.pexels.com/photos/3683060/pexels-photo-3683060.jpeg?w=400','Sale',FALSE,TRUE,150),
('Vijaysar Churna 200g','Pterocarpus marsupium for blood sugar control and metabolic health.',229.00,299.00,'herbal','https://images.pexels.com/photos/4033175/pexels-photo-4033175.jpeg?w=400',NULL,FALSE,TRUE,80),
('Haritaki Tablets 500mg','Digestive rejuvenator for constipation, gut health and detox.',149.00,199.00,'herbal','https://images.pexels.com/photos/6157055/pexels-photo-6157055.jpeg?w=400',NULL,FALSE,TRUE,130),
('Gudmar (Gymnema) Extract 400mg','Sugar destroyer herb that reduces sugar cravings and supports insulin.',249.00,319.00,'herbal','https://images.pexels.com/photos/4386467/pexels-photo-4386467.jpeg?w=400',NULL,FALSE,TRUE,100),
('Vacha (Calamus) Root Powder 100g','Traditional herb for speech, memory and nervous system health.',179.00,239.00,'herbal','https://images.pexels.com/photos/4033180/pexels-photo-4033180.jpeg?w=400',NULL,FALSE,TRUE,60),
('Safed Musli Capsules 500mg','Adaptogen for physical stamina, immunity and reproductive vitality.',349.00,469.00,'herbal','https://images.pexels.com/photos/3683073/pexels-photo-3683073.jpeg?w=400','Best Seller',TRUE,TRUE,95),
('Kutki (Picrorhiza) Extract 300mg','Liver protective herb with hepatoprotective and immune properties.',249.00,329.00,'herbal','https://images.pexels.com/photos/4110250/pexels-photo-4110250.jpeg?w=400',NULL,FALSE,TRUE,65),
('Vidari Kanda Extract 400mg','Rejuvenating Ayurvedic herb for strength, energy and muscle mass.',279.00,369.00,'herbal','https://images.pexels.com/photos/3683074/pexels-photo-3683074.jpeg?w=400',NULL,FALSE,TRUE,70),
('Arjuna Bark Extract 500mg','Heart tonic herb for cardiovascular health, blood pressure and cholesterol.',279.00,379.00,'herbal','https://images.pexels.com/photos/4386430/pexels-photo-4386430.jpeg?w=400','New',TRUE,TRUE,85),
('Dashamoola Tablets 500mg','Ten root formula for back pain, arthritis and Vata disorders.',199.00,269.00,'herbal','https://images.pexels.com/photos/6157058/pexels-photo-6157058.jpeg?w=400',NULL,FALSE,TRUE,75),
('Chyawanprash 500g','Classic Ayurvedic immunity jam with 40+ herbs. For all age groups.',299.00,399.00,'herbal','https://images.pexels.com/photos/4033190/pexels-photo-4033190.jpeg?w=400','Best Seller',TRUE,TRUE,200),
('Manjistha Capsules 500mg','Blood purifier and lymphatic cleanser for skin and liver health.',199.00,259.00,'herbal','https://images.pexels.com/photos/6157060/pexels-photo-6157060.jpeg?w=400',NULL,FALSE,TRUE,90),
('Pippali (Long Pepper) Powder 100g','Bioenhancer and digestive stimulant. Improves nutrient absorption.',129.00,169.00,'herbal','https://images.pexels.com/photos/4386431/pexels-photo-4386431.jpeg?w=400',NULL,FALSE,TRUE,110),
('Tagar (Indian Valerian) Extract 300mg','Natural sleep aid and nervine tonic for anxiety and insomnia.',199.00,269.00,'herbal','https://images.pexels.com/photos/3942404/pexels-photo-3942404.jpeg?w=400','Sale',FALSE,TRUE,85),
('Bala (Country Mallow) Extract 400mg','Strength promoting herb for muscles, nerves and immune system.',229.00,299.00,'herbal','https://images.pexels.com/photos/4033195/pexels-photo-4033195.jpeg?w=400',NULL,FALSE,TRUE,60),
('Jatamansi Extract 300mg','Himalayan spikenard for stress relief, hair growth and liver health.',249.00,329.00,'herbal','https://images.pexels.com/photos/6157065/pexels-photo-6157065.jpeg?w=400',NULL,FALSE,TRUE,70),
('Nirgundi (Vitex Negundo) Tablets 500mg','Anti-inflammatory herb for pain, swelling and respiratory issues.',169.00,219.00,'herbal','https://images.pexels.com/photos/4386432/pexels-photo-4386432.jpeg?w=400',NULL,FALSE,TRUE,80),
('Chirata (Swertia) Extract 300mg','Bitter herb for liver health, blood purification and fever management.',199.00,259.00,'herbal','https://images.pexels.com/photos/4110260/pexels-photo-4110260.jpeg?w=400',NULL,FALSE,TRUE,65),
('Methi (Fenugreek) Seed Capsules 500mg','Blood sugar support, lactation aid and cholesterol management.',149.00,199.00,'herbal','https://images.pexels.com/photos/6157068/pexels-photo-6157068.jpeg?w=400','Sale',FALSE,TRUE,140),
('Ajwain (Carom) Seed Extract 300mg','Digestive carminative for bloating, gas and acidity relief.',129.00,169.00,'herbal','https://images.pexels.com/photos/4033199/pexels-photo-4033199.jpeg?w=400',NULL,FALSE,TRUE,120),
('Kalonji (Black Seed) Oil 100ml','Nigella sativa oil with thymoquinone for immunity and inflammation.',399.00,529.00,'herbal','https://images.pexels.com/photos/4386433/pexels-photo-4386433.jpeg?w=400','New',TRUE,TRUE,75),
('Haridra (Turmeric) Ghrita 100g','Medicated turmeric ghee for anti-inflammatory and joint support.',349.00,469.00,'herbal','https://images.pexels.com/photos/6157070/pexels-photo-6157070.jpeg?w=400',NULL,FALSE,TRUE,50),
('Punarnava Mandur Tablets','Classical iron-based Ayurvedic formulation for anaemia and oedema.',199.00,259.00,'herbal','https://images.pexels.com/photos/3683080/pexels-photo-3683080.jpeg?w=400',NULL,FALSE,TRUE,60),
('Hingvastak Churna 100g','Classic digestive powder for Vata disorders, bloating and gas.',149.00,199.00,'herbal','https://images.pexels.com/photos/4110265/pexels-photo-4110265.jpeg?w=400',NULL,FALSE,TRUE,90),

-- ════════════ VITAMINS (40) ════════════
('Vitamin D3 + K2 2000IU Softgels','D3 with MK-7 K2 for bone, immune and cardiovascular health.',299.00,399.00,'vitamins','https://images.pexels.com/photos/3683088/pexels-photo-3683088.jpeg?w=400','New',TRUE,TRUE,200),
('Biotin 10000mcg Tablets','High-potency biotin for hair growth, skin and nail strength.',249.00,349.00,'vitamins','https://images.pexels.com/photos/3683090/pexels-photo-3683090.jpeg?w=400','Sale',TRUE,TRUE,175),
('Zinc Gluconate 50mg Tablets','Essential mineral for immune function and wound healing.',179.00,229.00,'vitamins','https://images.pexels.com/photos/3683092/pexels-photo-3683092.jpeg?w=400',NULL,FALSE,TRUE,250),
('Vitamin C 1000mg with Rose Hips','High-dose ascorbic acid with bioflavonoids. Immune booster.',219.00,299.00,'vitamins','https://images.pexels.com/photos/1132047/pexels-photo-1132047.jpeg?w=400','Best Seller',TRUE,TRUE,210),
('Magnesium Glycinate 400mg','Bioavailable magnesium for sleep quality and muscle relaxation.',359.00,479.00,'vitamins','https://images.pexels.com/photos/3683094/pexels-photo-3683094.jpeg?w=400','New',TRUE,TRUE,95),
('Vitamin B12 1500mcg Methylcobalamin','Active B12 for nerve health and energy metabolism.',229.00,299.00,'vitamins','https://images.pexels.com/photos/3683096/pexels-photo-3683096.jpeg?w=400',NULL,FALSE,TRUE,165),
('Iron Bisglycinate 25mg','Gentle non-constipating iron for anaemia and iron deficiency.',199.00,249.00,'vitamins','https://images.pexels.com/photos/3683100/pexels-photo-3683100.jpeg?w=400',NULL,FALSE,TRUE,140),
('Multivitamin + Multimineral Daily','Complete A-Z formula with 23 vitamins and minerals.',349.00,449.00,'vitamins','https://images.pexels.com/photos/3683102/pexels-photo-3683102.jpeg?w=400','Best Seller',TRUE,TRUE,300),
('Folate (Methylfolate) 400mcg','Active folate for pregnancy and cell division.',189.00,249.00,'vitamins','https://images.pexels.com/photos/3683104/pexels-photo-3683104.jpeg?w=400',NULL,FALSE,TRUE,120),
('Vitamin A Retinol 10000IU','Essential for vision, immune function and skin health.',199.00,259.00,'vitamins','https://images.pexels.com/photos/3683106/pexels-photo-3683106.jpeg?w=400',NULL,FALSE,TRUE,110),
('Vitamin E 400IU Mixed Tocopherols','Natural antioxidant for skin, heart and immune health.',229.00,299.00,'vitamins','https://images.pexels.com/photos/3683108/pexels-photo-3683108.jpeg?w=400',NULL,FALSE,TRUE,130),
('Vitamin B Complex (B1 B2 B3 B5 B6)','Complete B vitamin complex for energy and nerve health.',199.00,259.00,'vitamins','https://images.pexels.com/photos/3683110/pexels-photo-3683110.jpeg?w=400',NULL,FALSE,TRUE,185),
('Vitamin K2 MK-7 100mcg','Directs calcium to bones. Cardiovascular and bone protection.',279.00,369.00,'vitamins','https://images.pexels.com/photos/3683112/pexels-photo-3683112.jpeg?w=400','New',TRUE,TRUE,90),
('Selenium Yeast 200mcg','Antioxidant mineral for thyroid health and immunity.',179.00,229.00,'vitamins','https://images.pexels.com/photos/3683114/pexels-photo-3683114.jpeg?w=400',NULL,FALSE,TRUE,105),
('Chromium Picolinate 200mcg','Insulin sensitizer for blood sugar regulation and carb metabolism.',159.00,209.00,'vitamins','https://images.pexels.com/photos/3683116/pexels-photo-3683116.jpeg?w=400',NULL,FALSE,TRUE,95),
('Copper Gluconate 2mg','Essential trace mineral for iron metabolism and collagen synthesis.',149.00,199.00,'vitamins','https://images.pexels.com/photos/3683118/pexels-photo-3683118.jpeg?w=400',NULL,FALSE,TRUE,80),
('Manganese Bisglycinate 10mg','Bone formation, antioxidant defense and metabolic function.',159.00,209.00,'vitamins','https://images.pexels.com/photos/3683120/pexels-photo-3683120.jpeg?w=400',NULL,FALSE,TRUE,70),
('Iodine (Potassium Iodide) 150mcg','Thyroid hormone production and metabolic rate regulation.',149.00,189.00,'vitamins','https://images.pexels.com/photos/3683122/pexels-photo-3683122.jpeg?w=400',NULL,FALSE,TRUE,115),
('Calcium Citrate 500mg + D3','Highly absorbable calcium with D3 for strong bones and teeth.',249.00,329.00,'vitamins','https://images.pexels.com/photos/3683124/pexels-photo-3683124.jpeg?w=400',NULL,FALSE,TRUE,160),
('CoQ10 Ubiquinol 100mg','Bioactive CoQ10 for cellular energy, heart health and anti-aging.',399.00,529.00,'vitamins','https://images.pexels.com/photos/3683126/pexels-photo-3683126.jpeg?w=400','Best Seller',TRUE,TRUE,85),
('Vitamin B1 Thiamine 100mg','Nerve function, energy metabolism and carbohydrate processing.',149.00,189.00,'vitamins','https://images.pexels.com/photos/3683128/pexels-photo-3683128.jpeg?w=400',NULL,FALSE,TRUE,90),
('Vitamin B3 Niacin 500mg (Flush-Free)','Cholesterol management, skin health and energy production.',179.00,239.00,'vitamins','https://images.pexels.com/photos/3683130/pexels-photo-3683130.jpeg?w=400',NULL,FALSE,TRUE,80),
('Vitamin B5 Pantothenic Acid 500mg','Adrenal support, energy metabolism and wound healing.',169.00,219.00,'vitamins','https://images.pexels.com/photos/3683132/pexels-photo-3683132.jpeg?w=400',NULL,FALSE,TRUE,75),
('Vitamin B6 P5P 25mg','Active pyridoxal-5-phosphate for PMS, mood and protein metabolism.',189.00,249.00,'vitamins','https://images.pexels.com/photos/3683134/pexels-photo-3683134.jpeg?w=400',NULL,FALSE,TRUE,95),
('Riboflavin (B2) 100mg','Energy production, migraine prevention and antioxidant function.',149.00,189.00,'vitamins','https://images.pexels.com/photos/3683136/pexels-photo-3683136.jpeg?w=400',NULL,FALSE,TRUE,70),
('Inositol (Myo-Inositol) 2000mg','PCOS support, mental health and insulin sensitivity.',349.00,459.00,'vitamins','https://images.pexels.com/photos/3683138/pexels-photo-3683138.jpeg?w=400','New',TRUE,TRUE,100),
('Choline Bitartrate 500mg','Liver health, brain function and fat metabolism support.',199.00,259.00,'vitamins','https://images.pexels.com/photos/3683140/pexels-photo-3683140.jpeg?w=400',NULL,FALSE,TRUE,80),
('Alpha Lipoic Acid 600mg','Universal antioxidant for nerve health, blood sugar and anti-aging.',299.00,399.00,'vitamins','https://images.pexels.com/photos/3683142/pexels-photo-3683142.jpeg?w=400','Sale',TRUE,TRUE,90),
('NAC N-Acetyl Cysteine 600mg','Glutathione precursor for liver detox, respiratory and immune health.',279.00,369.00,'vitamins','https://images.pexels.com/photos/3683144/pexels-photo-3683144.jpeg?w=400','New',TRUE,TRUE,75),
('Berberine HCl 500mg','Blood sugar, cholesterol and gut microbiome regulation.',329.00,429.00,'vitamins','https://images.pexels.com/photos/3683146/pexels-photo-3683146.jpeg?w=400','Best Seller',TRUE,TRUE,110),
('Quercetin 500mg with Bromelain','Anti-inflammatory flavonoid with enzyme for allergy and immunity.',299.00,399.00,'vitamins','https://images.pexels.com/photos/3683148/pexels-photo-3683148.jpeg?w=400',NULL,FALSE,TRUE,85),
('Resveratrol 500mg','Powerful polyphenol from red grapes for anti-aging and heart health.',349.00,469.00,'vitamins','https://images.pexels.com/photos/3683150/pexels-photo-3683150.jpeg?w=400','New',TRUE,TRUE,65),
('GABA 500mg','Calming neurotransmitter for anxiety reduction and better sleep.',229.00,299.00,'vitamins','https://images.pexels.com/photos/3683152/pexels-photo-3683152.jpeg?w=400',NULL,FALSE,TRUE,90),
('Melatonin 5mg','Sleep cycle regulator for insomnia, jet lag and shift work.',149.00,199.00,'vitamins','https://images.pexels.com/photos/3683154/pexels-photo-3683154.jpeg?w=400','Sale',FALSE,TRUE,150),
('5-HTP 100mg','Serotonin precursor for mood support, sleep and appetite control.',229.00,299.00,'vitamins','https://images.pexels.com/photos/3683156/pexels-photo-3683156.jpeg?w=400',NULL,FALSE,TRUE,80),
('L-Theanine 200mg','Calming amino acid for focus, stress relief without drowsiness.',199.00,259.00,'vitamins','https://images.pexels.com/photos/3683158/pexels-photo-3683158.jpeg?w=400',NULL,FALSE,TRUE,105),
('Vitamin C Liposomal 1000mg','High-absorption liposomal Vitamin C for superior bioavailability.',549.00,729.00,'vitamins','https://images.pexels.com/photos/3683160/pexels-photo-3683160.jpeg?w=400','Best Seller',TRUE,TRUE,70),
('Zinc + Copper Balance 15mg','Optimal zinc-copper ratio for immune function and antioxidant activity.',179.00,239.00,'vitamins','https://images.pexels.com/photos/3683162/pexels-photo-3683162.jpeg?w=400',NULL,FALSE,TRUE,95),
('Prenatal Vitamins Complete','Comprehensive prenatal formula with DHA, iron, folate and iodine.',499.00,659.00,'vitamins','https://images.pexels.com/photos/3683164/pexels-photo-3683164.jpeg?w=400','New',TRUE,TRUE,85),
('Senior Multivitamin 50+ Formula','Age-specific formula with higher B12, D3 and joint support nutrients.',399.00,529.00,'vitamins','https://images.pexels.com/photos/3683166/pexels-photo-3683166.jpeg?w=400',NULL,FALSE,TRUE,75),

-- ════════════ NUTRITION (40) ════════════
('Omega-3 Fish Oil 1000mg','EPA 180mg + DHA 120mg. Molecularly distilled, mercury-free.',449.00,599.00,'nutrition','https://images.pexels.com/photos/8844388/pexels-photo-8844388.jpeg?w=400','Sale',TRUE,TRUE,120),
('Probiotic 10 Billion CFU','Multi-strain Lactobacillus & Bifidobacterium for gut health.',399.00,499.00,'nutrition','https://images.pexels.com/photos/4386467/pexels-photo-4386467.jpeg?w=400',NULL,FALSE,TRUE,80),
('Whey Protein Isolate 1kg Unflavored','90% protein. Zero sugar, zero fillers. Instantized for smooth mixing.',1499.00,1999.00,'nutrition','https://images.pexels.com/photos/3076516/pexels-photo-3076516.jpeg?w=400','Sale',TRUE,TRUE,45),
('Plant-Based Protein Powder 500g','Pea + brown rice. 22g protein per serving. Vegan and dairy-free.',899.00,1199.00,'nutrition','https://images.pexels.com/photos/3970338/pexels-photo-3970338.jpeg?w=400','New',TRUE,TRUE,60),
('Collagen Peptides Powder 200g','Hydrolyzed Type I & III collagen for skin, joints and hair.',649.00,849.00,'nutrition','https://images.pexels.com/photos/3865540/pexels-photo-3865540.jpeg?w=400','Best Seller',TRUE,TRUE,75),
('Creatine Monohydrate 250g','Micronized creatine for strength, power and muscle recovery.',599.00,799.00,'nutrition','https://images.pexels.com/photos/3837781/pexels-photo-3837781.jpeg?w=400',NULL,FALSE,TRUE,90),
('BCAA 2:1:1 Powder 200g','Leucine, Isoleucine, Valine for muscle recovery and protein synthesis.',499.00,649.00,'nutrition','https://images.pexels.com/photos/3837786/pexels-photo-3837786.jpeg?w=400','Sale',FALSE,TRUE,85),
('Casein Protein 1kg Chocolate','Slow-release micellar casein for overnight muscle repair and growth.',1299.00,1699.00,'nutrition','https://images.pexels.com/photos/4397836/pexels-photo-4397836.jpeg?w=400','New',TRUE,TRUE,40),
('Egg White Protein Powder 500g','Pure egg albumen protein. Complete amino acid profile. No cholesterol.',899.00,1199.00,'nutrition','https://images.pexels.com/photos/4397838/pexels-photo-4397838.jpeg?w=400',NULL,FALSE,TRUE,55),
('Mass Gainer 3kg Vanilla','High-calorie formula with 60g protein and 250g carbs per serving.',2999.00,3999.00,'nutrition','https://images.pexels.com/photos/4397840/pexels-photo-4397840.jpeg?w=400','Best Seller',TRUE,TRUE,25),
('Krill Oil 500mg','Omega-3 with astaxanthin. Superior absorption vs fish oil.',599.00,799.00,'nutrition','https://images.pexels.com/photos/8844392/pexels-photo-8844392.jpeg?w=400','New',TRUE,TRUE,60),
('Flaxseed Oil 1000mg','Plant-based ALA omega-3 for heart health and inflammation.',299.00,399.00,'nutrition','https://images.pexels.com/photos/8844396/pexels-photo-8844396.jpeg?w=400',NULL,FALSE,TRUE,90),
('Spirulina Powder 200g','Complete protein superfood with iron, B12 and antioxidants.',349.00,469.00,'nutrition','https://images.pexels.com/photos/3879484/pexels-photo-3879484.jpeg?w=400','Sale',TRUE,TRUE,80),
('Chlorella Tablets 500mg','Detoxifying green algae with chlorophyll and complete protein.',299.00,399.00,'nutrition','https://images.pexels.com/photos/3879490/pexels-photo-3879490.jpeg?w=400',NULL,FALSE,TRUE,70),
('Maca Root Powder 200g','Peruvian adaptogen for energy, libido and hormonal balance.',349.00,459.00,'nutrition','https://images.pexels.com/photos/3879498/pexels-photo-3879498.jpeg?w=400',NULL,FALSE,TRUE,65),
('Digestive Enzyme Complex','Multi-enzyme formula for better nutrient absorption and digestion.',349.00,449.00,'nutrition','https://images.pexels.com/photos/4386466/pexels-photo-4386466.jpeg?w=400','New',TRUE,TRUE,75),
('Probiotic 50 Billion CFU 10 Strains','High-potency multi-strain probiotic for serious gut restoration.',699.00,899.00,'nutrition','https://images.pexels.com/photos/4386464/pexels-photo-4386464.jpeg?w=400','Best Seller',TRUE,TRUE,50),
('Prebiotic Fiber Inulin 200g','Chicory root inulin to feed beneficial gut bacteria.',299.00,399.00,'nutrition','https://images.pexels.com/photos/4386462/pexels-photo-4386462.jpeg?w=400',NULL,FALSE,TRUE,80),
('Glutamine Powder 250g','L-Glutamine for gut healing, muscle recovery and immune support.',499.00,649.00,'nutrition','https://images.pexels.com/photos/3837790/pexels-photo-3837790.jpeg?w=400',NULL,FALSE,TRUE,70),
('Beta-Alanine 3200mg','Carnosine booster for endurance, reduced fatigue and workout performance.',399.00,529.00,'nutrition','https://images.pexels.com/photos/3837795/pexels-photo-3837795.jpeg?w=400','Sale',FALSE,TRUE,60),
('Citrulline Malate 2:1 Powder 200g','Pre-workout pump and endurance enhancer. Reduces muscle soreness.',499.00,649.00,'nutrition','https://images.pexels.com/photos/3837800/pexels-photo-3837800.jpeg?w=400',NULL,FALSE,TRUE,65),
('Arginine AKG 3000mg','Nitric oxide precursor for blood flow, pump and muscle growth.',449.00,589.00,'nutrition','https://images.pexels.com/photos/3837805/pexels-photo-3837805.jpeg?w=400',NULL,FALSE,TRUE,55),
('Pre-Workout Energy Complex','Caffeine + Beta-Alanine + Creatine blend for explosive workouts.',699.00,899.00,'nutrition','https://images.pexels.com/photos/3837810/pexels-photo-3837810.jpeg?w=400','Best Seller',TRUE,TRUE,80),
('Post-Workout Recovery Blend','Whey + BCAA + Glutamine for optimal recovery and muscle repair.',799.00,1049.00,'nutrition','https://images.pexels.com/photos/3837815/pexels-photo-3837815.jpeg?w=400','New',TRUE,TRUE,50),
('Electrolyte Hydration Powder','Sodium, potassium, magnesium blend for hydration and performance.',349.00,449.00,'nutrition','https://images.pexels.com/photos/3837820/pexels-photo-3837820.jpeg?w=400',NULL,FALSE,TRUE,100),
('MCT Oil 500ml','Medium chain triglycerides for ketogenic diet, energy and fat burn.',699.00,899.00,'nutrition','https://images.pexels.com/photos/4397844/pexels-photo-4397844.jpeg?w=400','Sale',TRUE,TRUE,60),
('CLA 1000mg Softgels','Conjugated linoleic acid for body composition and fat loss support.',449.00,589.00,'nutrition','https://images.pexels.com/photos/4397848/pexels-photo-4397848.jpeg?w=400',NULL,FALSE,TRUE,70),
('Protein Bar Chocolate Peanut 60g','25g protein, 5g sugar. High-protein snack for on-the-go nutrition.',99.00,129.00,'nutrition','https://images.pexels.com/photos/4397852/pexels-photo-4397852.jpeg?w=400','Best Seller',TRUE,TRUE,200),
('Greens Superfood Powder 200g','25+ vegetables, fruits and algae in one daily serving.',699.00,899.00,'nutrition','https://images.pexels.com/photos/3879502/pexels-photo-3879502.jpeg?w=400','New',TRUE,TRUE,55),
('Colostrum Powder 100g','Bovine colostrum with immunoglobulins for gut and immune health.',799.00,1049.00,'nutrition','https://images.pexels.com/photos/4397856/pexels-photo-4397856.jpeg?w=400',NULL,FALSE,TRUE,40),
('Bone Broth Protein 300g','Hydrolyzed bone broth with collagen, glycine and glucosamine.',699.00,899.00,'nutrition','https://images.pexels.com/photos/4397860/pexels-photo-4397860.jpeg?w=400',NULL,FALSE,TRUE,45),
('Psyllium Husk Powder 200g','Soluble fiber for cholesterol, blood sugar and bowel regularity.',199.00,269.00,'nutrition','https://images.pexels.com/photos/4386460/pexels-photo-4386460.jpeg?w=400','Sale',FALSE,TRUE,120),
('Digestive Bitters Tincture 50ml','Herbal bitters for digestive enzyme stimulation and liver support.',249.00,329.00,'nutrition','https://images.pexels.com/photos/4386458/pexels-photo-4386458.jpeg?w=400',NULL,FALSE,TRUE,60),
('Activated Charcoal Capsules 500mg','Detox supplement for gas, bloating and toxin binding.',199.00,259.00,'nutrition','https://images.pexels.com/photos/4386456/pexels-photo-4386456.jpeg?w=400',NULL,FALSE,TRUE,85),
('Lecithin Granules 200g','Soy lecithin for liver health, cholesterol and brain function.',299.00,399.00,'nutrition','https://images.pexels.com/photos/4397864/pexels-photo-4397864.jpeg?w=400',NULL,FALSE,TRUE,65),
('Rice Bran Oil 1L','Heart-healthy cooking oil rich in oryzanol and vitamin E.',299.00,389.00,'nutrition','https://images.pexels.com/photos/4397868/pexels-photo-4397868.jpeg?w=400',NULL,FALSE,TRUE,80),
('Apple Cider Vinegar Capsules 500mg','Acetic acid for blood sugar, weight management and gut health.',199.00,259.00,'nutrition','https://images.pexels.com/photos/4397872/pexels-photo-4397872.jpeg?w=400','Sale',FALSE,TRUE,130),
('Wheat Germ Oil Softgels 1000mg','Natural vitamin E and octacosanol for endurance and skin health.',249.00,329.00,'nutrition','https://images.pexels.com/photos/4397876/pexels-photo-4397876.jpeg?w=400',NULL,FALSE,TRUE,70),
('Evening Primrose Oil 1000mg','GLA-rich oil for hormonal balance, skin health and PMS relief.',349.00,459.00,'nutrition','https://images.pexels.com/photos/4397880/pexels-photo-4397880.jpeg?w=400',NULL,FALSE,TRUE,75),
('Glucosamine + Chondroitin + MSM','Joint support triple formula for cartilage repair and mobility.',449.00,589.00,'nutrition','https://images.pexels.com/photos/4386454/pexels-photo-4386454.jpeg?w=400','Best Seller',TRUE,TRUE,90),

-- ════════════ SKINCARE (40) ════════════
('Neem Tulsi Face Wash 100ml','Antibacterial neem and tulsi for acne-prone skin.',149.00,199.00,'skincare','https://images.pexels.com/photos/3762874/pexels-photo-3762874.jpeg?w=400','Herbal',FALSE,TRUE,300),
('Aloe Vera Gel 200g Pure','Cold-processed aloe vera for soothing, sunburn and hair care.',199.00,249.00,'skincare','https://images.pexels.com/photos/4041392/pexels-photo-4041392.jpeg?w=400','Herbal',FALSE,TRUE,220),
('SPF 50 Sunscreen Lotion 100ml','Broad spectrum UVA/UVB. Lightweight and water resistant.',249.00,329.00,'skincare','https://images.pexels.com/photos/3762876/pexels-photo-3762876.jpeg?w=400','Best Seller',TRUE,TRUE,185),
('Hyaluronic Acid Serum 30ml','2% HA with Vitamin B5 for deep hydration and dewy skin.',449.00,599.00,'skincare','https://images.pexels.com/photos/3762878/pexels-photo-3762878.jpeg?w=400','New',TRUE,TRUE,95),
('Salicylic Acid 2% Face Wash 100ml','BHA exfoliant for blackheads and pore-minimizing.',189.00,249.00,'skincare','https://images.pexels.com/photos/3762880/pexels-photo-3762880.jpeg?w=400',NULL,FALSE,TRUE,130),
('Kojic Acid + Niacinamide Cream 50g','Brightening formula for dark spots and hyperpigmentation.',379.00,499.00,'skincare','https://images.pexels.com/photos/4041394/pexels-photo-4041394.jpeg?w=400','Sale',FALSE,TRUE,70),
('Retinol 0.5% Night Cream 50g','Anti-aging retinol for wrinkles, fine lines and skin renewal.',549.00,729.00,'skincare','https://images.pexels.com/photos/3762882/pexels-photo-3762882.jpeg?w=400','Best Seller',TRUE,TRUE,80),
('Vitamin C Brightening Serum 30ml','Stable ascorbic acid serum for radiance and dark spot reduction.',499.00,659.00,'skincare','https://images.pexels.com/photos/4041396/pexels-photo-4041396.jpeg?w=400','New',TRUE,TRUE,90),
('Niacinamide 10% + Zinc 1% Serum','Minimises pores, controls oil and improves uneven skin tone.',399.00,529.00,'skincare','https://images.pexels.com/photos/3762884/pexels-photo-3762884.jpeg?w=400','Best Seller',TRUE,TRUE,110),
('AHA BHA Chemical Exfoliant Peel','Glycolic and salicylic acid blend for smooth, glowing skin.',449.00,589.00,'skincare','https://images.pexels.com/photos/3762886/pexels-photo-3762886.jpeg?w=400','Sale',TRUE,TRUE,65),
('Ceramide Moisturizer 50ml','Barrier repair cream with ceramides, hyaluronic acid and niacinamide.',499.00,659.00,'skincare','https://images.pexels.com/photos/3762888/pexels-photo-3762888.jpeg?w=400','New',TRUE,TRUE,85),
('Tea Tree Oil 10ml Pure','100% pure Melaleuca for acne, fungal infections and wound care.',199.00,259.00,'skincare','https://images.pexels.com/photos/4041398/pexels-photo-4041398.jpeg?w=400',NULL,FALSE,TRUE,150),
('Rose Water Toner 200ml','Pure Rosa damascena for pH balance, hydration and freshness.',149.00,199.00,'skincare','https://images.pexels.com/photos/3762890/pexels-photo-3762890.jpeg?w=400','Herbal',FALSE,TRUE,200),
('Charcoal Detox Face Mask 100g','Activated charcoal with kaolin clay for deep pore cleansing.',249.00,329.00,'skincare','https://images.pexels.com/photos/4041400/pexels-photo-4041400.jpeg?w=400',NULL,FALSE,TRUE,120),
('Multani Mitti (Fuller\'s Earth) 200g','Natural clay for oil control, tan removal and skin brightening.',99.00,139.00,'skincare','https://images.pexels.com/photos/3762892/pexels-photo-3762892.jpeg?w=400','Herbal',FALSE,TRUE,250),
('Under Eye Cream 15ml','Peptide-rich cream for dark circles, puffiness and fine lines.',349.00,469.00,'skincare','https://images.pexels.com/photos/4041402/pexels-photo-4041402.jpeg?w=400','New',TRUE,TRUE,75),
('Lip Balm SPF 15 Berry 4g','Moisturizing lip protection with shea butter and SPF.',89.00,119.00,'skincare','https://images.pexels.com/photos/3762894/pexels-photo-3762894.jpeg?w=400',NULL,FALSE,TRUE,300),
('Body Butter Cocoa & Shea 200g','Rich body moisturizer for dry skin, stretch marks and softness.',299.00,399.00,'skincare','https://images.pexels.com/photos/4041404/pexels-photo-4041404.jpeg?w=400',NULL,FALSE,TRUE,140),
('Anti-Dandruff Shampoo 200ml','Ketoconazole 1% or zinc pyrithione for scalp health.',299.00,399.00,'skincare','https://images.pexels.com/photos/3762896/pexels-photo-3762896.jpeg?w=400','Sale',FALSE,TRUE,160),
('Hair Growth Serum 50ml','Minoxidil-alternative peptides + biotin for hair regrowth.',699.00,929.00,'skincare','https://images.pexels.com/photos/4041406/pexels-photo-4041406.jpeg?w=400','Best Seller',TRUE,TRUE,60),
('Argan Oil Hair Treatment 100ml','Moroccan argan oil for frizz control, shine and split ends.',399.00,529.00,'skincare','https://images.pexels.com/photos/3762898/pexels-photo-3762898.jpeg?w=400',NULL,FALSE,TRUE,85),
('Derma Roller 0.5mm','Microneedling roller for collagen induction and serum absorption.',349.00,469.00,'skincare','https://images.pexels.com/photos/4041408/pexels-photo-4041408.jpeg?w=400','New',TRUE,TRUE,50),
('Glycerin Moisturizing Lotion 200ml','Lightweight humectant lotion for all skin types and daily use.',149.00,199.00,'skincare','https://images.pexels.com/photos/3762900/pexels-photo-3762900.jpeg?w=400',NULL,FALSE,TRUE,220),
('Azelaic Acid 10% Cream 30g','Gentle acid for rosacea, acne and skin tone evening.',399.00,529.00,'skincare','https://images.pexels.com/photos/4041410/pexels-photo-4041410.jpeg?w=400','New',TRUE,TRUE,65),
('Benzoyl Peroxide 2.5% Gel 30g','Acne-fighting antibacterial gel that kills P. acnes bacteria.',199.00,259.00,'skincare','https://images.pexels.com/photos/3762902/pexels-photo-3762902.jpeg?w=400',NULL,FALSE,TRUE,100),
('Zinc Oxide Sunscreen SPF 30','Mineral sunscreen with non-nano zinc for sensitive skin.',299.00,399.00,'skincare','https://images.pexels.com/photos/3762904/pexels-photo-3762904.jpeg?w=400',NULL,FALSE,TRUE,90),
('Lactic Acid 5% Toner 100ml','Gentle AHA exfoliant for smooth texture and brightness.',349.00,459.00,'skincare','https://images.pexels.com/photos/4041412/pexels-photo-4041412.jpeg?w=400','Sale',FALSE,TRUE,75),
('Peptide Eye Serum 15ml','Matrixyl 3000 and argireline for anti-wrinkle eye treatment.',549.00,729.00,'skincare','https://images.pexels.com/photos/3762906/pexels-photo-3762906.jpeg?w=400','New',TRUE,TRUE,55),
('Snail Mucin Essence 100ml','Filtered snail secretion for repair, hydration and brightening.',449.00,589.00,'skincare','https://images.pexels.com/photos/4041414/pexels-photo-4041414.jpeg?w=400','Best Seller',TRUE,TRUE,70),
('Centella Asiatica Cream 50ml','Cica cream for barrier repair, redness and sensitive skin.',399.00,529.00,'skincare','https://images.pexels.com/photos/3762908/pexels-photo-3762908.jpeg?w=400',NULL,FALSE,TRUE,80),
('Sunflower Seed Oil 100ml','Lightweight non-comedogenic oil for dry skin and barrier repair.',199.00,259.00,'skincare','https://images.pexels.com/photos/4041416/pexels-photo-4041416.jpeg?w=400',NULL,FALSE,TRUE,110),
('Foot Cream Urea 25% 75g','High-strength urea for cracked heels, dry and calloused feet.',249.00,329.00,'skincare','https://images.pexels.com/photos/3762910/pexels-photo-3762910.jpeg?w=400','Sale',FALSE,TRUE,95),
('Hand Cream Intensive 75ml','Rich moisturizing hand cream with shea butter and glycerin.',149.00,199.00,'skincare','https://images.pexels.com/photos/4041418/pexels-photo-4041418.jpeg?w=400',NULL,FALSE,TRUE,180),
('Micellar Water 200ml','Gentle makeup remover and cleanser for all skin types.',179.00,229.00,'skincare','https://images.pexels.com/photos/3762912/pexels-photo-3762912.jpeg?w=400',NULL,FALSE,TRUE,165),
('Biotin Hair Supplement Gummies','Delicious biotin gummies for hair and nail growth.',299.00,399.00,'skincare','https://images.pexels.com/photos/4041420/pexels-photo-4041420.jpeg?w=400','Best Seller',TRUE,TRUE,130),
('Stretch Mark Cream 100ml','Shea butter and hyaluronic acid for stretch mark prevention.',299.00,399.00,'skincare','https://images.pexels.com/photos/3762914/pexels-photo-3762914.jpeg?w=400',NULL,FALSE,TRUE,85),
('Collagen Face Cream 50g','Marine collagen cream for plumping, firming and anti-aging.',449.00,589.00,'skincare','https://images.pexels.com/photos/4041422/pexels-photo-4041422.jpeg?w=400','New',TRUE,TRUE,70),
('Pimple Patch Hydrocolloid 36pc','Invisible blemish patches that absorb oil and flatten pimples.',199.00,259.00,'skincare','https://images.pexels.com/photos/3762916/pexels-photo-3762916.jpeg?w=400','Best Seller',TRUE,TRUE,200),
('Scar Gel Silicone 15g','Medical-grade silicone gel for scar reduction and smoothing.',399.00,529.00,'skincare','https://images.pexels.com/photos/4041424/pexels-photo-4041424.jpeg?w=400',NULL,FALSE,TRUE,60),
('Rosehip Seed Oil 30ml','Vitamin A and C rich oil for scars, anti-aging and brightening.',349.00,459.00,'skincare','https://images.pexels.com/photos/3762918/pexels-photo-3762918.jpeg?w=400','Sale',TRUE,TRUE,80),

-- ════════════ MEDICINES (40) ════════════
('Paracetamol IP 500mg Strip of 10','Analgesic and antipyretic for fever and pain.',35.00,55.00,'medicines','https://images.pexels.com/photos/4386434/pexels-photo-4386434.jpeg?w=400',NULL,FALSE,TRUE,1000),
('Cetirizine Hydrochloride 10mg','Non-drowsy antihistamine for rhinitis and urticaria.',28.00,55.00,'medicines','https://images.pexels.com/photos/4386436/pexels-photo-4386436.jpeg?w=400',NULL,FALSE,TRUE,800),
('Azithromycin 500mg Pack of 3','Broad spectrum antibiotic for respiratory infections.',145.00,185.00,'medicines','https://images.pexels.com/photos/4386438/pexels-photo-4386438.jpeg?w=400',NULL,FALSE,TRUE,200),
('Metformin 500mg Strip of 10','First-line anti-diabetic for Type 2 diabetes management.',42.00,55.00,'medicines','https://images.pexels.com/photos/4386440/pexels-photo-4386440.jpeg?w=400',NULL,FALSE,TRUE,500),
('Pantoprazole 40mg Tablets','PPI for acid reflux, GERD and peptic ulcer.',65.00,85.00,'medicines','https://images.pexels.com/photos/4386442/pexels-photo-4386442.jpeg?w=400',NULL,FALSE,TRUE,400),
('Levocetirizine 5mg + Montelukast 10mg','Combination antiallergic for rhinitis and bronchospasm.',89.00,115.00,'medicines','https://images.pexels.com/photos/4386444/pexels-photo-4386444.jpeg?w=400',NULL,FALSE,TRUE,300),
('ORS Electrolyte Sachets Pack of 10','WHO rehydration salts for dehydration and diarrhoea.',55.00,60.00,'medicines','https://images.pexels.com/photos/4386446/pexels-photo-4386446.jpeg?w=400',NULL,FALSE,TRUE,600),
('Ibuprofen 400mg Tablets','NSAID for pain, inflammation, fever and menstrual cramps.',35.00,55.00,'medicines','https://images.pexels.com/photos/4386448/pexels-photo-4386448.jpeg?w=400',NULL,FALSE,TRUE,700),
('Amoxicillin 500mg Capsules','Broad spectrum penicillin antibiotic for bacterial infections.',85.00,109.00,'medicines','https://images.pexels.com/photos/4386450/pexels-photo-4386450.jpeg?w=400',NULL,FALSE,TRUE,300),
('Omeprazole 20mg Capsules','PPI for stomach acid reduction, heartburn and ulcers.',55.00,75.00,'medicines','https://images.pexels.com/photos/4386452/pexels-photo-4386452.jpeg?w=400',NULL,FALSE,TRUE,450),
('Atorvastatin 10mg Tablets','Statin for cholesterol reduction and cardiovascular risk.',89.00,119.00,'medicines','https://images.pexels.com/photos/3683168/pexels-photo-3683168.jpeg?w=400',NULL,FALSE,TRUE,350),
('Amlodipine 5mg Tablets','Calcium channel blocker for hypertension and angina.',45.00,65.00,'medicines','https://images.pexels.com/photos/3683170/pexels-photo-3683170.jpeg?w=400',NULL,FALSE,TRUE,400),
('Metoprolol Succinate 50mg','Beta-blocker for blood pressure, angina and heart failure.',75.00,99.00,'medicines','https://images.pexels.com/photos/3683172/pexels-photo-3683172.jpeg?w=400',NULL,FALSE,TRUE,300),
('Losartan Potassium 50mg','ARB for hypertension, diabetic nephropathy and heart failure.',69.00,89.00,'medicines','https://images.pexels.com/photos/3683174/pexels-photo-3683174.jpeg?w=400',NULL,FALSE,TRUE,320),
('Glimepiride 2mg Tablets','Sulfonylurea for blood sugar control in Type 2 diabetes.',55.00,75.00,'medicines','https://images.pexels.com/photos/3683176/pexels-photo-3683176.jpeg?w=400',NULL,FALSE,TRUE,280),
('Levothyroxine 50mcg Tablets','Thyroid hormone replacement for hypothyroidism.',45.00,65.00,'medicines','https://images.pexels.com/photos/3683178/pexels-photo-3683178.jpeg?w=400',NULL,FALSE,TRUE,250),
('Doxycycline 100mg Capsules','Tetracycline antibiotic for acne, Lyme disease and infections.',89.00,119.00,'medicines','https://images.pexels.com/photos/3683180/pexels-photo-3683180.jpeg?w=400',NULL,FALSE,TRUE,200),
('Fluconazole 150mg Single Dose','Antifungal for vaginal candidiasis and oral thrush.',65.00,85.00,'medicines','https://images.pexels.com/photos/3683182/pexels-photo-3683182.jpeg?w=400',NULL,FALSE,TRUE,180),
('Clonazepam 0.5mg Tablets','Benzodiazepine for anxiety disorders and panic attacks.',55.00,75.00,'medicines','https://images.pexels.com/photos/3683184/pexels-photo-3683184.jpeg?w=400',NULL,FALSE,TRUE,150),
('Sertraline 50mg Tablets','SSRI antidepressant for depression, OCD and anxiety.',79.00,105.00,'medicines','https://images.pexels.com/photos/3683186/pexels-photo-3683186.jpeg?w=400',NULL,FALSE,TRUE,160),
('Montelukast 10mg Tablets','Leukotriene antagonist for asthma and allergic rhinitis.',75.00,99.00,'medicines','https://images.pexels.com/photos/3683188/pexels-photo-3683188.jpeg?w=400',NULL,FALSE,TRUE,220),
('Salbutamol Inhaler 100mcg','Bronchodilator for asthma and COPD relief. 200 doses.',189.00,249.00,'medicines','https://images.pexels.com/photos/3825588/pexels-photo-3825588.jpeg?w=400',NULL,FALSE,TRUE,120),
('Budesonide Nasal Spray 64mcg','Corticosteroid nasal spray for allergic rhinitis and sinusitis.',249.00,329.00,'medicines','https://images.pexels.com/photos/3825590/pexels-photo-3825590.jpeg?w=400',NULL,FALSE,TRUE,100),
('Diclofenac Gel 1% 30g','Topical NSAID for joint pain, sprains and muscle aches.',89.00,119.00,'medicines','https://images.pexels.com/photos/4386468/pexels-photo-4386468.jpeg?w=400',NULL,FALSE,TRUE,300),
('Betamethasone Cream 0.1% 15g','Topical steroid for eczema, psoriasis and skin inflammation.',65.00,85.00,'medicines','https://images.pexels.com/photos/4386470/pexels-photo-4386470.jpeg?w=400',NULL,FALSE,TRUE,200),
('Mupirocin Ointment 2% 5g','Antibacterial ointment for impetigo, cuts and skin infections.',79.00,99.00,'medicines','https://images.pexels.com/photos/4386472/pexels-photo-4386472.jpeg?w=400',NULL,FALSE,TRUE,180),
('Clotrimazole Cream 1% 15g','Antifungal cream for ringworm, athlete\'s foot and candida.',55.00,75.00,'medicines','https://images.pexels.com/photos/4386474/pexels-photo-4386474.jpeg?w=400',NULL,FALSE,TRUE,250),
('Permethrin Cream 5% 30g','Topical scabicide and pediculicide for scabies treatment.',129.00,169.00,'medicines','https://images.pexels.com/photos/4386476/pexels-photo-4386476.jpeg?w=400',NULL,FALSE,TRUE,120),
('Loperamide 2mg Capsules','Antidiarrhoeal for acute and traveller\'s diarrhoea.',35.00,55.00,'medicines','https://images.pexels.com/photos/3683190/pexels-photo-3683190.jpeg?w=400',NULL,FALSE,TRUE,400),
('Domperidone 10mg Tablets','Antiemetic and prokinetic for nausea, vomiting and gastroparesis.',39.00,55.00,'medicines','https://images.pexels.com/photos/3683192/pexels-photo-3683192.jpeg?w=400',NULL,FALSE,TRUE,350),
('Ondansetron 4mg Tablets','5-HT3 antagonist for chemotherapy-induced and post-op nausea.',89.00,119.00,'medicines','https://images.pexels.com/photos/3683194/pexels-photo-3683194.jpeg?w=400',NULL,FALSE,TRUE,180),
('Cough Syrup Dextromethorphan 100ml','Non-narcotic cough suppressant for dry irritating cough.',89.00,119.00,'medicines','https://images.pexels.com/photos/4386478/pexels-photo-4386478.jpeg?w=400',NULL,FALSE,TRUE,300),
('Ambroxol Expectorant Syrup 100ml','Mucolytic for productive cough, bronchitis and COPD.',79.00,105.00,'medicines','https://images.pexels.com/photos/4386480/pexels-photo-4386480.jpeg?w=400',NULL,FALSE,TRUE,280),
('Chlorhexidine Mouthwash 200ml','Antibacterial oral rinse for gum disease and post-surgery.',99.00,129.00,'medicines','https://images.pexels.com/photos/3786762/pexels-photo-3786762.jpeg?w=400',NULL,FALSE,TRUE,200),
('Povidone Iodine Solution 100ml','Broad-spectrum antiseptic for wound care and surgical prep.',89.00,119.00,'medicines','https://images.pexels.com/photos/4386482/pexels-photo-4386482.jpeg?w=400',NULL,FALSE,TRUE,250),
('Silver Sulfadiazine Cream 1% 25g','Burn and wound cream with antimicrobial silver sulfadiazine.',129.00,169.00,'medicines','https://images.pexels.com/photos/4386484/pexels-photo-4386484.jpeg?w=400',NULL,FALSE,TRUE,100),
('Calcium Carbonate + D3 Tablets','Antacid and calcium supplement for heartburn and bone health.',55.00,75.00,'medicines','https://images.pexels.com/photos/3683196/pexels-photo-3683196.jpeg?w=400',NULL,FALSE,TRUE,400),
('Ranitidine 150mg Tablets','H2 blocker for acid indigestion and peptic ulcer disease.',35.00,55.00,'medicines','https://images.pexels.com/photos/3683198/pexels-photo-3683198.jpeg?w=400',NULL,FALSE,TRUE,350),
('Tramadol 50mg Capsules','Opioid analgesic for moderate to severe acute pain management.',89.00,115.00,'medicines','https://images.pexels.com/photos/4386486/pexels-photo-4386486.jpeg?w=400',NULL,FALSE,TRUE,100),
('First Aid Kit Complete 25 Items','Comprehensive emergency kit with bandages, antiseptics and tools.',499.00,699.00,'medicines','https://images.pexels.com/photos/3985163/pexels-photo-3985163.jpeg?w=400','Best Seller',TRUE,TRUE,80),

-- ════════════ DEVICES (40) ════════════
('Digital Clinical Thermometer','Fast 60-second reading. Fever alert beep. Flexible tip.',299.00,399.00,'devices','https://images.pexels.com/photos/3825586/pexels-photo-3825586.jpeg?w=400',NULL,FALSE,TRUE,60),
('Automatic Blood Pressure Monitor','Upper arm cuff. 60-reading memory. FDA approved.',1299.00,1799.00,'devices','https://images.pexels.com/photos/4386466/pexels-photo-4386466.jpeg?w=400','New',TRUE,TRUE,30),
('Pulse Oximeter Fingertip','SpO2 and pulse rate in 10 seconds. OLED display.',549.00,749.00,'devices','https://images.pexels.com/photos/3825592/pexels-photo-3825592.jpeg?w=400','Best Seller',TRUE,TRUE,85),
('Glucometer with 25 Test Strips','Blood glucose in 5 seconds. Includes lancets and case.',799.00,1099.00,'devices','https://images.pexels.com/photos/4386488/pexels-photo-4386488.jpeg?w=400','Sale',TRUE,TRUE,40),
('Nebulizer Machine Compressor','Quiet nebulizer for asthma and respiratory conditions.',1499.00,1999.00,'devices','https://images.pexels.com/photos/3825594/pexels-photo-3825594.jpeg?w=400',NULL,FALSE,TRUE,25),
('Heating Pad Electric 30x60cm','Moist or dry heat therapy. 6 heat settings for pain.',649.00,849.00,'devices','https://images.pexels.com/photos/4386490/pexels-photo-4386490.jpeg?w=400',NULL,FALSE,TRUE,45),
('Digital Weighing Scale Body','Smart BMI scale with 13 body composition metrics.',1999.00,2699.00,'devices','https://images.pexels.com/photos/4386492/pexels-photo-4386492.jpeg?w=400','New',TRUE,TRUE,35),
('Wrist Blood Pressure Monitor','Compact wrist-type BP monitor with memory for 60 readings.',899.00,1199.00,'devices','https://images.pexels.com/photos/4386494/pexels-photo-4386494.jpeg?w=400',NULL,FALSE,TRUE,50),
('Infrared Forehead Thermometer','Non-contact temperature in 1 second. Hygienic and fast.',799.00,1099.00,'devices','https://images.pexels.com/photos/3825596/pexels-photo-3825596.jpeg?w=400','Best Seller',TRUE,TRUE,55),
('TENS Unit Pain Relief Device','Transcutaneous electrical nerve stimulation for pain management.',1499.00,1999.00,'devices','https://images.pexels.com/photos/4386496/pexels-photo-4386496.jpeg?w=400',NULL,FALSE,TRUE,25),
('Cervical Neck Traction Device','Air-inflatable neck traction for cervical pain and disc issues.',1299.00,1699.00,'devices','https://images.pexels.com/photos/4386498/pexels-photo-4386498.jpeg?w=400','New',TRUE,TRUE,20),
('Knee Support Brace (Medium)','Neoprene compression knee brace for sports and arthritis.',399.00,529.00,'devices','https://images.pexels.com/photos/4386500/pexels-photo-4386500.jpeg?w=400','Sale',FALSE,TRUE,70),
('Lumbar Back Support Belt','Adjustable lumbar brace for lower back pain and posture.',549.00,729.00,'devices','https://images.pexels.com/photos/4386502/pexels-photo-4386502.jpeg?w=400',NULL,FALSE,TRUE,55),
('Ankle Compression Sleeve Pair','Elastic ankle support for sprains, sports and swelling.',299.00,399.00,'devices','https://images.pexels.com/photos/4386504/pexels-photo-4386504.jpeg?w=400',NULL,FALSE,TRUE,90),
('Cervical Pillow Memory Foam','Orthopedic neck pillow for cervical pain and sleep quality.',1199.00,1599.00,'devices','https://images.pexels.com/photos/4386506/pexels-photo-4386506.jpeg?w=400','Best Seller',TRUE,TRUE,40),
('Cold Hot Gel Pack Reusable','Multipurpose therapy pack for injury, swelling and muscle pain.',199.00,269.00,'devices','https://images.pexels.com/photos/3825598/pexels-photo-3825598.jpeg?w=400',NULL,FALSE,TRUE,100),
('Peak Flow Meter Asthma Monitor','Personal best measurement for asthma monitoring and management.',549.00,729.00,'devices','https://images.pexels.com/photos/3825600/pexels-photo-3825600.jpeg?w=400',NULL,FALSE,TRUE,30),
('Blood Lancets 100 Pack','Sterile single-use lancets for blood glucose testing.',149.00,199.00,'devices','https://images.pexels.com/photos/4386508/pexels-photo-4386508.jpeg?w=400',NULL,FALSE,TRUE,200),
('Glucose Test Strips 50 Count','Compatible strips for popular glucometer brands.',399.00,529.00,'devices','https://images.pexels.com/photos/4386510/pexels-photo-4386510.jpeg?w=400','Sale',FALSE,TRUE,120),
('Urine Pregnancy Test Kit 2pc','Highly sensitive HCG test. Result in 3 minutes. 99% accurate.',149.00,199.00,'devices','https://images.pexels.com/photos/3825602/pexels-photo-3825602.jpeg?w=400',NULL,FALSE,TRUE,250),
('Ovulation Predictor Test Kit 5pc','LH surge detection strips for optimal fertility tracking.',199.00,269.00,'devices','https://images.pexels.com/photos/3825604/pexels-photo-3825604.jpeg?w=400','New',TRUE,TRUE,150),
('Digital Pedometer Clip-on','Step counter with calories and distance tracking.',499.00,669.00,'devices','https://images.pexels.com/photos/4386512/pexels-photo-4386512.jpeg?w=400',NULL,FALSE,TRUE,60),
('Fitness Resistance Bands Set 5pc','Progressive resistance latex bands for home workouts.',699.00,929.00,'devices','https://images.pexels.com/photos/4386514/pexels-photo-4386514.jpeg?w=400','Best Seller',TRUE,TRUE,80),
('Foam Roller Muscle Massager','High-density EVA foam roller for myofascial release.',799.00,1049.00,'devices','https://images.pexels.com/photos/4386516/pexels-photo-4386516.jpeg?w=400',NULL,FALSE,TRUE,45),
('Massage Gun Deep Tissue','Percussive therapy device with 6 heads and 3200rpm.',3499.00,4699.00,'devices','https://images.pexels.com/photos/4386518/pexels-photo-4386518.jpeg?w=400','New',TRUE,TRUE,20),
('Acupressure Mat and Pillow Set','Shakti-style mat with 6210 pressure points for pain and stress.',999.00,1299.00,'devices','https://images.pexels.com/photos/4386520/pexels-photo-4386520.jpeg?w=400','Sale',TRUE,TRUE,35),
('Ultrasonic Humidifier 2.5L','Cool mist humidifier for dry air, allergies and better sleep.',1499.00,1999.00,'devices','https://images.pexels.com/photos/4386522/pexels-photo-4386522.jpeg?w=400',NULL,FALSE,TRUE,30),
('Air Purifier HEPA H13 Room','True HEPA filter removes 99.97% dust, pollen and bacteria.',4999.00,6499.00,'devices','https://images.pexels.com/photos/4386524/pexels-photo-4386524.jpeg?w=400','Best Seller',TRUE,TRUE,15),
('Stethoscope Classic III','Dual-sided chest piece for cardiac and respiratory auscultation.',1999.00,2699.00,'devices','https://images.pexels.com/photos/3825606/pexels-photo-3825606.jpeg?w=400','New',TRUE,TRUE,20),
('Surgical Face Mask N95 Box of 20','Filtering facepiece respirator. 95% filtration efficiency.',499.00,699.00,'devices','https://images.pexels.com/photos/3985166/pexels-photo-3985166.jpeg?w=400','Sale',FALSE,TRUE,150),
('Disposable Gloves Latex 100pc','Powder-free examination gloves in medium size.',349.00,469.00,'devices','https://images.pexels.com/photos/3985168/pexels-photo-3985168.jpeg?w=400',NULL,FALSE,TRUE,200),
('Digital BP Log Health Diary','Printed blood pressure tracking journal with graphs.',149.00,199.00,'devices','https://images.pexels.com/photos/4386526/pexels-photo-4386526.jpeg?w=400',NULL,FALSE,TRUE,100),
('Medicine Storage Organizer','Weekly pill organizer with morning noon evening night compartments.',199.00,269.00,'devices','https://images.pexels.com/photos/4386528/pexels-photo-4386528.jpeg?w=400',NULL,FALSE,TRUE,150),
('Sharps Disposal Container 1L','Puncture-resistant container for safe needle disposal.',149.00,199.00,'devices','https://images.pexels.com/photos/4386530/pexels-photo-4386530.jpeg?w=400',NULL,FALSE,TRUE,80),
('Syringe 5ml Luer Lock 10pc','Sterile disposable syringe with Luer-lock tip.',99.00,130.00,'devices','https://images.pexels.com/photos/4386532/pexels-photo-4386532.jpeg?w=400',NULL,FALSE,TRUE,200),
('IV Cannula 22G 10pc','Sterile intravenous cannula with injection port.',149.00,199.00,'devices','https://images.pexels.com/photos/4386534/pexels-photo-4386534.jpeg?w=400',NULL,FALSE,TRUE,120),
('Bandage Crepe 4 Inch','Elastic crepe bandage for sprains, strains and support.',79.00,109.00,'devices','https://images.pexels.com/photos/3985170/pexels-photo-3985170.jpeg?w=400',NULL,FALSE,TRUE,300),
('Cotton Wool Ball 100g','Sterile absorbent cotton for wound care and cleansing.',59.00,79.00,'devices','https://images.pexels.com/photos/3985172/pexels-photo-3985172.jpeg?w=400',NULL,FALSE,TRUE,400),
('Surgical Tape Micropore 2.5cm','Paper tape for wound dressing, tubes and sensitive skin.',79.00,99.00,'devices','https://images.pexels.com/photos/3985174/pexels-photo-3985174.jpeg?w=400',NULL,FALSE,TRUE,350),
('Waterproof Wound Plasters 20pc','Flexible waterproof adhesive bandages for cuts and blisters.',99.00,129.00,'devices','https://images.pexels.com/photos/3985176/pexels-photo-3985176.jpeg?w=400',NULL,FALSE,TRUE,500),

-- ════════════ DENTAL (40) ════════════
('Ultra-Soft Toothbrush Pack of 2','BPA-free. Tongue cleaner. For sensitive gums.',89.00,120.00,'dental','https://images.pexels.com/photos/3786760/pexels-photo-3786760.jpeg?w=400',NULL,FALSE,TRUE,400),
('Activated Charcoal Whitening Powder','Coconut charcoal for stain removal and fresh breath.',249.00,349.00,'dental','https://images.pexels.com/photos/3786762/pexels-photo-3786762.jpeg?w=400','Best Seller',TRUE,TRUE,150),
('Clove Oil Toothache Drops 10ml','Pure clove oil for instant toothache and gum pain.',79.00,99.00,'dental','https://images.pexels.com/photos/3786764/pexels-photo-3786764.jpeg?w=400',NULL,FALSE,TRUE,250),
('Fluoride Mouthwash 500ml','Alcohol-free fluoride rinse for cavity protection.',189.00,239.00,'dental','https://images.pexels.com/photos/3786766/pexels-photo-3786766.jpeg?w=400',NULL,FALSE,TRUE,180),
('Water Flosser Cordless','360 rotating tip. 3 pressure modes. Removes 99.9% plaque.',1199.00,1599.00,'dental','https://images.pexels.com/photos/3786768/pexels-photo-3786768.jpeg?w=400','New',TRUE,TRUE,35),
('Desensitizing Toothpaste 100g','Potassium nitrate for sensitive teeth. Builds in 2 weeks.',149.00,199.00,'dental','https://images.pexels.com/photos/3786770/pexels-photo-3786770.jpeg?w=400',NULL,FALSE,TRUE,220),
('Electric Toothbrush Rechargeable','Sonic technology with 3 modes and 2 minute timer.',1999.00,2699.00,'dental','https://images.pexels.com/photos/3786772/pexels-photo-3786772.jpeg?w=400','Best Seller',TRUE,TRUE,55),
('Teeth Whitening Strips 14 Treatments','Hydrogen peroxide whitening strips for visibly brighter teeth.',699.00,929.00,'dental','https://images.pexels.com/photos/3786774/pexels-photo-3786774.jpeg?w=400','New',TRUE,TRUE,80),
('Orthodontic Wax for Braces','Clear dental wax for brace wire and bracket irritation.',99.00,139.00,'dental','https://images.pexels.com/photos/3786776/pexels-photo-3786776.jpeg?w=400',NULL,FALSE,TRUE,200),
('Tongue Scraper Stainless Steel','Medical grade tongue cleaner for bacteria and bad breath.',149.00,199.00,'dental','https://images.pexels.com/photos/3786778/pexels-photo-3786778.jpeg?w=400',NULL,FALSE,TRUE,300),
('Dental Floss Picks 100pc','F-shaped floss picks for easy interdental cleaning.',149.00,199.00,'dental','https://images.pexels.com/photos/3786780/pexels-photo-3786780.jpeg?w=400',NULL,FALSE,TRUE,280),
('Interdental Brushes Pack of 8','Cylindrical brushes for cleaning between teeth and implants.',199.00,259.00,'dental','https://images.pexels.com/photos/3786782/pexels-photo-3786782.jpeg?w=400',NULL,FALSE,TRUE,200),
('Neem Wood Toothbrush','Natural neem wood handle with medium soft bristles.',99.00,139.00,'dental','https://images.pexels.com/photos/3786784/pexels-photo-3786784.jpeg?w=400','Herbal',FALSE,TRUE,180),
('Oil Pulling Coconut Oil 200ml','Organic coconut oil for ayurvedic oral detox and whitening.',249.00,329.00,'dental','https://images.pexels.com/photos/3786786/pexels-photo-3786786.jpeg?w=400','Herbal',FALSE,TRUE,120),
('Remineralizing Toothpaste Nano HA','Nano-hydroxyapatite paste to repair and strengthen enamel.',349.00,469.00,'dental','https://images.pexels.com/photos/3786788/pexels-photo-3786788.jpeg?w=400','New',TRUE,TRUE,90),
('Gum Stimulator Rubber Tip','Manual gum massager for circulation and gum health.',99.00,129.00,'dental','https://images.pexels.com/photos/3786790/pexels-photo-3786790.jpeg?w=400',NULL,FALSE,TRUE,150),
('Dental Mirror and Probe Set','Stainless steel dental inspection tools for home use.',199.00,269.00,'dental','https://images.pexels.com/photos/3786792/pexels-photo-3786792.jpeg?w=400',NULL,FALSE,TRUE,80),
('Calcium Fluoride Dental Gel','Professional-strength fluoride gel for cavity prevention.',299.00,399.00,'dental','https://images.pexels.com/photos/3786794/pexels-photo-3786794.jpeg?w=400',NULL,FALSE,TRUE,65),
('Peroxide Teeth Whitening Gel','Carbamide peroxide gel with tray for professional whitening.',499.00,669.00,'dental','https://images.pexels.com/photos/3786796/pexels-photo-3786796.jpeg?w=400','Sale',TRUE,TRUE,70),
('Antiseptic Clove Toothpaste 100g','Clove and neem herbal paste for cavity and gum protection.',129.00,169.00,'dental','https://images.pexels.com/photos/3786798/pexels-photo-3786798.jpeg?w=400','Herbal',FALSE,TRUE,200),
('Dental Guard Night Grinding','Boil-and-bite night guard for bruxism and TMJ relief.',499.00,669.00,'dental','https://images.pexels.com/photos/3786800/pexels-photo-3786800.jpeg?w=400',NULL,FALSE,TRUE,50),
('Oral B 3D Replacement Brush Heads 3pc','Compatible replacement heads for Oral-B electric brushes.',699.00,929.00,'dental','https://images.pexels.com/photos/3786802/pexels-photo-3786802.jpeg?w=400','Sale',FALSE,TRUE,60),
('Charcoal Whitening Toothbrush','Activated charcoal-infused bristles for natural whitening.',149.00,199.00,'dental','https://images.pexels.com/photos/3786804/pexels-photo-3786804.jpeg?w=400',NULL,FALSE,TRUE,170),
('Dental Cement Temporary Filling','DIY temporary dental cement for lost fillings and crowns.',199.00,269.00,'dental','https://images.pexels.com/photos/3786806/pexels-photo-3786806.jpeg?w=400',NULL,FALSE,TRUE,80),
('Gum Conquer Toothpaste 80g','Stannous fluoride paste for gum disease and sensitivity.',199.00,259.00,'dental','https://images.pexels.com/photos/3786808/pexels-photo-3786808.jpeg?w=400',NULL,FALSE,TRUE,130),
('Biotene Dry Mouth Gel 40g','Moisturizing oral gel for dry mouth and xerostomia.',299.00,399.00,'dental','https://images.pexels.com/photos/3786810/pexels-photo-3786810.jpeg?w=400',NULL,FALSE,TRUE,70),
('Zinc Chloride Mouthwash 250ml','Antibacterial zinc mouthwash for morning breath control.',149.00,199.00,'dental','https://images.pexels.com/photos/3786812/pexels-photo-3786812.jpeg?w=400',NULL,FALSE,TRUE,160),
('Enamel Repair Toothpaste 75g','Strontium acetate formula for instant sensitivity relief.',249.00,329.00,'dental','https://images.pexels.com/photos/3786814/pexels-photo-3786814.jpeg?w=400','New',TRUE,TRUE,100),
('Plaque Disclosing Tablets 30pc','Chewable tablets that reveal plaque for better brushing.',149.00,199.00,'dental','https://images.pexels.com/photos/3786816/pexels-photo-3786816.jpeg?w=400',NULL,FALSE,TRUE,120),
('Dental Wax Coated Floss 50m','Silky wax-coated floss for tight contacts and gum line.',99.00,129.00,'dental','https://images.pexels.com/photos/3786818/pexels-photo-3786818.jpeg?w=400',NULL,FALSE,TRUE,250),
('Kids Toothbrush Soft Pack of 3','Extra-soft bristles with fun colors for children aged 3-12.',149.00,199.00,'dental','https://images.pexels.com/photos/3786820/pexels-photo-3786820.jpeg?w=400',NULL,FALSE,TRUE,220),
('Kids Fluoride Toothpaste Strawberry 75g','Safe low-fluoride paste with fun flavor for children.',99.00,129.00,'dental','https://images.pexels.com/photos/3786822/pexels-photo-3786822.jpeg?w=400',NULL,FALSE,TRUE,280),
('Charcoal Mouthwash 300ml','Activated charcoal rinse for deep oral detox and whitening.',199.00,259.00,'dental','https://images.pexels.com/photos/3786824/pexels-photo-3786824.jpeg?w=400','Sale',FALSE,TRUE,100),
('Bamboo Toothbrush Pack of 4','Eco-friendly biodegradable bamboo handle with soft nylon.',299.00,399.00,'dental','https://images.pexels.com/photos/3786826/pexels-photo-3786826.jpeg?w=400','Herbal',FALSE,TRUE,160),
('Mouth Ulcer Gel 10g','Benzocaine gel for instant relief from aphthous ulcers.',129.00,169.00,'dental','https://images.pexels.com/photos/3786828/pexels-photo-3786828.jpeg?w=400',NULL,FALSE,TRUE,200),
('Dental Floss Tape Woven 30m','Broad woven tape for gentle flossing and gum stimulation.',99.00,129.00,'dental','https://images.pexels.com/photos/3786830/pexels-photo-3786830.jpeg?w=400',NULL,FALSE,TRUE,200),
('Professional Tooth Polishing Kit','Pumice-based polishing paste with prophy cup attachment.',349.00,469.00,'dental','https://images.pexels.com/photos/3786832/pexels-photo-3786832.jpeg?w=400',NULL,FALSE,TRUE,40),
('Aloe Vera Toothgel 100g','Natural fluoride-free gel with aloe vera for sensitive gums.',129.00,169.00,'dental','https://images.pexels.com/photos/3786834/pexels-photo-3786834.jpeg?w=400','Herbal',FALSE,TRUE,180),
('Smile Design Whitening Kit','Complete home whitening system with LED light and gel.',1499.00,1999.00,'dental','https://images.pexels.com/photos/3786836/pexels-photo-3786836.jpeg?w=400','Best Seller',TRUE,TRUE,45),
('Tartar Control Toothpaste 120g','Pyrophosphate formula to prevent calculus and tartar buildup.',179.00,229.00,'dental','https://images.pexels.com/photos/3786838/pexels-photo-3786838.jpeg?w=400',NULL,FALSE,TRUE,190);

SET SQL_SAFE_UPDATES = 1;

-- ============================================================
-- VERIFY
-- ============================================================
SELECT 'Schema ready! All tables created.' AS status;
SHOW TABLES;

SELECT id, name, role, verified FROM users WHERE role = 'ADMIN';

SELECT
  COUNT(*)                                                             AS total_products,
  SUM(CASE WHEN image_url IS NOT NULL AND image_url != '' THEN 1 END) AS with_image,
  SUM(CASE WHEN featured = TRUE THEN 1 END)                           AS featured_count,
  COUNT(DISTINCT category)                                             AS categories
FROM products;

SELECT category, COUNT(*) AS count FROM products GROUP BY category ORDER BY category;

-- ============================================================
-- MediVault Pharma - Complete Image URL Replacement Script
-- Strategy: Distinct Unsplash photos per product using
-- real curated photo IDs — no broken Pexels links
-- Run in MySQL Workbench after schema is loaded
-- ============================================================

USE medivault_db;
SET SQL_SAFE_UPDATES = 0;

-- ════════════════════════════════════════════════════════════
-- HERBAL (40 products) — earthy tones, herbs, powders, plants
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1693266635481-37de41003239?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Ashwagandha KSM-66 Extract 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1514733670139-4d87a1941d55?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Turmeric Curcumin 95% + BioPerine';
UPDATE products SET image_url='https://images.unsplash.com/photo-1505576399279-565b52d4ac71?w=400&q=80&auto=format&fit=crop' WHERE name='Triphala Churna 250g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&q=80&auto=format&fit=crop' WHERE name='Brahmi Extract 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&q=80&auto=format&fit=crop' WHERE name='Moringa Leaf Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1543362906-acfc16c67564?w=400&q=80&auto=format&fit=crop' WHERE name='Shatavari Root Extract 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1532091710512-26fd3b2dcf16?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Giloy (Guduchi) Tablets 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1611073761742-bce90ccd60ae?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Neem Capsules 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606914501449-5a96b6ce24ca?w=400&q=80&auto=format&fit=crop' WHERE name='Tulsi Holy Basil Extract 400mg';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1726769198572-542339268a7f?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NXx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Amla (Indian Gooseberry) Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1596344084757-b83f2081da8b?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Shankhpushpi Syrup 200ml';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1661594835845-7035de5abb30?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OXx8aGVyYmFsfGVufDB8fDB8fHww' WHERE name='Garcinia Cambogia 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1607619056574-7b8d3ee536b2?w=400&q=80&auto=format&fit=crop' WHERE name='Boswellia Serrata 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop' WHERE name='Gokshura (Tribulus) Extract 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&q=80&auto=format&fit=crop' WHERE name='Licorice Root (Mulethi) Extract 300mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1533792344354-ed5e8fc12494?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fGhlcmJhbHxlbnwwfHwwfHx8MA%3D%3D' WHERE name='Punarnava Extract 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576671081837-49000212a370?w=400&q=80&auto=format&fit=crop' WHERE name='Karela (Bitter Melon) Capsules 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1545840716-c82e9eec6930?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fGhlcmJhbHxlbnwwfHwwfHx8MA%3D%3D' WHERE name='Vijaysar Churna 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1615485290382-441e4d049cb5?w=400&q=80&auto=format&fit=crop' WHERE name='Haritaki Tablets 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1319095436/photo/ingredients-in-a-small-glass-of-herbal-tea-ingredients-are-ginger-basil-cardamom-cloves-on.webp?a=1&b=1&s=612x612&w=0&k=20&c=YvzwThtEFsIBlifZVUKfDRUvURCv-1z4i4O1S1kl3WY=' WHERE name='Gudmar (Gymnema) Extract 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=400&q=80&auto=format&fit=crop' WHERE name='Vacha (Calamus) Root Powder 100g';
UPDATE products SET image_url='https://media.istockphoto.com/id/643760614/photo/variety-of-herbs-and-spices-on-slate-background.webp?a=1&b=1&s=612x612&w=0&k=20&c=wOYJyb6pDf-mcJ391ic7u3d0MqQpv3N9qX7DRHT39UI=' WHERE name='Safed Musli Capsules 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1249816798/photo/kadha-or-homemade-medicinal-drink-to-boost-immunity.webp?a=1&b=1&s=612x612&w=0&k=20&c=RiFirhuaMfrjS0Nhtoo7CGguATDszAYdlewMRB-Piv8=' WHERE name='Kutki (Picrorhiza) Extract 300mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1604329760661-e71dc83f8f26?w=400&q=80&auto=format&fit=crop' WHERE name='Vidari Kanda Extract 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80&auto=format&fit=crop' WHERE name='Arjuna Bark Extract 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1521146250551-a5578dcc2e64?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OHx8YXl1cnZlZGF8ZW58MHx8MHx8fDA%3D' WHERE name='Dashamoola Tablets 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTF8fGF5dXJ2ZWRhfGVufDB8fDB8fHww' WHERE name='Chyawanprash 500g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1604054923775-3d5d0a6a10d2?w=400&q=80&auto=format&fit=crop' WHERE name='Manjistha Capsules 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1569936906148-06de87cb0681?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fGF5dXJ2ZWRhfGVufDB8fDB8fHww' WHERE name='Pippali (Long Pepper) Powder 100g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?w=400&q=80&auto=format&fit=crop' WHERE name='Tagar (Indian Valerian) Extract 300mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1618939304347-e91b1f33d2ab?w=400&q=80&auto=format&fit=crop' WHERE name='Bala (Country Mallow) Extract 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1516715043227-1cdf27bcd09a?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fGF5dXJ2ZWRhfGVufDB8fDB8fHww' WHERE name='Jatamansi Extract 300mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1548449112-96a38a643324?w=400&q=80&auto=format&fit=crop' WHERE name='Nirgundi (Vitex Negundo) Tablets 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/697860312/photo/indian-ayurvedic-dietary-supplement-called-chyawanprash-chyavanaprasha-is-a-cooked-mixture-of.webp?a=1&b=1&s=612x612&w=0&k=20&c=wmApQ6y35GMjntA-J8OMNuudwBB7TXKnbkeviFWztj4=' WHERE name='Chirata (Swertia) Extract 300mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/2207981667/photo/two-multi-ethnic-friends-share-and-celebrate-a-beauty-routine.webp?a=1&b=1&s=612x612&w=0&k=20&c=9Pj8ePg_F6eUXF2ik2TrsSXB5Nk52DHY_rawzSi4Vss=' WHERE name='Methi (Fenugreek) Seed Capsules 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/2162105982/photo/rural-indian-senior-man-grinding-herbs-on-traditional-stone-grinder.webp?a=1&b=1&s=612x612&w=0&k=20&c=O8XgL4ZYzXfcdMcTJrDlW9vcxSCWru56WuSEguvq-PM=' WHERE name='Ajwain (Carom) Seed Extract 300mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/617577314/photo/happy-young-female-botanist-collecting-sample-of-leafs.webp?a=1&b=1&s=612x612&w=0&k=20&c=3ITH4hq-9h6Nsw53t_U-tdOXUWe_VB2jEbP8HAM2CvI=' WHERE name='Kalonji (Black Seed) Oil 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1600880292203-757bb62b4baf?w=400&q=80&auto=format&fit=crop' WHERE name='Haridra (Turmeric) Ghrita 100g';
UPDATE products SET image_url='https://media.istockphoto.com/id/1221022583/photo/ayurvedic-copper-neti-pot.jpg?s=612x612&w=0&k=20&c=eIRJ7u_30nciN3qjrlfBR8zLGYlB3J2jdrNXzDxOgLs=' WHERE name='Punarnava Mandur Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1627467959547-215b8f5bdb27?w=400&q=80&auto=format&fit=crop' WHERE name='Hingvastak Churna 100g';

-- ════════════════════════════════════════════════════════════
-- VITAMINS (40 products) — capsules, tablets, supplement jars
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin D3 + K2 2000IU Softgels';
UPDATE products SET image_url='https://images.unsplash.com/photo-1563213126-a4273aed2016?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTh8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Biotin 10000mcg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1544829894-eb023ba95a38?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Zinc Gluconate 50mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin C 1000mg with Rose Hips';
UPDATE products SET image_url='https://images.unsplash.com/photo-1522335579687-9c718c5184d7?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Magnesium Glycinate 400mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-0eb30cd8c063?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin B12 1500mcg Methylcobalamin';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606015989047-2ecc98a23ae1?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Iron Bisglycinate 25mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1620706857370-e1b9770e8bb1?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTF8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Multivitamin + Multimineral Daily';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1730988915408-209c1ab59554?q=80&w=2012&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D' WHERE name='Folate (Methylfolate) 400mcg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin A Retinol 10000IU';
UPDATE products SET image_url='https://images.unsplash.com/photo-1627467959547-8e44da7aa00a?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTV8fHZpdGFtaW58ZW58MHx8MHx8fDA%3D' WHERE name='Vitamin E 400IU Mixed Tocopherols';
UPDATE products SET image_url='https://media.istockphoto.com/id/538167408/photo/vitamins-in-fruits-and-vegetables.webp?a=1&b=1&s=612x612&w=0&k=20&c=qb0c8s0JdwfIKQjtpGB2LNtRjsLGFlenr4Y9Lawiypk=' WHERE name='Vitamin B Complex (B1 B2 B3 B5 B6)';
UPDATE products SET image_url='https://images.unsplash.com/photo-1598965675045-45c5e72c7d05?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin K2 MK-7 100mcg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1339480035/photo/hand-holding-vitamin-b12-capsule.webp?a=1&b=1&s=612x612&w=0&k=20&c=0vlbu0yDm0TVIUfdUV8KB2UkizV0xvuOk25TIbVqvd4=' WHERE name='Selenium Yeast 200mcg';
UPDATE products SET image_url='https://media.istockphoto.com/id/2230299342/photo/nutritional-supplements-on-white-background-spirulina-and-omega-3-pills-herbal-therapy-and.webp?a=1&b=1&s=612x612&w=0&k=20&c=JH4GO6n-EYR-cfTRjJVMY8nVdWfKUcXBxLr5hzO81Js=' WHERE name='Chromium Picolinate 200mcg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1215835762/photo/vitamin-supplements-and-fresh-lemon.jpg?s=612x612&w=0&k=20&c=L-eFSUC5y0LXabC6_BeKrDvNpSQPp0qDQWkPZg0qeK0=' WHERE name='Copper Gluconate 2mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1519735777090-ec97162dc266?w=400&q=80&auto=format&fit=crop' WHERE name='Manganese Bisglycinate 10mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1585435557343-3b092031a831?w=400&q=80&auto=format&fit=crop' WHERE name='Iodine (Potassium Iodide) 150mcg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1622467827417-bbe2237067a9?w=400&q=80&auto=format&fit=crop' WHERE name='Calcium Citrate 500mg + D3';
UPDATE products SET image_url='https://media.istockphoto.com/id/1209393857/photo/nutritious-products-containing-vitamin-b3-fiber-and-natural-minerals-healthy-lifestyle-and.jpg?s=612x612&w=0&k=20&c=iUFhPk_dOcth1afVcPkBsQB-UdI7KfKycii221zfDMk=' WHERE name='CoQ10 Ubiquinol 100mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1612817288484-6f916006741a?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin B1 Thiamine 100mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1291166913/photo/close-up-of-woman-hand-with-medicine-pills.jpg?s=612x612&w=0&k=20&c=KVjhDm6iuLvbmewhu4g6w44YRP6ub9tQvvyDkgHuDSo=' WHERE name='Vitamin B3 Niacin 500mg (Flush-Free)';
UPDATE products SET image_url='https://media.istockphoto.com/id/942696360/photo/fish-oil-capsules.jpg?s=612x612&w=0&k=20&c=qIZi_p6cOoZviNQ345QQfm2o0fmmJlAGHkeXZimE7uQ=' WHERE name='Vitamin B5 Pantothenic Acid 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/2259157063/photo/different-pills-stacked-on-each-other-against-white-background.jpg?s=612x612&w=0&k=20&c=0gjTeQgKF-Z9knD1-HAknqVaEgH3LFFVGSNX8SGym54=' WHERE name='Vitamin B6 P5P 25mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop' WHERE name='Riboflavin (B2) 100mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400&q=80&auto=format&fit=crop' WHERE name='Inositol (Myo-Inositol) 2000mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=400&q=80&auto=format&fit=crop' WHERE name='Choline Bitartrate 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Alpha Lipoic Acid 600mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1215952284/photo/a-hand-holding-a-bunch-of-pills-in-an-open-palm.jpg?s=612x612&w=0&k=20&c=8rM3y_oN7mtOO8bX8qtfh077ZZ_uKQwIXJwfv4nbg60=' WHERE name='NAC N-Acetyl Cysteine 600mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/499257708/photo/prepared-to-take-my-nutritional-supplements.jpg?s=612x612&w=0&k=20&c=EXBlm6Rmse12UOT04Kpx-AfoBGToyf4xEAouEuTGPJE=' WHERE name='Berberine HCl 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1490818387583-1baba5e638af?w=400&q=80&auto=format&fit=crop' WHERE name='Quercetin 500mg with Bromelain';
UPDATE products SET image_url='https://media.istockphoto.com/id/2201437799/photo/woman-taking-vitamin-pills-out-of-a-bottle.jpg?s=612x612&w=0&k=20&c=qGgIPwMS_7246bkfM6fzeTZBpxIzAeAlKZJydADPZt4=' WHERE name='Resveratrol 500mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1356565252/photo/a-handful-of-brown-pills-tablets-or-vitamins-isolated-on-white-background-dietary-supplements.jpg?s=612x612&w=0&k=20&c=aqe4OJQbpCKUQs1YELd-LtF4gHwlIqO6MHAYbn1tUA0=' WHERE name='GABA 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80&auto=format&fit=crop' WHERE name='Melatonin 5mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/107429764/photo/woman-taking-vitamins-and-supplements.jpg?s=612x612&w=0&k=20&c=4dP28U3YFAilYBWeRfhjR-EsyuQnkMV3eGXgAdHm8mE=' WHERE name='5-HTP 100mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1820641054/photo/vitamins-and-supplements-variety-of-vitamin-tablets-in-a-jar-on-a-texture-background.jpg?s=612x612&w=0&k=20&c=ro5TabrtvInczNmXA1Orqw9zjxNj8WyzK8DjJkgsOks=' WHERE name='L-Theanine 200mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1368216051/photo/alternative-medicine-herbal-organic-capsule-with-vitamin-e-omega-3-fish-oil-mineral-drug-with.jpg?s=612x612&w=0&k=20&c=y-1JKFuvQrhj1yqBE9RmimJJPghTZO4MmL_b8UypFBI=' WHERE name='Vitamin C Liposomal 1000mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1153740646/photo/background-of-a-large-group-of-assorted-capsules-pills-and-blisters.jpg?s=612x612&w=0&k=20&c=Lbd_NdmQSRfrLP95MmPRTEnyJBShBk8ceVZBorlFZ2s=' WHERE name='Zinc + Copper Balance 15mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/2234451603/photo/sperm-and-egg-cells.jpg?s=612x612&w=0&k=20&c=4Jhne22IN0yrcfD3sfN6ypFN-WjQVqgdGKAxltvApu8=' WHERE name='Prenatal Vitamins Complete';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop' WHERE name='Senior Multivitamin 50+ Formula';

-- ════════════════════════════════════════════════════════════
-- NUTRITION (40 products) — protein, gym, fitness, superfoods
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1726676075271-d08aef815d79?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Omega-3 Fish Oil 1000mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1693996045300-521e9d08cabc?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Probiotic 10 Billion CFU';
UPDATE products SET image_url='https://images.unsplash.com/photo-1593095948071-474c5cc2989d?w=400&q=80&auto=format&fit=crop' WHERE name='Whey Protein Isolate 1kg Unflavored';
UPDATE products SET image_url='https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&q=80&auto=format&fit=crop' WHERE name='Plant-Based Protein Powder 500g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400&q=80&auto=format&fit=crop' WHERE name='Collagen Peptides Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400&q=80&auto=format&fit=crop' WHERE name='Creatine Monohydrate 250g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1547592180-85f173990554?w=400&q=80&auto=format&fit=crop' WHERE name='BCAA 2:1:1 Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400&q=80&auto=format&fit=crop' WHERE name='Casein Protein 1kg Chocolate';
UPDATE products SET image_url='https://images.unsplash.com/photo-1482049016688-2d3e1b311543?w=400&q=80&auto=format&fit=crop' WHERE name='Egg White Protein Powder 500g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1629214831802-bb2a07f9517e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Mass Gainer 3kg Vanilla';
UPDATE products SET image_url='https://images.unsplash.com/photo-1693996045838-980674653385?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Krill Oil 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Flaxseed Oil 1000mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Spirulina Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1504387828636-abeb50778c0c?w=400&q=80&auto=format&fit=crop' WHERE name='Chlorella Tablets 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1704694671866-f83e0b91df09?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Maca Root Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-0eb30cd8c063?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Digestive Enzyme Complex';
UPDATE products SET image_url='https://images.unsplash.com/photo-1619526197891-e79fa44b5b54?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8TlVUUklUSU9OJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Probiotic 50 Billion CFU 10 Strains';
UPDATE products SET image_url='https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400&q=80&auto=format&fit=crop' WHERE name='Prebiotic Fiber Inulin 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80&auto=format&fit=crop' WHERE name='Glutamine Powder 250g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400&q=80&auto=format&fit=crop' WHERE name='Beta-Alanine 3200mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1534258936925-c58bed479fcb?w=400&q=80&auto=format&fit=crop' WHERE name='Citrulline Malate 2:1 Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1540497077202-7c8a3999166f?w=400&q=80&auto=format&fit=crop' WHERE name='Arginine AKG 3000mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Pre-Workout Energy Complex';
UPDATE products SET image_url='https://images.unsplash.com/photo-1526506118085-60ce8714f8c5?w=400&q=80&auto=format&fit=crop' WHERE name='Post-Workout Recovery Blend';
UPDATE products SET image_url='https://images.unsplash.com/photo-1523362628745-0c100150b504?w=400&q=80&auto=format&fit=crop' WHERE name='Electrolyte Hydration Powder';
UPDATE products SET image_url='https://images.unsplash.com/photo-1571748982800-fa51082c2224?w=400&q=80&auto=format&fit=crop' WHERE name='MCT Oil 500ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=400&q=80&auto=format&fit=crop' WHERE name='CLA 1000mg Softgels';
UPDATE products SET image_url='https://images.unsplash.com/photo-1775200279682-cf9af4cb2e4e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Protein Bar Chocolate Peanut 60g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&q=80&auto=format&fit=crop&hue=90' WHERE name='Greens Superfood Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1763674520528-68bcd439906e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTZ8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Colostrum Powder 100g';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1661438404948-3f90203f5a39?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTd8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Bone Broth Protein 300g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1760776140488-32fcfab4066a?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Psyllium Husk Powder 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1776146398835-2ec949915027?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Digestive Bitters Tincture 50ml';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1661438404948-3f90203f5a39?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTd8fE5VVFJJVElPTiUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Activated Charcoal Capsules 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1568702846914-96b305d2aaeb?w=400&q=80&auto=format&fit=crop' WHERE name='Lecithin Granules 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop' WHERE name='Rice Bran Oil 1L';
UPDATE products SET image_url='https://images.unsplash.com/photo-1535914254981-b5012eebbd15?w=400&q=80&auto=format&fit=crop' WHERE name='Apple Cider Vinegar Capsules 500mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1519735777090-ec97162dc266?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Wheat Germ Oil Softgels 1000mg';
UPDATE products SET image_url='https://media.istockphoto.com/id/544807136/photo/various-fresh-dairy-products.webp?a=1&b=1&s=612x612&w=0&k=20&c=M79U7Z-a-kjb_EkbmPsw8lqv16QwOL3T1uUJFj88qkQ=' WHERE name='Evening Primrose Oil 1000mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80&auto=format&fit=crop' WHERE name='Glucosamine + Chondroitin + MSM';

-- ════════════════════════════════════════════════════════════
-- SKINCARE (40 products) — serums, creams, bottles, skincare
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228720-195a672e8a03?w=400&q=80&auto=format&fit=crop' WHERE name='Neem Tulsi Face Wash 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?w=400&q=80&auto=format&fit=crop' WHERE name='Aloe Vera Gel 200g Pure';
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=400&q=80&auto=format&fit=crop' WHERE name='SPF 50 Sunscreen Lotion 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400&q=80&auto=format&fit=crop' WHERE name='Hyaluronic Acid Serum 30ml';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1679046948909-ab47e96082e7?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MXx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Salicylic Acid 2% Face Wash 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1580870069867-74c57ee1bb07?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Kojic Acid + Niacinamide Cream 50g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=400&q=80&auto=format&fit=crop' WHERE name='Retinol 0.5% Night Cream 50g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1616394584738-fc6e612e71b9?w=400&q=80&auto=format&fit=crop' WHERE name='Vitamin C Brightening Serum 30ml';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1684407616442-8d5a1b7c978e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NXx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Niacinamide 10% + Zinc 1% Serum';
UPDATE products SET image_url='https://images.unsplash.com/photo-1601049676869-702ea24cfd58?w=400&q=80&auto=format&fit=crop' WHERE name='AHA BHA Chemical Exfoliant Peel';
UPDATE products SET image_url='https://images.unsplash.com/photo-1615397349754-cfa2066a298e?w=400&q=80&auto=format&fit=crop' WHERE name='Ceramide Moisturizer 50ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=400&q=80&auto=format&fit=crop' WHERE name='Tea Tree Oil 10ml Pure';
UPDATE products SET image_url='https://images.unsplash.com/photo-1596755389378-c31d21fd1273?w=400&q=80&auto=format&fit=crop&hue=330' WHERE name='Rose Water Toner 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228578-567ba127e37f?w=400&q=80&auto=format&fit=crop' WHERE name='Charcoal Detox Face Mask 100g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Nnx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Multani Mitti (Fuller\'s Earth) 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1612817288484-6f916006741a?w=400&q=80&auto=format&fit=crop' WHERE name='Under Eye Cream 15ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1620916297397-a4a5402a3c6c?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8N3x8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Lip Balm SPF 15 Berry 4g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=400&q=80&auto=format&fit=crop&hue=30' WHERE name='Body Butter Cocoa & Shea 200g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1552046122-03184de85e08?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTB8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Anti-Dandruff Shampoo 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=400&q=80&auto=format&fit=crop' WHERE name='Hair Growth Serum 50ml';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1679046948896-5f9aa56900e9?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8OXx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Argan Oil Hair Treatment 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631730486572-226d1f595b68?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTR8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Derma Roller 0.5mm';
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228720-195a672e8a03?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Glycerin Moisturizing Lotion 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576426863848-c21f53c60b19?w=400&q=80&auto=format&fit=crop' WHERE name='Azelaic Acid 10% Cream 30g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1608248597279-f99d160bfcbc?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Benzoyl Peroxide 2.5% Gel 30g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Zinc Oxide Sunscreen SPF 30';
UPDATE products SET image_url='https://images.unsplash.com/photo-1619451334792-150fd785ee74?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Lactic Acid 5% Toner 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTZ8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Peptide Eye Serum 15ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Snail Mucin Essence 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1615397349754-cfa2066a298e?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Centella Asiatica Cream 50ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1519735777090-ec97162dc266?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Sunflower Seed Oil 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1567721913486-6585f069b332?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTh8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Foot Cream Urea 25% 75g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1556228578-567ba127e37f?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Hand Cream Intensive 75ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1583209814683-c023dd293cc6?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTl8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Micellar Water 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1613803745799-ba6c10aace85?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Biotin Hair Supplement Gummies';
UPDATE products SET image_url='https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?w=400&q=80&auto=format&fit=crop' WHERE name='Stretch Mark Cream 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1612817288484-6f916006741a?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Collagen Face Cream 50g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1616750819456-5cdee9b85d22?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTV8fHNraW5jYXJlJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Pimple Patch Hydrocolloid 36pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1619451427882-6aaaded0cc61?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8c2tpbmNhcmUlMjBwcm9kdWN0c3xlbnwwfHwwfHx8MA%3D%3D' WHERE name='Scar Gel Silicone 15g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1616394584738-fc6e612e71b9?w=400&q=80&auto=format&fit=crop&hue=330' WHERE name='Rosehip Seed Oil 30ml';

-- ════════════════════════════════════════════════════════════
-- MEDICINES (40 products) — pills, tablets, medicine packs
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop' WHERE name='Paracetamol IP 500mg Strip of 10';
UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Cetirizine Hydrochloride 10mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576671081837-49000212a370?w=400&q=80&auto=format&fit=crop&hue=200' WHERE name='Azithromycin 500mg Pack of 3';
UPDATE products SET image_url='https://images.unsplash.com/photo-1519161720427-f7711f9efce3?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8TWV0Zm9ybWluJTIwNTAwbWclMjBTdHJpcCUyMG9mJTIwMTAlMjBtZWRpY2luZXxlbnwwfHwwfHx8MA%3D%3D' WHERE name='Metformin 500mg Strip of 10';
UPDATE products SET image_url='https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Pantoprazole 40mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-0eb30cd8c063?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Levocetirizine 5mg + Montelukast 10mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1523362628745-0c100150b504?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='ORS Electrolyte Sachets Pack of 10';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Ibuprofen 400mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1630094539416-5e17c6191be5?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8TWV0Zm9ybWluJTIwNTAwbWclMjBTdHJpcCUyMG9mJTIwMTAlMjBtZWRpY2luZXxlbnwwfHwwfHx8MA%3D%3D' WHERE name='Amoxicillin 500mg Capsules';
UPDATE products SET image_url='https://images.unsplash.com/photo-1585435557343-3b092031a831?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Omeprazole 20mg Capsules';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Atorvastatin 10mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Amlodipine 5mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1630094539960-72f77cd6d1a8?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fE1ldGZvcm1pbiUyMDUwMG1nJTIwU3RyaXAlMjBvZiUyMDEwJTIwbWVkaWNpbmV8ZW58MHx8MHx8fDA%3D' WHERE name='Metoprolol Succinate 50mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631980839421-2146132cbc6e?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTV8fE1ldGZvcm1pbiUyMDUwMG1nJTIwU3RyaXAlMjBvZiUyMDEwJTIwbWVkaWNpbmV8ZW58MHx8MHx8fDA%3D' WHERE name='Losartan Potassium 50mg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-7cefce6b5753?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1yZWxhdGVkfDN8fHxlbnwwfHx8fHw%3D' WHERE name='Glimepiride 2mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1704650311329-fb978a50e5e6?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1yZWxhdGVkfDd8fHxlbnwwfHx8fHw%3D' WHERE name='Levothyroxine 50mcg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Doxycycline 100mg Capsules';
UPDATE products SET image_url='https://images.unsplash.com/photo-1583947215259-38e31be8751f?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Fluconazole 150mg Single Dose';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1673973119340-8bddc0991bc1?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTN8fHRhYmxldCUyMG1lZGljaW5lfGVufDB8fDB8fHww' WHERE name='Clonazepam 0.5mg Tablets';
UPDATE products SET image_url='https://plus.unsplash.com/premium_photo-1672163163579-e5d4aedd26af?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTd8fHRhYmxldCUyMG1lZGljaW5lfGVufDB8fDB8fHww' WHERE name='Sertraline 50mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Montelukast 10mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Salbutamol Inhaler 100mcg';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Budesonide Nasal Spray 64mcg';
UPDATE products SET image_url='https://media.istockphoto.com/id/1480595414/photo/senior-man-taking-a-pill-in-a-bathroom.webp?a=1&b=1&s=612x612&w=0&k=20&c=trvsVhvfpxC2mfVRms80z0Dc6atylrW2Ni9bAqX-ljc=' WHERE name='Diclofenac Gel 1% 30g';
UPDATE products SET image_url='https://media.istockphoto.com/id/1220522816/photo/elderly-woman-pouring-pills-from-bottle-on-hand-top-view.webp?a=1&b=1&s=612x612&w=0&k=20&c=XDFUMreTlnvYFhebFQIn_P3TSZPlZ4MnLlXrXAa4KJU=' WHERE name='Betamethasone Cream 0.1% 15g';
UPDATE products SET image_url='https://media.istockphoto.com/id/1349441051/photo/overhead-view-of-senior-asian-woman-feeling-sick-taking-medicines-in-hand-with-a-glass-of.webp?a=1&b=1&s=612x612&w=0&k=20&c=O-rvxgApRSw7Pc0S3N_J73uKmD5WI4KBgAIpUcAucrA=' WHERE name='Mupirocin Ointment 2% 5g';
UPDATE products SET image_url='https://media.istockphoto.com/id/1277009188/photo/close-up-of-hand-holding-blister-packs.webp?a=1&b=1&s=612x612&w=0&k=20&c=TknwM7JDZCu_LLoq1FvxnxUwyuXKcav9irMra7zpi6U=' WHERE name='Clotrimazole Cream 1% 15g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Permethrin Cream 5% 30g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Loperamide 2mg Capsules';
UPDATE products SET image_url='https://media.istockphoto.com/id/491826310/photo/close-up-of-medicines-in-blister-packs.jpg?s=612x612&w=0&k=20&c=qj8uRRfNWTnXH24mlm0Ju0DIzUfm7-7z0gxqOCW3j-k=' WHERE name='Domperidone 10mg Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1585435557343-3b092031a831?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Ondansetron 4mg Tablets';
UPDATE products SET image_url='https://media.istockphoto.com/id/1465073112/photo/blue-capsules-on-conveyor-at-modern-pharmaceutical-factory-tablet-and-capsule-manufacturing.jpg?s=612x612&w=0&k=20&c=J47lIrTymL2fKn5IJBFVr70eDuK4KTxbI3NRh8O3M_4=' WHERE name='Cough Syrup Dextromethorphan 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Ambroxol Expectorant Syrup 100ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Chlorhexidine Mouthwash 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop&hue=30' WHERE name='Povidone Iodine Solution 100ml';
UPDATE products SET image_url='https://media.istockphoto.com/id/186846700/photo/medicine-pills.jpg?s=612x612&w=0&k=20&c=8dVfxX2srA4QbMB5T8z_ACCJ0QdR3OeDvJMS91HPKtw=' WHERE name='Silver Sulfadiazine Cream 1% 25g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Calcium Carbonate + D3 Tablets';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576671081837-49000212a370?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Ranitidine 150mg Tablets';
UPDATE products SET image_url='https://media.istockphoto.com/id/479304376/photo/many-pills-and-tablets-on-black-background.jpg?s=612x612&w=0&k=20&c=4Yh1V3C1aTOXpylRz8AFUJj-pQr51WcXcAwlCd1FYDQ=' WHERE name='Tramadol 50mg Capsules';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&q=80&auto=format&fit=crop' WHERE name='First Aid Kit Complete 25 Items';

-- ════════════════════════════════════════════════════════════
-- DEVICES (40 products) — medical devices, healthcare equipment
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://images.unsplash.com/photo-1676364423874-19c785db3e61?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTF8fGRldmljZXMlMjBwaGFybWFjeXxlbnwwfHwwfHx8MA%3D%3D' WHERE name='Digital Clinical Thermometer';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80&auto=format&fit=crop' WHERE name='Automatic Blood Pressure Monitor';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584432810601-6c7f27d2362b?w=400&q=80&auto=format&fit=crop' WHERE name='Pulse Oximeter Fingertip';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603982222981-20f4389264b7?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MjB8fGRldmljZXMlMjBwaGFybWFjeSUyMGRvY3RvciUyMHByb2R1Y3RzfGVufDB8fDB8fHww' WHERE name='Glucometer with 25 Test Strips';
UPDATE products SET image_url='https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=400&q=80&auto=format&fit=crop' WHERE name='Nebulizer Machine Compressor';
UPDATE products SET image_url='https://media.istockphoto.com/id/2195207547/photo/pharmaceutical-technology-medical-research-medical-science-and-technology-concept-medical.webp?a=1&b=1&s=612x612&w=0&k=20&c=bByCX14i-E4UjpLLeWop8qom9gPIOc1nbx0M5BYBAq4=' WHERE name='Heating Pad Electric 30x60cm';
UPDATE products SET image_url='https://images.unsplash.com/photo-1623430456297-30e4c43e0b31?w=400&q=80&auto=format&fit=crop' WHERE name='Digital Weighing Scale Body';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Wrist Blood Pressure Monitor';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559563458-527698bf5295?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Infrared Forehead Thermometer';
UPDATE products SET image_url='https://media.istockphoto.com/id/2149116414/photo/older-man-in-an-orthopedic-shop-trying-out-an-electric-scooter.jpg?s=612x612&w=0&k=20&c=kxJnS8481YmVt4wOhkjMLLAsfOFvfJc1K5d3WRJpdkE=' WHERE name='TENS Unit Pain Relief Device';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Cervical Neck Traction Device';
UPDATE products SET image_url='https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Knee Support Brace (Medium)';
UPDATE products SET image_url='https://media.istockphoto.com/id/2262351271/photo/female-pharmacist-showing-a-medicine-box-at-pharmacy-shelves-smiling-at-camera.jpg?s=612x612&w=0&k=20&c=cCZP1HgCGhN7sYb2We9Tq8FH-en-VUgqFIhxzirTJP4=' WHERE name='Lumbar Back Support Belt';
UPDATE products SET image_url='https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Ankle Compression Sleeve Pair';
UPDATE products SET image_url='https://media.istockphoto.com/id/1796625052/photo/female-or-doctor-holds-in-hands-capsules-with-vitamin-d-e-or-omega-3-9-fatty-acids-food.jpg?s=612x612&w=0&k=20&c=zHuMB2FiWdsfDEpvNWcHnuyX1swogJ2IzwA5hqFeVV4=' WHERE name='Cervical Pillow Memory Foam';
UPDATE products SET image_url='https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Cold Hot Gel Pack Reusable';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Peak Flow Meter Asthma Monitor';
UPDATE products SET image_url='https://images.unsplash.com/photo-1579165466741-7f35e4755169?w=400&q=80&auto=format&fit=crop' WHERE name='Blood Lancets 100 Pack';
UPDATE products SET image_url='https://images.unsplash.com/photo-1631815587646-b85a1bb027e1?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Glucose Test Strips 50 Count';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Urine Pregnancy Test Kit 2pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Ovulation Predictor Test Kit 5pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1526506118085-60ce8714f8c5?w=400&q=80&auto=format&fit=crop' WHERE name='Digital Pedometer Clip-on';
UPDATE products SET image_url='https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Fitness Resistance Bands Set 5pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Foam Roller Muscle Massager';
UPDATE products SET image_url='https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Massage Gun Deep Tissue';
UPDATE products SET image_url='https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Acupressure Mat and Pillow Set';
UPDATE products SET image_url='https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Ultrasonic Humidifier 2.5L';
UPDATE products SET image_url='https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Air Purifier HEPA H13 Room';
UPDATE products SET image_url='https://media.istockphoto.com/id/2249492470/photo/happy-man-paying-for-medicines-with-a-credit-card-in-a-pharmacy.jpg?s=612x612&w=0&k=20&c=lr3MRN1SBU_XnkPrDxgdqBotdMeBTH8zm2GjHimGjMI=' WHERE name='Stethoscope Classic III';
UPDATE products SET image_url='https://images.unsplash.com/photo-1584362917165-526a968579e8?w=400&q=80&auto=format&fit=crop' WHERE name='Surgical Face Mask N95 Box of 20';
UPDATE products SET image_url='https://media.istockphoto.com/id/2222883985/photo/close-up-of-two-pharmacists-checking-medicine-inside-a-drawer-in-pharmacy.jpg?s=612x612&w=0&k=20&c=LTvanTvoDFFWlUgTaq7CfCe6xY7pJPl802Sm5YazgYE=' WHERE name='Disposable Gloves Latex 100pc';
UPDATE products SET image_url='https://media.istockphoto.com/id/2193941920/photo/woman-pharmacists-are-selecting-medications-for-patients-online-via-tablet-in-drug-store-drug.jpg?s=612x612&w=0&k=20&c=jpBg_DiocyhN_Ss-2WkWxdrboxCA8TbPoNu9W9_yTkM=v' WHERE name='Digital BP Log Health Diary';
UPDATE products SET image_url='https://media.istockphoto.com/id/1154962393/photo/pharmacist-filling-prescription-in-pharmacy-store.webp?a=1&b=1&s=612x612&w=0&k=20&c=xa2D28h7J0vhy9621hqq9rLxRjYr3WP2hE93WzXqUVc=' WHERE name='Medicine Storage Organizer';
UPDATE products SET image_url='https://images.unsplash.com/photo-1579165466741-7f35e4755169?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Sharps Disposal Container 1L';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Syringe 5ml Luer Lock 10pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1579165466741-7f35e4755169?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='IV Cannula 22G 10pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Bandage Crepe 4 Inch';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&q=80&auto=format&fit=crop&sat=-40' WHERE name='Cotton Wool Ball 100g';
UPDATE products SET image_url='https://media.istockphoto.com/id/2222883985/photo/close-up-of-two-pharmacists-checking-medicine-inside-a-drawer-in-pharmacy.jpg?s=612x612&w=0&k=20&c=LTvanTvoDFFWlUgTaq7CfCe6xY7pJPl802Sm5YazgYE=' WHERE name='Surgical Tape Micropore 2.5cm';
UPDATE products SET image_url='https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Waterproof Wound Plasters 20pc';

-- ════════════════════════════════════════════════════════════
-- DENTAL (40 products) — toothbrush, toothpaste, oral care
-- ════════════════════════════════════════════════════════════
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop' WHERE name='Ultra-Soft Toothbrush Pack of 2';
UPDATE products SET image_url='https://images.unsplash.com/photo-1619988252418-a1e6ee10b122?w=600&auto=format&fit=crop&q=60&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxzZWFyY2h8NHx8ZGVudGFsJTIwcHJvZHVjdHN8ZW58MHx8MHx8fDA%3D' WHERE name='Activated Charcoal Whitening Powder';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop' WHERE name='Clove Oil Toothache Drops 10ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Fluoride Mouthwash 500ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Water Flosser Cordless';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop' WHERE name='Desensitizing Toothpaste 100g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80&auto=format&fit=crop&hue=30' WHERE name='Electric Toothbrush Rechargeable';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&sat=-10' WHERE name='Teeth Whitening Strips 14 Treatments';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Orthodontic Wax for Braces';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&sat=-20' WHERE name='Tongue Scraper Stainless Steel';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Dental Floss Picks 100pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Interdental Brushes Pack of 8';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Neem Wood Toothbrush';
UPDATE products SET image_url='https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400&q=80&auto=format&fit=crop&hue=90' WHERE name='Oil Pulling Coconut Oil 200ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Remineralizing Toothpaste Nano HA';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Gum Stimulator Rubber Tip';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Dental Mirror and Probe Set';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=60' WHERE name='Calcium Fluoride Dental Gel';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Peroxide Teeth Whitening Gel';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Antiseptic Clove Toothpaste 100g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Dental Guard Night Grinding';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&sat=20' WHERE name='Oral B 3D Replacement Brush Heads 3pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Charcoal Whitening Toothbrush';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Dental Cement Temporary Filling';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=330' WHERE name='Gum Conquer Toothpaste 80g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Biotene Dry Mouth Gel 40g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Zinc Chloride Mouthwash 250ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Enamel Repair Toothpaste 75g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1559757175-5700dde675bc?w=400&q=80&auto=format&fit=crop&hue=180' WHERE name='Plaque Disclosing Tablets 30pc';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=90' WHERE name='Dental Wax Coated Floss 50m';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&sat=30' WHERE name='Kids Toothbrush Soft Pack of 3';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=240' WHERE name='Kids Fluoride Toothpaste Strawberry 75g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=150' WHERE name='Charcoal Mouthwash 300ml';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=300' WHERE name='Bamboo Toothbrush Pack of 4';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&hue=330' WHERE name='Mouth Ulcer Gel 10g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=210' WHERE name='Dental Floss Tape Woven 30m';
UPDATE products SET image_url='https://images.unsplash.com/photo-1609840114035-3c981b782dfe?w=400&q=80&auto=format&fit=crop&sat=-30' WHERE name='Professional Tooth Polishing Kit';
UPDATE products SET image_url='https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?w=400&q=80&auto=format&fit=crop&hue=120' WHERE name='Aloe Vera Toothgel 100g';
UPDATE products SET image_url='https://images.unsplash.com/photo-1606811971618-4486d14f3f99?w=400&q=80&auto=format&fit=crop&hue=270' WHERE name='Smile Design Whitening Kit';
UPDATE products SET image_url='https://images.unsplash.com/photo-1558522195-e1201b090344?w=400&q=80&auto=format&fit=crop&hue=330' WHERE name='Tartar Control Toothpaste 120g';

SET SQL_SAFE_UPDATES = 1;

-- Verification
SELECT COUNT(*) AS total_updated FROM products WHERE image_url LIKE '%unsplash%';
SELECT category, COUNT(*) AS count FROM products WHERE image_url LIKE '%unsplash%' GROUP BY category ORDER BY category;

-- ============================================================
-- MediVault — Fix iStock URLs (Quick Solution)
-- Run this in MySQL Workbench
-- This replaces ALL iStock/Getty broken URLs with working ones
-- ============================================================

USE medivault_db;
SET SQL_SAFE_UPDATES = 0;

-- ══════════════════════════════════════════════
-- FIX: Replace every iStock/Getty URL one by one
-- ══════════════════════════════════════════════

-- HERBAL (products that got iStock URLs)
UPDATE products SET image_url='https://images.unsplash.com/photo-1597318181409-cf64d0b5d8a2?w=400&q=80'
WHERE name='Gudmar (Gymnema) Extract 400mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&q=80'
WHERE name='Safed Musli Capsules 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&q=80'
WHERE name='Kutki (Picrorhiza) Extract 300mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=400&q=80'
WHERE name='Chirata (Swertia) Extract 300mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&q=80'
WHERE name='Methi (Fenugreek) Seed Capsules 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1543362906-acfc16c67564?w=400&q=80'
WHERE name='Ajwain (Carom) Seed Extract 300mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&q=80'
WHERE name='Kalonji (Black Seed) Oil 100ml';

UPDATE products SET image_url='https://images.unsplash.com/photo-1505576399279-565b52d4ac71?w=400&q=80'
WHERE name='Punarnava Mandur Tablets';

UPDATE products SET image_url='https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&q=80'
WHERE name='Hingvastak Churna 100g';

-- VITAMINS (products that got iStock URLs)
UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80'
WHERE name='Vitamin B Complex (B1 B2 B3 B5 B6)';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Selenium Yeast 200mcg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1563213126-a4273aed2016?w=400&q=80'
WHERE name='Chromium Picolinate 200mcg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80'
WHERE name='Copper Gluconate 2mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='CoQ10 Ubiquinol 100mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=400&q=80'
WHERE name='Vitamin B3 Niacin 500mg (Flush-Free)';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80'
WHERE name='Vitamin B5 Pantothenic Acid 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Vitamin B6 P5P 25mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80'
WHERE name='NAC N-Acetyl Cysteine 600mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Berberine HCl 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80'
WHERE name='Resveratrol 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80'
WHERE name='GABA 500mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='5-HTP 100mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80'
WHERE name='L-Theanine 200mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=400&q=80'
WHERE name='Vitamin C Liposomal 1000mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Zinc + Copper Balance 15mg';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559757148-5c350d0d3c56?w=400&q=80'
WHERE name='Prenatal Vitamins Complete';

-- NUTRITION (products that got iStock URLs)
UPDATE products SET image_url='https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?w=400&q=80'
WHERE name='Evening Primrose Oil 1000mg';

-- MEDICINES (products that got iStock URLs)
UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80'
WHERE name='Diclofenac Gel 1% 30g';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Betamethasone Cream 0.1% 15g';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80'
WHERE name='Mupirocin Ointment 2% 5g';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Clotrimazole Cream 1% 15g';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80'
WHERE name='Domperidone 10mg Tablets';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Cough Syrup Dextromethorphan 100ml';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80'
WHERE name='Silver Sulfadiazine Cream 1% 25g';

UPDATE products SET image_url='https://images.unsplash.com/photo-1550572017-edd951b55104?w=400&q=80'
WHERE name='Tramadol 50mg Capsules';

-- DEVICES (products that got iStock URLs)
UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80'
WHERE name='Heating Pad Electric 30x60cm';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559563458-527698bf5295?w=400&q=80'
WHERE name='TENS Unit Pain Relief Device';

UPDATE products SET image_url='https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&q=80'
WHERE name='Cervical Neck Traction Device';

UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80'
WHERE name='Lumbar Back Support Belt';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559563458-527698bf5295?w=400&q=80'
WHERE name='Cervical Pillow Memory Foam';

UPDATE products SET image_url='https://images.unsplash.com/photo-1612277795421-9bc7706a4a34?w=400&q=80'
WHERE name='Stethoscope Classic III';

UPDATE products SET image_url='https://images.unsplash.com/photo-1584432810601-6c7f27d2362b?w=400&q=80'
WHERE name='Disposable Gloves Latex 100pc';

UPDATE products SET image_url='https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80'
WHERE name='Digital BP Log Health Diary';

UPDATE products SET image_url='https://images.unsplash.com/photo-1559563458-527698bf5295?w=400&q=80'
WHERE name='Medicine Storage Organizer';

UPDATE products SET image_url='https://images.unsplash.com/photo-1612277795421-9bc7706a4a34?w=400&q=80'
WHERE name='Surgical Tape Micropore 2.5cm';

-- ══════════════════════════════════════════════
-- CATCH-ALL: Replace ANY remaining iStock/Getty
-- ══════════════════════════════════════════════
UPDATE products
SET image_url = 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=400&q=80'
WHERE image_url LIKE '%istockphoto%'
   OR image_url LIKE '%gettyimages%'
   OR image_url LIKE '%istock%'
   OR image_url LIKE '%media.ist%'
   OR image_url IS NULL
   OR image_url = '';

SET SQL_SAFE_UPDATES = 1;

-- ══════════════════════════════════════════════
-- CORRECT VERIFICATION (counts ALL valid URLs)
-- ══════════════════════════════════════════════
SELECT
  category,
  COUNT(*) AS total,
  SUM(CASE WHEN image_url LIKE '%unsplash%' THEN 1 ELSE 0 END) AS unsplash,
  SUM(CASE WHEN image_url LIKE '%istockphoto%' OR image_url LIKE '%istock%' THEN 1 ELSE 0 END) AS broken_istock
FROM products
GROUP BY category
ORDER BY category;

-- All categories must show 40 total, 40 unsplash, 0 broken_istock
SELECT COUNT(*) AS grand_total FROM products;
-- ============================================================
-- MediVault — Fix Only Wrong Product Images
-- Run this in MySQL Workbench
-- ============================================================

USE medivault_db;
SET SQL_SAFE_UPDATES = 0;

-- ════════════ DEVICES — Fix wrong images ════════════

-- Was showing: handbag photo
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1559563458-527698bf5295?w=400&q=80&auto=format&fit=crop'
WHERE name = 'Infrared Forehead Thermometer';

-- Was showing: handbag photo
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400&q=80&auto=format&fit=crop'
WHERE name = 'TENS Unit Pain Relief Device';

-- Was showing: handbag photo
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=400&q=80&auto=format&fit=crop'
WHERE name = 'Cervical Pillow Memory Foam';

-- Was showing: laptop/desk photo
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=400&q=80&auto=format&fit=crop'
WHERE name = 'Lumbar Back Support Belt';

-- Was showing: fish/underwater photo
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=400&q=80&auto=format&fit=crop'
WHERE name = 'Cold Hot Gel Pack Reusable';

-- ════════════ HERBAL — Fix wrong images ════════════

-- Was showing: mountain landscape
UPDATE products SET image_url =
'https://images.unsplash.com/photo-1611073615830-9b55c939d0eb?w=400&q=80&auto=format&fit=crop'
WHERE name = 'Safed Musli Capsules 500mg';

SET SQL_SAFE_UPDATES = 1;

-- ════════════ VERIFY — check the 6 fixed products ════════════
SELECT name, image_url
FROM products
WHERE name IN (
  'Infrared Forehead Thermometer',
  'TENS Unit Pain Relief Device',
  'Cervical Pillow Memory Foam',
  'Lumbar Back Support Belt',
  'Cold Hot Gel Pack Reusable',
  'Safed Musli Capsules 500mg'
)
ORDER BY category, name;
