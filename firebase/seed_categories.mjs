/**
 * Optional one-time database seed script for Cloud Firestore `categories`
 * and Firebase Realtime Database `live_pulse/gold_usd`.
 *
 * Usage:
 *   npm install firebase-admin
 *   export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccountKey.json
 *   export FIREBASE_DATABASE_URL=https://YOUR_PROJECT_ID-default-rtdb.firebaseio.com
 *   node firebase/seed_categories.mjs
 */

import admin from 'firebase-admin';

if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  console.error('Set GOOGLE_APPLICATION_CREDENTIALS to your Firebase service account JSON path.');
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  databaseURL: process.env.FIREBASE_DATABASE_URL,
});

const db = admin.firestore();
const rtdb = admin.database();

const categories = [
  { categoryId: 'gold-currency', categoryName: 'Gold Currency' },
  { categoryId: 'trending', categoryName: 'Trending' },
  { categoryId: 'business', categoryName: 'Business' },
  { categoryId: 'sports', categoryName: 'Sports' },
  { categoryId: 'entertainment', categoryName: 'Entertainment' },
  { categoryId: 'health', categoryName: 'Health' },
  { categoryId: 'science', categoryName: 'Science' },
  { categoryId: 'top-headlines', categoryName: 'Top Headlines' },
];

async function seed() {
  const batch = db.batch();
  for (const cat of categories) {
    batch.set(db.collection('categories').doc(cat.categoryId), cat, { merge: true });
  }
  await batch.commit();

  if (process.env.FIREBASE_DATABASE_URL) {
    await rtdb.ref('live_pulse/gold_usd').set({
      goldUsdPrice: '$2,684.40/oz',
      goldChange: '+0.84%',
      dollarIndex: '105.42 DXY',
      dollarChange: '-0.18%',
      breakingHeadline: 'Gold steady near session highs as currency traders weigh central bank guidance.',
      updatedAt: Date.now(),
    });
  }

  console.log('Seeded Firestore categories and Realtime Database live_pulse successfully.');
  process.exit(0);
}

seed().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
