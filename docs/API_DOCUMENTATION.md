# Paan Parlour - API Documentation Index

Welcome to the Paan Parlour Home Delivery API documentation.

## 📚 Documentation Guides

- 🛍️ **[Buyer Portal / Mobile App API Documentation](./BUYER_API_DOCUMENTATION.md)** — Complete API specifications for Buyer Registration, Login, Google Auth, OTP, Catalog, Cart, Checkout, and Order Tracking.

---

## 🚀 Quick Reference

### Base URLs
- **Localhost:** `http://localhost:5000/api`
- **Android Physical Device (via ADB reverse):** `http://localhost:5000/api`
- **Android Physical Device (WiFi IP):** `http://<WIFI_IP>:5000/api`
- **Android Emulator:** `http://10.0.2.2:5000/api`

---

## 📑 Summary of Endpoints

### 🔐 Authentication (`/api/auth`)
| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/send-register-otp` | Send 6-digit email OTP for registration | No |
| `POST` | `/api/auth/register` | Register new user with OTP | No |
| `POST` | `/api/auth/login` | Login with email & password | No |
| `POST` | `/api/auth/google` | Sign-in / Sign-up with Google OAuth | No |
| `POST` | `/api/auth/forgot-password` | Send password reset OTP | No |
| `POST` | `/api/auth/reset-password` | Verify OTP and set new password | No |

---

### 🍃 Products & Categories (`/api/products`)
| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/products` | Get list of all available products | No |
| `GET` | `/api/products/categories` | Get all product categories | No |
| `POST` | `/api/products` | Create product | Admin Only |
| `PUT` | `/api/products/:id` | Update product | Admin Only |
| `DELETE` | `/api/products/:id` | Delete product | Admin Only |

---

### 🛒 Cart (`/api/cart`)
| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/cart` | Get current user's cart items | Buyer (`Bearer`) |
| `POST` | `/api/cart` | Add item or increment/decrement quantity | Buyer (`Bearer`) |
| `DELETE` | `/api/cart/:productId` | Remove specific product from cart | Buyer (`Bearer`) |
| `DELETE` | `/api/cart/clear/all` | Clear all items from cart | Buyer (`Bearer`) |

---

### 📦 Orders (`/api/orders`)
| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/orders` | Place order (COD or ONLINE_UPI) | Buyer (`Bearer`) |
| `GET` | `/api/orders/my` | Get current user's order history | Buyer (`Bearer`) |
| `GET` | `/api/orders/admin/all` | Get all customer orders | Admin Only |
| `PATCH` | `/api/orders/:id/status` | Update order status / payment | Admin Only |
| `DELETE` | `/api/orders/:id` | Delete an order | Admin Only |
| `DELETE` | `/api/orders/admin/clear-all` | Clear all orders | Admin Only |

---

### ⚡ System & Sync (`/api/firebase`, `/api/health`)
| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Server health check | No |
| `GET` | `/api/firebase/status` | Check Firebase initialization status | No |
| `POST` | `/api/firebase/sync` | Trigger full sync to Firestore | No |
