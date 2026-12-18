const pool = require('../config/db');
const { getOrCreateCart } = require('./cartController');
const { isDeliveryAvailable } = require('../utils/delivery');

const VALID_STATUSES = ['PENDING', 'ACCEPTED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED'];

async function attachOrderItems(rows) {
  if (!rows.length) return rows;
  const orderIds = rows.map((r) => r.id);
  const [items] = await pool.query(
    'SELECT * FROM order_items WHERE order_id IN (?)',
    [orderIds]
  );
  const map = {};
  items.forEach((item) => {
    if (!map[item.order_id]) map[item.order_id] = [];
    map[item.order_id].push(item);
  });
  rows.forEach((row) => {
    row.items = map[row.id] || [];
  });
  return rows;
}

async function createOrder(req, res) {
  const connection = await pool.getConnection();
  try {
    const { address_line, city, state, pincode, payment_method, transaction_ref } = req.body;
    if (!address_line || !city || !state || !pincode) return res.status(400).json({ message: 'Complete address is required' });
    if (!isDeliveryAvailable(pincode, city)) {
      return res.status(400).json({
        message: 'Service is not available. Delivery is only available in Botad (PIN: 364710).'
      });
    }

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
        [orderResult.insertId, item.product_id || null, item.name, item.price, item.quantity]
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
    await attachOrderItems(rows);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function allOrders(req, res) {
  try {
    const [rows] = await pool.query(`
      SELECT o.*, u.name AS customer_name, u.phone, u.email,
             du.name AS assigned_delivery_name,
             a.address_line, a.city, a.state, a.pincode
      FROM orders o
      JOIN users u ON u.id=o.user_id
      JOIN addresses a ON a.id=o.address_id
      LEFT JOIN users du ON du.id=o.assigned_delivery_id
      ORDER BY o.created_at DESC
    `);

    await attachOrderItems(rows);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function sellerOrders(req, res) {
  try {
    const isAdmin = req.user.role === 'admin';
    const sql = isAdmin
      ? `
        SELECT o.*, u.name AS customer_name, u.phone, u.email,
               du.name AS assigned_delivery_name,
               a.address_line, a.city, a.state, a.pincode
        FROM orders o
        JOIN users u ON u.id=o.user_id
        JOIN addresses a ON a.id=o.address_id
        LEFT JOIN users du ON du.id=o.assigned_delivery_id
        ORDER BY o.created_at DESC
      `
      : `
        SELECT o.*, u.name AS customer_name, u.phone, u.email,
               du.name AS assigned_delivery_name,
               a.address_line, a.city, a.state, a.pincode
        FROM orders o
        JOIN users u ON u.id=o.user_id
        JOIN addresses a ON a.id=o.address_id
        LEFT JOIN users du ON du.id=o.assigned_delivery_id
        WHERE o.seller_id IS NULL OR o.seller_id=?
        ORDER BY o.created_at DESC
      `;

    const [rows] = isAdmin ? await pool.query(sql) : await pool.query(sql, [req.user.id]);
    await attachOrderItems(rows);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function deliveryOrders(req, res) {
  try {
    const isAdmin = req.user.role === 'admin';
    const sql = isAdmin
      ? `
        SELECT o.*, u.name AS customer_name, u.phone, u.email,
               du.name AS assigned_delivery_name,
               a.address_line, a.city, a.state, a.pincode
        FROM orders o
        JOIN users u ON u.id=o.user_id
        JOIN addresses a ON a.id=o.address_id
        LEFT JOIN users du ON du.id=o.assigned_delivery_id
        WHERE o.status IN ('PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED')
        ORDER BY o.created_at DESC
      `
      : `
        SELECT o.*, u.name AS customer_name, u.phone, u.email,
               du.name AS assigned_delivery_name,
               a.address_line, a.city, a.state, a.pincode
        FROM orders o
        JOIN users u ON u.id=o.user_id
        JOIN addresses a ON a.id=o.address_id
        LEFT JOIN users du ON du.id=o.assigned_delivery_id
        WHERE o.assigned_delivery_id=?
           OR (o.assigned_delivery_id IS NULL AND o.status IN ('PREPARING', 'OUT_FOR_DELIVERY'))
           OR (o.status='DELIVERED' AND (o.assigned_delivery_id=? OR o.delivered_by=?))
        ORDER BY o.created_at DESC
      `;

    const [rows] = isAdmin
      ? await pool.query(sql)
      : await pool.query(sql, [req.user.id, req.user.id, req.user.name]);
    await attachOrderItems(rows);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function listDeliveryPartners(req, res) {
  try {
    const [rows] = await pool.query(
      "SELECT id, name, email, phone FROM users WHERE role='delivery' ORDER BY name"
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function assignDeliveryPartner(req, res) {
  try {
    const { delivery_user_id } = req.body;
    const [orderRows] = await pool.query('SELECT * FROM orders WHERE id=?', [req.params.id]);
    if (!orderRows.length) {
      return res.status(404).json({ message: 'Order not found' });
    }

    if (!delivery_user_id) {
      await pool.query('UPDATE orders SET assigned_delivery_id=NULL, delivered_by=NULL WHERE id=?', [req.params.id]);
      return res.json({ message: `Order #${req.params.id} unassigned` });
    }

    const [userRows] = await pool.query("SELECT id, name, role FROM users WHERE id=? AND role='delivery'", [delivery_user_id]);
    if (!userRows.length) {
      return res.status(404).json({ message: 'Delivery partner not found' });
    }

    const rider = userRows[0];
    await pool.query(
      'UPDATE orders SET assigned_delivery_id=?, delivered_by=? WHERE id=?',
      [rider.id, rider.name, req.params.id]
    );
    return res.json({
      message: `Order #${req.params.id} assigned to ${rider.name}`,
      assigned_delivery_id: rider.id,
      assigned_delivery_name: rider.name
    });
  } catch (err) {
    return res.status(500).json({ message: err.message });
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
    const [existingRows] = await pool.query('SELECT * FROM orders WHERE id=?', [req.params.id]);
    if (!existingRows.length) {
      return res.status(404).json({ message: 'Order not found' });
    }
    const existingOrder = existingRows[0];
    const role = req.user.role;
    const { status, payment_method, payment_status, transaction_ref, assigned_delivery_id } = req.body;

    if (status && !VALID_STATUSES.includes(status)) {
      return res.status(400).json({ message: 'Invalid order status' });
    }

    // Customers may only cancel their own PENDING order
    if (role === 'customer') {
      if (existingOrder.user_id !== req.user.id || status !== 'CANCELLED' || existingOrder.status !== 'PENDING') {
        return res.status(403).json({ message: 'Staff or Admin access required to update order status' });
      }
      await pool.query('UPDATE orders SET status=? WHERE id=?', ['CANCELLED', req.params.id]);
      return res.json({ message: `Order #${req.params.id} cancelled` });
    }

    // Delivery staff can only manage orders assigned to them or unclaimed orders ready for pickup/delivery
    if (role === 'delivery') {
      if (existingOrder.assigned_delivery_id && existingOrder.assigned_delivery_id !== req.user.id) {
        return res.status(403).json({ message: 'This order is assigned to another delivery partner' });
      }
      if (status && !['OUT_FOR_DELIVERY', 'DELIVERED'].includes(status)) {
        return res.status(403).json({ message: 'Delivery staff can only set status to OUT_FOR_DELIVERY or DELIVERED' });
      }
    }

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
    if (role === 'delivery') {
      updates.push('assigned_delivery_id=?');
      params.push(req.user.id);
      updates.push('delivered_by=?');
      params.push(req.user.name);
    } else if (role === 'seller' && !existingOrder.seller_id) {
      updates.push('seller_id=?');
      params.push(req.user.id);
    }

    if ((role === 'admin' || role === 'seller') && assigned_delivery_id !== undefined) {
      updates.push('assigned_delivery_id=?');
      params.push(assigned_delivery_id || null);
    }
    if ((role === 'admin' || role === 'seller') && req.body.delivered_by !== undefined) {
      updates.push('delivered_by=?');
      params.push(req.body.delivered_by || null);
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

module.exports = {
  createOrder,
  myOrders,
  allOrders,
  sellerOrders,
  deliveryOrders,
  listDeliveryPartners,
  assignDeliveryPartner,
  updateStatus,
  deleteOrder,
  clearAllOrders
};
