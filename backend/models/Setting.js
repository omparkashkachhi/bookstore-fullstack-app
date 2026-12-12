const mongoose = require('mongoose');

const settingSchema = new mongoose.Schema({
    storeName: { type: String, required: true, default: 'Book Store' },
    deliveryFee: { type: Number, required: true, default: 5 },
    taxPercent: { type: Number, required: true, default: 10 },
    codEnabled: { type: Boolean, default: true },
    cardEnabled: { type: Boolean, default: true },
}, { timestamps: true });

module.exports = mongoose.model('Setting', settingSchema);