const router = require('express').Router();
const { auth, requireRole } = require('../middleware/auth');
const c = require('../controllers/cartController');

router.get('/', auth, requireRole('customer', 'admin'), c.getCart);
router.post('/', auth, requireRole('customer', 'admin'), c.addToCart);
router.delete('/clear/all', auth, requireRole('customer', 'admin'), c.clearCart);
router.delete('/:productId', auth, requireRole('customer', 'admin'), c.removeFromCart);

module.exports = router;
