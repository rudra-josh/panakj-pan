const { db, isFirebaseInitialized } = require('../config/firebase');
const { FieldValue } = require('firebase-admin/firestore');
const pool = require('../config/db');

async function syncUserToFirebase(emailOrId) {
  if (!isFirebaseInitialized || !db) return;
  try {
    const isId = typeof emailOrId === 'number' || /^\d+$/.test(emailOrId);
    const sql = isId ? 'SELECT * FROM users WHERE id=?' : 'SELECT * FROM users WHERE email=?';
    const [rows] = await pool.query(sql, [emailOrId]);

    if (rows.length) {
      const u = rows[0];
      const userData = {
        id: u.id,
        name: u.name,
        email: u.email,
        phone: u.phone || null,
        role: u.role || 'customer',
        reset_otp: u.reset_otp || null,
        reset_otp_expires: u.reset_otp_expires ? new Date(u.reset_otp_expires).toISOString() : null,
        plain_password: FieldValue.delete(),
        updated_at: new Date()
      };

      // Save/sync to main 'users' collection
      await db.collection('users').doc(String(u.id)).set(userData, { merge: true });

      // Save/sync role-specific collections in Firebase Firestore
      const userRole = (u.role || 'customer').toString().toLowerCase();
      if (userRole === 'admin' || userRole === 'seller') {
        await db.collection('sellers').doc(String(u.id)).set({
          ...userData,
          seller_id: u.id,
          shop_name: u.name,
          terminal: 'Botad Main Terminal',
          status: 'ACTIVE'
        }, { merge: true });
        console.log(`🔥 [FIREBASE] Synced seller member ${u.email} to 'sellers' collection!`);
      } else if (userRole === 'delivery') {
        await db.collection('delivery_partners').doc(String(u.id)).set({
          ...userData,
          partner_id: u.id,
          rider_name: u.name,
          status: 'ACTIVE'
        }, { merge: true });
        console.log(`🔥 [FIREBASE] Synced delivery partner member ${u.email} to 'delivery_partners' collection!`);
      }

      // Save/sync active OTP to dedicated 'otps' collection in Firestore
      if (u.reset_otp) {
        const cleanEmailKey = u.email.toLowerCase().replace(/[^a-z0-9]/g, '_');
        await db.collection('otps').doc(cleanEmailKey).set({
          email: u.email,
          otp: String(u.reset_otp),
          expires_at: u.reset_otp_expires ? new Date(u.reset_otp_expires).toISOString() : null,
          created_at: new Date()
        });
      }

      console.log(`🔥 [FIREBASE] Synced user ${u.email} (Role: ${u.role}, OTP: ${u.reset_otp || 'N/A'}) to Firebase Firestore!`);
    }
  } catch (err) {
    console.warn(`[FIREBASE WARNING] Failed to sync user ${emailOrId} to Firebase:`, err.message);
  }
}


async function syncAllDataToFirebase() {
  if (!isFirebaseInitialized || !db) {
    console.log('[FIREBASE SYNC] Firebase is not initialized. Skipping data upload.');
    return { success: false, message: 'Firebase not initialized' };
  }

  try {
    console.log('\n==================================================');
    console.log('🔥 [FIREBASE SYNC] Starting data sync to Firebase Firestore...');

    // 1. Sync Categories
    const [categories] = await pool.query('SELECT * FROM categories');
    if (categories && categories.length) {
      const catBatch = db.batch();
      categories.forEach(cat => {
        const ref = db.collection('categories').doc(String(cat.id));
        catBatch.set(ref, {
          id: cat.id,
          name: cat.name,
          updated_at: new Date()
        }, { merge: true });
      });
      await catBatch.commit();
      console.log(`✅ [FIREBASE SYNC] Synced ${categories.length} Categories to Firestore ('categories' collection).`);
    }

    // 2. Sync Products
    const [products] = await pool.query('SELECT * FROM products');
    if (products && products.length) {
      const prodBatch = db.batch();
      products.forEach(p => {
        const ref = db.collection('products').doc(String(p.id));
        prodBatch.set(ref, {
          id: p.id,
          category_id: p.category_id,
          name: p.name,
          description: p.description || '',
          price: Number(p.price),
          image_url: p.image_url || '',
          is_available: Boolean(p.is_available),
          updated_at: new Date()
        }, { merge: true });
      });
      await prodBatch.commit();
      console.log(`✅ [FIREBASE SYNC] Synced ${products.length} Products to Firestore ('products' collection).`);
    }

    // 3. Sync Users & OTPs
    const [users] = await pool.query('SELECT * FROM users');
    if (users && users.length) {
      const userBatch = db.batch();
      users.forEach(u => {
        const ref = db.collection('users').doc(String(u.id));
        userBatch.set(ref, {
          id: u.id,
          name: u.name,
          email: u.email,
          phone: u.phone || null,
          role: u.role || 'customer',
          reset_otp: u.reset_otp || null,
          reset_otp_expires: u.reset_otp_expires ? new Date(u.reset_otp_expires).toISOString() : null,
          updated_at: new Date()
        }, { merge: true });

        if (u.reset_otp) {
          const cleanEmailKey = u.email.toLowerCase().replace(/[^a-z0-9]/g, '_');
          const otpRef = db.collection('otps').doc(cleanEmailKey);
          userBatch.set(otpRef, {
            email: u.email,
            otp: String(u.reset_otp),
            expires_at: u.reset_otp_expires ? new Date(u.reset_otp_expires).toISOString() : null,
            created_at: new Date()
          });
        }
      });
      await userBatch.commit();
      console.log(`✅ [FIREBASE SYNC] Synced ${users.length} Users & OTPs to Firestore ('users' & 'otps' collections).`);
    }

    // 4. Sync Orders
    const [orders] = await pool.query('SELECT * FROM orders');
    if (orders && orders.length) {
      const orderBatch = db.batch();
      orders.forEach(o => {
        const ref = db.collection('orders').doc(String(o.id));
        orderBatch.set(ref, {
          id: o.id,
          user_id: o.user_id,
          address_id: o.address_id,
          total_amount: Number(o.total_amount),
          payment_method: o.payment_method,
          status: o.status,
          updated_at: new Date()
        }, { merge: true });
      });
      await orderBatch.commit();
      console.log(`✅ [FIREBASE SYNC] Synced ${orders.length} Orders to Firestore ('orders' collection).`);
    }

    console.log('🔥 [FIREBASE SYNC] All data successfully synced to Firebase Firestore!');
    console.log('==================================================\n');

    return {
      success: true,
      counts: {
        categories: categories ? categories.length : 0,
        products: products ? products.length : 0,
        users: users ? users.length : 0,
        orders: orders ? orders.length : 0
      }
    };
  } catch (err) {
    console.error('❌ [FIREBASE SYNC ERROR] Failed to sync data to Firebase:', err.message);
    return { success: false, error: err.message };
  }
}

module.exports = { syncAllDataToFirebase, syncUserToFirebase };
