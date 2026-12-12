const User = require('../models/User');
const Book = require('../models/Book');
const Order = require('../models/Order');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');

exports.stats = asyncHandler(async (req, res) => {
  const [users, books, orders, sales, recent, byStatus] = await Promise.all([
    User.countDocuments({ role: 'customer' }),
    Book.countDocuments(),
    Order.countDocuments(),
    Order.aggregate([{ $match: { status: { $ne: 'Cancelled' } } }, { $group: { _id: null, total: { $sum: '$totalAmount' } } }]),
    Order.find().sort({ createdAt: -1 }).limit(5).populate('user', 'name'),
    Order.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
  ]);
  res.json({
    success: true,
    stats: {
      users, books, orders,
      totalSales: sales[0] ? sales[0].total : 0,
      recentOrders: recent,
      ordersByStatus: Object.fromEntries(byStatus.map((s) => [s._id, s.count])),
    },
  });
});

exports.listUsers = asyncHandler(async (req, res) => {
  res.json({ success: true, users: await User.find().sort({ createdAt: -1 }) });
});

exports.toggleBlock = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.id);
  if (!user) throw httpError(404, 'User not found');
  if (user.role === 'admin') throw httpError(400, 'Cannot block an admin');
  user.isBlocked = !user.isBlocked;
  await user.save();
  res.json({ success: true, user });
});

exports.deleteUser = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.id);
  if (!user) throw httpError(404, 'User not found');
  if (user.role === 'admin') throw httpError(400, 'Cannot delete an admin');
  await user.deleteOne();
  res.json({ success: true });
});

exports.upload = (req, res, next) => {
  if (!req.file) return next(httpError(400, 'No image uploaded'));
  res.status(201).json({ success: true, url: `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}` });
};
