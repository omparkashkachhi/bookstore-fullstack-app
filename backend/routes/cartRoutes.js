const router = require('express').Router();
const c = require('../controllers/cartController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect);
router.get('/', c.getCart);
router.post('/', c.addToCart);
router.delete('/', c.clearCart);
router.put('/:bookId', c.updateQuantity);
router.delete('/:bookId', c.removeItem);

module.exports = router;
