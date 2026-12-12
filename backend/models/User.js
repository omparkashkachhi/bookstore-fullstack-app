const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const addressSchema = new mongoose.Schema({
  label: { type: String, default: 'Home' },
  fullName: { type: String, required: true, trim: true },
  phone: { type: String, required: true, trim: true },
  street: { type: String, required: true, trim: true },
  city: { type: String, required: true, trim: true },
  state: { type: String, trim: true, default: '' },
  postalCode: { type: String, trim: true, default: '' },
  country: { type: String, trim: true, default: 'Pakistan' },
  isDefault: { type: Boolean, default: false },
});

// NOTE: never store full card numbers / CVV. Only display info is saved.
const paymentSchema = new mongoose.Schema({
  brand: { type: String, default: 'Card' },
  last4: { type: String, required: true, match: /^\d{4}$/ },
  holderName: { type: String, required: true, trim: true },
  expiry: { type: String, required: true }, // MM/YY
  isDefault: { type: Boolean, default: false },
});

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: [true, 'Name is required'], trim: true, maxlength: 60 },
    email: {
      type: String,
      required: [true, 'Email is required'],
      unique: true,
      lowercase: true,
      trim: true,
      match: [/^\S+@\S+\.\S+$/, 'Please enter a valid email'],
    },
    password: { type: String, required: true, minlength: 6, select: false },
    phone: { type: String, default: '' },
    avatar: { type: String, default: '' },
    role: { type: String, enum: ['customer', 'admin'], default: 'customer' },
    authProvider: { type: String, enum: ['local', 'google', 'facebook', 'apple'], default: 'local' },
    isBlocked: { type: Boolean, default: false },
    addresses: [addressSchema],
    paymentMethods: [paymentSchema],
    wishlist: [{ type: mongoose.Schema.Types.ObjectId, ref: 'Book' }],
    resetCodeHash: { type: String, select: false },
    resetCodeExpires: { type: Date, select: false },
  },
  { timestamps: true }
);

userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

userSchema.methods.matchPassword = function (plain) {
  return bcrypt.compare(plain, this.password);
};

module.exports = mongoose.model('User', userSchema);
