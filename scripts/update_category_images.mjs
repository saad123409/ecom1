/**
 * Update Category Images in Firestore
 * Adds relevant wooden product Unsplash images to each category
 * 
 * Run: node scripts/update_category_images.mjs
 */

import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { readFileSync } from 'fs';
import { dirname, join } from 'path';
import { fileURLToPath } from 'url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const serviceAccount = JSON.parse(
  readFileSync(join(__dirname, 'serviceAccountKey.json'), 'utf8')
);

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

// Category ID → Unsplash image URL mapping
// All images are royalty-free wooden/handmade product images from Unsplash
const categoryImages = {
  // ── PARENT CATEGORIES ──
  'kitchen_dining':     'https://images.unsplash.com/photo-1556909114-44e3e70034e2?w=400&h=400&fit=crop&q=80',
  'home_decor':         'https://images.unsplash.com/photo-1616046229478-9901c5536a45?w=400&h=400&fit=crop&q=80',
  'wall_decor':         'https://images.unsplash.com/photo-1513519245088-0e12902e35ca?w=400&h=400&fit=crop&q=80',
  'table_decor':        'https://images.unsplash.com/photo-1594026112284-02bb6f3352fe?w=400&h=400&fit=crop&q=80',
  'storage_organizers': 'https://images.unsplash.com/photo-1597072689227-8882273e8f6a?w=400&h=400&fit=crop&q=80',
  'bar_vintage':        'https://images.unsplash.com/photo-1582056615449-56e9f5bd884f?w=400&h=400&fit=crop&q=80',
  'gift_collection':    'https://images.unsplash.com/photo-1549465220-1a8b9238f495?w=400&h=400&fit=crop&q=80',
  'eco_friendly':       'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?w=400&h=400&fit=crop&q=80',
  'premium_collection': 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400&h=400&fit=crop&q=80',
  'utility_products':   'https://images.unsplash.com/photo-1581783898377-1c85bf937427?w=400&h=400&fit=crop&q=80',

  // ── KITCHEN & DINING SUBCATEGORIES ──
  'kitchen_essentials':    'https://images.unsplash.com/photo-1615484477778-ca3b77940c25?w=400&h=400&fit=crop&q=80',
  'dining_essentials':     'https://images.unsplash.com/photo-1614886137291-af48f1ff58eb?w=400&h=400&fit=crop&q=80',
  'serving_essentials':    'https://images.unsplash.com/photo-1605522561233-768ad7a8fabf?w=400&h=400&fit=crop&q=80',
  'tableware':             'https://images.unsplash.com/photo-1603199506016-5838d17aabb5?w=400&h=400&fit=crop&q=80',
  'food_storage':          'https://images.unsplash.com/photo-1584568694244-14fbdf83bd30?w=400&h=400&fit=crop&q=80',
  'cooking_accessories':   'https://images.unsplash.com/photo-1590794056226-79ef3a8147e1?w=400&h=400&fit=crop&q=80',
  'daily_use_kitchenware': 'https://images.unsplash.com/photo-1556910103-1c02745aae4d?w=400&h=400&fit=crop&q=80',

  // ── HOME DÉCOR SUBCATEGORIES ──
  'handcrafted_decor':  'https://images.unsplash.com/photo-1513519245088-0e12902e35ca?w=400&h=400&fit=crop&q=80',
  'antique_style_decor':'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=400&h=400&fit=crop&q=80',
  'vintage_decor':      'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=400&h=400&fit=crop&q=80',
  'rustic_decor':       'https://images.unsplash.com/photo-1600585152220-90363fe7e115?w=400&h=400&fit=crop&q=80',
  'modern_decor':       'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400&h=400&fit=crop&q=80',
  'minimal_decor':      'https://images.unsplash.com/photo-1598300042247-d088f8ab3a91?w=400&h=400&fit=crop&q=80',
  'luxury_decor':       'https://images.unsplash.com/photo-1618219908412-a29a1bb7b86e?w=400&h=400&fit=crop&q=80',
  'traditional_decor':  'https://images.unsplash.com/photo-1531685250784-7569952593d2?w=400&h=400&fit=crop&q=80',

  // ── WALL DÉCOR SUBCATEGORIES ──
  'wall_shelves':         'https://images.unsplash.com/photo-1532372576444-dda954194ad0?w=400&h=400&fit=crop&q=80',
  'decorative_shelves':   'https://images.unsplash.com/photo-1594624269420-19b5b2229a0c?w=400&h=400&fit=crop&q=80',
  'floating_shelves':     'https://images.unsplash.com/photo-1593085260707-5377ba37f868?w=400&h=400&fit=crop&q=80',
  'wall_mounted_decor':   'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&q=80',
  'wall_accents':         'https://images.unsplash.com/photo-1581783898377-1c85bf937427?w=400&h=400&fit=crop&q=80',
  'statement_wall_pieces':'https://images.unsplash.com/photo-1609799517470-5c3a1a147092?w=400&h=400&fit=crop&q=80',

  // ── STORAGE & ORGANIZERS SUBCATEGORIES ──
  'home_storage':         'https://images.unsplash.com/photo-1595428774223-ef52624120d2?w=400&h=400&fit=crop&q=80',
  'kitchen_storage':      'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400&h=400&fit=crop&q=80',
  'table_organizers':     'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?w=400&h=400&fit=crop&q=80',
  'multipurpose_storage': 'https://images.unsplash.com/photo-1542621334-a254cf47733d?w=400&h=400&fit=crop&q=80',
  'decorative_storage':   'https://images.unsplash.com/photo-1517705008128-361805f42e86?w=400&h=400&fit=crop&q=80',

  // ── GIFT COLLECTION SUBCATEGORIES ──
  'handmade_gifts':     'https://images.unsplash.com/photo-1513885535751-8b9238bd345a?w=400&h=400&fit=crop&q=80',
  'home_gifting':        'https://images.unsplash.com/photo-1512909006721-3d6018887383?w=400&h=400&fit=crop&q=80',
  'festive_collection':  'https://images.unsplash.com/photo-1511988617509-a57c8a288659?w=400&h=400&fit=crop&q=80',
  'corporate_gifting':   'https://images.unsplash.com/photo-1543071293-d91175a68672?w=400&h=400&fit=crop&q=80',
  'premium_gifting':     'https://images.unsplash.com/photo-1513519245088-0e12902e35ca?w=400&h=400&fit=crop&q=80',

  // ── ECO-FRIENDLY SUBCATEGORIES ──
  'sustainable_products': 'https://images.unsplash.com/photo-1604187351574-c75ca79f5807?w=400&h=400&fit=crop&q=80',
  'artisan_made':         'https://images.unsplash.com/photo-1452587925148-ce544e77e70d?w=400&h=400&fit=crop&q=80',
  'natural_products':     'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=400&fit=crop&q=80',
  'plastic_free':         'https://images.unsplash.com/photo-1605600659908-0ef719419d41?w=400&h=400&fit=crop&q=80',

  // ── PREMIUM COLLECTION SUBCATEGORIES ──
  'solid_wood':           'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=400&h=400&fit=crop&q=80',
  'reclaimed_wood':       'https://images.unsplash.com/photo-1604079628040-94301bb21b91?w=400&h=400&fit=crop&q=80',
  'wood_iron':            'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400&h=400&fit=crop&q=80',
  'limited_edition':      'https://images.unsplash.com/photo-1618219908412-a29a1bb7b86e?w=400&h=400&fit=crop&q=80',
  'exclusive_collection': 'https://images.unsplash.com/photo-1600585152220-90363fe7e115?w=400&h=400&fit=crop&q=80',

  // ── UTILITY SUBCATEGORIES ──
  'daily_use':          'https://images.unsplash.com/photo-1590794056226-79ef3a8147e1?w=400&h=400&fit=crop&q=80',
  'office_use':         'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?w=400&h=400&fit=crop&q=80',
  'cafe_restaurant':    'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=400&h=400&fit=crop&q=80',

  // ── SPECIAL COLLECTIONS ──
  'new_arrivals':       'https://images.unsplash.com/photo-1616046229478-9901c5536a45?w=400&h=400&fit=crop&q=80',
  'best_sellers':       'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400&h=400&fit=crop&q=80',
  'trending_now':       'https://images.unsplash.com/photo-1594026112284-02bb6f3352fe?w=400&h=400&fit=crop&q=80',
  'sale':               'https://images.unsplash.com/photo-1549465220-1a8b9238f495?w=400&h=400&fit=crop&q=80',
};

async function updateCategoryImages() {
  const batch = db.batch();
  let count = 0;

  for (const [catId, imageUrl] of Object.entries(categoryImages)) {
    const ref = db.collection('categories').doc(catId);
    const doc = await ref.get();
    
    if (doc.exists) {
      batch.update(ref, { imageUrl });
      count++;
      console.log(`  ✅ ${catId} → image set`);
    } else {
      console.log(`  ⚠️  ${catId} — not found in Firestore, skipping`);
    }
  }

  if (count > 0) {
    await batch.commit();
    console.log(`\n🎉 Updated images for ${count} categories!`);
  } else {
    console.log('\n⚠️ No categories found to update.');
  }
}

updateCategoryImages().catch(console.error);
