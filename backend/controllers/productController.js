const pool = require('../config/db');

async function listProducts(req, res) {
  try {
    const wantsAll = req.query.all === 'true' || req.query.seller === 'true';
    const isStaff = req.user && (req.user.role === 'admin' || req.user.role === 'seller');
    const whereClause = wantsAll && isStaff ? '' : 'WHERE p.is_available=1';

    const [rows] = await pool.query(`
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON c.id=p.category_id
      ${whereClause}
      ORDER BY p.id DESC
    `);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function listSellerProducts(req, res) {
  try {
    if (req.user.role === 'admin') {
      const [rows] = await pool.query(`
        SELECT p.*, c.name AS category_name
        FROM products p
        LEFT JOIN categories c ON c.id=p.category_id
        ORDER BY p.id DESC
      `);
      return res.json(rows);
    }

    const [rows] = await pool.query(
      `
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON c.id=p.category_id
      WHERE p.seller_id IS NULL OR p.seller_id=?
      ORDER BY p.id DESC
    `,
      [req.user.id]
    );
    return res.json(rows);
  } catch (err) {
    return res.status(500).json({ message: err.message });
  }
}

async function listCategories(req, res) {
  try {
    const [rows] = await pool.query('SELECT * FROM categories ORDER BY name');
    res.json(rows);
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function createProduct(req, res) {
  try {
    const { name, description, price, category_id, image_url, stock, is_available, seller_id } = req.body;
    if (!name || !String(name).trim() || price === undefined || Number(price) < 0) {
      return res.status(400).json({ message: 'Valid product name and price are required' });
    }

    const parsedStock = stock !== undefined && stock !== '' ? Math.max(0, parseInt(stock, 10) || 0) : 50;
    const available = is_available !== undefined ? Boolean(is_available) : parsedStock > 0;
    const ownerId = req.user.role === 'seller' ? req.user.id : (seller_id || null);

    const [result] = await pool.query(
      'INSERT INTO products (name,description,price,category_id,image_url,stock,is_available,seller_id) VALUES (?,?,?,?,?,?,?,?)',
      [
        String(name).trim(),
        description || '',
        Number(price),
        category_id || null,
        image_url || '',
        parsedStock,
        available ? 1 : 0,
        ownerId
      ]
    );

    const [createdRows] = await pool.query(
      'SELECT p.*, c.name AS category_name FROM products p LEFT JOIN categories c ON c.id=p.category_id WHERE p.id=?',
      [result.insertId]
    );

    res.status(201).json({
      id: result.insertId,
      product: createdRows[0] || { id: result.insertId, name, price: Number(price), stock: parsedStock, is_available: available ? 1 : 0 },
      message: 'Product created'
    });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function findPermittedProduct(req, res) {
  const [rows] = await pool.query('SELECT * FROM products WHERE id=?', [req.params.id]);
  if (!rows.length) {
    res.status(404).json({ message: 'Product not found' });
    return null;
  }
  const existing = rows[0];
  if (req.user.role === 'seller' && existing.seller_id && existing.seller_id !== req.user.id) {
    res.status(403).json({ message: 'You do not have permission to modify another seller’s product' });
    return null;
  }
  return existing;
}

async function updateProduct(req, res) {
  try {
    const existing = await findPermittedProduct(req, res);
    if (!existing) return;

    const { name, description, price, category_id, image_url, is_available, stock } = req.body;
    const nextName = name !== undefined ? String(name).trim() : existing.name;
    const nextDesc = description !== undefined ? description : (existing.description || '');
    const nextPrice = price !== undefined ? Number(price) : Number(existing.price);
    const nextCategory = category_id !== undefined ? (category_id || null) : existing.category_id;
    const nextImage = image_url !== undefined ? image_url : (existing.image_url || '');
    const nextStock = stock !== undefined && stock !== '' ? Math.max(0, parseInt(stock, 10) || 0) : (existing.stock ?? 50);
    const nextAvailable = is_available !== undefined ? (is_available ? 1 : 0) : (existing.is_available ? 1 : 0);

    await pool.query(
      'UPDATE products SET name=?,description=?,price=?,category_id=?,image_url=?,stock=?,is_available=? WHERE id=?',
      [nextName, nextDesc, nextPrice, nextCategory, nextImage, nextStock, nextAvailable, req.params.id]
    );
    res.json({ message: 'Product updated' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function updateProductStock(req, res) {
  try {
    const existing = await findPermittedProduct(req, res);
    if (!existing) return;

    const { stock, is_available } = req.body;
    const nextStock = stock !== undefined && stock !== '' ? Math.max(0, parseInt(stock, 10) || 0) : (existing.stock ?? 50);
    const nextAvailable = is_available !== undefined
      ? (is_available ? 1 : 0)
      : (stock !== undefined ? (nextStock > 0 ? 1 : 0) : (existing.is_available ? 1 : 0));

    await pool.query(
      'UPDATE products SET stock=?,is_available=? WHERE id=?',
      [nextStock, nextAvailable, req.params.id]
    );
    res.json({ message: 'Product stock updated', stock: nextStock, is_available: nextAvailable });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function deleteProduct(req, res) {
  try {
    const existing = await findPermittedProduct(req, res);
    if (!existing) return;

    await pool.query('DELETE FROM products WHERE id=?', [req.params.id]);
    res.json({ message: 'Product deleted' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

module.exports = {
  listProducts,
  listSellerProducts,
  listCategories,
  createProduct,
  updateProduct,
  updateProductStock,
  deleteProduct
};
