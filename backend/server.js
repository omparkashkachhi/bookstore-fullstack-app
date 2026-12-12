require('dotenv').config();
const fs = require('fs');
const path = require('path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const multer = require('multer');
const connectDB = require('./config/db'); // must load before models (sets JSON options)
const { notFound, errorHandler } = require('./middleware/errorMiddleware');

const app = express();

// Disable 304 ETag & Browser Caching for 100% Real-Time Fresh API Responses
app.disable('etag');
app.use('/api', (req, res, next) => {
  res.set('Cache-Control', 'no-store, no-cache, must-revalidate, private');
  next();
});

// Ensure uploads directories exist so image serving/uploading never fails
const uploadsDir = path.join(__dirname, 'uploads');
fs.mkdirSync(path.join(uploadsDir, 'books'), { recursive: true });
fs.mkdirSync(path.join(uploadsDir, 'banners'), { recursive: true });

// Security & CORS (Allows Flutter Real Device & React Admin Panel)
app.use(helmet({ crossOriginResourcePolicy: false }));
app.use(cors());

// Body parsers
app.use(express.json({ limit: '5mb' }));
app.use(express.urlencoded({ extended: true, limit: '5mb' }));

if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('dev'));
}

// Serve static images publicly
app.use('/uploads', express.static(uploadsDir));

// --- Multer Configuration for Direct Book Cover Uploads ---
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(uploadsDir, 'books')); // Book images uploads/books folder mein save hongi
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

const upload = multer({ storage: storage });

// Brute-force protection combined cleanly with auth routes
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  standardHeaders: true,
  legacyHeaders: false,
  message: { success: false, message: 'Too many requests, please try again later.' },
});

// Health check & public home route
app.get('/', (req, res) => {
  res.json({ success: true, message: 'Book Store API is running' });
});
app.get('/api/home', require('./controllers/bookController').getHome);

// 🚀 Direct Image Upload API Endpoint (Frontend BookForm ke liye)
app.post('/api/upload', upload.single('image'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'Koi file upload nahi hui.' });
    }
    const filePath = `/uploads/books/${req.file.filename}`;
    res.status(200).json({ success: true, filePath });
  } catch (err) {
    console.error('Upload error:', err);
    res.status(500).json({ success: false, message: 'Server error during upload' });
  }
});

// API Routes
app.use('/api/auth', authLimiter, require('./routes/authRoutes'));
app.use('/api/categories', require('./routes/categoryRoutes'));
app.use('/api/books', require('./routes/bookRoutes'));
app.use('/api/reviews', require('./routes/reviewRoutes'));
app.use('/api/cart', require('./routes/cartRoutes'));
app.use('/api/orders', require('./routes/orderRoutes'));
app.use('/api/profile', require('./routes/profileRoutes'));
app.use('/api/admin', require('./routes/adminRoutes'));
app.use('/api/settings', require('./routes/settingRoutes'));

// 🚀 Naye Routes Jo Add Kiye Gaye Hain (404 Error Fix Karne Ke Liye)
app.use('/api/banners', require('./routes/bannerRoutes'));
app.use('/api/users', require('./routes/userRoutes'));

// Error Handlers
app.use(notFound);
app.use(errorHandler);

const PORT = process.env.PORT || 5000;
connectDB()
  .then(() => {
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`API listening on http://0.0.0.0:${PORT}`);
    });
  })
  .catch((err) => {
    console.error('DB connection failed:', err.message);
    process.exit(1);
  });

module.exports = app;