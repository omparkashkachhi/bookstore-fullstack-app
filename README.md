 # Book Store – Full Stack Application

A Full Stack Book Store Application built using Flutter, React, Node.js, Express.js and MongoDB.

## Project Structure

```text
BookStore/
├── backend/          Node.js + Express + MongoDB REST API
├── bookstore-admin/  React Admin Dashboard
├── customer_app/     Flutter Customer Android App
├── docs/             API Documentation
└── README.md
```

## 1. Backend Setup

Requirements: Node.js 18+, MongoDB.

```bash
cd backend
npm install
```

Create your `.env` file using `.env.example` as a reference, then configure your MongoDB URI and JWT secret.

```bash
npm run dev
```

Backend default URL:

```text
http://localhost:5000
```

## 2. React Admin Dashboard

```bash
cd bookstore-admin
npm install
npm run dev
```

## 3. Flutter Customer App

Requirements: Flutter 3.22+, Dart 3.3+.

```bash
cd customer_app
flutter pub get
flutter run
```

## 4. Technologies Used

- Flutter & Dart
- React.js
- Node.js
- Express.js
- MongoDB
- Mongoose
- JWT Authentication
- REST API

## 5. Application Features

- User Registration and Login
- Book Catalog and Search
- Book Details
- Shopping Cart
- Wishlist
- Checkout and Orders
- User Profile
- Admin Dashboard
- Light and Dark Themes
- REST API Integration

## 6. API Documentation

See [docs/API.md](docs/API.md).

## Developer

**Om Parkash**

GitHub: https://github.com/omparkashkachhi

LinkedIn: https://linkedin.com/in/om-parkash-ab85513ab/

## Application Screenshots

### Customer Mobile Application

| Home | Search |
|---|---|
| ![Home](screenshots/customers_screenshot/home.jpeg) | ![Search](screenshots/customers_screenshot/search.jpeg) |

| Book Categories | Science |
|---|---|
| ![Technology](screenshots/customers_screenshot/technology.jpeg) | ![Science](screenshots/customers_screenshot/science.jpeg) |

| Fiction | Business |
|---|---|
| ![Fiction](screenshots/customers_screenshot/fiction.jpeg) | ![Business](screenshots/customers_screenshot/business.jpeg) |

| Cart | Checkout |
|---|---|
| ![Cart](screenshots/customers_screenshot/cart.jpeg) | ![Checkout](screenshots/customers_screenshot/checkout.jpeg) |

| Profile | Wishlist |
|---|---|
| ![Profile](screenshots/customers_screenshot/profile.jpeg) | ![Wishlist](screenshots/customers_screenshot/wishlist.jpeg) |

### Admin Dashboard

| Dashboard | Dashboard Overview |
|---|---|
| ![Dashboard](screenshots/Admin_panel_screenshot/dasboard_1.png) | ![Dashboard](screenshots/Admin_panel_screenshot/dashboard_2.png) |

| Manage Books | Book Categories |
|---|---|
| ![Manage Books](screenshots/Admin_panel_screenshot/manage_book_1.png) | ![Categories](screenshots/Admin_panel_screenshot/books_category.png) |

| Customers | Store Settings |
|---|---|
| ![Customers](screenshots/Admin_panel_screenshot/customers.png) | ![Settings](screenshots/Admin_panel_screenshot/store_settings.png) |

| Manage Books | Sale Banner |
|---|---|
| ![Manage Books](screenshots/Admin_panel_screenshot/manage_book_2.png) | ![Sale Banner](screenshots/Admin_panel_screenshot/sale_banner.png) |
