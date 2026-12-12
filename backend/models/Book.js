const mongoose = require('mongoose');

const bookSchema = new mongoose.Schema(
  {
    title: { type: String, required: [true, 'Title is required'], trim: true },
    author: { type: String, required: [true, 'Author is required'], trim: true },
    genre: { type: String, required: [true, 'Genre is required'], trim: true },
    description: { type: String, default: '' },
    coverImage: { type: String, default: '' },
    price: { type: Number, required: [true, 'Price is required'], min: 0 },
    discountPercent: { type: Number, default: 0, min: 0, max: 90 },
    stock: { type: Number, default: 0, min: 0 },
    isbn: { type: String, default: '' },
    publishedDate: { type: Date, default: Date.now },
    isBestseller: { type: Boolean, default: false },
    soldCount: { type: Number, default: 0 },
    avgRating: { type: Number, default: 0 },
    ratingsCount: { type: Number, default: 0 },
  },
  { timestamps: true }
);

bookSchema.virtual('finalPrice').get(function () {
  return Math.round(this.price * (1 - (this.discountPercent || 0) / 100) * 100) / 100;
});

bookSchema.index({ title: 'text', author: 'text', genre: 'text' });
bookSchema.index({ genre: 1, price: 1 });

module.exports = mongoose.model('Book', bookSchema);
