const pool = require('../config/db');
const { getOrCreateCart } = require('./cartController');
const { isDeliveryAvailable } = require('../utils/delivery');

async function createOrder(req, res) {
  const connection = await pool.getConnection();
  try {
    const { address_line, city, state, pincode, payment_method, transaction_ref } = req.body;
    if (!address_line || !city || !state || !pincode) return res.status(400).json({ message: 'Complete address is required' });
    if (!isDeliveryAvailable(pincode)) return res.status(400).json({ message: 'Sorry, delivery is not available in this PIN code' });

    const cartId = await getOrCreateCart(req.user.id);
    let [items] = await connection.query(`
      SELECT ci.product_id, ci.quantity, p.name, p.price
      FROM cart_items ci JOIN products p ON p.id=ci.product_id
      WHERE ci.cart_id=?
    `, [cartId]);

    if (!items.length && Array.isArray(req.body.items) && req.body.items.length > 0) {
      items = req.body.items.map((i) => ({
        product_id: i.product_id || i.id,
        quantity: i.quantity || 1,
        name: i.name || 'Paan Item',
        price: Number(i.price) || 0
      }));
    }

    if (!items.length) return res.status(400).json({ message: 'Cart is empty' });

    const total = items.reduce((sum, item) => sum + Number(item.price) * item.quantity, 0);
    const payMethod = payment_method === 'ONLINE_UPI' ? 'ONLINE_UPI' : 'COD';
    const payStatus = payMethod === 'ONLINE_UPI' ? 'PAID' : 'PENDING';
    const txRef = transaction_ref || null;

    await connection.beginTransaction();

    const [addressResult] = await connection.query(
      'INSERT INTO addresses (user_id,address_line,city,state,pincode) VALUES (?,?,?,?,?)',
      [req.user.id, address_line, city, state, pincode]
    );

    const [orderResult] = await connection.query(
      'INSERT INTO orders (user_id,address_id,total_amount,payment_method,payment_status,transaction_ref) VALUES (?,?,?,?,?,?)',
      [req.user.id, addressResult.insertId, total, payMethod, payStatus, txRef]
    );

    for (const item of items) {
      await connection.query(
        'INSERT INTO order_items (order_id,product_id,product_name,price,quantity) VALUES (?,?,?,?,?)',
        [orderResult.insertId, item.product_id, item.name, item.price, item.quantity]
      );
    }

    await connection.query('DELETE FROM cart_items WHERE cart_id=?', [cartId]);
    await connection.commit();

    res.status(201).json({ orderId: orderResult.insertId, total, payment_method: payMethod, payment_status: payStatus, transaction_ref: txRef });
  } catch (err) {
    await connection.rollback();
    res.status(500).json({ message: err.message });
  } finally {
    connection.release();
  }
}

async function myOrders(req, res) {
  try {
    const [rows] = await pool.query(`
      SELECT o.*, a.address_line, a.city, a.state, a.pincode
      FROM orders o JOIN addresses a ON a.id=o.address_id
      WHERE o.user_id=? ORDER BY o.created_at DESC
    `, [req.user.id]);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function allOrders(req, res) {
  try {
    const [rows] = await pool.query(`
      SELECT o.*, u.name AS customer_name, u.phone, u.email,
             a.address_line, a.city, a.state, a.pincode
      FROM orders o
      JOIN users u ON u.id=o.user_id
      JOIN addresses a ON a.id=o.address_id
      ORDER BY o.created_at DESC
    `);

    if (rows.length > 0) {
      const orderIds = rows.map(r => r.id);
      const [items] = await pool.query(
        'SELECT * FROM order_items WHERE order_id IN (?)',
        [orderIds]
      );
      const map = {};
      items.forEach(i => {
        if (!map[i.order_id]) map[i.order_id] = [];
        map[i.order_id].push(i);
      });
      rows.forEach(r => {
        r.items = map[r.id] || [];
      });
    }

    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function deleteOrder(req, res) {
  try {
    const orderId = req.params.id;
    await pool.query('DELETE FROM order_items WHERE order_id=?', [orderId]);
    await pool.query('DELETE FROM orders WHERE id=?', [orderId]);
    res.json({ message: `Order #${orderId} deleted successfully` });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function clearAllOrders(req, res) {
  try {
    await pool.query('DELETE FROM order_items');
    await pool.query('DELETE FROM orders');
    res.json({ message: 'All orders deleted from database' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function updateStatus(req, res) {
  try {
    const { status, payment_method, payment_status, transaction_ref } = req.body;
    const updates = [];
    const params = [];

    if (status) {
      updates.push('status=?');
      params.push(status);
    }
    if (payment_method) {
      updates.push('payment_method=?');
      params.push(payment_method);
    }
    if (payment_status) {
      updates.push('payment_status=?');
      params.push(payment_status);
    }
    if (transaction_ref) {
      updates.push('transaction_ref=?');
      params.push(transaction_ref);
    }
    if (req.body.delivered_by !== undefined) {
      updates.push('delivered_by=?');
      params.push(req.body.delivered_by);
    }

    if (!updates.length) {
      return res.status(400).json({ message: 'No fields provided to update' });
    }

    params.push(req.params.id);
    await pool.query(`UPDATE orders SET ${updates.join(', ')} WHERE id=?`, params);
    res.json({ message: `Order #${req.params.id} updated successfully` });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

module.exports = { createOrder, myOrders, allOrders, updateStatus, deleteOrder, clearAllOrders };


