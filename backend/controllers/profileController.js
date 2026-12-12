const User = require('../models/User');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');

// PUT /api/profile  { name, phone, avatar }
exports.updateProfile = asyncHandler(async (req, res) => {
  const { name, phone, avatar } = req.body;

  if (name !== undefined && name.trim() !== '') {
    req.user.name = name.trim();
  }
  if (phone !== undefined) {
    req.user.phone = phone.trim();
  }
  if (avatar !== undefined) {
    req.user.avatar = avatar;
  }

  const updatedUser = await req.user.save();
  res.json({ success: true, user: updatedUser });
});

// PUT /api/profile/password { currentPassword, newPassword }
exports.changePassword = asyncHandler(async (req, res) => {
  const { currentPassword, newPassword } = req.body;
  if (!currentPassword || !newPassword) throw httpError(400, 'Both passwords are required');
  if (newPassword.length < 6) throw httpError(400, 'New password must be at least 6 characters');
  const user = await User.findById(req.user.id).select('+password');
  if (!(await user.matchPassword(currentPassword))) throw httpError(400, 'Current password is incorrect');
  user.password = newPassword;
  await user.save();
  res.json({ success: true, message: 'Password updated' });
});

const setSingleDefault = (list, keepId) =>
  list.forEach((item) => { item.isDefault = String(item._id) === String(keepId); });

// ---- Addresses ----
exports.addAddress = asyncHandler(async (req, res) => {
  req.user.addresses.push(req.body);
  const added = req.user.addresses[req.user.addresses.length - 1];
  if (added.isDefault || req.user.addresses.length === 1) setSingleDefault(req.user.addresses, added._id);
  await req.user.save();
  res.status(201).json({ success: true, addresses: req.user.addresses });
});

exports.updateAddress = asyncHandler(async (req, res) => {
  const addr = req.user.addresses.id(req.params.id);
  if (!addr) throw httpError(404, 'Address not found');
  addr.set(req.body);
  if (req.body.isDefault) setSingleDefault(req.user.addresses, addr._id);
  await req.user.save();
  res.json({ success: true, addresses: req.user.addresses });
});

exports.deleteAddress = asyncHandler(async (req, res) => {
  const addr = req.user.addresses.id(req.params.id);
  if (!addr) throw httpError(404, 'Address not found');
  addr.deleteOne();
  if (req.user.addresses.length && !req.user.addresses.some((a) => a.isDefault)) {
    req.user.addresses[0].isDefault = true;
  }
  await req.user.save();
  res.json({ success: true, addresses: req.user.addresses });
});

// ---- Payment methods (display info only) ----
exports.addPayment = asyncHandler(async (req, res) => {
  const { brand, holderName, expiry } = req.body;
  // Accept either last4 or a full number (only the last 4 digits are kept)
  const digits = String(req.body.cardNumber || req.body.last4 || '').replace(/\D/g, '');
  if (digits.length < 4) throw httpError(400, 'Valid card number required');
  req.user.paymentMethods.push({ brand, holderName, expiry, last4: digits.slice(-4), isDefault: req.body.isDefault });
  const added = req.user.paymentMethods[req.user.paymentMethods.length - 1];
  if (added.isDefault || req.user.paymentMethods.length === 1) setSingleDefault(req.user.paymentMethods, added._id);
  await req.user.save();
  res.status(201).json({ success: true, paymentMethods: req.user.paymentMethods });
});

exports.deletePayment = asyncHandler(async (req, res) => {
  const pm = req.user.paymentMethods.id(req.params.id);
  if (!pm) throw httpError(404, 'Payment method not found');
  pm.deleteOne();
  if (req.user.paymentMethods.length && !req.user.paymentMethods.some((p) => p.isDefault)) {
    req.user.paymentMethods[0].isDefault = true;
  }
  await req.user.save();
  res.json({ success: true, paymentMethods: req.user.paymentMethods });
});

// ---- Wishlist ----
exports.getWishlist = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user.id).populate('wishlist');
  res.json({ success: true, books: user.wishlist });
});

exports.toggleWishlist = asyncHandler(async (req, res) => {
  const bookId = req.params.bookId;
  const exists = req.user.wishlist.some((id) => String(id) === bookId);
  if (exists) req.user.wishlist = req.user.wishlist.filter((id) => String(id) !== bookId);
  else req.user.wishlist.push(bookId);
  await req.user.save();
  res.json({ success: true, inWishlist: !exists, wishlistIds: req.user.wishlist.map(String) });
});

exports.clearWishlist = asyncHandler(async (req, res) => {
  req.user.wishlist = [];
  await req.user.save();
  res.json({ success: true, wishlistIds: [] });
});