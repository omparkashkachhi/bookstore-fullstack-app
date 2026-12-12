const Order = require('../models/Order');
const Book = require('../models/Book');
const Cart = require('../models/Cart');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');

const round2 = (n) => Math.round(n * 100) / 100;
const genOrderNumber = () =>
  `ORD${Date.now().toString().slice(-6)}${Math.floor(10 + Math.random() * 90)}`;

// POST /api/orders { addressId | shippingAddress, paymentMethod: 'COD'|'CARD', paymentId? }
exports.createOrder = asyncHandler(async (req, res) => {
  const cart = await Cart.findOne({ user: req.user.id }).populate('items.book');
  const lines = cart ? cart.items.filter((i) => i.book) : [];
  if (!lines.length) throw httpError(400, 'Your cart is empty');

  // resolve shipping address
  let addr = req.body.shippingAddress;
  if (req.body.addressId) addr = req.user.addresses.id(req.body.addressId);
  if (!addr) throw httpError(400, 'Shipping address is required');
  const shippingAddress = {
    fullName: addr.fullName, phone: addr.phone, street: addr.street, city: addr.city,
    state: addr.state, postalCode: addr.postalCode, country: addr.country,
  };
  if (!shippingAddress.fullName || !shippingAddress.street || !shippingAddress.city || !shippingAddress.phone)
    throw httpError(400, 'Incomplete shipping address');

  const paymentMethod = req.body.paymentMethod === 'CARD' ? 'CARD' : 'COD';
  let paymentInfo = 'Cash on Delivery';
  if (paymentMethod === 'CARD') {
    const pm = req.user.paymentMethods.id(req.body.paymentId);
    if (!pm) throw httpError(400, 'Select a saved card');
    paymentInfo = `${pm.brand} •••• ${pm.last4}`;
  }

  // stock check (server trusts DB prices, never client prices)
  for (const l of lines) {
    if (l.book.stock < l.quantity) throw httpError(400, `"${l.book.title}" has only ${l.book.stock} left in stock`);
  }

  const items = lines.map((l) => ({
    book: l.book.id, title: l.book.title, author: l.book.author, coverImage: l.book.coverImage,
    price: l.book.finalPrice, quantity: l.quantity,
  }));
  const totalAmount = round2(items.reduce((s, i) => s + i.price * i.quantity, 0));

  const order = await Order.create({
    orderNumber: genOrderNumber(),
    user: req.user.id, items, shippingAddress, paymentMethod, paymentInfo, totalAmount,
    tracking: [{ status: 'Processing', note: 'Order placed successfully' }],
  });

  await Promise.all(
    lines.map((l) => Book.updateOne({ _id: l.book.id }, { $inc: { stock: -l.quantity, soldCount: l.quantity } }))
  );
  cart.items = [];
  await cart.save();
  res.status(201).json({ success: true, order });
});

// GET /api/orders?status=
exports.myOrders = asyncHandler(async (req, res) => {
  const filter = { user: req.user.id };
  if (req.query.status && req.query.status !== 'All') filter.status = req.query.status;
  res.json({ success: true, orders: await Order.find(filter).sort({ createdAt: -1 }) });
});

exports.getOrder = asyncHandler(async (req, res) => {
  const order = await Order.findById(req.params.id);
  if (!order || (String(order.user) !== req.user.id && req.user.role !== 'admin')) throw httpError(404, 'Order not found');
  res.json({ success: true, order });
});

// PUT /api/orders/:id/cancel (only while Processing)
exports.cancelOrder = asyncHandler(async (req, res) => {
  const order = await Order.findOne({ _id: req.params.id, user: req.user.id });
  if (!order) throw httpError(404, 'Order not found');
  if (order.status !== 'Processing') throw httpError(400, 'Only orders in Processing can be cancelled');
  order.status = 'Cancelled';
  order.tracking.push({ status: 'Cancelled', note: 'Cancelled by customer' });
  await order.save();
  await Promise.all(
    order.items.map((i) => Book.updateOne({ _id: i.book }, { $inc: { stock: i.quantity, soldCount: -i.quantity } }))
  );
  res.json({ success: true, order });
});

// ---------- Admin ----------
exports.allOrders = asyncHandler(async (req, res) => {
  const filter = {};
  if (req.query.status && req.query.status !== 'All') filter.status = req.query.status;
  const orders = await Order.find(filter).sort({ createdAt: -1 }).populate('user', 'name email');
  res.json({ success: true, orders });
});

// PUT /api/admin/orders/:id/status { status, note }
exports.updateStatus = asyncHandler(async (req, res) => {
  const { status, note } = req.body;
  if (!Order.STATUSES.includes(status)) throw httpError(400, `Status must be one of: ${Order.STATUSES.join(', ')}`);
  const order = await Order.findById(req.params.id);
  if (!order) throw httpError(404, 'Order not found');
  order.status = status;
  order.tracking.push({ status, note: note || `Order is now ${status}` });
  await order.save();
  res.json({ success: true, order });
});
