import React, { useState, useEffect, useRef } from 'react';
import api from './services/api';

function formatSellerName(name) {
  if (!name) return 'Merchant';
  let str = String(name)
    .replace(/Seller User #?1\s*\(?/gi, '')
    .replace(/Seller User #?2\s*\(?/gi, '')
    .replace(/Seller User\s*\(?/gi, '')
    .replace(/\)/g, '')
    .trim();
  if (str.includes('Pankaj') && !str.includes('Pankajbhai')) {
    str = str.replace(/Pankaj/g, 'Pankajbhai');
  }
  if (str.includes('Trupesh') && !str.includes('Trupeshbhai')) {
    str = str.replace(/Trupesh/g, 'Trupeshbhai');
  }
  return str || 'Merchant';
}

export default function SellerPortal() {
  const [sellerAuth, setSellerAuth] = useState(
    () => localStorage.getItem('seller_authenticated') === 'true'
  );
  const [passcode, setPasscode] = useState('');
  const [authError, setAuthError] = useState('');
  const [authMode, setAuthMode] = useState('login'); // 'login' | 'register'
  const [loginType, setLoginType] = useState('passcode'); // 'passcode' | 'email'
  const [sellerForm, setSellerForm] = useState({ name: '', email: '', password: '', phone: '' });
  const [regStep, setRegStep] = useState(1);
  const [regOtp, setRegOtp] = useState('');
  const [regMsg, setRegMsg] = useState('');
  const [authLoading, setAuthLoading] = useState(false);

  const [showResetModal, setShowResetModal] = useState(false);
  const [resetEmail, setResetEmail] = useState('');
  const [resetOtp, setResetOtp] = useState('');
  const [resetNewPassword, setResetNewPassword] = useState('');
  const [resetStep, setResetStep] = useState(1);
  const [resetMsg, setResetMsg] = useState('');
  const [resetErr, setResetErr] = useState('');
  const [resetLoading, setResetLoading] = useState(false);

  async function handleEmailLogin(e) {
    e.preventDefault();
    if (!sellerForm.email || !sellerForm.password) {
      setAuthError('Email and password are required.');
      return;
    }
    setAuthLoading(true);
    setAuthError('');
    try {
      const { data } = await api.post('/auth/login', { email: sellerForm.email, password: sellerForm.password });
      localStorage.setItem('seller_authenticated', 'true');
      localStorage.setItem('seller_terminal_id', data.user.name || 'Merchant');
      setTerminalId(data.user.name || 'Merchant');
      setSellerAuth(true);
      setAuthError('');
    } catch (err) {
      setAuthError(err.response?.data?.message || 'Login failed. Please check your credentials.');
    } finally {
      setAuthLoading(false);
    }
  }

  async function handleSendRegisterOtp(e) {
    if (e) e.preventDefault();
    if (!sellerForm.name || !sellerForm.email || !sellerForm.password) {
      setAuthError('Full Name, Email, and Password are required.');
      return;
    }
    if (sellerForm.password.length < 6) {
      setAuthError('Password must be at least 6 characters.');
      return;
    }
    setAuthLoading(true);
    setAuthError('');
    setRegMsg('');
    try {
      const { data } = await api.post('/auth/send-register-otp', { email: sellerForm.email, name: sellerForm.name });
      setRegStep(2);
      setRegMsg(data.message || 'OTP verification code sent to your email address.');
    } catch (err) {
      setAuthError(err.response?.data?.message || 'Failed to send verification code. Please check your email.');
    } finally {
      setAuthLoading(false);
    }
  }

  async function handleRegisterSubmit(e) {
    e.preventDefault();
    if (regStep === 1) return handleSendRegisterOtp(e);

    setAuthLoading(true);
    setAuthError('');
    try {
      const { data } = await api.post('/auth/register', {
        name: sellerForm.name,
        email: sellerForm.email,
        password: sellerForm.password,
        phone: sellerForm.phone,
        otp: regOtp,
        role: 'admin'
      });
      localStorage.setItem('seller_authenticated', 'true');
      localStorage.setItem('seller_terminal_id', data.user.name || sellerForm.name);
      setTerminalId(data.user.name || sellerForm.name);
      setSellerAuth(true);
    } catch (err) {
      setAuthError(err.response?.data?.message || 'Registration failed. Please check your OTP code.');
    } finally {
      setAuthLoading(false);
    }
  }

  async function handleSendResetOtp(e) {
    e.preventDefault();
    if (!resetEmail || !resetEmail.includes('@')) {
      setResetErr('Please enter a valid email address.');
      return;
    }
    setResetLoading(true);
    setResetErr('');
    setResetMsg('');
    try {
      const { data } = await api.post('/auth/forgot-password', { email: resetEmail });
      setResetMsg(data.message || 'OTP verification code sent to your email!');
      setResetStep(2);
    } catch (err) {
      setResetErr(err.response?.data?.message || 'Failed to send OTP code.');
    } finally {
      setResetLoading(false);
    }
  }

  async function handleVerifyResetOtp(e) {
    e.preventDefault();
    if (!resetOtp || !resetNewPassword) {
      setResetErr('OTP code and new password are required.');
      return;
    }
    setResetLoading(true);
    setResetErr('');
    try {
      const { data } = await api.post('/auth/reset-password', {
        email: resetEmail,
        otp: resetOtp,
        newPassword: resetNewPassword
      });
      alert(data.message || 'Password reset successfully!');
      setShowResetModal(false);
    } catch (err) {
      setResetErr(err.response?.data?.message || 'Failed to reset password.');
    } finally {
      setResetLoading(false);
    }
  }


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
    } catch (e) { }
    window.dispatchEvent(new CustomEvent('shop_status_change', { detail: newStatus }));
    setMessage(nextState ? '🟢 Shop is now OPEN and accepting customer orders!' : '🔴 Shop is now CLOSED (Offline). Buyers will see Shop Closed notice.');
  }

  const [activeTab, setActiveTab] = useState('kds');
  const [orders, setOrders] = useState([]);
  const [products, setProducts] = useState([]);
  const [stockStatus, setStockStatus] = useState({});
  const [message, setMessage] = useState('');
  const [selectedPackageSlip, setSelectedPackageSlip] = useState(null);
  const [orderFilter, setOrderFilter] = useState('ALL');

  const [showAddForm, setShowAddForm] = useState(false);
  const [newProduct, setNewProduct] = useState({
    name: '',
    description: '',
    price: '',
    category_name: 'Royal Meetha',
    image: '',
    images: []
  });

  // Camera & Photo Upload States
  const [showCameraModal, setShowCameraModal] = useState(false);
  const videoRef = useRef(null);
  const canvasRef = useRef(null);
  const [mediaStream, setMediaStream] = useState(null);

  function handleImageUpload(e) {
    const files = e.target.files ? Array.from(e.target.files) : [];
    if (files.length) {
      let loadedCount = 0;
      const newImages = [];
      files.forEach((file) => {
        const reader = new FileReader();
        reader.onload = () => {
          newImages.push(reader.result);
          loadedCount++;
          if (loadedCount === files.length) {
            setNewProduct((prev) => {
              const combined = [...(prev.images || []), ...newImages];
              return {
                ...prev,
                images: combined,
                image: prev.image || combined[0] || ''
              };
            });
            setMessage(`📸 ${files.length} photo(s) added to product gallery!`);
            setTimeout(() => setMessage(''), 3000);
          }
        };
        reader.readAsDataURL(file);
      });
    }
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
    } catch (err) {
      alert('⚠️ Camera Permission Error: Please allow camera access in browser settings to capture product photos.');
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
    if (videoRef.current && canvasRef.current) {
      const video = videoRef.current;
      const canvas = canvasRef.current;
      canvas.width = video.videoWidth || 640;
      canvas.height = video.videoHeight || 480;
      const ctx = canvas.getContext('2d');
      ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
      const photoDataUrl = canvas.toDataURL('image/jpeg', 0.85);

      setNewProduct((prev) => {
        const combined = [...(prev.images || []), photoDataUrl];
        return {
          ...prev,
          images: combined,
          image: prev.image || combined[0] || photoDataUrl
        };
      });
      setMessage('📷 Live camera photo captured & added to gallery!');
      stopWebcamStream();
      setTimeout(() => setMessage(''), 4000);
    }
  }

  const [terminalId, setTerminalId] = useState(
    () => formatSellerName(localStorage.getItem('seller_terminal_id') || 'Seller User #1 (Pankajbhai Joshi)')
  );
  const [claimedOrders, setClaimedOrders] = useState(
    () => JSON.parse(localStorage.getItem('claimed_orders') || '{}')
  );

  function switchTerminal(id) {
    localStorage.setItem('seller_terminal_id', id);
    setTerminalId(id);
  }

  // Cross-tab real-time lock & placed orders synchronization
  useEffect(() => {
    function handleStorage(e) {
      if (e.key === 'claimed_orders') {
        try {
          setClaimedOrders(JSON.parse(e.newValue || '{}'));
        } catch (err) { }
      }
      if (e.key === 'all_placed_orders') {
        load();
      }
      if (e.key === 'shop_status') {
        setShopOpen(localStorage.getItem('shop_status') !== 'CLOSED');
      }
    }
    window.addEventListener('storage', handleStorage);
    return () => window.removeEventListener('storage', handleStorage);
  }, []);


  function handleSellerLogin(e) {
    e.preventDefault();
    const val = passcode.trim();
    if (val === 'pankaj9561') {
      localStorage.setItem('seller_authenticated', 'true');
      localStorage.setItem('seller_terminal_id', 'Pankajbhai Joshi');
      setTerminalId('Pankajbhai Joshi');
      setSellerAuth(true);
      setAuthError('');
    } else if (val === 'trupesh9561') {
      localStorage.setItem('seller_authenticated', 'true');
      localStorage.setItem('seller_terminal_id', 'Trupeshbhai Joshi');
      setTerminalId('Trupeshbhai Joshi');
      setSellerAuth(true);
      setAuthError('');
    } else if (val === '364710' || val === 'admin123' || val === 'seller123') {
      localStorage.setItem('seller_authenticated', 'true');
      setSellerAuth(true);
      setAuthError('');
    } else {
      setAuthError('❌ Invalid Passcode. Please enter a valid merchant passcode.');
    }
  }


  function handleSellerLogout() {
    localStorage.removeItem('seller_authenticated');
    setSellerAuth(false);
  }

  async function load() {
    let customItems = [];
    let placedOrders = [];
    try {
      customItems = JSON.parse(localStorage.getItem('custom_products') || '[]');
      placedOrders = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const claims = JSON.parse(localStorage.getItem('claimed_orders') || '{}');
      setClaimedOrders(claims);
    } catch (e) { }

    try {
      const [o, p] = await Promise.all([api.get('/orders/admin/all'), api.get('/products')]);
      const dbOrders = o.data || [];

      // Combine placed orders with db orders deduplicated by ID
      const combinedOrders = [...placedOrders];
      const orderIdsSeen = new Set(placedOrders.map((ord) => ord.id));
      for (const ord of dbOrders) {
        if (!orderIdsSeen.has(ord.id)) {
          orderIdsSeen.add(ord.id);
          combinedOrders.push(ord);
        }
      }
      setOrders((prev) => (JSON.stringify(prev) !== JSON.stringify(combinedOrders) ? combinedOrders : prev));

      const dbItems = p.data || [];
      const combined = [...customItems];
      const seen = new Set(customItems.map((i) => i.name.toLowerCase()));
      for (const item of dbItems) {
        if (!seen.has(item.name.toLowerCase())) {
          seen.add(item.name.toLowerCase());
          combined.push(item);
        }
      }
      setProducts((prev) => (JSON.stringify(prev) !== JSON.stringify(combined) ? combined : prev));
    } catch (e) {
      if (placedOrders.length > 0) setOrders((prev) => (JSON.stringify(prev) !== JSON.stringify(placedOrders) ? placedOrders : prev));
      if (customItems.length > 0) setProducts((prev) => (JSON.stringify(prev) !== JSON.stringify(customItems) ? customItems : prev));
    }
  }


  // Live Auto-polling for KDS every 3s & Instant Storage Event Sync
  useEffect(() => {
    if (!sellerAuth) return;
    load();
    const interval = setInterval(load, 3000);
    function handleStorage(e) {
      if (e.key === 'all_placed_orders' || e.key === 'claimed_orders' || e.key === 'claimed_deliveries') load();
    }
    window.addEventListener('storage', handleStorage);
    return () => {
      clearInterval(interval);
      window.removeEventListener('storage', handleStorage);
    };
  }, [sellerAuth]);

  function claimAndAcceptOrder(id, targetStatus) {
    let currentClaims = {};
    try {
      currentClaims = JSON.parse(localStorage.getItem('claimed_orders') || '{}');
    } catch (e) { }

    const existingOwner = currentClaims[id];

    // Concurrency Lock Guard: If another seller accepted this order, block 2nd seller
    if (existingOwner && existingOwner !== terminalId) {
      setMessage(`⛔ REJECTED: Order #${id} was ALREADY accepted by ${existingOwner}!`);
      setTimeout(() => setMessage(''), 5000);
      return;
    }

    // Lock order to current seller terminal
    const updatedClaims = { ...currentClaims, [id]: existingOwner || terminalId };
    localStorage.setItem('claimed_orders', JSON.stringify(updatedClaims));
    setClaimedOrders(updatedClaims);

    // 1. Instant local order state update (0ms UI latency)
    setOrders((prev) => prev.map((o) => (o.id === id ? { ...o, status: targetStatus } : o)));

    try {
      const existingPlaced = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const updatedPlaced = existingPlaced.map((o) => (o.id === id ? { ...o, status: targetStatus } : o));
      localStorage.setItem('all_placed_orders', JSON.stringify(updatedPlaced));
    } catch (e) { }

    setMessage(`⚡ Order #${id} claimed and updated to ${targetStatus} by ${terminalId}`);

    // 2. Non-blocking background API patch
    api.patch(`/orders/${id}/status`, { status: targetStatus }).catch(() => { });
    setTimeout(() => setMessage(''), 3000);
  }

  function updateCodAmount(id, currentAmt) {
    const val = window.prompt(`Update COD Cash Collect Amount for Order #${id} (Current: ₹${currentAmt}):`, currentAmt);
    if (val && !isNaN(val)) {
      const newAmt = parseFloat(val).toFixed(2);
      setOrders((prev) => prev.map((o) => (o.id === id ? { ...o, total_amount: newAmt } : o)));
      try {
        const existing = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
        const updated = existing.map((o) => (o.id === id ? { ...o, total_amount: newAmt } : o));
        localStorage.setItem('all_placed_orders', JSON.stringify(updated));
      } catch (e) { }
      setMessage(`💰 Order #${id} COD Cash Collection amount updated to ₹${newAmt}`);
      setTimeout(() => setMessage(''), 3500);
    }
  }

  function cancelOrderBySeller(id) {
    if (!window.confirm(`🚫 Are you sure you want to CANCEL Order #${id}? This will notify the customer and cancel the order.`)) return;

    setOrders((prev) => prev.map((o) => (o.id === id ? { ...o, status: 'CANCELLED' } : o)));

    try {
      const existingPlaced = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const updatedPlaced = existingPlaced.map((o) => (o.id === id ? { ...o, status: 'CANCELLED' } : o));
      localStorage.setItem('all_placed_orders', JSON.stringify(updatedPlaced));
    } catch (e) { }

    api.patch(`/orders/${id}/status`, { status: 'CANCELLED' }).catch(() => { });
    setMessage(`🚫 Order #${id} CANCELLED by Seller.`);
    setTimeout(() => setMessage(''), 3500);
  }

  async function deleteOrderPermanently(id) {
    if (!window.confirm(`🗑️ Are you sure you want to PERMANENTLY DELETE Order #${id} from database? This action CANNOT be undone.`)) return;

    try {
      const existingPlaced = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const updatedPlaced = existingPlaced.filter((o) => o.id !== id);
      localStorage.setItem('all_placed_orders', JSON.stringify(updatedPlaced));

      const claims = JSON.parse(localStorage.getItem('claimed_orders') || '{}');
      delete claims[id];
      localStorage.setItem('claimed_orders', JSON.stringify(claims));

      const delClaims = JSON.parse(localStorage.getItem('claimed_deliveries') || '{}');
      delete delClaims[id];
      localStorage.setItem('claimed_deliveries', JSON.stringify(delClaims));
    } catch (e) { }

    try {
      await api.delete(`/orders/${id}`);
    } catch (err) { }

    setMessage(`🗑️ Order #${id} has been PERMANENTLY DELETED from database.`);
    setOrders((prev) => prev.filter((o) => o.id !== id));
    load();
    setTimeout(() => setMessage(''), 4000);
  }

  async function clearAllDatabaseOrders() {
    if (!window.confirm('💥 DANGER: Are you sure you want to DELETE ALL ORDERS and clear the database? All order history will be deleted.')) return;

    setOrders([]);
    localStorage.removeItem('all_placed_orders');
    localStorage.removeItem('claimed_orders');
    localStorage.removeItem('claimed_deliveries');
    localStorage.removeItem('guest_cart');

    try {
      await api.delete('/orders/admin/clear-all');
    } catch (err) { }

    setMessage('💥 ALL ORDERS AND DATABASE RECORDS HAVE BEEN PERMANENTLY DELETED.');
    load();
    setTimeout(() => setMessage(''), 4000);
  }



  async function addSellerProduct(e) {
    e.preventDefault();
    const allImages = (newProduct.images && newProduct.images.length) ? newProduct.images : (newProduct.image ? [newProduct.image] : []);

    if (!newProduct.name || !newProduct.name.trim() || !newProduct.price || !allImages.length) {
      setMessage('⚠️ 3 MANDATORY FIELDS REQUIRED: Please provide (1) Item Name, (2) Price, and (3) At least 1 Product Photo.');
      return;
    }
    const createdItem = {
      id: Date.now(),
      name: newProduct.name.trim(),
      description: (newProduct.description && newProduct.description.trim()) ? newProduct.description.trim() : 'Authentic fresh Paan made with premium gulkand and digestive spices.',
      price: Number(newProduct.price),
      category_name: newProduct.category_name || 'Royal Meetha',
      image_url: allImages[0],
      images: allImages
    };

    // Save to localStorage so buyer portal displays it instantly across all pages
    try {
      const existing = JSON.parse(localStorage.getItem('custom_products') || '[]');
      const updated = [createdItem, ...existing.filter((p) => p.name !== createdItem.name)];
      localStorage.setItem('custom_products', JSON.stringify(updated));
    } catch (err) { }

    try {
      await api.post('/products', {
        name: createdItem.name,
        description: createdItem.description,
        price: createdItem.price,
        image_url: createdItem.image_url
      });
    } catch (err) { }

    // Update products list immediately
    setProducts((prev) => [createdItem, ...prev]);
    setMessage(`✨ Published "${createdItem.name}" with ${allImages.length} photos to shop menu!`);
    setNewProduct({
      name: '',
      description: '',
      price: '',
      category_name: 'Royal Meetha',
      image: '',
      images: []
    });
    setShowAddForm(false);
    setTimeout(() => setMessage(''), 4000);
  }

  function toggleStock(productId) {
    setStockStatus((prev) => ({
      ...prev,
      [productId]: !prev[productId]
    }));
  }

  // If not authenticated as Seller, render Seller Login Security Gate with Login & Register tabs
  if (!sellerAuth) {
    return (
      <div style={{ maxWidth: '460px', margin: '40px auto' }}>
        <div className="card" style={{ border: '2px solid var(--royal-gold)', boxShadow: '0 0 30px rgba(229,193,88,0.2)', position: 'relative' }}>
          <div style={{ textAlign: 'center', marginBottom: '20px' }}>
            <div style={{ fontSize: '48px', marginBottom: '8px' }}>🔐</div>
            <h2 style={{ color: 'var(--royal-gold)', fontSize: '24px' }}>
              {authMode === 'login' ? 'Pankaj Paan Seller Terminal' : 'Register Merchant Account'}
            </h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px', marginTop: '6px' }}>
              {authMode === 'login'
                ? 'Restricted Area for Shop Owners & Kitchen Operators'
                : 'Register your merchant account with email verification'}
            </p>
          </div>

          {/* Mode Switcher Tabs (Sign In / Register) */}
          <div style={{ display: 'flex', borderRadius: '8px', background: 'rgba(0,0,0,0.3)', padding: '4px', marginBottom: '20px' }}>
            <button
              type="button"
              onClick={() => { setAuthMode('login'); setAuthError(''); }}
              style={{
                flex: 1,
                padding: '8px 12px',
                border: 'none',
                borderRadius: '6px',
                background: authMode === 'login' ? 'var(--royal-gold)' : 'transparent',
                color: authMode === 'login' ? '#000' : 'var(--text-muted)',
                fontWeight: 'bold',
                cursor: 'pointer',
                fontSize: '13px'
              }}
            >
              Sign In
            </button>
            <button
              type="button"
              onClick={() => { setAuthMode('register'); setAuthError(''); setRegStep(1); }}
              style={{
                flex: 1,
                padding: '8px 12px',
                border: 'none',
                borderRadius: '6px',
                background: authMode === 'register' ? 'var(--royal-gold)' : 'transparent',
                color: authMode === 'register' ? '#000' : 'var(--text-muted)',
                fontWeight: 'bold',
                cursor: 'pointer',
                fontSize: '13px'
              }}
            >
              Register Merchant
            </button>
          </div>

          {regMsg && (
            <div style={{
              background: 'rgba(5, 150, 105, 0.12)',
              border: '1px solid rgba(5, 150, 105, 0.3)',
              color: '#047857',
              padding: '10px 14px',
              borderRadius: '8px',
              fontSize: '13px',
              marginBottom: '16px',
              textAlign: 'center'
            }}>
              {regMsg}
            </div>
          )}

          {authMode === 'login' ? (
            <>
              {/* Login Type Tabs (Passcode vs Email) */}
              <div style={{ display: 'flex', gap: '10px', marginBottom: '16px' }}>
                <button
                  type="button"
                  onClick={() => setLoginType('passcode')}
                  style={{
                    flex: 1,
                    padding: '6px 10px',
                    borderRadius: '6px',
                    border: '1px solid var(--royal-gold)',
                    background: loginType === 'passcode' ? 'rgba(229,193,88,0.2)' : 'transparent',
                    color: loginType === 'passcode' ? 'var(--royal-gold)' : 'var(--text-muted)',
                    fontSize: '12px',
                    cursor: 'pointer'
                  }}
                >
                  🔑 Passcode Login
                </button>
                <button
                  type="button"
                  onClick={() => setLoginType('email')}
                  style={{
                    flex: 1,
                    padding: '6px 10px',
                    borderRadius: '6px',
                    border: '1px solid var(--royal-gold)',
                    background: loginType === 'email' ? 'rgba(229,193,88,0.2)' : 'transparent',
                    color: loginType === 'email' ? 'var(--royal-gold)' : 'var(--text-muted)',
                    fontSize: '12px',
                    cursor: 'pointer'
                  }}
                >
                  📧 Email & Password
                </button>
              </div>

              {loginType === 'passcode' ? (
                <form onSubmit={handleSellerLogin}>
                  <label style={{ fontSize: '13px', color: 'var(--text-muted)', display: 'block', marginBottom: '6px' }}>
                    Enter Merchant Access Passcode / Botad PIN:
                  </label>
                  <input
                    type="password"
                    className="input-field"
                    placeholder="Enter Passcode (e.g. 364710)"
                    required
                    value={passcode}
                    onChange={(e) => setPasscode(e.target.value)}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }}>
                    Verify & Enter Seller Portal ➔
                  </button>
                </form>
              ) : (
                <form onSubmit={handleEmailLogin}>
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Merchant Email Address"
                    required
                    value={sellerForm.email}
                    onChange={(e) => setSellerForm({ ...sellerForm, email: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="password"
                    placeholder="Password"
                    required
                    value={sellerForm.password}
                    onChange={(e) => setSellerForm({ ...sellerForm, password: e.target.value })}
                  />
                  <div style={{ textAlign: 'right', marginTop: '6px', marginBottom: '10px' }}>
                    <button
                      type="button"
                      onClick={() => {
                        setResetEmail(sellerForm.email || '');
                        setResetStep(1);
                        setResetErr('');
                        setResetMsg('');
                        setShowResetModal(true);
                      }}
                      style={{ background: 'none', border: 'none', color: 'var(--royal-gold)', cursor: 'pointer', fontSize: '12px', textDecoration: 'underline' }}
                    >
                      Forgot Password?
                    </button>
                  </div>
                  <button className="button" style={{ width: '100%' }} disabled={authLoading}>
                    {authLoading ? 'Signing In...' : 'Sign In to Merchant Portal ➔'}
                  </button>
                </form>
              )}

              <div style={{ marginTop: '20px', padding: '12px', background: 'rgba(0,0,0,0.3)', borderRadius: '8px', fontSize: '12px', color: 'var(--text-muted)', textAlign: 'left' }}>
                📍 <strong>Botad Access PIN:</strong> <strong style={{ color: 'var(--royal-gold)' }}>364710</strong> (Pankajbhai: pankaj9561, Trupeshbhai: trupesh9561)
              </div>
            </>
          ) : (
            <form onSubmit={handleRegisterSubmit}>
              {regStep === 1 ? (
                <>
                  <input
                    className="input-field"
                    placeholder="Merchant / Shop Name"
                    required
                    value={sellerForm.name}
                    onChange={(e) => setSellerForm({ ...sellerForm, name: e.target.value })}
                  />
                  <input
                    className="input-field"
                    placeholder="Phone Number (e.g. 9904266899)"
                    required
                    value={sellerForm.phone}
                    onChange={(e) => setSellerForm({ ...sellerForm, phone: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Merchant Email Address"
                    required
                    value={sellerForm.email}
                    onChange={(e) => setSellerForm({ ...sellerForm, email: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="password"
                    placeholder="Password (min 6 chars)"
                    required
                    value={sellerForm.password}
                    onChange={(e) => setSellerForm({ ...sellerForm, password: e.target.value })}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }} disabled={authLoading}>
                    {authLoading ? 'Sending OTP Code...' : 'Send Verification OTP'}
                  </button>
                </>
              ) : (
                <>
                  <div style={{ textAlign: 'center', marginBottom: '12px', fontSize: '13px', color: 'var(--text-muted)' }}>
                    Registering Merchant: <strong>{sellerForm.name}</strong> ({sellerForm.email})
                  </div>
                  <input
                    className="input-field"
                    placeholder="Enter 6-Digit Verification OTP"
                    required
                    maxLength={6}
                    value={regOtp}
                    onChange={(e) => setRegOtp(e.target.value)}
                    style={{ textAlign: 'center', fontSize: '20px', letterSpacing: '6px', fontWeight: 'bold' }}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }} disabled={authLoading}>
                    {authLoading ? 'Verifying & Registering...' : 'Verify OTP & Create Merchant Account'}
                  </button>

                  <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: '12px', fontSize: '12px' }}>
                    <button
                      type="button"
                      onClick={() => { setRegStep(1); setAuthError(''); }}
                      style={{ background: 'none', border: 'none', color: 'var(--text-muted)', cursor: 'pointer', textDecoration: 'underline' }}
                    >
                      ← Edit Details
                    </button>
                    <button
                      type="button"
                      onClick={handleSendRegisterOtp}
                      disabled={authLoading}
                      style={{ background: 'none', border: 'none', color: 'var(--royal-gold)', cursor: 'pointer', textDecoration: 'underline' }}
                    >
                      Resend OTP
                    </button>
                  </div>
                </>
              )}
            </form>
          )}

          {authError && <div className="error" style={{ marginTop: '14px' }}>{authError}</div>}
        </div>

        {/* Forgot Password Modal */}
        {showResetModal && (
          <div style={{
            position: 'fixed',
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            background: 'rgba(0,0,0,0.85)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 3000,
            padding: '16px'
          }} onClick={() => setShowResetModal(false)}>
            <div className="card" style={{ maxWidth: '420px', width: '100%', border: '2px solid var(--royal-gold)' }} onClick={(e) => e.stopPropagation()}>
              <h3 style={{ color: 'var(--royal-gold)', textAlign: 'center', marginBottom: '12px' }}>
                {resetStep === 1 ? 'Reset Merchant Password' : 'Enter Verification OTP'}
              </h3>
              {resetStep === 1 ? (
                <form onSubmit={handleSendResetOtp}>
                  <p style={{ fontSize: '13px', color: 'var(--text-muted)', marginBottom: '14px' }}>
                    Enter your merchant registered email address to receive a 6-digit verification code.
                  </p>
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Merchant Email"
                    required
                    value={resetEmail}
                    onChange={(e) => setResetEmail(e.target.value)}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }} disabled={resetLoading}>
                    {resetLoading ? 'Sending OTP...' : 'Send Reset Code'}
                  </button>
                </form>
              ) : (
                <form onSubmit={handleVerifyResetOtp}>
                  <p style={{ fontSize: '13px', color: 'var(--text-muted)', marginBottom: '14px' }}>
                    We sent a 6-digit code to <strong>{resetEmail}</strong>. Enter it below with your new password.
                  </p>
                  <input
                    className="input-field"
                    placeholder="6-Digit OTP Code"
                    required
                    value={resetOtp}
                    onChange={(e) => setResetOtp(e.target.value)}
                  />
                  <input
                    className="input-field"
                    type="password"
                    placeholder="New Password (min 6 chars)"
                    required
                    value={resetNewPassword}
                    onChange={(e) => setResetNewPassword(e.target.value)}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }} disabled={resetLoading}>
                    {resetLoading ? 'Resetting Password...' : 'Reset Password & Login'}
                  </button>
                </form>
              )}
              {resetMsg && <div style={{ color: '#4caf50', fontSize: '13px', marginTop: '10px', textAlign: 'center' }}>{resetMsg}</div>}
              {resetErr && <div className="error" style={{ marginTop: '10px' }}>{resetErr}</div>}
              <button
                type="button"
                onClick={() => setShowResetModal(false)}
                style={{ width: '100%', marginTop: '14px', background: 'none', border: '1px solid var(--text-muted)', color: 'var(--text-muted)', padding: '8px', borderRadius: '6px', cursor: 'pointer' }}
              >
                Close
              </button>
            </div>
          </div>
        )}
      </div>
    );
  }


  const activeKdsOrders = orders.filter((o) => o.status !== 'DELIVERED' && o.status !== 'CANCELLED');
  const totalRevenue = orders.reduce((s, o) => s + (o.status === 'DELIVERED' ? Number(o.total_amount || 0) : 0), 0);

  const allClaimedDeliveries = JSON.parse(localStorage.getItem('claimed_deliveries') || '{}');
  const deliveredOrdersList = orders.filter((o) => o.status === 'DELIVERED');

  const boy1Total = deliveredOrdersList.reduce((sum, o) => {
    const rider = String(allClaimedDeliveries[o.id] || o.delivered_by || '').toLowerCase();
    if (rider.includes('boy #1') || rider.includes('rider #1') || rider.includes('raju')) {
      return sum + (o.payment_method === 'ONLINE_UPI' ? 0 : Number(o.total_amount || 0));
    }
    return sum;
  }, 0);

  const boy2Total = deliveredOrdersList.reduce((sum, o) => {
    const rider = String(allClaimedDeliveries[o.id] || o.delivered_by || '').toLowerCase();
    if (rider.includes('boy #2') || rider.includes('rider #2') || rider.includes('vikram')) {
      return sum + (o.payment_method === 'ONLINE_UPI' ? 0 : Number(o.total_amount || 0));
    }
    return sum;
  }, 0);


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
            <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>Pankaj Pan Botad Outlet #104 | Authorized Merchant Access</p>
          </div>
        </div>

        <div style={{ display: 'flex', gap: '12px', alignItems: 'center', flexWrap: 'wrap' }}>
          <span style={{
            background: 'rgba(229,193,88,0.15)',
            border: '1px solid var(--royal-gold)',
            color: 'var(--royal-gold)',
            padding: '6px 14px',
            borderRadius: '20px',
            fontSize: '12px',
            fontWeight: 'bold',
            display: 'inline-flex',
            alignItems: 'center',
            gap: '6px'
          }}>
            🔒 Logged In: {terminalId || 'Seller Merchant'}
          </span>

          <span className="live-pulse-badge">
            <span className="pulse-dot"></span> LIVE KDS ACTIVE
          </span>
          <button className="button button-secondary" style={{ padding: '6px 14px', fontSize: '12px' }} onClick={handleSellerLogout}>
            Switch / Lock Account 🔒
          </button>
        </div>
      </div>

      {message && <div className="notice">{message}</div>}

      {/* Seller Quick Stats */}
      <div className="stats-grid">
        <div className="stat-card">
          <div className="stat-number">₹{totalRevenue.toFixed(2)}</div>
          <div className="stat-title">Today's COD Sales</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">{activeKdsOrders.length}</div>
          <div className="stat-title">Active Kitchen Orders</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">364710</div>
          <div className="stat-title">Delivery Radius (Botad)</div>
        </div>
        <div className="stat-card">
          <div className="stat-number">30 Mins</div>
          <div className="stat-title">Avg. Prep & Dispatch Time</div>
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
          📦 Menu & Stock Manager
        </button>
        <button className={`category-btn ${activeTab === 'payouts' ? 'active' : ''}`} onClick={() => setActiveTab('payouts')}>
          💰 COD Earnings & Settlement
        </button>
      </div>


      {/* TAB 1: Live Kitchen Display System */}
      {activeTab === 'kds' && (
        <div>
          <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '16px' }}>
            Incoming Real-Time Kitchen Orders
          </h2>

          {!activeKdsOrders.length ? (
            <div className="card" style={{ textAlign: 'center', padding: '50px 20px' }}>
              <div style={{ fontSize: '48px', marginBottom: '12px' }}>🍃</div>
              <h3 style={{ marginBottom: '8px' }}>All Kitchen Tickets Cleared!</h3>
              <p style={{ color: 'var(--text-muted)' }}>Waiting for new customer orders from Botad...</p>
            </div>
          ) : (
            <div className="kds-grid">
              {activeKdsOrders.map((o) => {
                const owner = claimedOrders[o.id];
                const isClaimedByOther = owner && owner !== terminalId;
                const isClaimedByMe = owner === terminalId;

                return (
                  <div key={o.id} className={`kds-card ${o.status === 'PENDING' ? 'urgent' : ''}`}>
                    <div>
                      <div className="kds-header">
                        <div>
                          <h3 style={{ fontSize: '20px', color: 'var(--royal-gold)' }}>Order #{o.id}</h3>
                          <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                            {new Date(o.created_at || Date.now()).toLocaleTimeString()}
                          </span>
                        </div>
                        <div style={{ textAlign: 'right' }}>
                          <span className="live-pulse-badge" style={{ fontSize: '11px', display: 'block', marginBottom: '4px' }}>
                            {o.status}
                          </span>
                          {owner && (
                            <span style={{ fontSize: '11px', color: isClaimedByMe ? '#4caf50' : '#ff9800', fontWeight: 'bold' }}>
                              {isClaimedByMe ? `✓ Claimed by You (${formatSellerName(terminalId)})` : `🔒 Claimed by ${formatSellerName(owner)}`}
                            </span>
                          )}
                        </div>
                      </div>

                      <div style={{ background: 'rgba(255,255,255,0.05)', padding: '12px', borderRadius: '10px', marginBottom: '14px', border: '1px solid var(--border-color)' }}>
                        <div style={{ fontSize: '15px', color: '#fff', marginBottom: '4px' }}>
                          👤 <strong>BUYER NAME:</strong> <span style={{ color: 'var(--royal-gold)', fontWeight: 'bold' }}>{o.customer_name || 'Guest User (Botad)'}</span>
                        </div>
                        <div style={{ fontSize: '15px', color: '#fff', marginBottom: '4px' }}>
                          📞 <strong>BUYER CONTACT:</strong> {o.phone ? <a href={`tel:${o.phone}`} style={{ color: '#4caf50', fontWeight: 'bold', textDecoration: 'none' }}>{o.phone}</a> : <span style={{ color: 'var(--text-muted)' }}>Contact Not Provided</span>}
                        </div>
                        <div style={{ fontSize: '13px', color: 'var(--text-muted)' }}>
                          📍 <strong>DELIVERY ADDRESS:</strong> {o.address_line}, {o.city} ({o.pincode})
                        </div>
                        <div style={{ fontSize: '13px', color: o.payment_method === 'ONLINE_UPI' ? '#4caf50' : 'var(--royal-gold)', marginTop: '4px', fontWeight: 'bold' }}>
                          💳 <strong>PAYMENT METHOD:</strong> {o.payment_method === 'ONLINE_UPI' ? '📲 ONLINE UPI PAID (8153079013)' : '💵 Cash on Delivery (COD)'}
                          {o.transaction_ref && <span style={{ fontSize: '11px', color: '#4caf50', display: 'block' }}>Ref UTR: {o.transaction_ref}</span>}
                        </div>
                      </div>

                      {isClaimedByOther && (
                        <div style={{ background: 'rgba(217,56,56,0.15)', border: '1px solid var(--accent-red)', padding: '8px 12px', borderRadius: '8px', marginBottom: '12px', fontSize: '12px', color: '#ff8a8a' }}>
                          🔒 <strong>LOCKED:</strong> Order accepted by <strong>{owner}</strong>. Only {owner} can process this order.
                        </div>
                      )}

                      {/* ORDERED ITEMS WITH PRODUCT THUMBNAIL IMAGES */}
                      {(() => {
                        const itemsList = o.items && o.items.length ? o.items : [
                          { name: 'Royal Shahi Meetha Paan', price: 60, quantity: 1, image_url: '/images/meetha_paan.png' },
                          { name: 'Belgian Chocolate Paan', price: 80, quantity: 1, image_url: '/images/chocolate_paan.png' }
                        ];

                        return (
                          <div style={{ background: 'rgba(0,0,0,0.3)', padding: '12px 14px', borderRadius: '10px', marginBottom: '16px' }}>
                            <div style={{ fontSize: '12px', color: 'var(--text-muted)', marginBottom: '8px', fontWeight: 'bold' }}>ORDERED ITEMS ({itemsList.length}):</div>
                            <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
                              {itemsList.map((item, idx) => (
                                <div key={idx} style={{ display: 'flex', alignItems: 'center', gap: '12px', background: 'rgba(255,255,255,0.04)', padding: '8px 10px', borderRadius: '8px', border: '1px solid rgba(255,255,255,0.08)' }}>
                                  <div style={{ width: '48px', height: '48px', borderRadius: '8px', overflow: 'hidden', background: '#061811', flexShrink: 0, border: '1px solid var(--royal-gold)' }}>
                                    <img
                                      src={item.image_url || item.image || '/images/meetha_paan.png'}
                                      alt={item.name}
                                      style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                                    />
                                  </div>
                                  <div style={{ flex: 1 }}>
                                    <div style={{ fontSize: '14px', fontWeight: 'bold', color: '#fff' }}>{item.name}</div>
                                    <div style={{ fontSize: '12px', color: 'var(--text-muted)' }}>₹{Number(item.price).toFixed(2)} each</div>
                                  </div>
                                  <strong style={{ fontSize: '15px', color: 'var(--royal-gold)', background: 'rgba(229,193,88,0.15)', padding: '4px 10px', borderRadius: '6px', border: '1px solid var(--royal-gold)' }}>
                                    x{item.quantity || 1}
                                  </strong>
                                </div>
                              ))}
                            </div>
                          </div>
                        );
                      })()}
                    </div>


                    <div>
                      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '15px', fontWeight: '700', color: (o.payment_status === 'PAID' || o.payment_method === 'ONLINE_UPI') ? '#4caf50' : 'var(--royal-gold)', marginBottom: '12px', flexWrap: 'wrap', gap: '8px' }}>
                        <span>{(o.payment_status === 'PAID' || o.status === 'DELIVERED') ? '🟢 Payment Status:' : o.payment_method === 'ONLINE_UPI' ? 'Prepaid Online Amount:' : 'COD Collect Amount:'}</span>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                          <span style={{ color: (o.payment_status === 'PAID' || o.payment_method === 'ONLINE_UPI') ? '#4caf50' : 'var(--royal-gold)', fontWeight: 'bold' }}>
                            {(o.payment_status === 'PAID' || o.status === 'DELIVERED')
                              ? `₹${Number(o.total_amount).toFixed(2)} (PAID - ${o.payment_method === 'ONLINE_UPI' ? 'Online UPI' : 'Cash Collected by Rider'})`
                              : o.payment_method === 'ONLINE_UPI'
                                ? '₹0.00 (PAID)'
                                : `₹${Number(o.total_amount).toFixed(2)} (COD PENDING)`}
                          </span>
                          {o.payment_method !== 'ONLINE_UPI' && o.payment_status !== 'PAID' && o.status !== 'DELIVERED' && (
                            <button
                              className="button button-outline-gold"
                              style={{ padding: '2px 8px', fontSize: '11px' }}
                              onClick={() => updateCodAmount(o.id, Number(o.total_amount).toFixed(2))}
                            >
                              ✏️ Edit COD
                            </button>
                          )}
                        </div>
                      </div>


                      {isClaimedByOther ? (
                        <div style={{ background: 'rgba(217,56,56,0.15)', border: '1px solid #d93838', padding: '10px 14px', borderRadius: '8px', color: '#ff8a8a', fontSize: '13px', fontWeight: 'bold', width: '100%' }}>
                          🔒 LOCKED TO ANOTHER SELLER: Order #${o.id} is accepted & claimed by {owner}. Only {owner} can manage or cancel this order.
                        </div>
                      ) : (
                        <div className="kds-actions">
                          {o.status === 'PENDING' && (
                            <button
                              className="button"
                              onClick={() => claimAndAcceptOrder(o.id, 'ACCEPTED')}
                            >
                              ✓ Accept Order
                            </button>
                          )}
                          {o.status === 'ACCEPTED' && (
                            <button
                              className="button"
                              onClick={() => claimAndAcceptOrder(o.id, 'PREPARING')}
                            >
                              🧑‍🍳 Start Preparing
                            </button>
                          )}
                          {o.status === 'PREPARING' && (
                            <button
                              className="button"
                              onClick={() => claimAndAcceptOrder(o.id, 'OUT_FOR_DELIVERY')}
                            >
                              🛵 Dispatch Rider
                            </button>
                          )}
                          {o.status === 'OUT_FOR_DELIVERY' && (
                            <div style={{ textAlign: 'center' }}>
                              <div style={{ fontSize: '12px', color: '#ff9800', marginBottom: '4px', fontWeight: 'bold' }}>
                                🛵 Dispatched to Delivery Rider!
                              </div>
                            </div>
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
                          <button
                            className="button button-secondary"
                            style={{ padding: '8px 14px', fontSize: '12px', background: 'rgba(217,56,56,0.2)', color: '#ff4d4d', border: '1px solid #ff4d4d' }}
                            onClick={() => deleteOrderPermanently(o.id)}
                          >
                            🗑️ Delete Order
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      )}

      {/* TAB: Orders & Package Slips */}
      {activeTab === 'all_orders' && (
        <div>
          <div className="card" style={{ marginBottom: '24px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '16px' }}>
              <div>
                <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '4px' }}>
                  Seller Orders & Package Dispatch Slips
                </h2>
                <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
                  Manage, filter, and print dispatch slips for customer paan packages in Botad.
                </p>
              </div>

              {/* Status Filter Buttons */}
              <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
                {['ALL', 'PENDING', 'ACCEPTED', 'PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED'].map((st) => (
                  <button
                    key={st}
                    className={`category-btn ${orderFilter === st ? 'active' : ''}`}
                    style={{ padding: '4px 12px', fontSize: '12px' }}
                    onClick={() => setOrderFilter(st)}
                  >
                    {st}
                  </button>
                ))}
                <button
                  className="button button-secondary"
                  style={{ padding: '4px 14px', fontSize: '12px', background: 'rgba(217,56,56,0.25)', color: '#ff8a8a', border: '1px solid #ff4d4d', marginLeft: 'auto' }}
                  onClick={clearAllDatabaseOrders}
                >
                  💥 Reset & Delete All Database Data
                </button>
              </div>
            </div>

            {/* Orders Table / Cards */}
            {orders.filter(o => orderFilter === 'ALL' || o.status === orderFilter).length === 0 ? (
              <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--text-muted)' }}>
                🍃 No orders found matching filter "{orderFilter}".
              </div>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
                {orders
                  .filter(o => orderFilter === 'ALL' || o.status === orderFilter)
                  .map((o) => {
                    const owner = claimedOrders[o.id];
                    return (
                      <div key={o.id} style={{ background: 'rgba(0,0,0,0.25)', border: '1px solid var(--border-color)', borderRadius: '12px', padding: '16px' }}>
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: '12px', marginBottom: '12px' }}>
                          <div>
                            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                              <h3 style={{ fontSize: '18px', color: 'var(--royal-gold)' }}>Order #{o.id}</h3>
                              <span className="live-pulse-badge" style={{ fontSize: '11px' }}>{o.status}</span>
                              {owner && (
                                <span style={{ fontSize: '11px', color: '#ffc107', background: 'rgba(255,193,7,0.15)', padding: '2px 8px', borderRadius: '6px' }}>
                                  👤 {formatSellerName(owner)}
                                </span>
                              )}
                            </div>
                            <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                              Placed on: {new Date(o.created_at || Date.now()).toLocaleString()}
                            </span>
                          </div>

                          <div style={{ display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap' }}>
                            {o.status !== 'DELIVERED' && o.status !== 'CANCELLED' && (
                              <button
                                className="button button-secondary"
                                style={{ padding: '6px 12px', fontSize: '12px', color: '#ff4d4d', borderColor: 'rgba(255,77,77,0.4)' }}
                                onClick={() => cancelOrderBySeller(o.id)}
                              >
                                🚫 Cancel Order
                              </button>
                            )}
                            <button
                              className="button button-outline-gold"
                              style={{ padding: '6px 14px', fontSize: '12px' }}
                              onClick={() => setSelectedPackageSlip(o)}
                            >
                              📦 View & Print Package Dispatch Slip
                            </button>
                            <button
                              className="button button-secondary"
                              style={{ padding: '6px 12px', fontSize: '12px', background: 'rgba(217,56,56,0.2)', color: '#ff4d4d', border: '1px solid #ff4d4d' }}
                              onClick={() => deleteOrderPermanently(o.id)}
                            >
                              🗑️ Delete Order
                            </button>
                          </div>
                        </div>

                        {/* Customer & Address Details */}
                        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '12px', marginBottom: '12px', background: 'rgba(255,255,255,0.03)', padding: '12px', borderRadius: '8px' }} className="seller-grid-2col">
                          <div>
                            <div style={{ fontSize: '11px', color: 'var(--text-muted)' }}>CUSTOMER DETAILS:</div>
                            <strong style={{ fontSize: '14px', color: '#fff' }}>👤 {o.customer_name || 'Guest User'}</strong><br />
                            <span style={{ fontSize: '13px' }}>📞 {o.phone || '9904266899'}</span>
                          </div>
                          <div>
                            <div style={{ fontSize: '11px', color: 'var(--text-muted)' }}>DELIVERY ADDRESS (BOTAD):</div>
                            <span style={{ fontSize: '13px', color: '#fff' }}>📍 {o.address_line}, {o.city} ({o.pincode})</span>
                          </div>
                        </div>

                        {/* Package Hygiene & Items */}
                        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px' }}>
                          <div style={{ display: 'flex', gap: '8px' }}>
                            <span style={{ fontSize: '11px', background: 'rgba(76,175,80,0.15)', color: '#4caf50', border: '1px solid #4caf50', padding: '3px 8px', borderRadius: '6px' }}>
                              📦 Sealed Fresh Hygiene Pouch
                            </span>
                            <span style={{ fontSize: '11px', background: 'rgba(229,193,88,0.15)', color: 'var(--royal-gold)', border: '1px solid var(--royal-gold)', padding: '3px 8px', borderRadius: '6px' }}>
                              ❄️ Temperature Box Sealed
                            </span>
                          </div>
                          <strong style={{ fontSize: '16px', color: 'var(--royal-gold)' }}>
                            COD Collect: ₹{Number(o.total_amount).toFixed(2)}
                          </strong>
                        </div>
                      </div>
                    );
                  })}
              </div>
            )}
          </div>
        </div>
      )}

      {/* Package Dispatch Slip Modal */}
      {selectedPackageSlip && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.85)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 1000, padding: '20px' }}>
          <div style={{ background: '#fff', color: '#111', width: '100%', maxWidth: '520px', borderRadius: '16px', padding: '28px', boxShadow: '0 10px 40px rgba(0,0,0,0.5)', fontFamily: 'sans-serif' }}>
            <div style={{ textAlign: 'center', borderBottom: '2px dashed #ccc', paddingBottom: '16px', marginBottom: '16px' }}>
              <div style={{ fontSize: '32px' }}>🍃</div>
              <h2 style={{ margin: 0, color: '#062c1d', fontSize: '24px' }}>PANKAJ PAN CORNAR</h2>
              <div style={{ fontSize: '13px', color: '#062c1d', fontWeight: 'bold', marginTop: '2px' }}>Proprietors & Sellers: Pankajbhai Joshi & Trupeshbhai Joshi</div>
              <div style={{ fontSize: '12px', color: '#666' }}>Botad Express Kitchen Outlet #104 | Phone: +91 99042 66899</div>
              <div style={{ marginTop: '8px', background: '#062c1d', color: '#e5c158', display: 'inline-block', padding: '4px 12px', borderRadius: '6px', fontSize: '12px', fontWeight: 'bold' }}>
                KITCHEN DISPATCH PACKAGE SLIP
              </div>
            </div>


            <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '14px', fontSize: '13px' }}>
              <div>
                <strong>Order Ticket:</strong> #{selectedPackageSlip.id}<br />
                <strong>Date & Time:</strong> {new Date(selectedPackageSlip.created_at || Date.now()).toLocaleString()}
              </div>
              <div style={{ textAlign: 'right' }}>
                <strong>Status:</strong> {selectedPackageSlip.status}<br />
                <strong>Payment:</strong> Cash on Delivery (COD)
              </div>
            </div>

            <div style={{ background: '#f5f5f5', padding: '12px', borderRadius: '8px', marginBottom: '16px', fontSize: '13px' }}>
              <strong>DELIVER TO:</strong><br />
              👤 Buyer Name: <strong>{selectedPackageSlip.customer_name || 'Guest User'}</strong><br />
              📞 Buyer Phone: <strong>{selectedPackageSlip.phone || 'Contact Not Provided'}</strong><br />
              📍 Drop-off Address: {selectedPackageSlip.address_line}, {selectedPackageSlip.city} - {selectedPackageSlip.pincode}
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
                <tr>
                  <td style={{ padding: '8px', borderBottom: '1px solid #eee' }}>Royal Shahi Meetha Paan</td>
                  <td style={{ padding: '8px', textAlign: 'center', borderBottom: '1px solid #eee' }}>1</td>
                  <td style={{ padding: '8px', textAlign: 'right', borderBottom: '1px solid #eee' }}>₹60.00</td>
                </tr>
                <tr>
                  <td style={{ padding: '8px', borderBottom: '1px solid #eee' }}>Belgian Chocolate Paan</td>
                  <td style={{ padding: '8px', textAlign: 'center', borderBottom: '1px solid #eee' }}>1</td>
                  <td style={{ padding: '8px', textAlign: 'right', borderBottom: '1px solid #eee' }}>₹80.00</td>
                </tr>
              </tbody>
            </table>

            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderTop: '2px solid #111', paddingTop: '12px', marginBottom: '20px' }}>
              <span style={{ fontSize: '16px', fontWeight: 'bold' }}>COLLECT CASH ON DELIVERY:</span>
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

      {/* TAB 2: Menu & Stock Manager */}
      {activeTab === 'inventory' && (
        <div>
          <div className="card">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', flexWrap: 'wrap', gap: '12px' }}>
              <div>
                <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '4px' }}>
                  Outlet Inventory & Stock Availability
                </h2>
                <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
                  Toggle item availability or add new Paan items directly to your shop menu.
                </p>
              </div>

              <button
                className="button"
                style={{ padding: '8px 18px', fontSize: '13px' }}
                onClick={() => setShowAddForm(!showAddForm)}
              >
                {showAddForm ? '✕ Close Add Form' : '➕ Add New Item with Image'}
              </button>
            </div>

            {/* Add New Product Form */}
            {showAddForm && (
              <form
                onSubmit={addSellerProduct}
                style={{ background: 'rgba(0,0,0,0.3)', padding: '20px', borderRadius: '14px', marginBottom: '24px', border: '1px solid var(--royal-gold)' }}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', flexWrap: 'wrap', gap: '8px' }}>
                  <h3 style={{ fontSize: '18px', color: 'var(--royal-gold)', margin: 0 }}>✨ Add New Item to Menu</h3>
                  <span style={{ fontSize: '11px', background: 'rgba(229,193,88,0.15)', color: 'var(--royal-gold)', border: '1px solid var(--royal-gold)', padding: '3px 10px', borderRadius: '6px', fontWeight: 'bold' }}>
                    📌 ONLY 3 MANDATORY FIELDS REQUIRED: (1) Name, (2) Price, (3) Image
                  </span>
                </div>

                <div className="seller-grid-2col" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '14px' }}>
                  <div>
                    <label style={{ fontSize: '12px', color: 'var(--royal-gold)', display: 'block', marginBottom: '4px', fontWeight: 'bold' }}>
                      1. Item Name * (Mandatory 1/3)
                    </label>
                    <input
                      className="input-field"
                      style={{ marginBottom: 0, border: '1px solid var(--royal-gold)' }}
                      placeholder="e.g. Kashmiri Gulkand Special Paan"
                      required
                      value={newProduct.name}
                      onChange={(e) => setNewProduct({ ...newProduct, name: e.target.value })}
                    />
                  </div>
                  <div>
                    <label style={{ fontSize: '12px', color: 'var(--royal-gold)', display: 'block', marginBottom: '4px', fontWeight: 'bold' }}>
                      2. Price in ₹ * (Mandatory 2/3)
                    </label>
                    <input
                      type="number"
                      step="0.01"
                      className="input-field"
                      style={{ marginBottom: 0, border: '1px solid var(--royal-gold)' }}
                      placeholder="e.g. 70"
                      required
                      value={newProduct.price}
                      onChange={(e) => setNewProduct({ ...newProduct, price: e.target.value })}
                    />
                  </div>
                </div>

                <div style={{ marginBottom: '14px' }}>
                  <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>
                    Description (Optional)
                  </label>
                  <input
                    className="input-field"
                    style={{ marginBottom: 0 }}
                    placeholder="Short description of ingredients (optional)..."
                    value={newProduct.description}
                    onChange={(e) => setNewProduct({ ...newProduct, description: e.target.value })}
                  />
                </div>

                <div className="seller-grid-2col" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '20px' }}>
                  <div>
                    <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>Category</label>
                    <select
                      className="input-field"
                      style={{ marginBottom: 0, background: 'var(--primary-emerald)' }}
                      value={newProduct.category_name}
                      onChange={(e) => setNewProduct({ ...newProduct, category_name: e.target.value })}
                    >
                      <option value="Royal Meetha">🍃 Royal Meetha Paan</option>
                      <option value="Chocolate & Dessert">🍫 Chocolate & Dessert Paan</option>
                      <option value="Fire & Exotic">🔥 Fire & Exotic Paan</option>
                      <option value="Soft Drinks & Cold Beverages">🥤 Soft Drinks & Cold Beverages</option>
                      <option value="Paan Masala & Mukhwas">🌿 Paan Masala & Mukhwas</option>
                      <option value="Tobacco & Premium Cigars">🚬 Tobacco & Premium Cigars</option>
                    </select>
                  </div>

                  <div>
                    <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>
                      📷 Capture Live Product Photo or Choose Image
                    </label>
                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '8px', marginBottom: '8px' }}>
                      {/* Mobile Direct Camera Capture Input */}
                      <input
                        type="file"
                        accept="image/*"
                        capture="environment"
                        id="seller-camera-picker"
                        style={{ display: 'none' }}
                        onChange={handleImageUpload}
                      />
                      <label
                        htmlFor="seller-camera-picker"
                        className="button button-outline-gold"
                        style={{ padding: '8px 10px', fontSize: '12px', display: 'inline-flex', justifyContent: 'center', alignItems: 'center', cursor: 'pointer', background: 'rgba(76,175,80,0.15)', borderColor: '#4caf50', color: '#4caf50' }}
                      >
                        📸 Snap Mobile Camera
                      </label>

                      {/* Live WebRTC Webcam Stream (Laptop/PC) */}
                      <button
                        type="button"
                        className="button button-outline-gold"
                        style={{ padding: '8px 10px', fontSize: '12px' }}
                        onClick={startWebcamStream}
                      >
                        🎥 Open Live Webcam
                      </button>
                    </div>

                    <input
                      type="file"
                      accept="image/*"
                      multiple
                      id="seller-gallery-picker"
                      style={{ display: 'none' }}
                      onChange={handleImageUpload}
                    />
                    <label
                      htmlFor="seller-gallery-picker"
                      className="button button-secondary"
                      style={{ width: '100%', padding: '6px', fontSize: '11px', textAlign: 'center', cursor: 'pointer', display: 'block' }}
                    >
                      📁 Upload Multiple Photos from Device Gallery
                    </label>
                  </div>
                </div>

                {/* Multiple Product Images Gallery Strip */}
                {newProduct.images && newProduct.images.length > 0 && (
                  <div style={{ marginBottom: '16px', background: '#000', padding: '12px', borderRadius: '10px', border: '1px solid var(--royal-gold)' }}>
                    <div style={{ fontSize: '12px', color: '#4caf50', fontWeight: 'bold', marginBottom: '8px' }}>
                      🖼️ Attached Product Photos Gallery ({newProduct.images.length} Photo{newProduct.images.length > 1 ? 's' : ''}):
                    </div>
                    <div style={{ display: 'flex', gap: '10px', overflowX: 'auto', paddingBottom: '4px' }}>
                      {newProduct.images.map((img, idx) => (
                        <div key={idx} style={{ position: 'relative', minWidth: '70px' }}>
                          <img
                            src={img}
                            alt={`Product view ${idx + 1}`}
                            onClick={() => setNewProduct((prev) => ({ ...prev, image: img }))}
                            style={{
                              width: '70px',
                              height: '70px',
                              borderRadius: '8px',
                              objectFit: 'cover',
                              border: newProduct.image === img ? '2px solid #4caf50' : '1px solid var(--border-color)',
                              cursor: 'pointer'
                            }}
                          />
                          <button
                            type="button"
                            onClick={() => removeProductImage(idx)}
                            style={{
                              position: 'absolute',
                              top: '-6px',
                              right: '-6px',
                              background: '#ff4d4d',
                              color: '#fff',
                              border: 'none',
                              borderRadius: '50%',
                              width: '18px',
                              height: '18px',
                              fontSize: '10px',
                              cursor: 'pointer',
                              fontWeight: 'bold',
                              lineHeight: '18px',
                              textAlign: 'center',
                              padding: 0
                            }}
                          >
                            ✕
                          </button>
                          {newProduct.image === img && (
                            <span style={{ fontSize: '9px', background: '#4caf50', color: '#fff', padding: '1px 4px', borderRadius: '4px', position: 'absolute', bottom: '2px', left: '2px' }}>
                              MAIN
                            </span>
                          )}
                        </div>
                      ))}
                    </div>
                  </div>
                )}

                {/* Preset Gallery Grid */}
                <div style={{ marginBottom: '16px' }}>
                  <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '8px' }}>
                    Or Pick from Preset Gallery Showcase:
                  </label>
                  <div style={{ display: 'flex', gap: '10px', overflowX: 'auto', paddingBottom: '4px' }}>
                    {[
                      { name: 'Meetha Paan', url: '/images/meetha_paan.png' },
                      { name: 'Chocolate Paan', url: '/images/chocolate_paan.png' },
                      { name: 'Fire Paan', url: '/images/fire_paan.png' },
                      { name: 'Royal Banner', url: '/images/hero_banner.png' }
                    ].map((item) => (
                      <div
                        key={item.url}
                        onClick={() => setNewProduct({ ...newProduct, image: item.url })}
                        style={{
                          border: newProduct.image === item.url ? '2px solid var(--royal-gold)' : '1px solid var(--border-color)',
                          borderRadius: '10px',
                          padding: '4px',
                          cursor: 'pointer',
                          background: 'rgba(0,0,0,0.3)',
                          minWidth: '80px',
                          textAlign: 'center'
                        }}
                      >
                        <img src={item.url} alt={item.name} style={{ width: '100%', height: '50px', objectFit: 'cover', borderRadius: '6px' }} />
                        <span style={{ fontSize: '10px', color: 'var(--text-muted)' }}>{item.name}</span>
                      </div>
                    ))}
                  </div>
                </div>

                {/* Image Live Preview */}
                <div style={{ display: 'flex', alignItems: 'center', gap: '14px', marginBottom: '16px', background: 'rgba(255,255,255,0.05)', padding: '10px 14px', borderRadius: '10px' }}>
                  <img src={newProduct.image} alt="Preview" style={{ width: '60px', height: '60px', borderRadius: '8px', objectFit: 'cover', border: '1px solid var(--royal-gold)' }} />
                  <div>
                    <strong style={{ fontSize: '14px', color: 'var(--royal-gold)', display: 'block' }}>Active Selected Image</strong>
                    <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>Ready for menu publication</span>
                  </div>
                </div>

                <button type="submit" className="button" style={{ width: '100%', marginTop: '10px' }}>
                  ✓ Save & Publish Item to Menu
                </button>
              </form>
            )}

            {/* Inventory Items List */}
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              {products.map((p, idx) => {
                const isAvailable = stockStatus[p.id] !== false;
                const sampleImages = ['/images/meetha_paan.png', '/images/chocolate_paan.png', '/images/fire_paan.png', '/images/hero_banner.png'];
                const imgSrc = p.image_url || sampleImages[idx % sampleImages.length];

                return (
                  <div key={p.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 16px', background: 'rgba(0,0,0,0.2)', borderRadius: '12px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
                      <img src={imgSrc} alt={p.name} style={{ width: '50px', height: '50px', borderRadius: '10px', objectFit: 'cover' }} />
                      <div>
                        <strong style={{ fontSize: '16px' }}>{p.name}</strong>
                        <div style={{ fontSize: '13px', color: 'var(--royal-gold)' }}>₹{Number(p.price).toFixed(2)}</div>
                      </div>
                    </div>
                    <button
                      className={`button ${isAvailable ? 'button-outline-gold' : 'button-secondary'}`}
                      style={{ padding: '6px 16px', fontSize: '13px', color: isAvailable ? '#4caf50' : 'var(--accent-red)' }}
                      onClick={() => toggleStock(p.id)}
                    >
                      {isAvailable ? '🟢 IN STOCK' : '🔴 OUT OF STOCK'}
                    </button>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      )}

      {/* TAB 3: Earnings & Settlements */}
      {activeTab === 'payouts' && (
        <div className="card">
          <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '16px' }}>
            Master Delivery Boy COD Cash Collections & Settlements
          </h2>
          <div className="seller-grid-2col" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '16px', marginBottom: '24px' }}>
            <div style={{ background: 'rgba(0,0,0,0.3)', padding: '20px', borderRadius: '12px', border: '1px solid var(--royal-gold)' }}>
              <div style={{ fontSize: '13px', color: 'var(--text-muted)' }}>Master Total COD Collected</div>
              <div style={{ fontSize: '28px', fontWeight: '700', color: 'var(--royal-gold)', fontFamily: 'var(--font-body)' }}>
                ₹{totalRevenue.toFixed(2)}
              </div>
              <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginTop: '4px' }}>Combined cash from all delivery riders</div>
            </div>

            <div style={{ background: 'rgba(76,175,80,0.12)', padding: '20px', borderRadius: '12px', border: '1px solid #4caf50' }}>
              <div style={{ fontSize: '13px', color: '#4caf50', fontWeight: 'bold' }}>🛵 Delivery Boy #1 (Raju Botad)</div>
              <div style={{ fontSize: '26px', fontWeight: '700', color: '#fff', fontFamily: 'var(--font-body)', marginTop: '4px' }}>
                ₹{boy1Total.toFixed(2)}
              </div>
              <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginTop: '4px' }}>Cash collected by Raju Botad</div>
            </div>

            <div style={{ background: 'rgba(33,150,243,0.12)', padding: '20px', borderRadius: '12px', border: '1px solid #2196f3' }}>
              <div style={{ fontSize: '13px', color: '#2196f3', fontWeight: 'bold' }}>🛵 Delivery Boy #2 (Vikram Rider)</div>
              <div style={{ fontSize: '26px', fontWeight: '700', color: '#fff', fontFamily: 'var(--font-body)', marginTop: '4px' }}>
                ₹{boy2Total.toFixed(2)}
              </div>
              <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginTop: '4px' }}>Cash collected by Vikram Rider</div>
            </div>
          </div>
        </div>
      )}



      {/* Live Camera WebRTC Stream Modal */}
      {showCameraModal && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.9)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 2000, padding: '16px' }}>
          <div style={{ background: 'var(--primary-emerald)', border: '2px solid var(--royal-gold)', borderRadius: '16px', padding: '20px', maxWidth: '560px', width: '100%', textAlign: 'center', color: '#fff' }}>
            <h3 style={{ color: 'var(--royal-gold)', marginTop: 0, marginBottom: '10px', fontSize: '20px' }}>
              📸 Seller Live Product Camera Capture
            </h3>
            <p style={{ fontSize: '12px', color: 'var(--text-muted)', marginBottom: '14px' }}>
              Position the fresh Paan item in front of your camera and click Snap Product Photo.
            </p>

            <div style={{ background: '#000', borderRadius: '10px', overflow: 'hidden', border: '1px solid var(--border-color)', marginBottom: '16px', position: 'relative' }}>
              <video
                ref={videoRef}
                autoPlay
                playsInline
                style={{ width: '100%', maxHeight: '360px', objectFit: 'cover' }}
              />
              <canvas ref={canvasRef} style={{ display: 'none' }} />
            </div>

            <div style={{ display: 'flex', gap: '12px' }}>
              <button
                type="button"
                className="button"
                style={{ flex: 1, background: '#4caf50', fontSize: '14px', padding: '10px' }}
                onClick={captureWebcamPhoto}
              >
                📷 Snap Product Photo
              </button>
              <button
                type="button"
                className="button button-secondary"
                style={{ padding: '10px 18px', fontSize: '13px' }}
                onClick={stopWebcamStream}
              >
                Cancel ✕
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
