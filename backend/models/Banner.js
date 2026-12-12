const mongoose = require('mongoose');

const bannerSchema = new mongoose.Schema(
  {
    title: { type: String, required: true, trim: true },
    subtitle: { type: String, default: '', trim: true },
    discountText: { type: String, default: '', trim: true }, // e.g. "FLAT 50% OFF"
    image: { type: String, default: '', trim: true },
    imageUrl: { type: String, default: '', trim: true },
    buttonText: { type: String, default: 'Shop Now →', trim: true },
    badge: { type: String, default: 'Shop Now →', trim: true },
    genre: { type: String, default: '', trim: true }, // optional: opens this category in Flutter app
    isActive: { type: Boolean, default: true },
    active: { type: Boolean, default: true },
  },
  { timestamps: true }
);

// Save karne se pehle image/imageUrl, badge/buttonText, aur active/isActive ko sync rakhein
bannerSchema.pre('save', function (next) {
  const img = (this.imageUrl || this.image || '').trim();
  this.image = img;
  this.imageUrl = img;

  const cta = (this.badge || this.buttonText || 'Shop Now →').trim();
  this.badge = cta;
  this.buttonText = cta;

  const activeState =
    typeof this.isActive === 'boolean'
      ? this.isActive
      : typeof this.active === 'boolean'
        ? this.active
        : true;
  this.isActive = activeState;
  this.active = activeState;

  next();
});

// Update ke waqt bhi related fields ko sync rakhein
bannerSchema.pre('findOneAndUpdate', function (next) {
  const update = this.getUpdate() || {};
  const target = update.$set ? update.$set : update;

  const imgSource =
    target.imageUrl !== undefined
      ? target.imageUrl
      : target.image !== undefined
        ? target.image
        : undefined;

  if (imgSource !== undefined) {
    const cleanImg = String(imgSource || '').trim();
    target.image = cleanImg;
    target.imageUrl = cleanImg;
  }

  const ctaSource =
    target.badge !== undefined
      ? target.badge
      : target.buttonText !== undefined
        ? target.buttonText
        : undefined;

  if (ctaSource !== undefined) {
    const cleanCta = String(ctaSource || 'Shop Now →').trim();
    target.badge = cleanCta;
    target.buttonText = cleanCta;
  }

  if (target.isActive !== undefined && target.active === undefined) {
    target.active = Boolean(target.isActive);
  } else if (target.active !== undefined && target.isActive === undefined) {
    target.isActive = Boolean(target.active);
  }

  next();
});

module.exports = mongoose.model('Banner', bannerSchema);