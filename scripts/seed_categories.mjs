/**
 * Seed Categories for Shopistr
 * Organized parent-child hierarchy for wooden handmade products
 * Run: node scripts/seed_categories.mjs
 */

import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';

// Initialize Firebase Admin with default credentials (gcloud auth)
const app = initializeApp({
  credential: applicationDefault(),
  projectId: 'shopistr-519cd',
});

const db = getFirestore();

// ============================================================
// CATEGORY DATA — Smart hierarchy: 10 parents + subcategories
// ============================================================

const categories = [
  // ── 1. KITCHEN & DINING ──
  {
    id: 'kitchen_dining',
    name: 'Kitchen & Dining',
    slug: 'kitchen-dining',
    description: 'Handcrafted wooden kitchen essentials and dining accessories',
    parentId: null,
    sortOrder: 1,
    icon: '🍽️',
  },
  { id: 'kitchen_essentials', name: 'Kitchen Essentials', slug: 'kitchen-essentials', parentId: 'kitchen_dining', sortOrder: 1 },
  { id: 'dining_essentials', name: 'Dining Essentials', slug: 'dining-essentials', parentId: 'kitchen_dining', sortOrder: 2 },
  { id: 'serving_essentials', name: 'Serving Essentials', slug: 'serving-essentials', parentId: 'kitchen_dining', sortOrder: 3 },
  { id: 'tableware', name: 'Tableware', slug: 'tableware', parentId: 'kitchen_dining', sortOrder: 4 },
  { id: 'food_storage', name: 'Food Storage', slug: 'food-storage', parentId: 'kitchen_dining', sortOrder: 5 },
  { id: 'cooking_accessories', name: 'Cooking Accessories', slug: 'cooking-accessories', parentId: 'kitchen_dining', sortOrder: 6 },
  { id: 'daily_use_kitchenware', name: 'Daily Use Kitchenware', slug: 'daily-use-kitchenware', parentId: 'kitchen_dining', sortOrder: 7 },

  // ── 2. HOME DÉCOR ──
  {
    id: 'home_decor',
    name: 'Home Décor',
    slug: 'home-decor',
    description: 'Beautiful wooden decorative pieces for your home',
    parentId: null,
    sortOrder: 2,
    icon: '🏠',
  },
  { id: 'handcrafted_decor', name: 'Handcrafted Décor', slug: 'handcrafted-decor', parentId: 'home_decor', sortOrder: 1 },
  { id: 'antique_style_decor', name: 'Antique Style Décor', slug: 'antique-style-decor', parentId: 'home_decor', sortOrder: 2 },
  { id: 'vintage_decor', name: 'Vintage Home Décor', slug: 'vintage-home-decor', parentId: 'home_decor', sortOrder: 3 },
  { id: 'rustic_decor', name: 'Rustic Home Décor', slug: 'rustic-home-decor', parentId: 'home_decor', sortOrder: 4 },
  { id: 'modern_decor', name: 'Modern Décor', slug: 'modern-decor', parentId: 'home_decor', sortOrder: 5 },
  { id: 'minimal_decor', name: 'Minimal Décor', slug: 'minimal-decor', parentId: 'home_decor', sortOrder: 6 },
  { id: 'luxury_decor', name: 'Luxury Décor', slug: 'luxury-decor', parentId: 'home_decor', sortOrder: 7 },
  { id: 'traditional_decor', name: 'Traditional Décor', slug: 'traditional-decor', parentId: 'home_decor', sortOrder: 8 },

  // ── 3. WALL DÉCOR ──
  {
    id: 'wall_decor',
    name: 'Wall Décor',
    slug: 'wall-decor',
    description: 'Wooden wall shelves, accents and decorative wall pieces',
    parentId: null,
    sortOrder: 3,
    icon: '🧱',
  },
  { id: 'wall_shelves', name: 'Wall Shelves', slug: 'wall-shelves', parentId: 'wall_decor', sortOrder: 1 },
  { id: 'decorative_shelves', name: 'Decorative Shelves', slug: 'decorative-shelves', parentId: 'wall_decor', sortOrder: 2 },
  { id: 'floating_shelves', name: 'Floating Shelves', slug: 'floating-shelves', parentId: 'wall_decor', sortOrder: 3 },
  { id: 'wall_mounted_decor', name: 'Wall Mounted Décor', slug: 'wall-mounted-decor', parentId: 'wall_decor', sortOrder: 4 },
  { id: 'wall_accents', name: 'Wall Accents', slug: 'wall-accents', parentId: 'wall_decor', sortOrder: 5 },
  { id: 'statement_wall_pieces', name: 'Statement Wall Pieces', slug: 'statement-wall-pieces', parentId: 'wall_decor', sortOrder: 6 },

  // ── 4. TABLE DÉCOR ──
  {
    id: 'table_decor',
    name: 'Table Décor',
    slug: 'table-decor',
    description: 'Elegant wooden table decorations and centerpieces',
    parentId: null,
    sortOrder: 4,
    icon: '🪵',
  },

  // ── 5. STORAGE & ORGANIZERS ──
  {
    id: 'storage_organizers',
    name: 'Storage & Organizers',
    slug: 'storage-organizers',
    description: 'Wooden storage solutions and organizers for every space',
    parentId: null,
    sortOrder: 5,
    icon: '🗄️',
  },
  { id: 'home_storage', name: 'Home Storage', slug: 'home-storage', parentId: 'storage_organizers', sortOrder: 1 },
  { id: 'kitchen_storage', name: 'Kitchen Storage', slug: 'kitchen-storage', parentId: 'storage_organizers', sortOrder: 2 },
  { id: 'table_organizers', name: 'Table Organizers', slug: 'table-organizers', parentId: 'storage_organizers', sortOrder: 3 },
  { id: 'multipurpose_storage', name: 'Multipurpose Storage', slug: 'multipurpose-storage', parentId: 'storage_organizers', sortOrder: 4 },
  { id: 'decorative_storage', name: 'Decorative Storage', slug: 'decorative-storage', parentId: 'storage_organizers', sortOrder: 5 },

  // ── 6. BAR & VINTAGE ──
  {
    id: 'bar_vintage',
    name: 'Bar & Vintage',
    slug: 'bar-vintage',
    description: 'Vintage and bar-style wooden accessories',
    parentId: null,
    sortOrder: 6,
    icon: '🍷',
  },

  // ── 7. GIFT COLLECTION ──
  {
    id: 'gift_collection',
    name: 'Gift Collection',
    slug: 'gift-collection',
    description: 'Handpicked wooden gifts for every occasion',
    parentId: null,
    sortOrder: 7,
    icon: '🎁',
  },
  { id: 'handmade_gifts', name: 'Handmade Gifts', slug: 'handmade-gifts', parentId: 'gift_collection', sortOrder: 1 },
  { id: 'home_gifting', name: 'Home Gifting', slug: 'home-gifting', parentId: 'gift_collection', sortOrder: 2 },
  { id: 'festive_collection', name: 'Festive Collection', slug: 'festive-collection', parentId: 'gift_collection', sortOrder: 3 },
  { id: 'corporate_gifting', name: 'Corporate Gifting', slug: 'corporate-gifting', parentId: 'gift_collection', sortOrder: 4 },
  { id: 'premium_gifting', name: 'Premium Gifting', slug: 'premium-gifting', parentId: 'gift_collection', sortOrder: 5 },

  // ── 8. ECO-FRIENDLY ──
  {
    id: 'eco_friendly',
    name: 'Eco-Friendly Collection',
    slug: 'eco-friendly-collection',
    description: 'Sustainable, eco-friendly handmade wooden products',
    parentId: null,
    sortOrder: 8,
    icon: '🌱',
  },
  { id: 'sustainable_products', name: 'Sustainable Products', slug: 'sustainable-products', parentId: 'eco_friendly', sortOrder: 1 },
  { id: 'artisan_made', name: 'Artisan Made', slug: 'artisan-made', parentId: 'eco_friendly', sortOrder: 2 },
  { id: 'natural_products', name: 'Natural Products', slug: 'natural-products', parentId: 'eco_friendly', sortOrder: 3 },
  { id: 'plastic_free', name: 'Plastic-Free Collection', slug: 'plastic-free-collection', parentId: 'eco_friendly', sortOrder: 4 },

  // ── 9. PREMIUM COLLECTION ──
  {
    id: 'premium_collection',
    name: 'Premium Collection',
    slug: 'premium-collection',
    description: 'Luxury handcrafted wooden pieces for the discerning buyer',
    parentId: null,
    sortOrder: 9,
    icon: '⭐',
  },
  { id: 'solid_wood', name: 'Solid Wood Collection', slug: 'solid-wood-collection', parentId: 'premium_collection', sortOrder: 1 },
  { id: 'reclaimed_wood', name: 'Reclaimed Wood Collection', slug: 'reclaimed-wood-collection', parentId: 'premium_collection', sortOrder: 2 },
  { id: 'wood_iron', name: 'Wood & Iron Collection', slug: 'wood-iron-collection', parentId: 'premium_collection', sortOrder: 3 },
  { id: 'limited_edition', name: 'Limited Edition', slug: 'limited-edition', parentId: 'premium_collection', sortOrder: 4 },
  { id: 'exclusive_collection', name: 'Exclusive Collection', slug: 'exclusive-collection', parentId: 'premium_collection', sortOrder: 5 },

  // ── 10. UTILITY PRODUCTS ──
  {
    id: 'utility_products',
    name: 'Utility Products',
    slug: 'utility-products',
    description: 'Functional wooden products for daily use',
    parentId: null,
    sortOrder: 10,
    icon: '🧭',
  },
  { id: 'daily_use', name: 'Daily Use Collection', slug: 'daily-use-collection', parentId: 'utility_products', sortOrder: 1 },
  { id: 'office_use', name: 'Office Use Collection', slug: 'office-use-collection', parentId: 'utility_products', sortOrder: 2 },
  { id: 'cafe_restaurant', name: 'Café & Restaurant Use', slug: 'cafe-restaurant-use', parentId: 'utility_products', sortOrder: 3 },

  // ── SPECIAL COLLECTIONS (tags, not browseable categories) ──
  {
    id: 'new_arrivals',
    name: 'New Arrivals',
    slug: 'new-arrivals',
    description: 'Latest additions to our collection',
    parentId: null,
    sortOrder: 11,
    icon: '🆕',
    isSpecial: true,
  },
  {
    id: 'best_sellers',
    name: 'Best Sellers',
    slug: 'best-sellers',
    description: 'Our most popular products',
    parentId: null,
    sortOrder: 12,
    icon: '🔥',
    isSpecial: true,
  },
  {
    id: 'trending',
    name: 'Trending Products',
    slug: 'trending-products',
    description: 'What\'s trending right now',
    parentId: null,
    sortOrder: 13,
    icon: '📈',
    isSpecial: true,
  },
  {
    id: 'seasonal',
    name: 'Seasonal Collection',
    slug: 'seasonal-collection',
    description: 'Seasonal and festive specials',
    parentId: null,
    sortOrder: 14,
    icon: '🎄',
    isSpecial: true,
  },
];

