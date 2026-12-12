const router = require('express').Router();
const book = require('../controllers/bookController');
const review = require('../controllers/reviewController');
const { protect, optionalAuth } = require('../middleware/authMiddleware');

router.get('/', book.listBooks);
router.get('/bestsellers', book.getBestsellers);
router.get('/new-arrivals', book.getNewArrivals);
router.get('/authors', book.getAuthors);
router.get('/:id', book.getBook);
router.get('/:id/reviews', optionalAuth, review.getReviews);
router.post('/:id/reviews', protect, review.addReview);

module.exports = router;
