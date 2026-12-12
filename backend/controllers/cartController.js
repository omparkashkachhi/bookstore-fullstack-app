const Cart = require('../models/Cart');
const Book = require('../models/Book');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');

const round2 = (n) => Math.round(n * 100) / 100;

async function buildCart(userId) {
  let cart = await Cart.findOne({ user: userId }).populate('items.book');
  if (!cart) cart = await Cart.create({ user: userId, items: [] });
  // drop items whose book was deleted
  const valid = cart.items.filter((i) => i.book);
  if (valid.length !== cart.items.length) { cart.items = valid; await cart.save(); }
  const items = valid.map((i) => ({
    book: i.book,
    quantity: i.quantity,
    lineTotal: round2(i.book.finalPrice * i.quantity),
  }));
  return {
    items,
    totalItems: items.reduce((s, i) => s + i.quantity, 0),
    totalAmount: round2(items.reduce((s, i) => s + i.lineTotal, 0)),
  };
}
exports.buildCart = buildCart;

exports.getCart = asyncHandler(async (req, res) => {
  res.json({ success: true, cart: await buildCart(req.user.id) });
});

// POST /api/cart { bookId, quantity }
exports.addToCart = asyncHandler(async (req, res) => {
  const { bookId } = req.body;
  const qty = Math.max(parseInt(req.body.quantity) || 1, 1);
  const book = await Book.findById(bookId);
  if (!book) throw httpError(404, 'Book not found');
  if (book.stock < 1) throw httpError(400, 'This book is out of stock');

  let cart = await Cart.findOne({ user: req.user.id });
  if (!cart) cart = new Cart({ user: req.user.id, items: [] });
  const existing = cart.items.find((i) => String(i.book) === bookId);
  if (existing) existing.quantity = Math.min(existing.quantity + qty, book.stock);
  else cart.items.push({ book: bookId, quantity: Math.min(qty, book.stock) });
  await cart.save();
  res.status(201).json({ success: true, cart: await buildCart(req.user.id) });
});

// PUT /api/cart/:bookId { quantity }
exports.updateQuantity = asyncHandler(async (req, res) => {
  const qty = parseInt(req.body.quantity);
  if (!qty || qty < 1) throw httpError(400, 'Quantity must be at least 1');
  const book = await Book.findById(req.params.bookId);
  if (!book) throw httpError(404, 'Book not found');
  const cart = await Cart.findOne({ user: req.user.id });
  const item = cart && cart.items.find((i) => String(i.book) === req.params.bookId);
  if (!item) throw httpError(404, 'Item not in cart');
  item.quantity = Math.min(qty, book.stock);
  await cart.save();
  res.json({ success: true, cart: await buildCart(req.user.id) });
});

exports.removeItem = asyncHandler(async (req, res) => {
  await Cart.updateOne({ user: req.user.id }, { $pull: { items: { book: req.params.bookId } } });
  res.json({ success: true, cart: await buildCart(req.user.id) });
});

exports.clearCart = asyncHandler(async (req, res) => {
  await Cart.updateOne({ user: req.user.id }, { $set: { items: [] } });
  res.json({ success: true, cart: await buildCart(req.user.id) });
});
