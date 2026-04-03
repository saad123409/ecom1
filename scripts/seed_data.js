// Seed data script for Shopistr Admin Dashboard
// Run with: node scripts/seed_data.js

const admin = require('firebase-admin');

// Initialize Firebase Admin
const serviceAccount = require('../service-account.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

const categories = [
  {
    id: 'electronics',
    name: 'Electronics',
    description: 'Phones, Laptops, Accessories',
    image: 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=400',
    isActive: true,
    order: 1
  },
  {
    id: 'clothing',
    name: 'Clothing',
    description: 'Men & Women Fashion',
    image: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=400',
    isActive: true,
    order: 2
  },
  {
    id: 'home',
    name: 'Home & Living',
    description: 'Furniture, Decor, Kitchen',
    image: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400',
    isActive: true,
    order: 3
  },
  {
    id: 'beauty',
    name: 'Beauty & Health',
    description: 'Skincare, Makeup, Wellness',
    image: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400',
    isActive: true,
    order: 4
  }
];

const products = [
  {
    name: 'iPhone 15 Pro',
    description: 'Latest Apple smartphone with A17 Pro chip, titanium design, and advanced camera system.',
    categoryId: 'electronics',
    categoryName: 'Electronics',
    basePrice: 129900,
    salePrice: 119900,
    stock: 25,
    images: ['https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'IPHONE15PRO',
    weight: 0.187
  },
  {
    name: 'Samsung Galaxy S24 Ultra',
    description: 'Premium Android flagship with S Pen, 200MP camera, and Snapdragon 8 Gen 3.',
    categoryId: 'electronics',
    categoryName: 'Electronics',
    basePrice: 134999,
    stock: 15,
    images: ['https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'SAMS24ULTRA'
  },
  {
    name: 'MacBook Air M3',
    description: 'Ultra-thin laptop with M3 chip, all-day battery, and stunning Retina display.',
    categoryId: 'electronics',
    categoryName: 'Electronics',
    basePrice: 114900,
    stock: 8,
    images: ['https://images.unsplash.com/photo-1611186871348-b1ce696e52c9?w=400'],
    isActive: true,
    isFeatured: false,
    sku: 'MBAIRM3'
  },
  {
    name: 'Sony WH-1000XM5',
    description: 'Industry-leading noise cancelling wireless headphones with 30-hour battery.',
    categoryId: 'electronics',
    categoryName: 'Electronics',
    basePrice: 29990,
    salePrice: 24990,
    stock: 5,
    images: ['https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'SONYWH1000XM5'
  },
  {
    name: 'Men\'s Classic Polo Shirt',
    description: 'Premium cotton polo shirt, perfect for casual and semi-formal occasions.',
    categoryId: 'clothing',
    categoryName: 'Clothing',
    basePrice: 1499,
    salePrice: 999,
    stock: 150,
    images: ['https://images.unsplash.com/photo-1625910513413-5fc28c0d8c53?w=400'],
    isActive: true,
    isFeatured: false,
    sku: 'POLO-M-CLASSIC'
  },
  {
    name: 'Women\'s Summer Dress',
    description: 'Floral print summer dress, lightweight and comfortable for all-day wear.',
    categoryId: 'clothing',
    categoryName: 'Clothing',
    basePrice: 2499,
    stock: 75,
    images: ['https://images.unsplash.com/photo-1572804013427-4d7ca7268217?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'DRESS-W-SUMMER'
  },
  {
    name: 'Premium Leather Sofa',
    description: '3-seater genuine leather sofa with modern design and premium comfort.',
    categoryId: 'home',
    categoryName: 'Home & Living',
    basePrice: 89999,
    salePrice: 74999,
    stock: 3,
    images: ['https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'SOFA-LEATHER-3S'
  },
  {
    name: 'Ceramic Dinner Set',
    description: '24-piece ceramic dinner set with elegant design for family dining.',
    categoryId: 'home',
    categoryName: 'Home & Living',
    basePrice: 4999,
    stock: 0,
    images: ['https://images.unsplash.com/photo-1603199506016-5d54ebfc4e37?w=400'],
    isActive: true,
    isFeatured: false,
    sku: 'DINNER-CERAMIC-24'
  },
  {
    name: 'Vitamin C Serum',
    description: 'Brightening vitamin C serum with hyaluronic acid for glowing skin.',
    categoryId: 'beauty',
    categoryName: 'Beauty & Health',
    basePrice: 1299,
    salePrice: 999,
    stock: 200,
    images: ['https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=400'],
    isActive: true,
    isFeatured: true,
    sku: 'SERUM-VITC'
  },
  {
    name: 'Organic Shampoo',
    description: 'Sulfate-free organic shampoo for healthy, shiny hair.',
    categoryId: 'beauty',
    categoryName: 'Beauty & Health',
    basePrice: 599,
    stock: 2,
    images: ['https://images.unsplash.com/photo-1535585209827-a15fcdbc4c2d?w=400'],
    isActive: true,
    isFeatured: false,
    sku: 'SHAMPOO-ORG'
  }
];

const orders = [
  {
    status: 'delivered',
    paymentStatus: 'completed',
    total: 149890,
    subtotal: 144890,
    shippingCost: 5000,
    shippingAddress: {
      name: 'Rahul Kumar',
      phone: '+91 9876543210',
      address: '123 Main Street',
      city: 'Mumbai',
      state: 'Maharashtra',
      pincode: '400001'
    },
    items: [
      { productId: 'prod1', name: 'iPhone 15 Pro', quantity: 1, price: 119900 },
      { productId: 'prod2', name: 'Sony WH-1000XM5', quantity: 1, price: 24990 }
    ],
    createdAt: new Date(Date.now() - 2 * 24 * 60 * 60 * 1000)
  },
  {
    status: 'processing',
    paymentStatus: 'completed',
    total: 77498,
    subtotal: 74998,
    shippingCost: 2500,
    shippingAddress: {
      name: 'Priya Sharma',
      phone: '+91 9876543211',
      address: '456 Park Avenue',
      city: 'Delhi',
      state: 'Delhi',
      pincode: '110001'
    },
    items: [
      { productId: 'prod3', name: 'Premium Leather Sofa', quantity: 1, price: 74999 }
    ],
    createdAt: new Date(Date.now() - 1 * 24 * 60 * 60 * 1000)
  },
  {
    status: 'pending',
    paymentStatus: 'pending',
    total: 3497,
    subtotal: 2997,
    shippingCost: 500,
    shippingAddress: {
      name: 'Amit Patel',
      phone: '+91 9876543212',
      address: '789 Garden View',
      city: 'Ahmedabad',
      state: 'Gujarat',
      pincode: '380001'
    },
    items: [
      { productId: 'prod4', name: 'Men\'s Classic Polo Shirt', quantity: 2, price: 999 },
      { productId: 'prod5', name: 'Vitamin C Serum', quantity: 1, price: 999 }
    ],
    createdAt: new Date()
  },
  {
    status: 'shipped',
    paymentStatus: 'completed',
    total: 137499,
    subtotal: 134999,
    shippingCost: 2500,
    shippingAddress: {
      name: 'Sneha Reddy',
      phone: '+91 9876543213',
      address: '101 Tech Park',
      city: 'Bangalore',
      state: 'Karnataka',
      pincode: '560001'
    },
    items: [
      { productId: 'prod6', name: 'Samsung Galaxy S24 Ultra', quantity: 1, price: 134999 }
    ],
    createdAt: new Date(Date.now() - 3 * 24 * 60 * 60 * 1000)
  },
  {
    status: 'delivered',
    paymentStatus: 'completed',
    total: 117400,
    subtotal: 114900,
    shippingCost: 2500,
    shippingAddress: {
      name: 'Vikram Singh',
      phone: '+91 9876543214',
      address: '202 Lake View',
      city: 'Chennai',
      state: 'Tamil Nadu',
      pincode: '600001'
    },
    items: [
      { productId: 'prod7', name: 'MacBook Air M3', quantity: 1, price: 114900 }
    ],
    createdAt: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)
  }
];

async function seedData() {
  console.log('Starting data seeding...\n');

  // Create categories
  console.log('Creating categories...');
  for (const category of categories) {
    const { id, ...data } = category;
    await db.collection('categories').doc(id).set({
      ...data,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    console.log(`  ✓ Created category: ${category.name}`);
  }

  // Create products
  console.log('\nCreating products...');
  for (const product of products) {
    const docRef = db.collection('products').doc();
    await docRef.set({
      ...product,
      id: docRef.id,
      attributes: {},
      variants: [],
      videos: [],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    console.log(`  ✓ Created product: ${product.name}`);
  }

  // Create orders
  console.log('\nCreating orders...');
  for (const order of orders) {
    const docRef = db.collection('orders').doc();
    await docRef.set({
      ...order,
      id: docRef.id,
      createdAt: admin.firestore.Timestamp.fromDate(order.createdAt),
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
    console.log(`  ✓ Created order: ${order.shippingAddress.name} - ${order.status}`);
  }

  // Create a banner
  console.log('\nCreating banners...');
  await db.collection('banners').doc('banner1').set({
    title: 'Summer Sale',
    subtitle: 'Up to 50% off on Electronics',
    image: 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?w=800',
    link: '/products?category=electronics',
    isActive: true,
    priority: 1,
    startDate: admin.firestore.Timestamp.fromDate(new Date()),
    endDate: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 30 * 24 * 60 * 60 * 1000)),
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  });
  console.log('  ✓ Created banner: Summer Sale');

  console.log('\n✅ Data seeding completed successfully!');
  process.exit(0);
}

seedData().catch(error => {
  console.error('Error seeding data:', error);
  process.exit(1);
});
