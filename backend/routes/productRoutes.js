const router = require('express').Router();
const { auth, admin } = require('../middleware/auth');
const c = require('../controllers/productController');

router.get('/', c.listProducts);
router.get('/categories', c.listCategories);
router.post('/', c.createProduct);
router.put('/:id', c.updateProduct);
router.delete('/:id', c.deleteProduct);


module.exports = router;
