# API Reference  (base URL: `http://HOST:5000/api`)
Auth header for protected routes: `Authorization: Bearer <token>`. Errors: `{ "success": false, "message": "..." }`.

## Auth
| Method | Path | Body |
|---|---|---|
| POST | /auth/register | name, email, password |
| POST | /auth/login | email, password |
| POST | /auth/social | provider, email, name |
| POST | /auth/forgot-password | email |
| POST | /auth/reset-password | email, code, newPassword |
| GET  | /auth/me | – |

## Catalog (public)
| GET /home | banners, categories, bestsellers, newArrivals in one call |
|---|---|
| GET /books | `q, genre, author, sort(price_asc,price_desc,popular,newest,rating), minPrice, maxPrice, bestseller, inStock, page, limit` |
| GET /books/bestsellers · /books/new-arrivals · /books/authors · /categories | |
| GET /books/:id | book + related |
| GET /books/:id/reviews · POST /books/:id/reviews | rating(1-5), comment |
| POST /reviews/:id/like · DELETE /reviews/:id | toggle like / delete own |

## Cart · Wishlist · Profile (login required)
| GET /cart · POST /cart {bookId, quantity} · PUT /cart/:bookId {quantity} · DELETE /cart/:bookId · DELETE /cart | |
|---|---|
| GET /profile/wishlist · POST /profile/wishlist/:bookId (toggle) · DELETE /profile/wishlist | |
| PUT /profile {name, phone} · PUT /profile/password {currentPassword, newPassword} | |
| POST/PUT/DELETE /profile/addresses[/:id] | label, fullName, phone, street, city, state, postalCode, country, isDefault |
| POST/DELETE /profile/payment-methods[/:id] | brand, last4, holderName, expiry |

## Orders (login required)
| POST /orders {addressId, paymentMethod: COD\|CARD, paymentId?} | builds order from the cart |
|---|---|
| GET /orders?status= · GET /orders/:id · PUT /orders/:id/cancel | statuses: Processing, Shipped, Out for Delivery, Delivered, Cancelled |

## Admin (role = admin)
| GET /admin/stats · GET /admin/users · PUT /admin/users/:id/block · DELETE /admin/users/:id | |
|---|---|
| POST /admin/books · PUT /admin/books/:id · DELETE /admin/books/:id | title, author, genre, price, discountPercent, stock, description, coverImage, isBestseller |
| POST /admin/upload (multipart field `image`) | returns image URL |
| POST/DELETE /admin/categories · POST/DELETE /admin/banners | |
| GET /admin/orders?status= · PUT /admin/orders/:id/status {status, note} | adds a tracking step |
