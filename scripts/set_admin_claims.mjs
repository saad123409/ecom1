import { initializeApp, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { execSync } from 'child_process';

// Use gcloud application default credentials via firebase CLI
// First get a fresh access token
const projectId = 'shopistr-519cd';
const adminUid = 'krztybBOPwZzYGxbGvZCnqjbHOv2';

// Use GOOGLE_APPLICATION_CREDENTIALS or application default
initializeApp({ projectId });

const auth = getAuth();

async function setAdminClaims() {
  try {
    // First check current claims
    const user = await auth.getUser(adminUid);
    console.log('Current user:', user.email);
    console.log('Current claims:', JSON.stringify(user.customClaims));

    // Set admin custom claims
    await auth.setCustomUserClaims(adminUid, { 
      admin: true, 
      role: 'super_admin' 
    });
    
    // Verify
    const updated = await auth.getUser(adminUid);
    console.log('Updated claims:', JSON.stringify(updated.customClaims));
    console.log('\n✅ Custom claims set successfully!');
    console.log('⚠️  Admin must sign out and sign back in for claims to take effect.');
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
}

setAdminClaims();
