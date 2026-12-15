const router = require('express').Router();
const { auth, admin } = require('../middleware/auth');
const c = require('../controllers/orderController');

router.post('/', auth, c.createOrder);
router.get('/my', auth, c.myOrders);
router.get('/admin/all', auth, admin, c.allOrders);
router.patch('/:id/status', auth, admin, c.updateStatus);
router.delete('/admin/clear-all', auth, admin, c.clearAllOrders);
router.delete('/:id', auth, admin, c.deleteOrder);

module.exports = router;
