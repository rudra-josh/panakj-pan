const pool = require('../config/db');

async function getOrCreateCart(userId) {
  const [rows] = await pool.query('SELECT * FROM carts WHERE user_id=?', [userId]);
  if (rows.length) return rows[0].id;
  const [result] = await pool.query('INSERT INTO carts (user_id) VALUES (?)', [userId]);
  return result.insertId;
}

async function getCart(req, res) {
  try {
    const cartId = await getOrCreateCart(req.user.id);
    const [items] = await pool.query(`
      SELECT ci.id, ci.product_id, ci.quantity, p.name, p.price, p.image_url
      FROM cart_items ci JOIN products p ON p.id=ci.product_id
      WHERE ci.cart_id=?
    `, [cartId]);
    res.json(items);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function addToCart(req, res) {
  try {
    const { product_id, quantity = 1 } = req.body;
    const cartId = await getOrCreateCart(req.user.id);
    await pool.query(`
      INSERT INTO cart_items (cart_id,product_id,quantity) VALUES (?,?,?)
      ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity)
    `, [cartId, product_id, quantity]);
    await pool.query('DELETE FROM cart_items WHERE cart_id=? AND quantity<=0', [cartId]);
    res.json({ message: 'Added to cart' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function removeFromCart(req, res) {
  try {
    const { productId } = req.params;
    const cartId = await getOrCreateCart(req.user.id);
    await pool.query('DELETE FROM cart_items WHERE cart_id=? AND product_id=?', [cartId, productId]);
    res.json({ message: 'Item removed from cart' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function clearCart(req, res) {
  try {
    const cartId = await getOrCreateCart(req.user.id);
    await pool.query('DELETE FROM cart_items WHERE cart_id=?', [cartId]);
    res.json({ message: 'Cart cleared' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

module.exports = { getCart, addToCart, removeFromCart, clearCart, getOrCreateCart };



