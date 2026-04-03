// Setup Handmade Wooden Products for Shopistr (using Client SDK)
import { initializeApp } from 'firebase/app';
import { getFirestore, doc, setDoc, collection, getDocs, writeBatch } from 'firebase/firestore';
import { getAuth, signInWithEmailAndPassword } from 'firebase/auth';

const firebaseConfig = {
  apiKey: "AIzaSyAz0TM6SY9UInc44uTGJDd3BzzRPBhf3Mo",
  authDomain: "shopistr-519cd.firebaseapp.com",
  projectId: "shopistr-519cd",
  storageBucket: "shopistr-519cd.firebasestorage.app",
  messagingSenderId: "677637655652",
  appId: "1:677637655652:web:991f7c7991490f9627e371"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);
const auth = getAuth(app);

// Admin credentials
const ADMIN_EMAIL = 'admin@shopistr.com';
const ADMIN_PASSWORD = 'Admin@123';

async function clearCollection(collectionName) {
  console.log(`🗑️ Clearing ${collectionName}...`);
  const snapshot = await getDocs(collection(db, collectionName));
  const batch = writeBatch(db);
  snapshot.docs.forEach(doc => {
    batch.delete(doc.ref);
  });
  await batch.commit();
  console.log(`  ✓ Cleared ${snapshot.docs.length} documents`);
}

