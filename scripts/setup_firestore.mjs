// Setup Firestore data using Firebase Web SDK
import { initializeApp } from 'firebase/app';
import { getFirestore, doc, setDoc, collection, getDocs } from 'firebase/firestore';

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

async function setupData() {
  console.log('Setting up Firestore data...\n');

  // Create admin user
  console.log('Creating admin user document...');
  try {
    await setDoc(doc(db, 'users', 'VvsV9vGbU6glJXiLuGHzsCSia5r2'), {
      email: 'admin@shopistr.com',
      displayName: 'Admin',
      role: 'admin',
      isActive: true,
      createdAt: new Date(),
      updatedAt: new Date()
    });
    console.log('✓ Admin user created');
  } catch (e) {
    console.log('Admin user error:', e.message);
  }

  // Create categories
  console.log('\nCreating categories...');
  const categories = [
    { id: 'electronics', name: 'Electronics', description: 'Phones, Laptops', isActive: true, order: 1 },
    { id: 'clothing', name: 'Clothing', description: 'Fashion', isActive: true, order: 2 },
    { id: 'home', name: 'Home & Living', description: 'Furniture', isActive: true, order: 3 },
    { id: 'beauty', name: 'Beauty', description: 'Skincare', isActive: true, order: 4 }
  ];

  for (const cat of categories) {
    try {
      await setDoc(doc(db, 'categories', cat.id), {
        ...cat,
        createdAt: new Date(),
        updatedAt: new Date()
      });
      console.log(`  ✓ ${cat.name}`);
    } catch (e) {
      console.log(`  ✗ ${cat.name}: ${e.message}`);
    }
  }

  // Create products
  console.log('\nCreating products...');
  const products = [
    { name: 'iPhone 15 Pro', categoryId: 'electronics', basePrice: 129900, stock: 25, isActive: true, isFeatured: true },
    { name: 'Samsung S24', categoryId: 'electronics', basePrice: 99900, stock: 15, isActive: true, isFeatured: true },
    { name: 'MacBook Air', categoryId: 'electronics', basePrice: 114900, stock: 8, isActive: true, isFeatured: false },
    { name: 'Polo Shirt', categoryId: 'clothing', basePrice: 1499, stock: 150, isActive: true, isFeatured: false },
    { name: 'Summer Dress', categoryId: 'clothing', basePrice: 2499, stock: 75, isActive: true, isFeatured: true },
    { name: 'Leather Sofa', categoryId: 'home', basePrice: 89999, salePrice: 74999, stock: 3, isActive: true, isFeatured: true },
    { name: 'Vitamin C Serum', categoryId: 'beauty', basePrice: 1299, stock: 200, isActive: true, isFeatured: true }
  ];

  for (let i = 0; i < products.length; i++) {
    try {
      await setDoc(doc(db, 'products', `prod_${i+1}`), {
        ...products[i],
        description: `High quality ${products[i].name}`,
        images: [],
        videos: [],
        attributes: {},
        variants: [],
        sku: `SKU-${i+1}`,
        createdAt: new Date(),
        updatedAt: new Date()
      });
      console.log(`  ✓ ${products[i].name}`);
    } catch (e) {
      console.log(`  ✗ ${products[i].name}: ${e.message}`);
    }
  }

  // Verify
  console.log('\nVerifying data...');
  const productsSnap = await getDocs(collection(db, 'products'));
  console.log(`Products: ${productsSnap.size}`);
  const catsSnap = await getDocs(collection(db, 'categories'));
  console.log(`Categories: ${catsSnap.size}`);

  console.log('\n✅ Setup complete!');
  process.exit(0);
}

setupData().catch(e => {
  console.error('Error:', e);
  process.exit(1);
});
