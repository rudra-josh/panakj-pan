const express = require('express');
const router = express.Router();
const { syncAllDataToFirebase } = require('../utils/syncToFirebase');
const { isFirebaseInitialized } = require('../config/firebase');

router.get('/status', (req, res) => {
  res.json({
    firebaseInitialized: isFirebaseInitialized,
    projectId: 'device-streaming-1cce51be'
  });
});

router.post('/sync', async (req, res) => {
  const result = await syncAllDataToFirebase();
  if (result.success) {
    res.json({ message: 'Data synced to Firebase Firestore successfully', counts: result.counts });
  } else {
    res.status(500).json({ message: 'Firebase sync failed', error: result.error });
  }
});

module.exports = router;
