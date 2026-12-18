const jwt = require('jsonwebtoken');
const pool = require('../config/db');

const JWT_SECRET = process.env.JWT_SECRET || 'paan_parlour_secret_key_2026';

/**
 * Verifies the Bearer JWT and hydrates req.user from the database so role
 * checks never rely on stale or client-forged claims.
 */
async function auth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.substring(7).trim() : null;

  if (!token) {
    return res.status(401).json({ message: 'Authentication required' });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    const [rows] = await pool.query(
      'SELECT id, name, email, phone, role FROM users WHERE id=?',
      [decoded.id]
    );
    if (!rows.length) {
      return res.status(401).json({ message: 'User account not found or inactive' });
    }
    req.user = rows[0];
    return next();
  } catch (err) {
    return res.status(401).json({ message: 'Invalid or expired token' });
  }
}

/**
 * Optionally populates req.user when a valid Bearer JWT is supplied.
 */
async function optionalAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.substring(7).trim() : null;
  if (!token) return next();

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    const [rows] = await pool.query(
      'SELECT id, name, email, phone, role FROM users WHERE id=?',
      [decoded.id]
    );
    if (rows.length) {
      req.user = rows[0];
    }
  } catch (_) {
    // Ignore invalid optional token for public endpoints
  }
  return next();
}

/**
 * Enforces that req.user holds one of the allowed backend roles.
 */
function requireRole(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ message: 'Authentication required' });
    }
    if (!allowedRoles.includes(req.user.role)) {
      return res.status(403).json({
        message: `Access denied. Required role: ${allowedRoles.join(' or ')}`
      });
    }
    return next();
  };
}

const admin = requireRole('admin');

module.exports = { auth, optionalAuth, requireRole, admin, JWT_SECRET };
