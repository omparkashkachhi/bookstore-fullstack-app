const router = require('express').Router();
const admin = require('../controllers/adminController');
const book = require('../controllers/bookController');
const order = require('../controllers/orderController');
const upload = require('../middleware/upload');
const { protect, adminOnly } = require('../middleware/authMiddleware');

router.use(protect, adminOnly);

router.get('/stats', admin.stats);
router.post('/upload', upload.single('image'), admin.upload);

router.get('/users', admin.listUsers);
router.put('/users/:id/block', admin.toggleBlock);
router.delete('/users/:id', admin.deleteUser);

router.post('/books', book.createBook);
router.put('/books/:id', book.updateBook);
router.delete('/books/:id', book.deleteBook);

router.post('/categories', book.createCategory);
router.delete('/categories/:id', book.deleteCategory);
router.post('/banners', book.createBanner);
router.delete('/banners/:id', book.deleteBanner);

router.get('/orders', order.allOrders);
router.put('/orders/:id/status', order.updateStatus);

module.exports = router;
