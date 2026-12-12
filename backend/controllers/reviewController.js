const Review = require('../models/Review');
const Book = require('../models/Book');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');

const shape = (r, userId) => ({
  id: r.id,
  book: String(r.book),
  user: String(r.user),
  userName: r.userName,
  rating: r.rating,
  comment: r.comment,
  likesCount: r.likes.length,
  likedByMe: userId ? r.likes.some((u) => String(u) === String(userId)) : false,
  createdAt: r.createdAt,
});

async function recalc(bookId) {
  const agg = await Review.aggregate([
    { $match: { book: new (require('mongoose').Types.ObjectId)(String(bookId)) } },
    { $group: { _id: '$book', avg: { $avg: '$rating' }, count: { $sum: 1 } } },
  ]);
  const { avg = 0, count = 0 } = agg[0] || {};
  await Book.findByIdAndUpdate(bookId, { avgRating: Math.round(avg * 10) / 10, ratingsCount: count });
}

// GET /api/books/:id/reviews  (public, uses token if present for likedByMe)
exports.getReviews = asyncHandler(async (req, res) => {
  const reviews = await Review.find({ book: req.params.id }).sort({ createdAt: -1 });
  res.json({ success: true, reviews: reviews.map((r) => shape(r, req.user && req.user.id)) });
});

// POST /api/books/:id/reviews { rating, comment }  (one review per user - updates if exists)
exports.addReview = asyncHandler(async (req, res) => {
  const { rating, comment } = req.body;
  if (!rating || rating < 1 || rating > 5) throw httpError(400, 'Rating must be between 1 and 5');
  const book = await Book.findById(req.params.id);
  if (!book) throw httpError(404, 'Book not found');
  const review = await Review.findOneAndUpdate(
    { book: book.id, user: req.user.id },
    { rating, comment: comment || '', userName: req.user.name },
    { new: true, upsert: true, setDefaultsOnInsert: true, runValidators: true }
  );
  await recalc(book.id);
  res.status(201).json({ success: true, review: shape(review, req.user.id) });
});

// POST /api/reviews/:reviewId/like  (toggle)
exports.toggleLike = asyncHandler(async (req, res) => {
  const review = await Review.findById(req.params.reviewId);
  if (!review) throw httpError(404, 'Review not found');
  const liked = review.likes.some((u) => String(u) === req.user.id);
  if (liked) review.likes = review.likes.filter((u) => String(u) !== req.user.id);
  else review.likes.push(req.user.id);
  await review.save();
  res.json({ success: true, review: shape(review, req.user.id) });
});

// DELETE /api/reviews/:reviewId (owner or admin)
exports.deleteReview = asyncHandler(async (req, res) => {
  const review = await Review.findById(req.params.reviewId);
  if (!review) throw httpError(404, 'Review not found');
  if (String(review.user) !== req.user.id && req.user.role !== 'admin') throw httpError(403, 'Not allowed');
  await review.deleteOne();
  await recalc(review.book);
  res.json({ success: true });
});
