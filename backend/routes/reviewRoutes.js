const router = require('express').Router();
const c = require('../controllers/reviewController');
const { protect } = require('../middleware/authMiddleware');

router.post('/:reviewId/like', protect, c.toggleLike);
router.delete('/:reviewId', protect, c.deleteReview);

module.exports = router;
