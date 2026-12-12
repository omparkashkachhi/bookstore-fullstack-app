const mongoose = require('mongoose');

const STATUSES = ['Processing', 'Shipped', 'Out for Delivery', 'Delivered', 'Cancelled'];

const orderSchema = new mongoose.Schema(
  {
    orderNumber: { type: String, unique: true },
    user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    items: [
      {
        _id: false,
        book: { type: mongoose.Schema.Types.ObjectId, ref: 'Book' },
        title: String,
        author: String,
        coverImage: String,
        price: Number, // unit price paid
        quantity: Number,
      },
    ],
    shippingAddress: {
      fullName: String, phone: String, street: String, city: String,
      state: String, postalCode: String, country: String,
    },
    paymentMethod: { type: String, enum: ['COD', 'CARD'], default: 'COD' },
    paymentInfo: { type: String, default: '' },
    totalAmount: { type: Number, required: true },
    status: { type: String, enum: STATUSES, default: 'Processing' },
    tracking: [
      { _id: false, status: String, note: String, date: { type: Date, default: Date.now } },
    ],
  },
  { timestamps: true }
);

orderSchema.statics.STATUSES = STATUSES;
module.exports = mongoose.model('Order', orderSchema);
