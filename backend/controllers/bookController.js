const Book = require('../models/Book');
const Category = require('../models/Category');
const Banner = require('../models/Banner');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');
const escapeRegex = require('../utils/escapeRegex');

const SORTS = {
  price_asc: { price: 1 },
  price_desc: { price: -1 },
  popular: { soldCount: -1, ratingsCount: -1 },
  newest: { publishedDate: -1 },
  rating: { avgRating: -1 },
};

// Discount & price fields ko normalize karne ka helper
const normalizeBookPricing = (input = {}) => {
  const price = Number(input.price ?? input.originalPrice ?? 0) || 0;
  let discount = Number(input.discount ?? input.discountPercent ?? 0) || 0;
  discount = Math.min(100, Math.max(0, discount));

  let discountedPrice;
  if (
    input.discountedPrice !== undefined &&
    input.discountedPrice !== null &&
    input.discountedPrice !== '' &&
    !Number.isNaN(Number(input.discountedPrice))
  ) {
    discountedPrice = Number(Number(input.discountedPrice).toFixed(2));
    if (price > 0 && (input.discount === undefined || input.discount === null || input.discount === '')) {
      discount = Math.min(100, Math.max(0, Math.round(((price - discountedPrice) / price) * 100)));
    }
  } else {
    discountedPrice = Number((price - (price * discount) / 100).toFixed(2));
  }

  return {
    price,
    originalPrice: price,
    discount,
    discountPercent: discount,
    discountedPrice,
  };
};

// Response book object ko enrich karne ka helper (taake Flutter/Admin ko hamesha discount & discountedPrice mile)
const formatBookResponse = (bookDoc) => {
  if (!bookDoc) return bookDoc;
  const obj = typeof bookDoc.toObject === 'function' ? bookDoc.toObject() : { ...bookDoc };
  const pricing = normalizeBookPricing(obj);
  return {
    ...obj,
    price: pricing.price,
    originalPrice: pricing.originalPrice,
    discount: pricing.discount,
    discountPercent: pricing.discountPercent,
    discountedPrice: pricing.discountedPrice,
  };
};

// GET /api/books?q=&genre=&author=&sort=&minPrice=&maxPrice=&bestseller=&page=&limit=
exports.listBooks = asyncHandler(async (req, res) => {
  const { q, genre, author, sort, minPrice, maxPrice, bestseller, inStock } = req.query;
  const page = Math.max(parseInt(req.query.page) || 1, 1);
  const limit = Math.min(parseInt(req.query.limit) || 12, 50);
  const filter = {};

  if (q && q.trim()) {
    const rx = new RegExp(escapeRegex(q.trim()), 'i');
    filter.$or = [{ title: rx }, { author: rx }, { genre: rx }];
  }
  if (genre) filter.genre = new RegExp(`^${escapeRegex(genre)}$`, 'i');
  if (author) filter.author = new RegExp(escapeRegex(author), 'i');
  if (bestseller === 'true') filter.isBestseller = true;
  if (inStock === 'true') filter.stock = { $gt: 0 };
  if (minPrice || maxPrice) {
    filter.price = {};
    if (minPrice) filter.price.$gte = Number(minPrice);
    if (maxPrice) filter.price.$lte = Number(maxPrice);
  }

  const [rawBooks, total] = await Promise.all([
    Book.find(filter).sort(SORTS[sort] || { createdAt: -1 }).skip((page - 1) * limit).limit(limit),
    Book.countDocuments(filter),
  ]);
  const books = rawBooks.map(formatBookResponse);
  res.json({ success: true, books, page, pages: Math.ceil(total / limit), total });
});

// GET /api/home  -> everything the home screen needs in ONE request (fast loading)
exports.getHome = asyncHandler(async (req, res) => {
  const [banners, categories, rawBestsellers, rawNewArrivals] = await Promise.all([
    Banner.find({ isActive: true }).sort({ createdAt: -1 }).limit(6),
    Category.find().sort({ name: 1 }),
    Book.find({ isBestseller: true }).sort({ soldCount: -1 }).limit(10),
    Book.find().sort({ publishedDate: -1 }).limit(10),
  ]);
  const bestsellers = rawBestsellers.map(formatBookResponse);
  const newArrivals = rawNewArrivals.map(formatBookResponse);
  res.json({ success: true, banners, categories, bestsellers, newArrivals });
});

exports.getBook = asyncHandler(async (req, res) => {
  const book = await Book.findById(req.params.id);
  if (!book) throw httpError(404, 'Book not found');
  const rawRelated = await Book.find({ genre: book.genre, _id: { $ne: book.id } }).limit(6);
  res.json({
    success: true,
    book: formatBookResponse(book),
    related: rawRelated.map(formatBookResponse),
  });
});

exports.getBestsellers = asyncHandler(async (req, res) => {
  const rawBooks = await Book.find({ isBestseller: true }).sort({ soldCount: -1 }).limit(20);
  res.json({ success: true, books: rawBooks.map(formatBookResponse) });
});

exports.getNewArrivals = asyncHandler(async (req, res) => {
  const rawBooks = await Book.find().sort({ publishedDate: -1 }).limit(20);
  res.json({ success: true, books: rawBooks.map(formatBookResponse) });
});

exports.getAuthors = asyncHandler(async (req, res) => {
  const authors = await Book.distinct('author');
  res.json({ success: true, authors: authors.sort() });
});

exports.getCategories = asyncHandler(async (req, res) => {
  res.json({ success: true, categories: await Category.find().sort({ name: 1 }) });
});

// ---------- Admin ----------
exports.createBook = asyncHandler(async (req, res) => {
  const pricing = normalizeBookPricing(req.body);
  const payload = {
    ...req.body,
    genre: req.body.genre || req.body.category,
    price: pricing.price,
    discount: pricing.discount,
    discountedPrice: pricing.discountedPrice,
  };
  const created = await Book.create(payload);
  res.status(201).json({ success: true, book: formatBookResponse(created) });
});

exports.updateBook = asyncHandler(async (req, res) => {
  const existing = await Book.findById(req.params.id);
  if (!existing) throw httpError(404, 'Book not found');

  const merged = { ...existing.toObject(), ...req.body };
  const pricing = normalizeBookPricing(merged);
  const payload = {
    ...req.body,
    ...(req.body.genre || req.body.category ? { genre: req.body.genre || req.body.category } : {}),
    price: pricing.price,
    discount: pricing.discount,
    discountedPrice: pricing.discountedPrice,
  };

  const book = await Book.findByIdAndUpdate(req.params.id, payload, {
    new: true,
    runValidators: true,
  });
  res.json({ success: true, book: formatBookResponse(book) });
});

exports.deleteBook = asyncHandler(async (req, res) => {
  const book = await Book.findByIdAndDelete(req.params.id);
  if (!book) throw httpError(404, 'Book not found');
  res.json({ success: true, message: 'Book removed' });
});

exports.createCategory = asyncHandler(async (req, res) => {
  res.status(201).json({ success: true, category: await Category.create(req.body) });
});
exports.deleteCategory = asyncHandler(async (req, res) => {
  await Category.findByIdAndDelete(req.params.id);
  res.json({ success: true });
});
exports.createBanner = asyncHandler(async (req, res) => {
  res.status(201).json({ success: true, banner: await Banner.create(req.body) });
});
exports.deleteBanner = asyncHandler(async (req, res) => {
  await Banner.findByIdAndDelete(req.params.id);
  res.json({ success: true });
});