const router = require('express').Router();
const { auth } = require('../middleware/auth');
const c = require('../controllers/cartController');

router.get('/', auth, c.getCart);
router.post('/', auth, c.addToCart);
router.delete('/clear/all', auth, c.clearCart);
router.delete('/:productId', auth, c.removeFromCart);

module.exports = router;
