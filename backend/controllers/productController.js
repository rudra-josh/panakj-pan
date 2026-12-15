const pool = require('../config/db');

async function listProducts(req, res) {
  try {
    const showAll = req.query.all === 'true' || req.query.seller === 'true';
    const whereClause = showAll ? '' : 'WHERE p.is_available=1';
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
    const { name, description, price, category_id, image_url } = req.body;
    if (!name || price === undefined) return res.status(400).json({ message: 'Name and price are required' });

    const [result] = await pool.query(
      'INSERT INTO products (name,description,price,category_id,image_url) VALUES (?,?,?,?,?)',
      [name, description || '', price, category_id || null, image_url || '']
    );
    res.status(201).json({ id: result.insertId, message: 'Product created' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function updateProduct(req, res) {
  try {
    const { name, description, price, category_id, image_url, is_available } = req.body;
    await pool.query(
      'UPDATE products SET name=?,description=?,price=?,category_id=?,image_url=?,is_available=? WHERE id=?',
      [name, description || '', price, category_id || null, image_url || '', is_available ?? true, req.params.id]
    );
    res.json({ message: 'Product updated' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

async function deleteProduct(req, res) {
  try {
    await pool.query('DELETE FROM products WHERE id=?', [req.params.id]);
    res.json({ message: 'Product deleted' });
  } catch (err) {
    res.status(500).json({ message: err.message });
  }
}

module.exports = { listProducts, listCategories, createProduct, updateProduct, deleteProduct };
