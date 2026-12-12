const router = require('express').Router();
const c = require('../controllers/profileController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect);
router.put('/', c.updateProfile);
router.put('/password', c.changePassword);

router.post('/addresses', c.addAddress);
router.put('/addresses/:id', c.updateAddress);
router.delete('/addresses/:id', c.deleteAddress);

router.post('/payment-methods', c.addPayment);
router.delete('/payment-methods/:id', c.deletePayment);

router.get('/wishlist', c.getWishlist);
router.delete('/wishlist', c.clearWishlist);
router.post('/wishlist/:bookId', c.toggleWishlist);

module.exports = router;
