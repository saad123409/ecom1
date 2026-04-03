/**
 * Fix existing products: copy first video from 'videos' array to 'videoUrl' field
 * Run: node scripts/fix_video_urls.mjs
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

async function fixVideoUrls() {
  const snapshot = await db.collection('products').get();
  let fixed = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const videos = data.videos || [];
    const videoUrl = data.videoUrl;

    // If product has videos but no videoUrl, set it
    if (videos.length > 0 && !videoUrl) {
      await doc.ref.update({ videoUrl: videos[0] });
      console.log(`  ✅ ${doc.id} (${data.name || data.title}) → videoUrl set from videos[0]`);
      fixed++;
    }
  }

  console.log(`\n🎉 Fixed ${fixed} products (${snapshot.size} total checked)`);
}

fixVideoUrls().catch(console.error);
