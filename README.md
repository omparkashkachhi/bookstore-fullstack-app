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
