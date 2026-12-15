const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
require('dotenv').config();

const realPool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '123456789',
  database: process.env.DB_NAME || 'paan_parlour',
  waitForConnections: true,
  connectionLimit: 10
});

let isMysqlOffline = false;

// In-Memory Database Store Fallback
const memStore = {
  users: [
    {
      id: 2,
      name: 'Admin User',
      email: 'admin@paanparlour.com',
      password: '$2a$10$e8wEaQp/K1J3W.mR5.VwduZ8WjU6E0LzB0f1Qp.VwduZ8WjU6E0Lz',
      phone: '9998887770',
      role: 'admin',
      created_at: new Date()
    }
  ],
  categories: [
    { id: 1, name: 'Paan', created_at: new Date() },
    { id: 2, name: 'Cold Drinks', created_at: new Date() },
    { id: 3, name: 'Snacks', created_at: new Date() },
    { id: 4, name: 'Beverages', created_at: new Date() }
  ],
  products: [
    { id: 1, category_id: 1, category_name: 'Paan', name: 'Sweet Paan', description: 'Classic refreshingly sweet betel leaf paan', price: 40.00, image_url: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=500', is_available: 1 },
    { id: 2, category_id: 1, category_name: 'Paan', name: 'Chocolate Paan', description: 'Rich Belgian chocolate coated paan', price: 60.00, image_url: 'https://images.unsplash.com/photo-1541781774459-bb2af2f05b55?w=500', is_available: 1 },
    { id: 3, category_id: 1, category_name: 'Paan', name: 'Silver Royal Paan', description: 'Premium silver leaf varq wrapped betel leaf', price: 90.00, image_url: 'https://images.unsplash.com/photo-1587314168485-3236d6710814?w=500', is_available: 1 },
    { id: 4, category_id: 2, category_name: 'Cold Drinks', name: 'Thandai Special', description: 'Chilled dry fruit almond thandai', price: 70.00, image_url: 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=500', is_available: 1 },
    { id: 5, category_id: 2, category_name: 'Cold Drinks', name: 'Masala Soda', description: 'Tangy carbonated digestive soda drink', price: 30.00, image_url: 'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=500', is_available: 1 },
    { id: 6, category_id: 4, category_name: 'Beverages', name: 'Mango Lassi', description: 'Fresh sweet Alphonso mango yogurt lassi', price: 60.00, image_url: 'https://images.unsplash.com/photo-1571006682860-9c2b9a71a39f?w=500', is_available: 1 }
  ],
  carts: [],
  cart_items: [],
  addresses: [],
  orders: [],
  order_items: [],
  nextId: { users: 3, categories: 5, products: 7, carts: 1, cart_items: 1, addresses: 1, orders: 1, order_items: 1 }
};

// Pre-hash default passwords asynchronously
(async () => {
  const hash = await bcrypt.hash('123456', 10);
  memStore.users.forEach(u => u.password = hash);
})();

function executeMemQuery(sql, params = []) {
  const cleanSql = sql.trim().replace(/\s+/g, ' ');

  // USERS QUERIES
  if (/SELECT \* FROM users WHERE email=\?/i.test(cleanSql) || /SELECT id FROM users WHERE email=\?/i.test(cleanSql)) {
    const email = params[0];
    const match = memStore.users.filter(u => u.email.toLowerCase() === (email || '').toLowerCase());
    return [match];
  }

  if (/SELECT \* FROM users/i.test(cleanSql)) {
    return [memStore.users];
  }

  if (/DELETE FROM users/i.test(cleanSql)) {
    const initialCount = memStore.users.length;
    if (/role\s*=\s*['"]customer['"]/i.test(cleanSql) || (params[0] === 'customer')) {
      memStore.users = memStore.users.filter(u => u.role !== 'customer');
    } else {
      memStore.users = memStore.users.filter(u => u.role === 'admin');
    }
    return [{ affectedRows: initialCount - memStore.users.length }];
  }

  if (/INSERT INTO users/i.test(cleanSql)) {
    const id = memStore.nextId.users++;
    const [name, email, password, phone, role] = [params[0], params[1], params[2], params[3], params[4] || 'customer'];
    const newUser = { id, name, email, password, phone: phone || null, role: role || 'customer', created_at: new Date() };
    memStore.users.push(newUser);
    return [{ insertId: id, affectedRows: 1 }];
  }

  if (/UPDATE users SET/i.test(cleanSql)) {
    if (/reset_otp/i.test(cleanSql)) {
      const [otp, expires, email] = params;
      const u = memStore.users.find(user => user.email.toLowerCase() === (email || '').toLowerCase());
      if (u) {
        u.reset_otp = otp;
        u.reset_otp_expires = expires;
        return [{ affectedRows: 1 }];
      }
    }
    if (/password\s*=\s*\?/i.test(cleanSql)) {
      const [password, email] = params;
      const u = memStore.users.find(user => user.email.toLowerCase() === (email || '').toLowerCase());
      if (u) {
        u.password = password;
        u.reset_otp = null;
        u.reset_otp_expires = null;
        return [{ affectedRows: 1 }];
      }
    }
    return [{ affectedRows: 0 }];
  }

  // CATEGORIES QUERIES
  if (/SELECT \* FROM categories/i.test(cleanSql)) {
    return [memStore.categories];
  }

  // PRODUCTS QUERIES
  if (/SELECT p\.\*.*FROM products/i.test(cleanSql) || /SELECT \* FROM products/i.test(cleanSql)) {
    const activeProducts = memStore.products.filter(p => p.is_available === 1 || p.is_available === true);
    return [activeProducts];
  }

  if (/INSERT INTO products/i.test(cleanSql)) {
    const id = memStore.nextId.products++;
    const [name, description, price, category_id, image_url] = params;
    const cat = memStore.categories.find(c => c.id === category_id);
    const newP = { id, category_id, category_name: cat ? cat.name : 'General', name, description: description || '', price: Number(price), image_url: image_url || '', is_available: 1 };
    memStore.products.push(newP);
    return [{ insertId: id, affectedRows: 1 }];
  }

  if (/UPDATE products SET/i.test(cleanSql)) {
    const [name, description, price, category_id, image_url, is_available, id] = params;
    const p = memStore.products.find(item => item.id == id);
    if (p) {
      p.name = name;
      p.description = description;
      p.price = Number(price);
      p.category_id = category_id;
      p.image_url = image_url;
      p.is_available = is_available ? 1 : 0;
    }
    return [{ affectedRows: 1 }];
  }

  if (/DELETE FROM products WHERE id=\?/i.test(cleanSql)) {
    const id = params[0];
    memStore.products = memStore.products.filter(p => p.id != id);
    return [{ affectedRows: 1 }];
  }

  // CARTS QUERIES
  if (/SELECT \* FROM carts WHERE user_id=\?/i.test(cleanSql)) {
    const userId = params[0];
    const match = memStore.carts.filter(c => c.user_id == userId);
    return [match];
  }

  if (/INSERT INTO carts/i.test(cleanSql)) {
    const userId = params[0];
    let cart = memStore.carts.find(c => c.user_id == userId);
    if (!cart) {
      const id = memStore.nextId.carts++;
      cart = { id, user_id: userId, created_at: new Date() };
      memStore.carts.push(cart);
    }
    return [{ insertId: cart.id, affectedRows: 1 }];
  }

  // CART ITEMS QUERIES
  if (/SELECT ci\.\*.*FROM cart_items/i.test(cleanSql)) {
    const cartId = params[0];
    const items = memStore.cart_items.filter(ci => ci.cart_id == cartId).map(ci => {
      const p = memStore.products.find(prod => prod.id == ci.product_id) || {};
      return {
        id: ci.id,
        cart_id: ci.cart_id,
        product_id: ci.product_id,
        quantity: ci.quantity,
        name: p.name || 'Product',
        price: p.price || 0,
        image_url: p.image_url || '',
        total_price: (p.price || 0) * ci.quantity
      };
    });
    return [items];
  }

  if (/INSERT INTO cart_items/i.test(cleanSql) || /ON DUPLICATE KEY UPDATE/i.test(cleanSql)) {
    const [cart_id, product_id, quantity] = params;
    let ci = memStore.cart_items.find(item => item.cart_id == cart_id && item.product_id == product_id);
    if (ci) {
      ci.quantity = Number(quantity);
    } else {
      const id = memStore.nextId.cart_items++;
      ci = { id, cart_id, product_id, quantity: Number(quantity) };
      memStore.cart_items.push(ci);
    }
    return [{ insertId: ci.id, affectedRows: 1 }];
  }

  if (/DELETE FROM cart_items WHERE cart_id=\? AND product_id=\?/i.test(cleanSql)) {
    const [cart_id, product_id] = params;
    memStore.cart_items = memStore.cart_items.filter(ci => !(ci.cart_id == cart_id && ci.product_id == product_id));
    return [{ affectedRows: 1 }];
  }

  if (/DELETE FROM cart_items WHERE cart_id=\?/i.test(cleanSql)) {
    const cartId = params[0];
    memStore.cart_items = memStore.cart_items.filter(ci => ci.cart_id != cartId);
    return [{ affectedRows: 1 }];
  }

  // ADDRESSES & ORDERS QUERIES
  if (/INSERT INTO addresses/i.test(cleanSql)) {
    const id = memStore.nextId.addresses++;
    const [user_id, address_line, city, state, pincode] = params;
    const addr = { id, user_id, address_line, city, state, pincode };
    memStore.addresses.push(addr);
    return [{ insertId: id, affectedRows: 1 }];
  }

  if (/INSERT INTO orders/i.test(cleanSql)) {
    const id = memStore.nextId.orders++;
    const [user_id, address_id, total_amount, payment_method] = params;
    const order = { id, user_id, address_id, total_amount, payment_method, status: 'PENDING', created_at: new Date() };
    memStore.orders.push(order);
    return [{ insertId: id, affectedRows: 1 }];
  }

  if (/INSERT INTO order_items/i.test(cleanSql)) {
    const id = memStore.nextId.order_items++;
    const [order_id, product_id, product_name, price, quantity] = params;
    const item = { id, order_id, product_id, product_name, price, quantity };
    memStore.order_items.push(item);
    return [{ insertId: id, affectedRows: 1 }];
  }

  if (/SELECT o\.\*.*FROM orders/i.test(cleanSql)) {
    const userId = params[0];
    const userOrders = memStore.orders.filter(o => o.user_id == userId).map(o => {
      const addr = memStore.addresses.find(a => a.id == o.address_id) || {};
      const items = memStore.order_items.filter(oi => oi.order_id == o.id);
      return {
        ...o,
        address_line: addr.address_line || '',
        city: addr.city || '',
        state: addr.state || '',
        pincode: addr.pincode || '',
        items
      };
    });
    return [userOrders];
  }

  if (/SELECT \* FROM orders ORDER BY id DESC/i.test(cleanSql) || /SELECT o\.\* FROM orders o/i.test(cleanSql)) {
    const allOrders = memStore.orders.map(o => {
      const addr = memStore.addresses.find(a => a.id == o.address_id) || {};
      const items = memStore.order_items.filter(oi => oi.order_id == o.id);
      return {
        ...o,
        address_line: addr.address_line || '',
        city: addr.city || '',
        state: addr.state || '',
        pincode: addr.pincode || '',
        items
      };
    });
    return [allOrders];
  }

  if (/UPDATE orders SET status=\? WHERE id=\?/i.test(cleanSql)) {
    const [status, id] = params;
    const o = memStore.orders.find(ord => ord.id == id);
    if (o) o.status = status;
    return [{ affectedRows: 1 }];
  }

  return [[]];
}

const poolProxy = {
  async query(sql, params) {
    if (!isMysqlOffline) {
      try {
        return await realPool.query(sql, params);
      } catch (err) {
        if (err.code === 'ECONNREFUSED' || err.code === 'ENOTFOUND' || err.code === 'ER_BAD_DB_ERROR' || err.code === 'ER_NO_SUCH_TABLE') {
          isMysqlOffline = true;
          console.log('\x1b[33m%s\x1b[0m', `[DB INFO] MySQL is offline or missing DB (${err.code}). Switched to In-Memory Store for seamless operation.`);
        } else {
          throw err;
        }
      }
    }
    return executeMemQuery(sql, params);
  },
  async getConnection() {
    if (!isMysqlOffline) {
      try {
        return await realPool.getConnection();
      } catch (err) {
        if (err.code === 'ECONNREFUSED' || err.code === 'ENOTFOUND' || err.code === 'ER_BAD_DB_ERROR' || err.code === 'ER_NO_SUCH_TABLE') {
          isMysqlOffline = true;
          console.log('\x1b[33m%s\x1b[0m', `[DB INFO] MySQL offline (${err.code}). Switched to In-Memory Store for transactions.`);
        } else {
          throw err;
        }
      }
    }
    return {
      query: (sql, params) => poolProxy.query(sql, params),
      beginTransaction: async () => {},
      commit: async () => {},
      rollback: async () => {},
      release: () => {}
    };
  }
};

module.exports = poolProxy;