async function setupData() {
  console.log('🔐 Logging in as admin...');
  
  try {
    await signInWithEmailAndPassword(auth, ADMIN_EMAIL, ADMIN_PASSWORD);
    console.log('✅ Logged in successfully!\n');
  } catch (error) {
    console.error('❌ Login failed:', error.message);
    console.log('Make sure admin user exists. Run: node create_admin.js first');
    process.exit(1);
  }

  console.log('🪵 Setting up Handmade Wooden Products Store...\n');

  // Clear existing categories and products
  await clearCollection('categories');
  await clearCollection('products');

  // Create Categories for Handmade Wooden Products
  console.log('\n📁 Creating Categories...');
  const categories = [
    { 
      id: 'wooden_decor', 
      name: 'Wooden Decor',
      slug: 'wooden-decor',
      description: 'Beautiful handcrafted wooden decorative items for your home',
      imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
      isActive: true, 
      sortOrder: 1,
      productCount: 2
    },
    { 
      id: 'kitchen_wooden', 
      name: 'Kitchen & Dining',
      slug: 'kitchen-dining',
      description: 'Handmade wooden kitchen utensils, bowls and serving items',
      imageUrl: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400',
      isActive: true, 
      sortOrder: 2,
      productCount: 3
    },
    { 
      id: 'furniture', 
      name: 'Wooden Furniture',
      slug: 'wooden-furniture',
      description: 'Premium handcrafted wooden furniture pieces',
      imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
      isActive: true, 
      sortOrder: 3,
      productCount: 2
    },
    { 
      id: 'gifts', 
      name: 'Handmade Gifts',
      slug: 'handmade-gifts',
      description: 'Unique handcrafted wooden gifts for special occasions',
      imageUrl: 'https://images.unsplash.com/photo-1513519245088-0e12902e35a6?w=400',
      isActive: true, 
      sortOrder: 4,
      productCount: 2
    },
    { 
      id: 'toys', 
      name: 'Wooden Toys',
      slug: 'wooden-toys',
      description: 'Safe and eco-friendly handmade wooden toys for kids',
      imageUrl: 'https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=400',
      isActive: true, 
      sortOrder: 5,
      productCount: 2
    },
    { 
      id: 'organizers', 
      name: 'Storage & Organizers',
      slug: 'storage-organizers',
      description: 'Handcrafted wooden storage boxes and organizers',
      imageUrl: 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=400',
      isActive: true, 
      sortOrder: 6,
      productCount: 2
    }
  ];

  for (const cat of categories) {
    await setDoc(doc(db, 'categories', cat.id), {
      ...cat,
      createdAt: new Date(),
      updatedAt: new Date()
    });
    console.log(`  ✓ ${cat.name}`);
  }

  // Create Handmade Wooden Products
  console.log('\n📦 Creating Products...');
  const products = [
    // Wooden Decor
    {
      id: 'wood_wall_art_01',
      name: 'Handcarved Wooden Wall Art',
      title: 'Handcarved Wooden Wall Art',
      description: 'Beautiful handcarved wooden wall art featuring traditional Indian motifs. Each piece is unique and crafted by skilled artisans using premium teak wood.',
      price: 2499,
      mrp: 3499,
      categoryId: 'wooden_decor',
      images: ['https://images.unsplash.com/photo-1582131503261-fca1d1c0589f?w=600'],
      stock: 15,
      isActive: true,
      featured: true,
      tags: ['wall art', 'handcarved', 'teak wood', 'decor'],
      attributes: [
        { name: 'Material', value: 'Teak Wood' },
        { name: 'Size', value: '24 x 18 inches' },
        { name: 'Weight', value: '2.5 kg' }
      ]
    },
    {
      id: 'wood_elephant_01',
      name: 'Wooden Elephant Sculpture',
      title: 'Wooden Elephant Sculpture',
      description: 'Elegant handcrafted elephant sculpture made from premium rosewood. Perfect for living room decor or as a gift.',
      price: 1899,
      mrp: 2499,
      categoryId: 'wooden_decor',
      images: ['https://images.unsplash.com/photo-1564429238535-9426a6023628?w=600'],
      stock: 20,
      isActive: true,
      featured: true,
      tags: ['elephant', 'sculpture', 'rosewood', 'decor'],
      attributes: [
        { name: 'Material', value: 'Rosewood' },
        { name: 'Height', value: '8 inches' },
        { name: 'Finish', value: 'Natural Polish' }
      ]
    },
    // Kitchen & Dining
    {
      id: 'wood_bowl_set_01',
      name: 'Handcrafted Wooden Bowl Set',
      title: 'Handcrafted Wooden Bowl Set (Set of 4)',
      description: 'Beautiful set of 4 handcrafted wooden bowls made from mango wood. Perfect for serving salads, fruits, or snacks.',
      price: 1299,
      mrp: 1799,
      categoryId: 'kitchen_wooden',
      images: ['https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=600'],
      stock: 30,
      isActive: true,
      featured: true,
      tags: ['bowls', 'mango wood', 'serving', 'kitchen'],
      attributes: [
        { name: 'Material', value: 'Mango Wood' },
        { name: 'Set Contains', value: '4 Bowls' },
        { name: 'Diameter', value: '6 inches each' }
      ]
    },
    {
      id: 'wood_cutting_board_01',
      name: 'Premium Wooden Cutting Board',
      title: 'Premium Wooden Cutting Board',
      description: 'Durable and beautiful cutting board made from acacia wood. Features juice groove and easy-grip handles.',
      price: 999,
      mrp: 1499,
      categoryId: 'kitchen_wooden',
      images: ['https://images.unsplash.com/photo-1594226801341-41427b4e5c22?w=600'],
      stock: 40,
      isActive: true,
      featured: false,
      tags: ['cutting board', 'acacia', 'kitchen', 'cooking'],
      attributes: [
        { name: 'Material', value: 'Acacia Wood' },
        { name: 'Size', value: '15 x 10 inches' },
        { name: 'Features', value: 'Juice Groove, Handles' }
      ]
    },
    {
      id: 'wood_spice_box_01',
      name: 'Handmade Wooden Spice Box',
      title: 'Handmade Wooden Spice Box (Masala Dabba)',
      description: 'Traditional Indian spice box (Masala Dabba) handcrafted from sheesham wood with 7 compartments.',
      price: 799,
      mrp: 1199,
      categoryId: 'kitchen_wooden',
      images: ['https://images.unsplash.com/photo-1532336414038-cf19250c5757?w=600'],
      stock: 25,
      isActive: true,
      featured: true,
      tags: ['spice box', 'masala dabba', 'sheesham', 'kitchen'],
      attributes: [
        { name: 'Material', value: 'Sheesham Wood' },
        { name: 'Compartments', value: '7' },
        { name: 'Lid Type', value: 'Rotating with Glass Top' }
      ]
    },
    // Furniture
    {
      id: 'wood_side_table_01',
      name: 'Handcrafted Side Table',
      title: 'Handcrafted Wooden Side Table',
      description: 'Elegant side table handcrafted from premium mango wood with traditional carved legs.',
      price: 4999,
      mrp: 6999,
      categoryId: 'furniture',
      images: ['https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=600'],
      stock: 8,
      isActive: true,
      featured: true,
      tags: ['side table', 'furniture', 'mango wood', 'carved'],
      attributes: [
        { name: 'Material', value: 'Mango Wood' },
        { name: 'Height', value: '24 inches' },
        { name: 'Top Diameter', value: '18 inches' }
      ]
    },
    {
      id: 'wood_stool_01',
      name: 'Rajasthani Painted Wooden Stool',
      title: 'Rajasthani Hand-Painted Wooden Stool',
      description: 'Colorful hand-painted wooden stool featuring traditional Rajasthani artwork. Perfect as accent furniture.',
      price: 2999,
      mrp: 3999,
      categoryId: 'furniture',
      images: ['https://images.unsplash.com/photo-1503602642458-232111445657?w=600'],
      stock: 12,
      isActive: true,
      featured: false,
      tags: ['stool', 'painted', 'rajasthani', 'furniture'],
      attributes: [
        { name: 'Material', value: 'Mango Wood' },
        { name: 'Height', value: '12 inches' },
        { name: 'Style', value: 'Rajasthani Hand-Painted' }
      ]
    },
    // Gifts
    {
      id: 'wood_photo_frame_01',
      name: 'Handcarved Photo Frame',
      title: 'Handcarved Wooden Photo Frame',
      description: 'Beautiful handcarved photo frame with intricate floral patterns. Perfect gift for loved ones.',
      price: 599,
      mrp: 899,
      categoryId: 'gifts',
      images: ['https://images.unsplash.com/photo-1513519245088-0e12902e35a6?w=600'],
      stock: 50,
      isActive: true,
      featured: true,
      tags: ['photo frame', 'carved', 'gift', 'decor'],
      attributes: [
        { name: 'Material', value: 'Sheesham Wood' },
        { name: 'Photo Size', value: '5 x 7 inches' },
        { name: 'Frame Size', value: '8 x 10 inches' }
      ]
    },
    {
      id: 'wood_jewelry_box_01',
      name: 'Handcrafted Jewelry Box',
      title: 'Handcrafted Wooden Jewelry Box',
      description: 'Elegant jewelry box with brass inlay work. Features multiple compartments and velvet lining.',
      price: 1499,
      mrp: 1999,
      categoryId: 'gifts',
      images: ['https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=600'],
      stock: 35,
      isActive: true,
      featured: true,
      tags: ['jewelry box', 'brass inlay', 'gift', 'storage'],
      attributes: [
        { name: 'Material', value: 'Sheesham Wood with Brass Inlay' },
        { name: 'Compartments', value: '5' },
        { name: 'Size', value: '8 x 6 x 4 inches' }
      ]
    },
    // Toys
    {
      id: 'wood_train_set_01',
      name: 'Wooden Train Set',
      title: 'Handmade Wooden Train Set',
      description: 'Safe and colorful wooden train set for kids. Made with non-toxic paints and smooth finish.',
      price: 899,
      mrp: 1299,
      categoryId: 'toys',
      images: ['https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=600'],
      stock: 25,
      isActive: true,
      featured: true,
      tags: ['train', 'toys', 'kids', 'wooden'],
      attributes: [
        { name: 'Material', value: 'Pine Wood' },
        { name: 'Pieces', value: '12' },
        { name: 'Age Group', value: '3+ years' }
      ]
    },
    {
      id: 'wood_puzzle_01',
      name: 'Wooden Animal Puzzle',
      title: 'Handmade Wooden Animal Puzzle',
      description: 'Educational wooden puzzle with colorful animal shapes. Develops motor skills and creativity.',
      price: 499,
      mrp: 699,
      categoryId: 'toys',
      images: ['https://images.unsplash.com/photo-1515488764276-beab7607c1e6?w=600'],
      stock: 40,
      isActive: true,
      featured: false,
      tags: ['puzzle', 'educational', 'kids', 'animals'],
      attributes: [
        { name: 'Material', value: 'Beech Wood' },
        { name: 'Pieces', value: '24' },
        { name: 'Age Group', value: '2+ years' }
      ]
    },
    // Organizers
    {
      id: 'wood_desk_organizer_01',
      name: 'Wooden Desk Organizer',
      title: 'Handcrafted Wooden Desk Organizer',
      description: 'Keep your desk tidy with this handcrafted wooden organizer. Multiple compartments for pens, cards and supplies.',
      price: 699,
      mrp: 999,
      categoryId: 'organizers',
      images: ['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=600'],
      stock: 30,
      isActive: true,
      featured: true,
      tags: ['desk organizer', 'office', 'storage', 'wooden'],
      attributes: [
        { name: 'Material', value: 'Mango Wood' },
        { name: 'Compartments', value: '6' },
        { name: 'Size', value: '10 x 6 x 5 inches' }
      ]
    },
    {
      id: 'wood_storage_box_01',
      name: 'Carved Storage Trunk',
      title: 'Handcarved Wooden Storage Trunk',
      description: 'Vintage-style storage trunk with beautiful hand-carved designs. Perfect for storing blankets, accessories.',
      price: 3499,
      mrp: 4499,
      categoryId: 'organizers',
      images: ['https://images.unsplash.com/photo-1558997519-83ea9252edf8?w=600'],
      stock: 10,
      isActive: true,
      featured: false,
      tags: ['trunk', 'storage', 'carved', 'vintage'],
      attributes: [
        { name: 'Material', value: 'Sheesham Wood' },
        { name: 'Size', value: '24 x 15 x 15 inches' },
        { name: 'Style', value: 'Vintage Carved' }
      ]
    }
  ];

  for (const prod of products) {
    await setDoc(doc(db, 'products', prod.id), {
      ...prod,
      rating: 0,
      reviewCount: 0,
      createdAt: new Date(),
      updatedAt: new Date()
    });
    console.log(`  ✓ ${prod.name} - ₹${prod.price}`);
  }

  console.log('\n✅ Handmade Wooden Products Store Setup Complete!');
  console.log(`   📁 ${categories.length} Categories`);
  console.log(`   📦 ${products.length} Products`);
  
  process.exit(0);
}

setupData().catch(err => {
  console.error('Error:', err);
  process.exit(1);
});
