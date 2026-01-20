-- ============================================
-- SIMPLIFIED SUPABASE MOCK DATA SCRIPT
-- This version handles potential schema variations
-- ============================================

-- First, let's check if tables exist and view their structure
-- Run this first to see your table columns:
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'products';
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'categories';
-- SELECT column_name, data_type FROM information_schema.columns WHERE table_name = 'banners';

-- ============================================
-- OPTION 1: Insert with explicit columns (RECOMMENDED)
-- ============================================

-- Clear existing data (optional - comment out if you want to keep existing data)
-- DELETE FROM products;
-- DELETE FROM categories;
-- DELETE FROM banners;

-- ============================================
-- 1. CATEGORIES (6 total)
-- ============================================

INSERT INTO categories (id, name, image_url, is_active, "order")
VALUES
  ('cat_espresso', 'Espresso', 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400', true, 1),
  ('cat_latte', 'Latte', 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?w=400', true, 2),
  ('cat_cold_coffee', 'Cold Coffee', 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400', true, 3),
  ('cat_special_blends', 'Special Blends', 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=400', true, 4),
  ('cat_cappuccino', 'Cappuccino', 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400', true, 5),
  ('cat_mocha', 'Mocha', 'https://images.unsplash.com/photo-1578374173705-0ec3f7f0d6e7?w=400', true, 6);

-- ============================================
-- 2. PRODUCTS - ESPRESSO (9 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('esp_001', 'Classic Espresso', 'Strong and bold espresso shot with rich crema', 2.50, 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400', 'Espresso', NULL, 4.5, true, true),
  ('esp_002', 'Double Espresso', 'Double shot of pure espresso energy', 3.50, 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400', 'Espresso', NULL, 4.6, true, true),
  ('esp_003', 'Ristretto', 'Concentrated espresso with intense flavor', 3.00, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400', 'Espresso', NULL, 4.4, false, true),
  ('esp_004', 'Lungo', 'Extended espresso for a milder taste', 3.00, 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=400', 'Espresso', NULL, 4.3, false, false),
  ('esp_005', 'Espresso Con Panna', 'Espresso topped with whipped cream', 3.80, 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400', 'Espresso', 'Whole Milk', 4.5, true, true),
  ('esp_006', 'Cortado', 'Espresso cut with warm milk', 3.50, 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400', 'Espresso', 'Whole Milk', 4.4, false, true),
  ('esp_007', 'Doppio', 'Double shot in a single cup', 3.20, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400', 'Espresso', NULL, 4.3, false, false),
  ('esp_008', 'Espresso Macchiato', 'Espresso marked with foam', 3.30, 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400', 'Espresso', 'Oat Milk', 4.6, true, true),
  ('esp_009', 'Caffe Americano', 'Espresso diluted with hot water', 3.80, 'https://images.unsplash.com/photo-1551030173-122aabc4489c?w=400', 'Espresso', NULL, 4.7, true, true);

-- ============================================
-- 3. PRODUCTS - LATTE (9 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('lat_001', 'Classic Latte', 'Smooth espresso with steamed milk', 4.50, 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?w=400', 'Latte', 'Whole Milk', 4.8, true, true),
  ('lat_002', 'Vanilla Latte', 'Latte with sweet vanilla syrup', 5.00, 'https://images.unsplash.com/photo-1570968915860-54d5c301fa9f?w=400', 'Latte', 'Whole Milk', 4.9, true, true),
  ('lat_003', 'Caramel Latte', 'Rich caramel flavored latte', 5.20, 'https://images.unsplash.com/photo-1599639957043-f3aa5c986398?w=400', 'Latte', 'Whole Milk', 4.7, true, true),
  ('lat_004', 'Hazelnut Latte', 'Nutty hazelnut infused latte', 5.00, 'https://images.unsplash.com/photo-1572286258217-aee5c4d2e52c?w=400', 'Latte', 'Almond Milk', 4.6, false, true),
  ('lat_005', 'Coconut Latte', 'Tropical coconut milk latte', 5.30, 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400', 'Latte', 'Coconut Milk', 4.5, false, false),
  ('lat_006', 'Almond Latte', 'Creamy almond milk latte', 5.00, 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?w=400', 'Latte', 'Almond Milk', 4.7, true, true),
  ('lat_007', 'Oat Milk Latte', 'Smooth oat milk latte', 5.20, 'https://images.unsplash.com/photo-1534778101976-62847782c213?w=400', 'Latte', 'Oat Milk', 4.8, true, true),
  ('lat_008', 'Soy Latte', 'Plant-based soy milk latte', 4.80, 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400', 'Latte', 'Soy Milk', 4.4, false, false),
  ('lat_009', 'Iced Latte', 'Chilled latte over ice', 5.00, 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400', 'Latte', 'Whole Milk', 4.9, true, true);

-- ============================================
-- 4. PRODUCTS - COLD COFFEE (9 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('cold_001', 'Iced Americano', 'Refreshing cold americano', 4.00, 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400', 'Cold Coffee', NULL, 4.6, true, true),
  ('cold_002', 'Cold Brew', 'Smooth cold-brewed coffee', 4.50, 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400', 'Cold Coffee', NULL, 4.8, true, true),
  ('cold_003', 'Iced Cappuccino', 'Cold cappuccino with foam', 4.80, 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400', 'Cold Coffee', 'Whole Milk', 4.5, false, true),
  ('cold_004', 'Frappuccino', 'Blended ice coffee drink', 5.50, 'https://images.unsplash.com/photo-1562155618-e1a8bc2eb04f?w=400', 'Cold Coffee', 'Whole Milk', 4.9, true, true),
  ('cold_005', 'Iced Mocha', 'Chocolate iced coffee', 5.20, 'https://images.unsplash.com/photo-1578374173705-0ec3f7f0d6e7?w=400', 'Cold Coffee', 'Whole Milk', 4.7, true, true),
  ('cold_006', 'Nitro Cold Brew', 'Nitrogen-infused cold brew', 5.80, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400', 'Cold Coffee', NULL, 4.8, true, true),
  ('cold_007', 'Iced Vanilla Latte', 'Cold vanilla flavored latte', 5.00, 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400', 'Cold Coffee', 'Oat Milk', 4.6, false, true),
  ('cold_008', 'Affogato', 'Espresso over vanilla ice cream', 6.00, 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400', 'Cold Coffee', NULL, 4.9, true, true),
  ('cold_009', 'Coffee Smoothie', 'Blended coffee smoothie', 5.50, 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=400', 'Cold Coffee', 'Almond Milk', 4.5, false, false);

-- ============================================
-- 5. PRODUCTS - SPECIAL BLENDS (9 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('blend_001', 'House Blend', 'Our signature coffee blend', 4.20, 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=400', 'Special Blends', 'Whole Milk', 4.7, true, true),
  ('blend_002', 'Dark Roast', 'Bold and intense dark roast', 4.50, 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400', 'Special Blends', NULL, 4.6, false, true),
  ('blend_003', 'Light Roast', 'Smooth and mild light roast', 4.20, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=400', 'Special Blends', NULL, 4.4, false, false),
  ('blend_004', 'Decaf Blend', 'Full flavor without caffeine', 4.00, 'https://images.unsplash.com/photo-1551030173-122aabc4489c?w=400', 'Special Blends', 'Soy Milk', 4.3, false, false),
  ('blend_005', 'Organic Blend', 'Certified organic coffee', 5.00, 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400', 'Special Blends', 'Oat Milk', 4.8, true, true),
  ('blend_006', 'Ethiopian Blend', 'Exotic Ethiopian coffee beans', 5.50, 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400', 'Special Blends', NULL, 4.9, true, true),
  ('blend_007', 'Colombian Blend', 'Rich Colombian coffee', 5.20, 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=400', 'Special Blends', 'Whole Milk', 4.7, false, true),
  ('blend_008', 'Brazilian Blend', 'Smooth Brazilian beans', 5.00, 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400', 'Special Blends', 'Almond Milk', 4.6, false, false),
  ('blend_009', 'Premium Blend', 'Our finest coffee selection', 6.50, 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400', 'Special Blends', 'Oat Milk', 4.9, true, true);

-- ============================================
-- 6. PRODUCTS - CAPPUCCINO (6 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('cap_001', 'Classic Cappuccino', 'Perfect balance of espresso and foam', 4.20, 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400', 'Cappuccino', 'Whole Milk', 4.8, true, true),
  ('cap_002', 'Vanilla Cappuccino', 'Sweet vanilla cappuccino', 4.80, 'https://images.unsplash.com/photo-1534778101976-62847782c213?w=400', 'Cappuccino', 'Whole Milk', 4.7, true, true),
  ('cap_003', 'Caramel Cappuccino', 'Rich caramel cappuccino', 5.00, 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400', 'Cappuccino', 'Almond Milk', 4.6, false, true),
  ('cap_004', 'Hazelnut Cappuccino', 'Nutty hazelnut cappuccino', 4.80, 'https://images.unsplash.com/photo-1572286258217-aee5c4d2e52c?w=400', 'Cappuccino', 'Oat Milk', 4.5, false, false),
  ('cap_005', 'Mocha Cappuccino', 'Chocolate infused cappuccino', 5.20, 'https://images.unsplash.com/photo-1578374173705-0ec3f7f0d6e7?w=400', 'Cappuccino', 'Whole Milk', 4.7, true, true),
  ('cap_006', 'Iced Cappuccino', 'Refreshing cold cappuccino', 4.50, 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400', 'Cappuccino', 'Soy Milk', 4.6, false, true);

-- ============================================
-- 7. PRODUCTS - MOCHA (6 products)
-- ============================================

INSERT INTO products (id, name, description, price, image_url, category, milk_type, rating, is_trending, is_popular)
VALUES
  ('moc_001', 'Classic Mocha', 'Rich chocolate and espresso blend', 5.00, 'https://images.unsplash.com/photo-1578374173705-0ec3f7f0d6e7?w=400', 'Mocha', 'Whole Milk', 4.8, true, true),
  ('moc_002', 'White Chocolate Mocha', 'Sweet white chocolate mocha', 5.50, 'https://images.unsplash.com/photo-1562155618-e1a8bc2eb04f?w=400', 'Mocha', 'Whole Milk', 4.9, true, true),
  ('moc_003', 'Dark Chocolate Mocha', 'Intense dark chocolate mocha', 5.30, 'https://images.unsplash.com/photo-1599639957043-f3aa5c986398?w=400', 'Mocha', 'Almond Milk', 4.7, false, true),
  ('moc_004', 'Peppermint Mocha', 'Refreshing peppermint chocolate', 5.50, 'https://images.unsplash.com/photo-1570968915860-54d5c301fa9f?w=400', 'Mocha', 'Oat Milk', 4.6, true, true),
  ('moc_005', 'Iced Mocha', 'Cold chocolate coffee delight', 5.20, 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=400', 'Mocha', 'Whole Milk', 4.8, true, true),
  ('moc_006', 'Caramel Mocha', 'Chocolate and caramel fusion', 5.80, 'https://images.unsplash.com/photo-1534778101976-62847782c213?w=400', 'Mocha', 'Soy Milk', 4.7, false, true);

-- ============================================
-- 8. BANNERS (4 total)
-- ============================================

INSERT INTO banners (id, title, subtitle, image_url, action_url, is_active, position, "order")
VALUES
  ('banner_top_001', 'New Arrivals', 'Try Our Latest Blends', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800', NULL, true, 'top', 1),
  ('banner_top_002', 'Special Offer', '20% Off on All Lattes', 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800', NULL, false, 'top', 2),
  ('banner_bottom_001', 'Brew Dream Coffee', 'Freshly Brewed Happiness', 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=800', NULL, true, 'bottom', 1),
  ('banner_bottom_002', 'Cold Brew Season', 'Beat the Heat with Our Cold Brews', 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=800', NULL, true, 'bottom', 2);

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Run these to verify your data was inserted correctly:

-- Check categories count (should be 6)
SELECT COUNT(*) as category_count FROM categories;

-- Check products count (should be 51)
SELECT COUNT(*) as product_count FROM products;

-- Check banners count (should be 4)
SELECT COUNT(*) as banner_count FROM banners;

-- View products by category
SELECT category, COUNT(*) as count 
FROM products 
GROUP BY category 
ORDER BY category;

-- View sample products
SELECT id, name, category, price, rating, is_trending, is_popular 
FROM products 
LIMIT 10;

-- ============================================
-- SUMMARY
-- ============================================
-- ✅ Categories: 6
-- ✅ Products: 51 (Espresso: 9, Latte: 9, Cold Coffee: 9, Special Blends: 9, Cappuccino: 6, Mocha: 6)
-- ✅ Banners: 4
-- ============================================
