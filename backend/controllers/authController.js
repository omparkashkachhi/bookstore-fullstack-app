const crypto = require('crypto');
const User = require('../models/User');
const asyncHandler = require('../utils/asyncHandler');
const httpError = require('../utils/httpError');
const { signToken } = require('../utils/token');

const authResponse = (res, user, status = 200) =>
  res.status(status).json({ success: true, token: signToken(user.id), user });

// POST /api/auth/register
exports.register = asyncHandler(async (req, res) => {
  const { name, email, password, phone } = req.body;
  if (!name || !email || !password) throw httpError(400, 'Name, email and password are required');
  if (password.length < 6) throw httpError(400, 'Password must be at least 6 characters');
  const user = await User.create({ name, email, password, phone });
  authResponse(res, user, 201);
});

// POST /api/auth/login
exports.login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) throw httpError(400, 'Email and password are required');
  const user = await User.findOne({ email: email.toLowerCase() }).select('+password');
  if (!user || !(await user.matchPassword(password))) throw httpError(401, 'Invalid email or password');
  if (user.isBlocked) throw httpError(403, 'Your account has been blocked');
  authResponse(res, user);
});

// POST /api/auth/admin-login (Admin Panel ke liye)
exports.adminLogin = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) throw httpError(400, 'Email and password are required');

  const user = await User.findOne({ email: email.toLowerCase() }).select('+password');
  if (!user || !(await user.matchPassword(password))) {
    throw httpError(401, 'Invalid email or password');
  }

  if (user.isBlocked) {
    throw httpError(403, 'Your account has been blocked');
  }

  // Check karein ke user ke paas admin role hai ya nahi
  const allowedRoles = ['admin', 'Super Admin', 'Administrator'];
  if (!allowedRoles.includes(user.role)) {
    throw httpError(403, 'Access denied. Admin privileges required.');
  }

  authResponse(res, user);
});

// POST /api/auth/social  { provider, email, name, avatar }
exports.socialLogin = asyncHandler(async (req, res) => {
  const { provider, email, name, avatar } = req.body;
  if (!provider || !email) throw httpError(400, 'Provider and email are required');
  let user = await User.findOne({ email: email.toLowerCase() });
  if (!user) {
    user = await User.create({
      name: name || email.split('@')[0],
      email,
      avatar: avatar || '',
      authProvider: provider,
      password: crypto.randomBytes(16).toString('hex'),
    });
  }
  if (user.isBlocked) throw httpError(403, 'Your account has been blocked');
  authResponse(res, user);
});

// POST /api/auth/forgot-password { email }
exports.forgotPassword = asyncHandler(async (req, res) => {
  const { email } = req.body;
  if (!email) throw httpError(400, 'Email is required');
  const user = await User.findOne({ email: email.toLowerCase() });
  const response = { success: true, message: 'If this email is registered, a reset code has been sent.' };
  if (user) {
    const code = String(Math.floor(100000 + Math.random() * 900000));
    user.resetCodeHash = crypto.createHash('sha256').update(code).digest('hex');
    user.resetCodeExpires = Date.now() + 15 * 60 * 1000;
    await user.save({ validateBeforeSave: false });
    console.log(`[Password reset] ${user.email} -> code ${code}`);
    if (process.env.NODE_ENV !== 'production') response.devCode = code;
  }
  res.json(response);
});

// POST /api/auth/reset-password { email, code, newPassword }
exports.resetPassword = asyncHandler(async (req, res) => {
  const { email, code, newPassword } = req.body;
  if (!email || !code || !newPassword) throw httpError(400, 'Email, code and new password are required');
  if (newPassword.length < 6) throw httpError(400, 'Password must be at least 6 characters');
  const hash = crypto.createHash('sha256').update(String(code)).digest('hex');
  const user = await User.findOne({
    email: email.toLowerCase(),
    resetCodeHash: hash,
    resetCodeExpires: { $gt: Date.now() },
  }).select('+password +resetCodeHash +resetCodeExpires');
  if (!user) throw httpError(400, 'Invalid or expired reset code');
  user.password = newPassword;
  user.resetCodeHash = undefined;
  user.resetCodeExpires = undefined;
  await user.save();
  res.json({ success: true, message: 'Password reset successful. You can login now.' });
});

// GET /api/auth/me
exports.getMe = asyncHandler(async (req, res) => {
  res.json({ success: true, user: req.user });
});