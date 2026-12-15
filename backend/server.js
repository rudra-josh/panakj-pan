require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();

app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'Accept'],
}));
app.use(express.json());

app.get('/', (req, res) => res.json({ message: 'Paan Parlour API is running' }));
app.get('/api/health', (req, res) => res.json({ status: 'ok', message: 'Paan Parlour API is healthy' }));

app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/products', require('./routes/productRoutes'));
app.use('/api/cart', require('./routes/cartRoutes'));
app.use('/api/orders', require('./routes/orderRoutes'));
app.use('/api/firebase', require('./routes/firebaseRoutes'));

const { syncAllDataToFirebase } = require('./utils/syncToFirebase');

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Paan Parlour API running on http://localhost:${PORT}`);
  
  // Trigger initial Firebase data sync 2 seconds after server start
  setTimeout(() => {
    syncAllDataToFirebase().catch(err => {
      console.error('Initial Firebase sync failed:', err.message);
    });
  }, 2000);
});

