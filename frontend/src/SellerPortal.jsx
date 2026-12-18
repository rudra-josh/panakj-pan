import React, { useState, useEffect, useRef } from 'react';
import api from './services/api';
import PortalAuthGuard from './components/PortalAuthGuard';

function SellerDashboard({ user, onLogout }) {
  const [shopOpen, setShopOpen] = useState(
    () => localStorage.getItem('shop_status') !== 'CLOSED'
  );

  function toggleShopOpen() {
    const nextState = !shopOpen;
    setShopOpen(nextState);
    const newStatus = nextState ? 'OPEN' : 'CLOSED';
    localStorage.setItem('shop_status', newStatus);
    localStorage.setItem('shop_status_ping', Date.now().toString());
    try {
      window.dispatchEvent(new StorageEvent('storage', { key: 'shop_status', newValue: newStatus }));
    } catch (_) {}
    window.dispatchEvent(new CustomEvent('shop_status_change', { detail: newStatus }));
    setMessage(nextState ? '🟢 Shop is now OPEN and accepting customer orders!' : '🔴 Shop is now CLOSED (Offline).');
  }

  const [activeTab, setActiveTab] = useState('kds');
  const [orders, setOrders] = useState([]);
  const [products, setProducts] = useState([]);
  const [categories, setCategories] = useState([]);
  const [deliveryPartners, setDeliveryPartners] = useState([]);
  const [selectedRiders, setSelectedRiders] = useState({});
  const [stockDrafts, setStockDrafts] = useState({});
  const [loading, setLoading] = useState(true);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [selectedPackageSlip, setSelectedPackageSlip] = useState(null);
  const [orderFilter, setOrderFilter] = useState('ALL');

  const [showAddForm, setShowAddForm] = useState(false);
  const [newProduct, setNewProduct] = useState({
    name: '',
    description: '',
    price: '',
    stock: '50',
    category_id: '',
    image: '',
    images: []
  });

  const [showCameraModal, setShowCameraModal] = useState(false);
  const videoRef = useRef(null);
  const canvasRef = useRef(null);
  const [mediaStream, setMediaStream] = useState(null);

  function handleImageUpload(e) {
    const files = e.target.files ? Array.from(e.target.files) : [];
    if (!files.length) return;
    let loadedCount = 0;
    const newImages = [];
    files.forEach((file) => {
      const reader = new FileReader();
      reader.onload = () => {
        newImages.push(reader.result);
        loadedCount += 1;
        if (loadedCount === files.length) {
          setNewProduct((prev) => {
            const combined = [...(prev.images || []), ...newImages];
            return {
              ...prev,
              images: combined,
              image: prev.image || combined[0] || ''
            };
          });
          setMessage(`📸 ${files.length} photo(s) attached.`);
          setTimeout(() => setMessage(''), 3000);
        }
      };
      reader.readAsDataURL(file);
    });
  }

  function removeProductImage(index) {
    setNewProduct((prev) => {
      const updated = prev.images.filter((_, i) => i !== index);
      return {
        ...prev,
        images: updated,
        image: updated.length ? updated[0] : ''
      };
    });
  }

  async function startWebcamStream() {
    setShowCameraModal(true);
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: 'environment', width: { ideal: 640 }, height: { ideal: 480 } }
      });
      setMediaStream(stream);
      if (videoRef.current) {
        videoRef.current.srcObject = stream;
      }
    } catch (_) {
      alert('Camera permission denied or unavailable.');
      setShowCameraModal(false);
    }
  }

  function stopWebcamStream() {
    if (mediaStream) {
      mediaStream.getTracks().forEach((track) => track.stop());
      setMediaStream(null);
    }
    setShowCameraModal(false);
  }

  function captureWebcamPhoto() {
    if (!videoRef.current || !canvasRef.current) return;
    const video = videoRef.current;
    const canvas = canvasRef.current;
    canvas.width = video.videoWidth || 640;
    canvas.height = video.videoHeight || 480;
    canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height);
    const photoDataUrl = canvas.toDataURL('image/jpeg', 0.85);
    setNewProduct((prev) => {
      const combined = [...(prev.images || []), photoDataUrl];
      return {
        ...prev,
        images: combined,
        image: prev.image || combined[0] || photoDataUrl
      };
    });
    stopWebcamStream();
  }

  async function load() {
    try {
      const [ordersRes, productsRes, catsRes, ridersRes] = await Promise.all([
        api.get('/orders/seller'),
        api.get('/products/seller'),
        api.get('/products/categories'),
        api.get('/orders/delivery-partners')
      ]);
      setOrders(Array.isArray(ordersRes.data) ? ordersRes.data : []);
      const prods = Array.isArray(productsRes.data) ? productsRes.data : [];
      setProducts(prods);
      setCategories(Array.isArray(catsRes.data) ? catsRes.data : []);
      setDeliveryPartners(Array.isArray(ridersRes.data) ? ridersRes.data : []);
      setStockDrafts((prev) => {
        const next = { ...prev };
        prods.forEach((p) => {
          if (next[p.id] === undefined) next[p.id] = String(p.stock ?? 50);
        });
        return next;
      });
      setError('');
    } catch (err) {
      setError(err.response?.data?.message || err.userMessage || 'Failed to load seller portal data.');
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    load();
    const interval = setInterval(load, 5000);
    return () => clearInterval(interval);
  }, []);

  async function updateOrderStatus(orderId, targetStatus) {
    setError('');
    try {
      const riderId = selectedRiders[orderId];
      const payload = { status: targetStatus };
      if (targetStatus === 'OUT_FOR_DELIVERY' && riderId) {
        payload.assigned_delivery_id = Number(riderId);
        const riderObj = deliveryPartners.find((r) => String(r.id) === String(riderId));
        if (riderObj) payload.delivered_by = riderObj.name;
      }
      await api.patch(`/orders/${orderId}/status`, payload);
      setMessage(`Order #${orderId} updated to ${targetStatus}.`);
      await load();
      setTimeout(() => setMessage(''), 3500);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not update order status.');
    }
  }

  async function assignRider(orderId, deliveryUserId) {
    setError('');
    try {
      await api.patch(`/orders/${orderId}/assign`, {
        delivery_user_id: deliveryUserId ? Number(deliveryUserId) : null
      });
      setMessage(`Delivery assignment updated for Order #${orderId}.`);
      await load();
      setTimeout(() => setMessage(''), 3500);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not assign delivery partner.');
    }
  }

  async function cancelOrderBySeller(id) {
    if (!window.confirm(`Are you sure you want to cancel Order #${id}?`)) return;
    await updateOrderStatus(id, 'CANCELLED');
  }

  async function addSellerProduct(e) {
    e.preventDefault();
    setError('');
    const allImages = (newProduct.images && newProduct.images.length)
      ? newProduct.images
      : (newProduct.image ? [newProduct.image] : []);

    if (!newProduct.name.trim() || newProduct.price === '') {
      setError('Product Name and Price are required.');
      return;
    }

    try {
      await api.post('/products', {
        name: newProduct.name.trim(),
        description: newProduct.description.trim() || 'Authentic fresh Paan item.',
        price: Number(newProduct.price),
        stock: Number(newProduct.stock || 50),
        category_id: newProduct.category_id ? Number(newProduct.category_id) : null,
        image_url: allImages[0] || '/images/meetha_paan.png'
      });
      setMessage(`Published "${newProduct.name.trim()}" to shop catalog.`);
      setNewProduct({
        name: '',
        description: '',
        price: '',
        stock: '50',
        category_id: '',
        image: '',
        images: []
      });
      setShowAddForm(false);
      await load();
      setTimeout(() => setMessage(''), 4000);
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to publish product.');
    }
  }

  async function toggleStockAvailability(product) {
    setError('');
    const nextAvailable = !(product.is_available === 1 || product.is_available === true);
    try {
      await api.patch(`/products/${product.id}/stock`, {
        is_available: nextAvailable,
        stock: Number(stockDrafts[product.id] ?? product.stock ?? 50)
      });
      setMessage(`Updated availability for "${product.name}".`);
      await load();
      setTimeout(() => setMessage(''), 3000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not update product availability.');
    }
  }

  async function saveProductStock(product) {
    setError('');
    const nextStock = Math.max(0, parseInt(stockDrafts[product.id] ?? product.stock ?? 0, 10) || 0);
    try {
      await api.patch(`/products/${product.id}/stock`, {
        stock: nextStock,
        is_available: nextStock > 0
      });
      setMessage(`Saved stock (${nextStock}) for "${product.name}".`);
      await load();
      setTimeout(() => setMessage(''), 3000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not update product stock.');
    }
  }

  async function deleteSellerProduct(product) {
    if (!window.confirm(`Delete "${product.name}"?`)) return;
    setError('');
    try {
      await api.delete(`/products/${product.id}`);
      setMessage(`Deleted "${product.name}".`);
      await load();
      setTimeout(() => setMessage(''), 3000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not delete product.');
    }
  }

  const activeKdsOrders = orders.filter((o) => o.status !== 'DELIVERED' && o.status !== 'CANCELLED');
  const deliveredOrdersList = orders.filter((o) => o.status === 'DELIVERED');
  const totalRevenue = deliveredOrdersList.reduce((s, o) => s + Number(o.total_amount || 0), 0);
  const inStockCount = products.filter((p) => (p.is_available === 1 || p.is_available === true) && (p.stock === undefined || Number(p.stock) > 0)).length;

  return (
    <div>
      {/* Seller Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '24px', flexWrap: 'wrap', gap: '16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
          <img
            src="/images/app_logo.png"
            alt="Pankaj Pan Logo"
            style={{ height: '54px', width: 'auto', borderRadius: '10px', border: '1px solid rgba(229,193,88,0.5)', boxShadow: '0 4px 15px rgba(0,0,0,0.4)' }}
          />
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px', marginBottom: '4px', flexWrap: 'wrap' }}>
              <h1 style={{ fontSize: '28px', color: 'var(--royal-gold)', fontFamily: 'var(--font-heading)' }}>PANKAJ PAN Seller Terminal</h1>
              <button
                className={`seller-status-pill ${shopOpen ? 'open' : 'closed'}`}
                style={{ cursor: 'pointer' }}
                onClick={toggleShopOpen}
              >
                <span className="pulse-dot" style={{ backgroundColor: shopOpen ? '#4caf50' : '#d93838' }}></span>
                {shopOpen ? '🟢 STORE ONLINE (Click to Pause)' : '🔴 STORE PAUSED (Click to Open)'}
              </button>
            </div>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
              Signed in as <strong>{user.name}</strong> ({user.email}) | Role: <strong>{user.role}</strong>
            </p>
          </div>
        </div>

        <div style={{ display: 'flex', gap: '12px', alignItems: 'center', flexWrap: 'wrap' }}>
          <span className="live-pulse-badge">
            <span className="pulse-dot"></span> LIVE KDS ACTIVE
          </span>
          <button className="button button-secondary" style={{ padding: '6px 14px', fontSize: '12px' }} onClick={onLogout}>
            Sign Out 🔒
          </button>
        </div>
      </div>

      {message && <div className="notice">{message}</div>}
      {error && <div className="error" style={{ marginBottom: '16px' }}>{error}</div>}

      {/* Seller Quick Stats */}
      <div className="stats-grid">
        <div className="stat-card">
          <div className="stat-number">₹{totalRevenue.toFixed(2)}</div>
          <div className="stat-title">Delivered Sales Revenue</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">{activeKdsOrders.length}</div>
          <div className="stat-title">Active Kitchen Orders</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">{inStockCount} / {products.length}</div>
          <div className="stat-title">Products In Stock</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">{deliveredOrdersList.length}</div>
          <div className="stat-title">Completed Orders</div>
        </div>
      </div>

      {/* Seller Navigation Tabs */}
      <div className="category-pills" style={{ marginBottom: '24px' }}>
        <button className={`category-btn ${activeTab === 'kds' ? 'active' : ''}`} onClick={() => setActiveTab('kds')}>
          🔥 Live Kitchen Display System ({activeKdsOrders.length})
        </button>
        <button className={`category-btn ${activeTab === 'all_orders' ? 'active' : ''}`} onClick={() => setActiveTab('all_orders')}>
          📋 Orders & Package Slips ({orders.length})
        </button>
        <button className={`category-btn ${activeTab === 'inventory' ? 'active' : ''}`} onClick={() => setActiveTab('inventory')}>
          📦 Products & Stock ({products.length})
        </button>
      </div>

      {loading && <div className="card"><p style={{ color: 'var(--text-muted)' }}>Loading seller orders and products...</p></div>}

      {/* TAB 1: Live Kitchen Display System */}
      {!loading && activeTab === 'kds' && (
        <div>
          <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '16px' }}>
            Incoming Real-Time Kitchen Orders
          </h2>

          {!activeKdsOrders.length ? (
            <div className="card" style={{ textAlign: 'center', padding: '50px 20px' }}>
              <div style={{ fontSize: '48px', marginBottom: '12px' }}>🍃</div>
              <h3 style={{ marginBottom: '8px' }}>All Kitchen Tickets Cleared!</h3>
              <p style={{ color: 'var(--text-muted)' }}>Waiting for new customer orders...</p>
            </div>
          ) : (
            <div className="kds-grid">
              {activeKdsOrders.map((o) => {
                const itemsList = Array.isArray(o.items) ? o.items : [];
                return (
                  <div key={o.id} className={`kds-card ${o.status === 'PENDING' ? 'urgent' : ''}`}>
                    <div>
                      <div className="kds-header">
                        <div>
                          <h3 style={{ fontSize: '20px', color: 'var(--royal-gold)' }}>Order #{o.id}</h3>
                          <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                            {o.created_at ? new Date(o.created_at).toLocaleString() : ''}
                          </span>
                        </div>
                        <span className="live-pulse-badge" style={{ fontSize: '11px' }}>{o.status}</span>
                      </div>

                      <div style={{ background: 'rgba(20,107,58,0.06)', padding: '12px', borderRadius: '10px', marginBottom: '14px', border: '1px solid var(--border-color)' }}>
                        <div style={{ fontSize: '15px', color: 'var(--text-main)', marginBottom: '4px' }}>
                          👤 <strong>BUYER:</strong> <span style={{ color: 'var(--primary-emerald)', fontWeight: 'bold' }}>{o.customer_name || 'Customer'}</span>
                        </div>
                        <div style={{ fontSize: '14px', color: 'var(--text-main)', marginBottom: '4px' }}>
                          📞 <strong>PHONE:</strong> {o.phone ? <a href={`tel:${o.phone}`} style={{ color: '#2e7d32', fontWeight: 'bold', textDecoration: 'none' }}>{o.phone}</a> : <span style={{ color: 'var(--text-muted)' }}>Not provided</span>}
                        </div>
                        <div style={{ fontSize: '13px', color: 'var(--text-muted)' }}>
                          📍 <strong>ADDRESS:</strong> {o.address_line}, {o.city}, {o.state} ({o.pincode})
                        </div>
                        <div style={{ fontSize: '13px', color: o.payment_method === 'ONLINE_UPI' ? '#4caf50' : 'var(--royal-gold)', marginTop: '4px', fontWeight: 'bold' }}>
                          💳 {o.payment_method === 'ONLINE_UPI' ? 'ONLINE UPI' : 'Cash on Delivery (COD)'} • ₹{Number(o.total_amount).toFixed(2)} ({o.payment_status})
                        </div>
                        {(o.assigned_delivery_name || o.delivered_by) && (
                          <div style={{ fontSize: '12px', color: '#4caf50', marginTop: '4px' }}>
                            🛵 Assigned Rider: <strong>{o.assigned_delivery_name || o.delivered_by}</strong>
                          </div>
                        )}
                      </div>

                      {itemsList.length > 0 && (
                        <div style={{ background: 'rgba(20,107,58,0.07)', border: '1px solid rgba(20,107,58,0.2)', padding: '12px 14px', borderRadius: '10px', marginBottom: '16px' }}>
                          <div style={{ fontSize: '12px', color: 'var(--text-muted)', marginBottom: '8px', fontWeight: 'bold' }}>
                            ORDERED ITEMS ({itemsList.length}):
                          </div>
                          <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                            {itemsList.map((item, idx) => (
                              <div key={idx} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', background: '#ffffff', border: '1px solid rgba(20,107,58,0.14)', padding: '8px 10px', borderRadius: '8px' }}>
                                <div>
                                  <div style={{ fontSize: '14px', fontWeight: 'bold', color: 'var(--text-main)' }}>{item.product_name || item.name}</div>
                                  <div style={{ fontSize: '12px', color: 'var(--text-muted)' }}>₹{Number(item.price).toFixed(2)} each</div>
                                </div>
                                <strong style={{ fontSize: '14px', color: 'var(--primary-emerald)' }}>x{item.quantity}</strong>
                              </div>
                            ))}
                          </div>
                        </div>
                      )}
                    </div>

                    <div>
                      {deliveryPartners.length > 0 && o.status !== 'CANCELLED' && o.status !== 'DELIVERED' && (
                        <div style={{ marginBottom: '10px' }}>
                          <label style={{ fontSize: '11px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>
                            Assign Delivery Partner:
                          </label>
                          <select
                            className="input-field"
                            style={{ marginBottom: 0, padding: '8px', background: 'var(--primary-emerald)', color: '#fff' }}
                            value={selectedRiders[o.id] ?? (o.assigned_delivery_id || '')}
                            onChange={(e) => {
                              const val = e.target.value;
                              setSelectedRiders((prev) => ({ ...prev, [o.id]: val }));
                              assignRider(o.id, val);
                            }}
                          >
                            <option value="">-- Open Queue (Unassigned) --</option>
                            {deliveryPartners.map((rider) => (
                              <option key={rider.id} value={rider.id}>
                                {rider.name} ({rider.phone || rider.email})
                              </option>
                            ))}
                          </select>
                        </div>
                      )}

                      <div className="kds-actions">
                        {o.status === 'PENDING' && (
                          <button className="button" onClick={() => updateOrderStatus(o.id, 'ACCEPTED')}>
                            ✓ Accept Order
                          </button>
                        )}
                        {o.status === 'ACCEPTED' && (
                          <button className="button" onClick={() => updateOrderStatus(o.id, 'PREPARING')}>
                            🧑‍🍳 Start Preparing
                          </button>
                        )}
                        {o.status === 'PREPARING' && (
                          <button className="button" onClick={() => updateOrderStatus(o.id, 'OUT_FOR_DELIVERY')}>
                            🛵 Dispatch for Delivery
                          </button>
                        )}
                        {o.status === 'OUT_FOR_DELIVERY' && (
                          <span style={{ fontSize: '12px', color: '#ff9800', fontWeight: 'bold' }}>
                            🛵 Out for Delivery
                          </span>
                        )}
                        {o.status !== 'CANCELLED' && o.status !== 'DELIVERED' && o.status !== 'OUT_FOR_DELIVERY' && (
                          <button
                            className="button button-secondary"
                            style={{ padding: '8px 14px', fontSize: '12px', borderColor: 'var(--accent-red)', color: '#ff8a8a' }}
                            onClick={() => cancelOrderBySeller(o.id)}
                          >
                            🚫 Cancel Order
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      )}

      {/* TAB 2: Orders & Package Slips */}
      {!loading && activeTab === 'all_orders' && (
        <div className="card" style={{ marginBottom: '24px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '16px' }}>
            <div>
              <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '4px' }}>
                Seller Orders & Package Dispatch Slips
              </h2>
              <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
                Filter orders and print dispatch slips from live database records.
              </p>
            </div>
            <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
              {['ALL', 'PENDING', 'ACCEPTED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED', 'CANCELLED'].map((st) => (
                <button
                  key={st}
                  className={`category-btn ${orderFilter === st ? 'active' : ''}`}
                  style={{ padding: '4px 12px', fontSize: '12px' }}
                  onClick={() => setOrderFilter(st)}
                >
                  {st}
                </button>
              ))}
            </div>
          </div>

          {orders.filter((o) => orderFilter === 'ALL' || o.status === orderFilter).length === 0 ? (
            <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--text-muted)' }}>
              No orders found matching "{orderFilter}".
            </div>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
              {orders
                .filter((o) => orderFilter === 'ALL' || o.status === orderFilter)
                .map((o) => (
                  <div key={o.id} style={{ background: 'rgba(0,0,0,0.25)', border: '1px solid var(--border-color)', borderRadius: '12px', padding: '16px' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '12px', marginBottom: '12px' }}>
                      <div>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <h3 style={{ fontSize: '18px', color: 'var(--royal-gold)' }}>Order #{o.id}</h3>
                          <span className="live-pulse-badge" style={{ fontSize: '11px' }}>{o.status}</span>
                        </div>
                        <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                          Placed: {o.created_at ? new Date(o.created_at).toLocaleString() : ''}
                        </span>
                      </div>
                      <button
                        className="button button-outline-gold"
                        style={{ padding: '6px 14px', fontSize: '12px' }}
                        onClick={() => setSelectedPackageSlip(o)}
                      >
                        📦 View & Print Dispatch Slip
                      </button>
                    </div>

                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', marginBottom: '10px', background: 'rgba(20,107,58,0.06)', padding: '12px', borderRadius: '8px', border: '1px solid rgba(20,107,58,0.16)' }} className="seller-grid-2col">
                      <div>
                        <div style={{ fontSize: '11px', color: 'var(--text-muted)' }}>CUSTOMER:</div>
                        <strong style={{ fontSize: '14px', color: 'var(--text-main)' }}>👤 {o.customer_name || 'Customer'}</strong><br />
                        <span style={{ fontSize: '13px', color: 'var(--text-main)' }}>📞 {o.phone || 'Not provided'}</span>
                      </div>
                      <div>
                        <div style={{ fontSize: '11px', color: 'var(--text-muted)' }}>DELIVERY ADDRESS:</div>
                        <span style={{ fontSize: '13px', color: 'var(--text-main)' }}>📍 {o.address_line}, {o.city}, {o.state} ({o.pincode})</span>
                      </div>
                    </div>

                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px' }}>
                      <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                        Rider: <strong>{o.assigned_delivery_name || o.delivered_by || 'Unassigned'}</strong>
                      </span>
                      <strong style={{ fontSize: '16px', color: 'var(--royal-gold)' }}>
                        Total: ₹{Number(o.total_amount).toFixed(2)} ({o.payment_method} - {o.payment_status})
                      </strong>
                    </div>
                  </div>
                ))}
            </div>
          )}
        </div>
      )}

      {/* Package Dispatch Slip Modal */}
      {selectedPackageSlip && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.85)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 1000, padding: '20px' }}>
          <div style={{ background: '#fff', color: '#111', width: '100%', maxWidth: '520px', borderRadius: '16px', padding: '28px', boxShadow: '0 10px 40px rgba(0,0,0,0.5)', fontFamily: 'sans-serif' }}>
            <div style={{ textAlign: 'center', borderBottom: '2px dashed #ccc', paddingBottom: '16px', marginBottom: '16px' }}>
              <div style={{ fontSize: '32px' }}>🍃</div>
              <h2 style={{ margin: 0, color: '#062c1d', fontSize: '24px' }}>PANKAJ PAN CORNAR</h2>
              <div style={{ marginTop: '8px', background: '#062c1d', color: '#e5c158', display: 'inline-block', padding: '4px 12px', borderRadius: '6px', fontSize: '12px', fontWeight: 'bold' }}>
                KITCHEN DISPATCH PACKAGE SLIP
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '14px', fontSize: '13px' }}>
              <div>
                <strong>Order Ticket:</strong> #{selectedPackageSlip.id}<br />
                <strong>Date:</strong> {selectedPackageSlip.created_at ? new Date(selectedPackageSlip.created_at).toLocaleString() : ''}
              </div>
              <div style={{ textAlign: 'right' }}>
                <strong>Status:</strong> {selectedPackageSlip.status}<br />
                <strong>Payment:</strong> {selectedPackageSlip.payment_method} ({selectedPackageSlip.payment_status})
              </div>
            </div>

            <div style={{ background: '#f5f5f5', padding: '12px', borderRadius: '8px', marginBottom: '16px', fontSize: '13px' }}>
              <strong>DELIVER TO:</strong><br />
              👤 Buyer: <strong>{selectedPackageSlip.customer_name || 'Customer'}</strong><br />
              📞 Phone: <strong>{selectedPackageSlip.phone || 'Not provided'}</strong><br />
              📍 Address: {selectedPackageSlip.address_line}, {selectedPackageSlip.city}, {selectedPackageSlip.state} - {selectedPackageSlip.pincode}
            </div>

            <table style={{ width: '100%', borderCollapse: 'collapse', marginBottom: '16px', fontSize: '13px' }}>
              <thead>
                <tr style={{ background: '#eee', textAlign: 'left' }}>
                  <th style={{ padding: '8px' }}>Package Item</th>
                  <th style={{ padding: '8px', textAlign: 'center' }}>Qty</th>
                  <th style={{ padding: '8px', textAlign: 'right' }}>Price</th>
                </tr>
              </thead>
              <tbody>
                {(selectedPackageSlip.items || []).map((item, idx) => (
                  <tr key={idx}>
                    <td style={{ padding: '8px', borderBottom: '1px solid #eee' }}>{item.product_name || item.name}</td>
                    <td style={{ padding: '8px', textAlign: 'center', borderBottom: '1px solid #eee' }}>{item.quantity}</td>
                    <td style={{ padding: '8px', textAlign: 'right', borderBottom: '1px solid #eee' }}>₹{Number(item.price).toFixed(2)}</td>
                  </tr>
                ))}
              </tbody>
            </table>

            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderTop: '2px solid #111', paddingTop: '12px', marginBottom: '20px' }}>
              <span style={{ fontSize: '16px', fontWeight: 'bold' }}>TOTAL AMOUNT:</span>
              <span style={{ fontSize: '22px', fontWeight: 'bold', color: '#d93838' }}>₹{Number(selectedPackageSlip.total_amount).toFixed(2)}</span>
            </div>

            <div style={{ display: 'flex', gap: '12px' }}>
              <button
                style={{ flex: 1, padding: '12px', background: '#062c1d', color: '#fff', border: 'none', borderRadius: '8px', fontWeight: 'bold', cursor: 'pointer' }}
                onClick={() => window.print()}
              >
                🖨️ Print Dispatch Receipt
              </button>
              <button
                style={{ padding: '12px 20px', background: '#eee', color: '#333', border: 'none', borderRadius: '8px', fontWeight: 'bold', cursor: 'pointer' }}
                onClick={() => setSelectedPackageSlip(null)}
              >
                Close ✕
              </button>
            </div>
          </div>
        </div>
      )}

      {/* TAB 3: Products & Stock Manager */}
      {!loading && activeTab === 'inventory' && (
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', flexWrap: 'wrap', gap: '12px' }}>
            <div>
              <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '4px' }}>
                Products & Stock Inventory
              </h2>
              <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
                Manage your permitted products, stock quantities, and store availability.
              </p>
            </div>
            <button className="button" style={{ padding: '8px 18px', fontSize: '13px' }} onClick={() => setShowAddForm(!showAddForm)}>
              {showAddForm ? '✕ Close Add Form' : '➕ Add New Item'}
            </button>
          </div>

          {showAddForm && (
            <form
              onSubmit={addSellerProduct}
              style={{ background: '#F7FAF8', padding: '20px', borderRadius: '14px', marginBottom: '24px', border: '1.5px solid var(--royal-gold)' }}
            >
              <h3 style={{ fontSize: '18px', color: 'var(--royal-gold)', marginBottom: '14px' }}>Add New Product</h3>
              <div className="seller-grid-2col" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '12px', marginBottom: '12px' }}>
                <input
                  className="input-field"
                  style={{ marginBottom: 0 }}
                  placeholder="Item Name *"
                  required
                  value={newProduct.name}
                  onChange={(e) => setNewProduct({ ...newProduct, name: e.target.value })}
                />
                <input
                  type="number"
                  step="0.01"
                  className="input-field"
                  style={{ marginBottom: 0 }}
                  placeholder="Price in ₹ *"
                  required
                  value={newProduct.price}
                  onChange={(e) => setNewProduct({ ...newProduct, price: e.target.value })}
                />
                <input
                  type="number"
                  min="0"
                  className="input-field"
                  style={{ marginBottom: 0 }}
                  placeholder="Initial Stock *"
                  required
                  value={newProduct.stock}
                  onChange={(e) => setNewProduct({ ...newProduct, stock: e.target.value })}
                />
              </div>

              <div className="seller-grid-2col" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', marginBottom: '12px' }}>
                <input
                  className="input-field"
                  style={{ marginBottom: 0 }}
                  placeholder="Description"
                  value={newProduct.description}
                  onChange={(e) => setNewProduct({ ...newProduct, description: e.target.value })}
                />
                <select
                  className="input-field"
                  style={{ marginBottom: 0, background: 'var(--primary-emerald)', color: '#fff' }}
                  value={newProduct.category_id}
                  onChange={(e) => setNewProduct({ ...newProduct, category_id: e.target.value })}
                >
                  <option value="">Select Category</option>
                  {categories.map((cat) => (
                    <option key={cat.id} value={cat.id}>{cat.name}</option>
                  ))}
                </select>
              </div>

              <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', marginBottom: '14px' }}>
                <input
                  type="file"
                  accept="image/*"
                  id="seller-gallery-picker"
                  style={{ display: 'none' }}
                  onChange={handleImageUpload}
                />
                <label htmlFor="seller-gallery-picker" className="button button-secondary" style={{ padding: '8px 14px', fontSize: '12px', cursor: 'pointer' }}>
                  📁 Upload Image
                </label>
                <button type="button" className="button button-outline-gold" style={{ padding: '8px 14px', fontSize: '12px' }} onClick={startWebcamStream}>
                  🎥 Open Webcam
                </button>
                <input
                  className="input-field"
                  style={{ flex: 1, marginBottom: 0, minWidth: '200px' }}
                  placeholder="Or paste image URL (optional)"
                  value={newProduct.image}
                  onChange={(e) => setNewProduct({ ...newProduct, image: e.target.value })}
                />
              </div>

              {newProduct.images.length > 0 && (
                <div style={{ display: 'flex', gap: '8px', marginBottom: '12px' }}>
                  {newProduct.images.map((img, idx) => (
                    <div key={idx} style={{ position: 'relative' }}>
                      <img src={img} alt="preview" style={{ width: '56px', height: '56px', borderRadius: '6px', objectFit: 'cover' }} />
                      <button type="button" onClick={() => removeProductImage(idx)} style={{ position: 'absolute', top: '-4px', right: '-4px', background: '#d93838', color: '#fff', border: 'none', borderRadius: '50%', width: '18px', height: '18px', fontSize: '10px', cursor: 'pointer' }}>✕</button>
                    </div>
                  ))}
                </div>
              )}

              <button type="submit" className="button" style={{ width: '100%' }}>
                ✓ Save Product to Database
              </button>
            </form>
          )}

          {!products.length ? (
            <p style={{ color: 'var(--text-muted)' }}>No permitted products found in database.</p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              {products.map((p) => {
                const isAvailable = p.is_available === 1 || p.is_available === true;
                return (
                  <div key={p.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 16px', background: '#F7FAF8', border: '1px solid rgba(20,107,58,0.16)', borderRadius: '12px', flexWrap: 'wrap', gap: '12px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                      <img src={p.image_url || '/images/meetha_paan.png'} alt={p.name} style={{ width: '50px', height: '50px', borderRadius: '10px', objectFit: 'cover' }} />
                      <div>
                        <strong style={{ fontSize: '16px' }}>{p.name}</strong>
                        <div style={{ fontSize: '13px', color: 'var(--royal-gold)' }}>
                          ₹{Number(p.price).toFixed(2)} • {p.category_name || 'Paan'} • Stock: {p.stock ?? 50}
                        </div>
                      </div>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                      <input
                        type="number"
                        min="0"
                        className="input-field"
                        style={{ width: '80px', marginBottom: 0, padding: '6px 8px' }}
                        value={stockDrafts[p.id] ?? String(p.stock ?? 50)}
                        onChange={(e) => setStockDrafts((prev) => ({ ...prev, [p.id]: e.target.value }))}
                      />
                      <button
                        type="button"
                        className="button button-outline-gold"
                        style={{ padding: '6px 12px', fontSize: '12px' }}
                        onClick={() => saveProductStock(p)}
                      >
                        Save Stock
                      </button>
                      <button
                        type="button"
                        className={`button ${isAvailable ? 'button-outline-gold' : 'button-secondary'}`}
                        style={{ padding: '6px 12px', fontSize: '12px', color: isAvailable ? '#4caf50' : 'var(--accent-red)' }}
                        onClick={() => toggleStockAvailability(p)}
                      >
                        {isAvailable ? '🟢 IN STOCK' : '🔴 OUT OF STOCK'}
                      </button>
                      <button
                        type="button"
                        className="button button-secondary"
                        style={{ padding: '6px 12px', fontSize: '12px', color: '#ff4d4d', borderColor: '#ff4d4d' }}
                        onClick={() => deleteSellerProduct(p)}
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      )}

      {showCameraModal && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.9)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 2000, padding: '16px' }}>
          <div style={{ background: 'var(--primary-emerald)', border: '2px solid var(--royal-gold)', borderRadius: '16px', padding: '20px', maxWidth: '560px', width: '100%', textAlign: 'center', color: '#fff' }}>
            <h3 style={{ color: 'var(--royal-gold)', marginTop: 0, marginBottom: '10px' }}>Seller Camera Capture</h3>
            <div style={{ background: '#000', borderRadius: '10px', overflow: 'hidden', marginBottom: '16px' }}>
              <video ref={videoRef} autoPlay playsInline style={{ width: '100%', maxHeight: '360px', objectFit: 'cover' }} />
              <canvas ref={canvasRef} style={{ display: 'none' }} />
            </div>
            <div style={{ display: 'flex', gap: '12px' }}>
              <button type="button" className="button" style={{ flex: 1, background: '#4caf50' }} onClick={captureWebcamPhoto}>📷 Snap Photo</button>
              <button type="button" className="button button-secondary" onClick={stopWebcamStream}>Cancel ✕</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

export default function SellerPortal() {
  return (
    <PortalAuthGuard
      portal="seller"
      allowedRoles={['seller', 'admin']}
      icon="🧑‍🍳"
      title="Seller Terminal"
      subtitle="Sign in with your authorized Seller or Admin account"
    >
      {({ user, onLogout }) => <SellerDashboard user={user} onLogout={onLogout} />}
    </PortalAuthGuard>
  );
}
