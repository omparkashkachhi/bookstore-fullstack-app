// Run: npm run seed   (wipes books/categories/banners and creates demo data + users)
require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('./config/db');
const User = require('./models/User');
const Book = require('./models/Book');
const Category = require('./models/Category');
const Banner = require('./models/Banner');

// IMAGE PATH LOGIC: Hum sirf relative path store karenge (jaise /uploads/books/image.jpg)
// Flutter app khud base URL laga degi.
const cover = (filename) => `/uploads/books/${filename}`;
const daysAgo = (d) => new Date(Date.now() - d * 86400000);

const categories = [
  { name: 'Fiction', icon: 'fiction', color: '#E53935' },
  { name: 'Science', icon: 'science', color: '#43A047' },
  { name: 'Technology', icon: 'technology', color: '#1E88E5' },
  { name: 'Self Help', icon: 'selfhelp', color: '#FB8C00' },
  { name: 'Business', icon: 'business', color: '#8E24AA' },
  { name: 'History', icon: 'history', color: '#6D4C41' },
];

const books = [
  // 1. Title, 2. Author, 3. Genre, 4. ISBN, 5. Price, 6. Discount, 7. Stock, 8. Desc, 9. Bestseller, 10. Sold, 11. Rating, 12. Reviews, 13. Age, 14. Filename
  ['Atomic Habits', 'James Clear', 'Self Help', '9780735211292', 3270, 33, 120, 'Tiny Changes, Remarkable Results. Build good habits, break bad ones.', true, 900, 4.8, 12000, 20, 'atomic_habits.jpg'],
  ['Clean Code', 'Robert C. Martin', 'Technology', '9780132350884', 4200, 50, 60, 'A handbook of agile software craftsmanship.', true, 700, 4.7, 8000, 200, 'clean_code.jpg'],
  ['Flutter in Action', 'Eric Windmill', 'Technology', '9781617296147', 4550, 35, 45, 'Build beautiful, natively compiled apps for mobile from a single codebase.', true, 400, 4.5, 900, 60, 'flutter_in_action.jpg'],
  ['The Pragmatic Programmer', 'Andrew Hunt', 'Technology', '9780135957059', 5800, 20, 50, 'Your journey to mastery, 20th anniversary edition.', false, 350, 4.7, 5000, 15, 'pragmatic_programmer.jpg'],
  ['Sapiens', 'Yuval Noah Harari', 'History', '9780062316097', 3500, 15, 80, 'A brief history of humankind.', true, 800, 4.6, 15000, 300, 'sapiens.jpg'],
  ['A Brief History of Time', 'Stephen Hawking', 'Science', '9780553380163', 2900, 10, 70, 'From the Big Bang to black holes.', false, 500, 4.6, 9000, 400, 'brief_history_of_time.jpg'],
  ['The Alchemist', 'Paulo Coelho', 'Fiction', '9780062315007', 2600, 25, 100, 'A magical story about following your dream.', true, 1000, 4.5, 20000, 500, 'the_alchemist.jpg'],
  ['1984', 'George Orwell', 'Fiction', '9780451524935', 2200, 0, 90, 'A dystopian social science fiction novel.', false, 600, 4.7, 18000, 700, '1984.jpg'],
  ['Rich Dad Poor Dad', 'Robert Kiyosaki', 'Business', '9781612680194', 2800, 30, 110, 'What the rich teach their kids about money.', true, 750, 4.4, 11000, 100, 'rich_dad_poor_dad.jpg'],
  ['Zero to One', 'Peter Thiel', 'Business', '9780804139298', 3100, 18, 55, 'Notes on startups, or how to build the future.', false, 300, 4.4, 4000, 10, 'zero_to_one.jpg'],
  ['Cosmos', 'Carl Sagan', 'Science', '9780345539434', 3300, 12, 40, 'The story of cosmic evolution, science and civilization.', false, 280, 4.8, 6000, 5, 'cosmos_book.jpg'],
  ['Deep Work', 'Cal Newport', 'Self Help', '9781455586691', 2950, 22, 65, 'Rules for focused success in a distracted world.', false, 330, 4.5, 7000, 3, 'deep_work.jpg'],
].map(([title, author, genre, isbn, price, discountPercent, stock, description, isBestseller, soldCount, avgRating, ratingsCount, age, imageName]) => ({
  title, author, genre, isbn, price, discountPercent, stock, description, isBestseller, soldCount,
  avgRating, ratingsCount,
  coverImage: cover(imageName), // Yahan sirf clean filename jayega
  publishedDate: daysAgo(age),
}));

(async () => {
  await connectDB();
  console.log('Clearing database...');
  await Promise.all([Book.deleteMany(), Category.deleteMany(), Banner.deleteMany()]);

  console.log('Seeding categories...');
  await Category.insertMany(categories);

  console.log('Seeding books...');
  await Book.insertMany(books);

  console.log('Seeding banners...');
  await Banner.create({ title: 'Big Book Sale', subtitle: 'Up to 60% OFF', buttonText: 'Shop Now', image: '/uploads/banners/sale.jpg' });
  await Banner.create({ title: 'New Arrivals', subtitle: 'Fresh reads every week', buttonText: 'Explore', image: '/uploads/banners/new.jpg' });

  const upsertUser = async (data) => {
    const existing = await User.findOne({ email: data.email });
    if (!existing) await User.create(data);
  };

  await upsertUser({ name: 'Admin', email: 'admin@bookstore.com', password: 'Admin@123', role: 'admin' });
  await upsertUser({ name: 'Om Parkash', email: 'customer@bookstore.com', password: 'Customer@123' });

  console.log('Seed complete!');
  console.log('  Admin:     admin@bookstore.com / Admin@123');
  console.log('  Customer:  customer@bookstore.com / Customer@123');

  await mongoose.disconnect();
})().catch((e) => {
  console.error('Seed failed:', e);
  process.exit(1);
});