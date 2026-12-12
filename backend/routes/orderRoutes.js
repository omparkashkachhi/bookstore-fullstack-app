const router = require('express').Router();
const c = require('../controllers/orderController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect);
router.post('/', c.createOrder);
router.get('/', c.myOrders);
router.get('/:id', c.getOrder);
router.put('/:id/cancel', c.cancelOrder);

module.exports = router;
