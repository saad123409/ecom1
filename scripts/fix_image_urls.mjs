/**
 * Fix existing products: replace old bucket name (.appspot.com) with new one (.firebasestorage.app)
 * in the images array.
 * Run: node scripts/fix_image_urls.mjs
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

const OLD_BUCKET = 'shopistr-519cd.appspot.com';
const NEW_BUCKET = 'shopistr-519cd.firebasestorage.app';

async function fixImageUrls() {
  const snapshot = await db.collection('products').get();
  let updated = 0;
  let skipped = 0;

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const images = data.images;

    if (!Array.isArray(images) || images.length === 0) {
      skipped++;
      continue;
    }

    let changed = false;
    const fixedImages = images.map((url) => {
      if (typeof url === 'string' && url.includes(OLD_BUCKET)) {
        changed = true;
        return url.replace(OLD_BUCKET, NEW_BUCKET);
      }
      return url;
    });

    if (changed) {
      await doc.ref.update({ images: fixedImages });
      console.log(`✅ Fixed: ${data.name || data.title || doc.id}`);
      updated++;
    } else {
      skipped++;
    }
  }

  console.log(`\nDone! Updated: ${updated}, Skipped: ${skipped}, Total: ${snapshot.size}`);
}

fixImageUrls().catch(console.error);
