const router = require('express').Router();
const c = require('../controllers/authController');
const { protect } = require('../middleware/authMiddleware');

router.post('/register', c.register);
router.post('/login', c.login);
router.post('/admin-login', c.adminLogin); // <-- Yeh line admin panel ke liye lazmi add karein!
router.post('/social', c.socialLogin);
router.post('/forgot-password', c.forgotPassword);
router.post('/reset-password', c.resetPassword);
router.get('/me', protect, c.getMe);

module.exports = router;