// ============================================================
// SEED FUNCTION
// ============================================================

async function seedCategories() {
  console.log('🌱 Seeding categories...\n');

  // First delete all existing categories
  const existing = await db.collection('categories').listDocuments();
  if (existing.length > 0) {
    console.log(`🗑️  Deleting ${existing.length} existing categories...`);
    const batch = db.batch();
    for (const doc of existing) {
      batch.delete(doc);
    }
    await batch.commit();
    console.log('   Done.\n');
  }

  // Seed new categories in batches
  const batchSize = 20;
  let count = 0;

  for (let i = 0; i < categories.length; i += batchSize) {
    const batch = db.batch();
    const chunk = categories.slice(i, i + batchSize);

    for (const cat of chunk) {
      const ref = db.collection('categories').doc(cat.id);
      batch.set(ref, {
        name: cat.name,
        slug: cat.slug,
        description: cat.description || '',
        imageUrl: cat.imageUrl || null,
        parentId: cat.parentId || null,
        sortOrder: cat.sortOrder,
        isActive: true,
        productCount: 0,
        icon: cat.icon || null,
        isSpecial: cat.isSpecial || false,
        createdAt: FieldValue.serverTimestamp(),
      });
      count++;
    }

    await batch.commit();
  }

  // Print summary
  const parents = categories.filter(c => !c.parentId);
  const children = categories.filter(c => c.parentId);
  const specials = categories.filter(c => c.isSpecial);

  console.log(`✅ Seeded ${count} categories:`);
  console.log(`   ${parents.length - specials.length} main categories`);
  console.log(`   ${children.length} subcategories`);
  console.log(`   ${specials.length} special collections`);
  console.log('\n📋 Category tree:\n');

  for (const parent of parents) {
    const subs = children.filter(c => c.parentId === parent.id);
    const label = parent.isSpecial ? '  [Special]' : '';
    console.log(`${parent.icon || '📁'} ${parent.name}${label}`);
    for (const sub of subs) {
      console.log(`   └─ ${sub.name}`);
    }
  }

  console.log('\n🎉 Done!');
}

seedCategories().catch(console.error);
