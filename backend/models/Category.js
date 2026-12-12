const mongoose = require('mongoose');
const categorySchema = new mongoose.Schema({
  name: { type: String, required: true, unique: true, trim: true },
  icon: { type: String, default: 'book' }, // key mapped to an icon in the app
  color: { type: String, default: '#1E88E5' },
});
module.exports = mongoose.model('Category', categorySchema);
