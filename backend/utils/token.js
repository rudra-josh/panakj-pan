const jwt = require('jsonwebtoken');

module.exports = function generateToken(user) {
  return jwt.sign(
    { id: user.id, name: user.name, email: user.email, role: user.role },
    process.env.JWT_SECRET || 'paan_parlour_secret_key_2026',
    { expiresIn: '7d' }
  );
};

