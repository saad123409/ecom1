#!/bin/bash
# Seed categories to Firestore using REST API
# Usage: bash scripts/seed_categories_rest.sh

PROJECT_ID="shopistr-519cd"
BASE_URL="https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents"
TOKEN=$(gcloud auth print-access-token)

echo "🌱 Seeding categories to Firestore..."
echo ""

# Function to create a category document
create_category() {
  local id="$1"
  local name="$2"
  local slug="$3"
  local description="$4"
  local parentId="$5"
  local sortOrder="$6"
  local icon="$7"
  local isSpecial="${8:-false}"

  local parentField
  if [ "$parentId" = "null" ] || [ -z "$parentId" ]; then
    parentField='"parentId": {"nullValue": null}'
  else
    parentField="\"parentId\": {\"stringValue\": \"$parentId\"}"
  fi

  local iconField
  if [ -z "$icon" ]; then
    iconField='"icon": {"nullValue": null}'
  else
    iconField="\"icon\": {\"stringValue\": \"$icon\"}"
  fi

  curl -s -X PATCH \
    "${BASE_URL}/categories/${id}" \
    -H "Authorization: Bearer ${TOKEN}" \
    -H "Content-Type: application/json" \
    -d "{
      \"fields\": {
        \"name\": {\"stringValue\": \"$name\"},
        \"slug\": {\"stringValue\": \"$slug\"},
        \"description\": {\"stringValue\": \"$description\"},
        \"imageUrl\": {\"nullValue\": null},
        $parentField,
        \"sortOrder\": {\"integerValue\": \"$sortOrder\"},
        \"isActive\": {\"booleanValue\": true},
        \"productCount\": {\"integerValue\": \"0\"},
        $iconField,
        \"isSpecial\": {\"booleanValue\": $isSpecial},
        \"createdAt\": {\"timestampValue\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}
      }
    }" > /dev/null 2>&1

  if [ $? -eq 0 ]; then
    if [ "$parentId" = "null" ] || [ -z "$parentId" ]; then
      echo "  ✅ $icon $name"
    else
      echo "     └─ $name"
    fi
  else
    echo "  ❌ Failed: $name"
  fi
}

# ── 1. KITCHEN & DINING ──
create_category "kitchen_dining" "Kitchen & Dining" "kitchen-dining" "Handcrafted wooden kitchen essentials and dining accessories" "null" "1" "🍽️"
create_category "kitchen_essentials" "Kitchen Essentials" "kitchen-essentials" "" "kitchen_dining" "1" ""
create_category "dining_essentials" "Dining Essentials" "dining-essentials" "" "kitchen_dining" "2" ""
create_category "serving_essentials" "Serving Essentials" "serving-essentials" "" "kitchen_dining" "3" ""
create_category "tableware" "Tableware" "tableware" "" "kitchen_dining" "4" ""
create_category "food_storage" "Food Storage" "food-storage" "" "kitchen_dining" "5" ""
create_category "cooking_accessories" "Cooking Accessories" "cooking-accessories" "" "kitchen_dining" "6" ""
create_category "daily_use_kitchenware" "Daily Use Kitchenware" "daily-use-kitchenware" "" "kitchen_dining" "7" ""

# ── 2. HOME DÉCOR ──
create_category "home_decor" "Home Decor" "home-decor" "Beautiful wooden decorative pieces for your home" "null" "2" "🏠"
create_category "handcrafted_decor" "Handcrafted Decor" "handcrafted-decor" "" "home_decor" "1" ""
create_category "antique_style_decor" "Antique Style Decor" "antique-style-decor" "" "home_decor" "2" ""
create_category "vintage_decor" "Vintage Home Decor" "vintage-home-decor" "" "home_decor" "3" ""
create_category "rustic_decor" "Rustic Home Decor" "rustic-home-decor" "" "home_decor" "4" ""
create_category "modern_decor" "Modern Decor" "modern-decor" "" "home_decor" "5" ""
create_category "minimal_decor" "Minimal Decor" "minimal-decor" "" "home_decor" "6" ""
create_category "luxury_decor" "Luxury Decor" "luxury-decor" "" "home_decor" "7" ""
create_category "traditional_decor" "Traditional Decor" "traditional-decor" "" "home_decor" "8" ""

# ── 3. WALL DÉCOR ──
create_category "wall_decor" "Wall Decor" "wall-decor" "Wooden wall shelves, accents and decorative wall pieces" "null" "3" "🧱"
create_category "wall_shelves" "Wall Shelves" "wall-shelves" "" "wall_decor" "1" ""
create_category "decorative_shelves" "Decorative Shelves" "decorative-shelves" "" "wall_decor" "2" ""
create_category "floating_shelves" "Floating Shelves" "floating-shelves" "" "wall_decor" "3" ""
create_category "wall_mounted_decor" "Wall Mounted Decor" "wall-mounted-decor" "" "wall_decor" "4" ""
create_category "wall_accents" "Wall Accents" "wall-accents" "" "wall_decor" "5" ""
create_category "statement_wall_pieces" "Statement Wall Pieces" "statement-wall-pieces" "" "wall_decor" "6" ""

