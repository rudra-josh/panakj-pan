const { initializeApp, cert, getApps } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getAuth } = require('firebase-admin/auth');
const path = require('path');
const fs = require('fs');

let db = null;
let auth = null;
let isFirebaseInitialized = false;

try {
  const serviceAccountPath = path.join(__dirname, 'firebase-service-account.json');
  if (fs.existsSync(serviceAccountPath)) {
    const serviceAccount = require(serviceAccountPath);

    if (!getApps().length) {
      initializeApp({
        credential: cert(serviceAccount),
        projectId: serviceAccount.project_id || 'device-streaming-1cce51be'
      });
    }

    db = getFirestore();
    auth = getAuth();
    isFirebaseInitialized = true;
    console.log('\x1b[32m%s\x1b[0m', `🔥 [FIREBASE] Successfully initialized Firebase Admin SDK (Project: ${serviceAccount.project_id})`);
  } else {
    console.warn('[FIREBASE WARNING] firebase-service-account.json not found in config directory.');
  }
} catch (err) {
  console.error('[FIREBASE ERROR] Failed to initialize Firebase Admin SDK:', err.message);
}

module.exports = {
  db,
  auth,
  isFirebaseInitialized
};
