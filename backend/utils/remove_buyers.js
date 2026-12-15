const pool = require('../config/db');

async function removeBuyersScript() {
  console.log('Executing script to remove all buyer/customer accounts...');
  try {
    const [result] = await pool.query("DELETE FROM users WHERE role = 'customer'");
    console.log(`[SUCCESS] Removed ${result.affectedRows || 0} buyer/customer account(s).`);
    console.log('Only Admin accounts remain in the database.');
  } catch (err) {
    console.error('[ERROR] Failed to remove buyers:', err.message || err);
  }
}

removeBuyersScript();
