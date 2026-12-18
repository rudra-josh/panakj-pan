const express = require('express');
const router = express.Router();
const { syncAllDataToFirebase } = require('../utils/syncToFirebase');
const { isFirebaseInitialized } = require('../config/firebase');
const { auth, requireRole } = require('../middleware/auth');

router.get('/status', (req, res) => {
  res.json({
    firebaseInitialized: isFirebaseInitialized,
    projectId: 'device-streaming-1cce51be'
  });
});

router.post('/sync', auth, requireRole('admin'), async (req, res) => {
  const result = await syncAllDataToFirebase();
  if (result.success) {
    res.json({ message: 'Data synced to Firebase Firestore successfully', counts: result.counts });
  } else {
    res.status(500).json({ message: 'Firebase sync failed', error: result.error });
  }
});

module.exports = router;
