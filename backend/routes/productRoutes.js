const router = require('express').Router();
const { auth, optionalAuth, requireRole } = require('../middleware/auth');
const c = require('../controllers/productController');

router.get('/', optionalAuth, c.listProducts);
router.get('/categories', c.listCategories);
router.get('/seller', auth, requireRole('admin', 'seller'), c.listSellerProducts);
router.post('/', auth, requireRole('admin', 'seller'), c.createProduct);
router.put('/:id', auth, requireRole('admin', 'seller'), c.updateProduct);
router.patch('/:id/stock', auth, requireRole('admin', 'seller'), c.updateProductStock);
router.delete('/:id', auth, requireRole('admin', 'seller'), c.deleteProduct);

module.exports = router;
