const router = require('express').Router();
const { auth, requireRole } = require('../middleware/auth');
const c = require('../controllers/orderController');

router.post('/', auth, requireRole('customer', 'admin'), c.createOrder);
router.get('/my', auth, requireRole('customer', 'admin'), c.myOrders);

// Portal-specific order endpoints with strict backend role verification
router.get('/admin/all', auth, requireRole('admin'), c.allOrders);
router.get('/seller', auth, requireRole('admin', 'seller'), c.sellerOrders);
router.get('/delivery', auth, requireRole('admin', 'delivery'), c.deliveryOrders);
router.get('/delivery-partners', auth, requireRole('admin', 'seller'), c.listDeliveryPartners);

router.patch('/:id/assign', auth, requireRole('admin', 'seller'), c.assignDeliveryPartner);
router.patch('/:id/delivery-status', auth, requireRole('admin', 'delivery'), c.updateStatus);
router.patch('/:id/status', auth, c.updateStatus);

router.delete('/admin/clear-all', auth, requireRole('admin'), c.clearAllOrders);
router.delete('/:id', auth, requireRole('admin'), c.deleteOrder);

module.exports = router;
