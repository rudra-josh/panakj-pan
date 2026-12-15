# Paan Parlour Home Delivery

A beginner-friendly full-stack starter project for a local Paan Parlour home-delivery business.

## Stack
- Frontend: React + Vite
- Backend: Node.js + Express
- Database: MySQL
- Authentication: JWT
- Payment: Cash on Delivery (COD) in this version

## Features
- Customer registration and login
- Product browsing and categories
- Cart
- Checkout and address
- Delivery-area validation by PIN code
- Cash on Delivery
- Customer order history
- Admin login
- Admin product management
- Admin order management
- Order status updates

## Requirements
Install:
1. Node.js 18+
2. MySQL 8+
3. VS Code
4. Postman (optional, for API testing)

## 1. Create database
Open MySQL Workbench and run:
```sql
SOURCE /path/to/paan-parlour/database/schema.sql;
```
Or open `database/schema.sql`, copy it into MySQL Workbench, and run it.

## 2. Configure backend
```bash
cd backend
copy .env.example .env
npm install
```
Edit `.env`:
```env
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=paan_parlour
JWT_SECRET=change_this_to_a_long_random_secret
DELIVERY_PINS=380001,380002,380005,380006
```

On macOS/Linux use:
```bash
cp .env.example .env
```

## 3. Start backend
```bash
cd backend
npm run dev
```
API: http://localhost:5000

## 4. Configure frontend
Open another terminal:
```bash
cd frontend
npm install
```

Create `.env` from `.env.example`:
```env
VITE_API_URL=http://localhost:5000/api
```

## 5. Start frontend
```bash
npm run dev
```
Open the URL shown by Vite, normally:
http://localhost:5173

## 6. Create an admin
Register a normal account first. Then run this SQL:
```sql
UPDATE users SET role = 'admin' WHERE email = 'your-email@example.com';
```
Then log in at:
http://localhost:5173/admin/login

## Demo flow
1. Register a customer.
2. Log in.
3. Browse products.
4. Add products to cart.
5. Enter a supported delivery PIN.
6. Place a COD order.
7. Promote your account to admin using SQL.
8. Log in to the admin panel.
9. Update order status.

## API
See `docs/API_DOCUMENTATION.md`.

## Important
This is a starter project. Before production use, add:
- HTTPS
- Strong JWT secret
- Rate limiting
- Input validation
- Secure image uploads
- Payment gateway
- Production database credentials
- Proper admin creation workflow
- Legal/privacy pages
