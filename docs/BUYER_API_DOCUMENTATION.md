# Paan Parlour - Buyer Portal API Documentation

Complete API reference for the Buyer Portal / Customer Mobile App (Flutter) and Web Portal.

---

## 📌 1. Base Configuration

| Environment | Base URL | Note |
| :--- | :--- | :--- |
| **Localhost (Web / Desktop)** | `http://localhost:5000/api` | Direct local connection |
| **Android Physical Device** | `http://localhost:5000/api` | Via `adb reverse tcp:5000 tcp:5000` |
| **Android Physical Device (LAN IP)** | `http://<YOUR_WIFI_IP>:5000/api` | Ensure phone and PC are on same WiFi |
| **Android Emulator** | `http://10.0.2.2:5000/api` | Android default host loopback |

### Standard Request Headers
```http
Content-Type: application/json
Accept: application/json
```

### Authenticated Request Headers
For private endpoints (Cart, Order placement, Order history):
```http
Authorization: Bearer <YOUR_JWT_ACCESS_TOKEN>
```

---

## 🔐 2. Authentication & Account APIs

### 2.1 Send Registration OTP
Generates and sends a 6-digit email verification OTP before account creation.

- **Method:** `POST`
- **Endpoint:** `/auth/send-register-otp`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "buyer@example.com",
  "name": "Rudra Sharma"
}
```

#### Response `(200 OK)`
```json
{
  "message": "Verification OTP sent to your email address."
}
```

#### Error Response `(409 Conflict)`
```json
{
  "message": "Email is already registered. Please sign in."
}
```

---

### 2.2 Register Customer
Verifies the OTP and registers a new buyer account with encrypted password storage and Firebase sync.

- **Method:** `POST`
- **Endpoint:** `/auth/register`
- **Auth Required:** No

#### Request Body
```json
{
  "name": "Rudra Sharma",
  "email": "buyer@example.com",
  "password": "SecurePassword123!",
  "phone": "9876543210",
  "otp": "481923",
  "role": "customer"
}
```

#### Response `(201 Created)`
```json
{
  "user": {
    "id": 12,
    "name": "Rudra Sharma",
    "email": "buyer@example.com",
    "phone": "9876543210",
    "role": "customer"
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MTIsIm5hbWUiOiJSdWRyYSBTaGFybWEiLCJlbWFpbCI6ImJ1eWVyQGV4YW1wbGUuY29tIiwicm9sZSI6ImN1c3RvbWVyIiwiaWF0IjoxNzg3NDk0MjEwfQ..."
}
```

---

### 2.3 Customer Login
Logs in an existing buyer with email and password.

- **Method:** `POST`
- **Endpoint:** `/auth/login`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "buyer@example.com",
  "password": "SecurePassword123!"
}
```

#### Response `(200 OK)`
```json
{
  "user": {
    "id": 12,
    "name": "Rudra Sharma",
    "email": "buyer@example.com",
    "phone": "9876543210",
    "role": "customer"
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MTIsIm5hbWUiOiJSdWRyYSBTaGFybWEiLCJlbWFpbCI6ImJ1eWVyQGV4YW1wbGUuY29tIiwicm9sZSI6ImN1c3RvbWVyIiwiaWF0IjoxNzg3NDk0MjEwfQ..."
}
```

#### Error Response `(401 Unauthorized)`
```json
{
  "message": "Invalid email or password"
}
```

---

### 2.4 Google Sign-In / OAuth
Logs in or auto-creates a customer account using Google Credentials.

- **Method:** `POST`
- **Endpoint:** `/auth/google`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "buyer@example.com",
  "name": "Rudra Sharma",
  "credential": "GOOGLE_ID_TOKEN_STRING"
}
```

#### Response `(200 OK)`
```json
{
  "user": {
    "id": 12,
    "name": "Rudra Sharma",
    "email": "buyer@example.com",
    "phone": null,
    "role": "customer"
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

---

### 2.5 Forgot Password (Send Reset OTP)
Sends a 6-digit password reset OTP to the user's email address.

- **Method:** `POST`
- **Endpoint:** `/auth/forgot-password`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "buyer@example.com"
}
```

#### Response `(200 OK)`
```json
{
  "message": "Password reset verification code (OTP) sent to your email address."
}
```

---

### 2.6 Reset Password
Verifies the OTP code and sets the new password.

- **Method:** `POST`
- **Endpoint:** `/auth/reset-password`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "buyer@example.com",
  "otp": "729104",
  "newPassword": "MyNewPassword123!"
}
```

#### Response `(200 OK)`
```json
{
  "message": "Password updated successfully! You can now log in."
}
```

---

## 🍃 3. Products & Categories APIs

### 3.1 List All Available Products
Fetches all products currently active and in stock.

- **Method:** `GET`
- **Endpoint:** `/products`
- **Auth Required:** No
- **Request Body:** None

#### Response `(200 OK)`
```json
[
  {
    "id": 1,
    "name": "Special Meetha Paan",
    "description": "Rich gulkand, tutty fruity, sweetened spices wrapped in fresh betel leaf.",
    "price": "30.00",
    "category_id": 1,
    "image_url": "https://images.unsplash.com/photo-1546833999-b9f581a1996d",
    "is_available": 1,
    "category_name": "Meetha Paan"
  },
  {
    "id": 2,
    "name": "Royal Chocolate Paan",
    "description": "Crisp betel leaf dipped in luscious chocolate with fresh mint filling.",
    "price": "50.00",
    "category_id": 2,
    "image_url": "https://images.unsplash.com/photo-1578985545062-69928b1d9587",
    "is_available": 1,
    "category_name": "Flavoured Paan"
  },
  {
    "id": 3,
    "name": "Classic Sada Paan",
    "description": "Traditional aromatic katha and chuna with fine supari in organic nagarvel leaf.",
    "price": "20.00",
    "category_id": 3,
    "image_url": "https://images.unsplash.com/photo-1563245372-f21724e3856d",
    "is_available": 1,
    "category_name": "Sada Paan"
  }
]
```

---

### 3.2 List All Categories
Fetches all product categories for filtering and navigation.

- **Method:** `GET`
- **Endpoint:** `/products/categories`
- **Auth Required:** No
- **Request Body:** None

#### Response `(200 OK)`
```json
[
  {
    "id": 1,
    "name": "Meetha Paan",
    "image_url": "https://images.unsplash.com/photo-1546833999-b9f581a1996d"
  },
  {
    "id": 2,
    "name": "Flavoured Paan",
    "image_url": "https://images.unsplash.com/photo-1578985545062-69928b1d9587"
  },
  {
    "id": 3,
    "name": "Sada Paan",
    "image_url": "https://images.unsplash.com/photo-1563245372-f21724e3856d"
  },
  {
    "id": 4,
    "name": "Premium / Gold Paan",
    "image_url": "https://images.unsplash.com/photo-1509440159596-0249088772ff"
  }
]
```

---

## 🛒 4. Cart Management APIs

> 🔒 **All Cart APIs require `Authorization: Bearer <TOKEN>` header.**

### 4.1 Get Buyer Cart Items
Returns all active items inside the authenticated user's cart.

- **Method:** `GET`
- **Endpoint:** `/cart`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Request Body:** None

#### Response `(200 OK)`
```json
[
  {
    "id": 14,
    "product_id": 1,
    "quantity": 2,
    "name": "Special Meetha Paan",
    "price": "30.00",
    "image_url": "https://images.unsplash.com/photo-1546833999-b9f581a1996d"
  },
  {
    "id": 15,
    "product_id": 2,
    "quantity": 1,
    "name": "Royal Chocolate Paan",
    "price": "50.00",
    "image_url": "https://images.unsplash.com/photo-1578985545062-69928b1d9587"
  }
]
```

---

### 4.2 Add to Cart / Increment / Decrement Quantity
Adds a product to the cart or adjusts quantity.

- **Method:** `POST`
- **Endpoint:** `/cart`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body (Add or Increment)
```json
{
  "product_id": 1,
  "quantity": 1
}
```

#### Request Body (Decrement Item)
```json
{
  "product_id": 1,
  "quantity": -1
}
```
*(If quantity drops to 0 or less, the item is automatically removed from the cart).*

#### Response `(200 OK)`
```json
{
  "message": "Added to cart"
}
```

---

### 4.3 Remove Single Item from Cart
Deletes a specific product line completely from the buyer's cart.

- **Method:** `DELETE`
- **Endpoint:** `/cart/:productId` *(e.g. `/api/cart/1`)*
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Request Body:** None

#### Response `(200 OK)`
```json
{
  "message": "Item removed from cart"
}
```

---

### 4.4 Clear All Cart Items
Removes all items from the buyer's active cart.

- **Method:** `DELETE`
- **Endpoint:** `/cart/clear/all`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Request Body:** None

#### Response `(200 OK)`
```json
{
  "message": "Cart cleared"
}
```

---

## 📦 5. Orders & Checkout APIs

> 🔒 **All Order APIs require `Authorization: Bearer <TOKEN>` header.**  
> ⚠️ **Serviceable PIN Code Check:** Default supported PIN is `364710` (Botad).

### 5.1 Place / Create Order
Creates a new order, records delivery address, saves order line items, and clears the cart.

- **Method:** `POST`
- **Endpoint:** `/orders`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Payment Methods Supported:
- `COD` (Cash on Delivery)
- `ONLINE_UPI` (Instant UPI Payment via QR / UPI Gateway)

#### Request Body (Cash on Delivery Example)
```json
{
  "address_line": "House No. 42, Near Jain Temple, Station Road",
  "city": "Botad",
  "state": "Gujarat",
  "pincode": "364710",
  "payment_method": "COD",
  "transaction_ref": null
}
```

#### Request Body (Online UPI Payment Example)
```json
{
  "address_line": "Flat 302, Gokul Heights, Paliyad Road",
  "city": "Botad",
  "state": "Gujarat",
  "pincode": "364710",
  "payment_method": "ONLINE_UPI",
  "transaction_ref": "UPI202608239981245"
}
```

#### Direct Checkout Request Body (With Direct Items Array)
*(Useful if placing an instant order without syncing with cart table first)*
```json
{
  "address_line": "Shop 4, Market Yard",
  "city": "Botad",
  "state": "Gujarat",
  "pincode": "364710",
  "payment_method": "ONLINE_UPI",
  "transaction_ref": "UPI9823746198",
  "items": [
    {
      "product_id": 1,
      "name": "Special Meetha Paan",
      "price": 30.00,
      "quantity": 2
    },
    {
      "product_id": 2,
      "name": "Royal Chocolate Paan",
      "price": 50.00,
      "quantity": 1
    }
  ]
}
```

#### Response `(201 Created)`
```json
{
  "orderId": 87,
  "total": 110.00,
  "payment_method": "ONLINE_UPI",
  "payment_status": "PAID",
  "transaction_ref": "UPI202608239981245"
}
```

#### Error Response `(400 Bad Request - Out of Delivery Area)`
```json
{
  "message": "Sorry, delivery is not available in this PIN code"
}
```

---

### 5.2 Get Buyer Order History
Returns all previous and active orders placed by the logged-in customer.

- **Method:** `GET`
- **Endpoint:** `/orders/my`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Request Body:** None

#### Response `(200 OK)`
```json
[
  {
    "id": 87,
    "user_id": 12,
    "address_id": 19,
    "total_amount": "110.00",
    "status": "pending",
    "payment_method": "ONLINE_UPI",
    "payment_status": "PAID",
    "transaction_ref": "UPI202608239981245",
    "created_at": "2026-08-23T10:30:15.000Z",
    "address_line": "Flat 302, Gokul Heights, Paliyad Road",
    "city": "Botad",
    "state": "Gujarat",
    "pincode": "364710"
  },
  {
    "id": 64,
    "user_id": 12,
    "address_id": 15,
    "total_amount": "60.00",
    "status": "delivered",
    "payment_method": "COD",
    "payment_status": "PAID",
    "transaction_ref": null,
    "created_at": "2026-08-20T18:45:00.000Z",
    "address_line": "Flat 302, Gokul Heights, Paliyad Road",
    "city": "Botad",
    "state": "Gujarat",
    "pincode": "364710"
  }
]
```

#### Order Status Lifecycle:
1. `pending` - Order received, waiting for parlour confirmation.
2. `accepted` - Parlour accepted the order.
3. `preparing` - Paan is being freshly prepared.
4. `out_for_delivery` - Assigned to delivery partner and on the way.
5. `delivered` - Successfully delivered to buyer.
6. `cancelled` - Cancelled by parlour or customer.

---

## ⚡ 6. System & Status APIs

### 6.1 Server Health Check
- **Method:** `GET`
- **Endpoint:** `/health`
- **Request Body:** None

#### Response `(200 OK)`
```json
{
  "status": "ok",
  "message": "Paan Parlour API is healthy"
}
```

### 6.2 Firebase Cloud Sync Status
- **Method:** `GET`
- **Endpoint:** `/firebase/status`
- **Request Body:** None

#### Response `(200 OK)`
```json
{
  "firebaseInitialized": true,
  "projectId": "device-streaming-1cce51be"
}
```

---

## 🧪 7. Quick cURL Test Examples

### Login Test:
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"buyer@example.com\",\"password\":\"SecurePassword123!\"}"
```

### Get Products:
```bash
curl http://localhost:5000/api/products
```

### Get My Orders:
```bash
curl http://localhost:5000/api/orders/my \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```