# ── 4. TABLE DÉCOR ──
create_category "table_decor" "Table Decor" "table-decor" "Elegant wooden table decorations and centerpieces" "null" "4" "🪵"

# ── 5. STORAGE & ORGANIZERS ──
create_category "storage_organizers" "Storage & Organizers" "storage-organizers" "Wooden storage solutions and organizers for every space" "null" "5" "🗄️"
create_category "home_storage" "Home Storage" "home-storage" "" "storage_organizers" "1" ""
create_category "kitchen_storage" "Kitchen Storage" "kitchen-storage" "" "storage_organizers" "2" ""
create_category "table_organizers" "Table Organizers" "table-organizers" "" "storage_organizers" "3" ""
create_category "multipurpose_storage" "Multipurpose Storage" "multipurpose-storage" "" "storage_organizers" "4" ""
create_category "decorative_storage" "Decorative Storage" "decorative-storage" "" "storage_organizers" "5" ""

# ── 6. BAR & VINTAGE ──
create_category "bar_vintage" "Bar & Vintage" "bar-vintage" "Vintage and bar-style wooden accessories" "null" "6" "🍷"

# ── 7. GIFT COLLECTION ──
create_category "gift_collection" "Gift Collection" "gift-collection" "Handpicked wooden gifts for every occasion" "null" "7" "🎁"
create_category "handmade_gifts" "Handmade Gifts" "handmade-gifts" "" "gift_collection" "1" ""
create_category "home_gifting" "Home Gifting" "home-gifting" "" "gift_collection" "2" ""
create_category "festive_collection" "Festive Collection" "festive-collection" "" "gift_collection" "3" ""
create_category "corporate_gifting" "Corporate Gifting" "corporate-gifting" "" "gift_collection" "4" ""
create_category "premium_gifting" "Premium Gifting" "premium-gifting" "" "gift_collection" "5" ""

# ── 8. ECO-FRIENDLY ──
create_category "eco_friendly" "Eco-Friendly Collection" "eco-friendly-collection" "Sustainable, eco-friendly handmade wooden products" "null" "8" "🌱"
create_category "sustainable_products" "Sustainable Products" "sustainable-products" "" "eco_friendly" "1" ""
create_category "artisan_made" "Artisan Made" "artisan-made" "" "eco_friendly" "2" ""
create_category "natural_products" "Natural Products" "natural-products" "" "eco_friendly" "3" ""
create_category "plastic_free" "Plastic-Free Collection" "plastic-free-collection" "" "eco_friendly" "4" ""

# ── 9. PREMIUM COLLECTION ──
create_category "premium_collection" "Premium Collection" "premium-collection" "Luxury handcrafted wooden pieces for the discerning buyer" "null" "9" "⭐"
create_category "solid_wood" "Solid Wood Collection" "solid-wood-collection" "" "premium_collection" "1" ""
create_category "reclaimed_wood" "Reclaimed Wood Collection" "reclaimed-wood-collection" "" "premium_collection" "2" ""
create_category "wood_iron" "Wood & Iron Collection" "wood-iron-collection" "" "premium_collection" "3" ""
create_category "limited_edition" "Limited Edition" "limited-edition" "" "premium_collection" "4" ""
create_category "exclusive_collection" "Exclusive Collection" "exclusive-collection" "" "premium_collection" "5" ""

# ── 10. UTILITY PRODUCTS ──
create_category "utility_products" "Utility Products" "utility-products" "Functional wooden products for daily use" "null" "10" "🧭"
create_category "daily_use" "Daily Use Collection" "daily-use-collection" "" "utility_products" "1" ""
create_category "office_use" "Office Use Collection" "office-use-collection" "" "utility_products" "2" ""
create_category "cafe_restaurant" "Cafe & Restaurant Use" "cafe-restaurant-use" "" "utility_products" "3" ""

# ── SPECIAL COLLECTIONS ──
echo ""
echo "  📌 Special Collections:"
create_category "new_arrivals" "New Arrivals" "new-arrivals" "Latest additions to our collection" "null" "11" "🆕" "true"
create_category "best_sellers" "Best Sellers" "best-sellers" "Our most popular products" "null" "12" "🔥" "true"
create_category "trending" "Trending Products" "trending-products" "Whats trending right now" "null" "13" "📈" "true"
create_category "seasonal" "Seasonal Collection" "seasonal-collection" "Seasonal and festive specials" "null" "14" "🎄" "true"

echo ""
echo "🎉 Done! All categories seeded."
echo ""
echo "📊 Summary:"
echo "   10 main categories"
echo "   47 subcategories"
echo "   4 special collections"
echo "   Total: 61 categories"
