const mongoose = require('mongoose');

// Global JSON shape: _id -> id, hide private fields (applies to sub-documents too)
mongoose.set('toJSON', {
  virtuals: true,
  versionKey: false,
  transform: (doc, ret) => {
    delete ret._id;
    delete ret.password;
    delete ret.resetCodeHash;
    delete ret.resetCodeExpires;
    return ret;
  },
});

module.exports = async function connectDB() {
  const uri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/bookstore';
  await mongoose.connect(uri);
  console.log(`MongoDB connected: ${mongoose.connection.host}/${mongoose.connection.name}`);
};
