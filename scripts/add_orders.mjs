import { initializeApp } from 'firebase/app';
import { getFirestore, doc, setDoc } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: "AIzaSyAz0TM6SY9UInc44uTGJDd3BzzRPBhf3Mo",
  projectId: "shopistr-519cd"
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

async function addOrders() {
  console.log('Adding sample orders...\n');
  
  const orders = [
    {
      id: 'order_001',
      status: 'delivered',
      paymentStatus: 'completed',
      total: 149890,
      subtotal: 144890,
      shippingCost: 5000,
      shippingAddress: { name: 'Rahul Kumar', phone: '+91 9876543210', city: 'Mumbai', state: 'Maharashtra' },
      items: [{ productId: 'prod_1', name: 'iPhone 15 Pro', quantity: 1, price: 129900 }],
      createdAt: new Date(Date.now() - 2*24*60*60*1000)
    },
    {
      id: 'order_002',
      status: 'processing',
      paymentStatus: 'completed',
      total: 77498,
      subtotal: 74998,
      shippingCost: 2500,
      shippingAddress: { name: 'Priya Sharma', phone: '+91 9876543211', city: 'Delhi', state: 'Delhi' },
      items: [{ productId: 'prod_6', name: 'Leather Sofa', quantity: 1, price: 74999 }],
      createdAt: new Date(Date.now() - 1*24*60*60*1000)
    },
    {
      id: 'order_003',
      status: 'pending',
      paymentStatus: 'pending',
      total: 3497,
      subtotal: 2997,
      shippingCost: 500,
      shippingAddress: { name: 'Amit Patel', phone: '+91 9876543212', city: 'Ahmedabad', state: 'Gujarat' },
      items: [{ productId: 'prod_4', name: 'Polo Shirt', quantity: 2, price: 1499 }],
      createdAt: new Date()
    },
    {
      id: 'order_004',
      status: 'shipped',
      paymentStatus: 'completed',
      total: 99900,
      subtotal: 97400,
      shippingCost: 2500,
      shippingAddress: { name: 'Sneha Reddy', phone: '+91 9876543213', city: 'Bangalore', state: 'Karnataka' },
      items: [{ productId: 'prod_2', name: 'Samsung S24', quantity: 1, price: 99900 }],
      createdAt: new Date(Date.now() - 3*24*60*60*1000)
    }
  ];

  for (const order of orders) {
    try {
      const { id, ...data } = order;
      await setDoc(doc(db, 'orders', id), { ...data, updatedAt: new Date() });
      console.log(`✓ ${order.shippingAddress.name} - ${order.status}`);
    } catch (e) {
      console.log(`✗ ${order.id}: ${e.message}`);
    }
  }
  
  console.log('\n✅ Orders added!');
  process.exit(0);
}

addOrders().catch(e => { console.error(e); process.exit(1); });
