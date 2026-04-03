const admin = require('firebase-admin');

// Initialize Firebase Admin SDK
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const auth = admin.auth();
const db = admin.firestore();

const ADMIN_EMAIL = 'admin@shopistr.com';
const ADMIN_PASSWORD = 'Admin@123';

async function createAdminUser() {
  try {
    console.log('Creating admin user...');
    
    // Check if user already exists
    let userRecord;
    try {
      userRecord = await auth.getUserByEmail(ADMIN_EMAIL);
      console.log('User already exists:', userRecord.uid);
    } catch (error) {
      if (error.code === 'auth/user-not-found') {
        // Create new user
        userRecord = await auth.createUser({
          email: ADMIN_EMAIL,
          password: ADMIN_PASSWORD,
          displayName: 'Admin',
          emailVerified: true,
        });
        console.log('User created:', userRecord.uid);
      } else {
        throw error;
      }
    }

    // Create/update user document in Firestore
    const userDoc = {
      email: ADMIN_EMAIL,
      displayName: 'Admin',
      role: {
        admin: true,
        superAdmin: true,
      },
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLoginAt: null,
    };

    await db.collection('users').doc(userRecord.uid).set(userDoc, { merge: true });
    console.log('Firestore document created/updated');

    console.log('\n✅ Admin user created successfully!');
    console.log('================================');
    console.log('Email:', ADMIN_EMAIL);
    console.log('Password:', ADMIN_PASSWORD);
    console.log('UID:', userRecord.uid);
    console.log('================================\n');

    process.exit(0);
  } catch (error) {
    console.error('Error creating admin user:', error);
    process.exit(1);
  }
}

createAdminUser();
