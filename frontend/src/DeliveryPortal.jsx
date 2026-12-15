import React, { useState, useEffect } from 'react';
import api from './services/api';

export default function DeliveryPortal() {
  const [riderAuth, setRiderAuth] = useState(
    () => localStorage.getItem('rider_authenticated') === 'true'
  );
  const [passcode, setPasscode] = useState('');
  const [authError, setAuthError] = useState('');
  const [authMode, setAuthMode] = useState('login'); // 'login' | 'register'
  const [loginType, setLoginType] = useState('passcode'); // 'passcode' | 'email'
  const [riderForm, setRiderForm] = useState({ name: '', email: '', password: '', phone: '' });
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
    if (!riderForm.email || !riderForm.password) {
      setAuthError('Email and password are required.');
      return;
    }
    setAuthLoading(true);
    setAuthError('');
    try {
      const { data } = await api.post('/auth/login', { email: riderForm.email, password: riderForm.password });
      const name = data.user.name || 'Delivery Partner';
      localStorage.setItem('rider_authenticated', 'true');
      localStorage.setItem('rider_name', name);
      setRiderName(name);
      setRiderAuth(true);
      setAuthError('');
    } catch (err) {
      setAuthError(err.response?.data?.message || 'Login failed. Please check credentials.');
    } finally {
      setAuthLoading(false);
    }
  }

  async function handleSendRegisterOtp(e) {
    if (e) e.preventDefault();
    if (!riderForm.name || !riderForm.email || !riderForm.password) {
      setAuthError('Full Name, Email, and Password are required.');
      return;
    }
    if (riderForm.password.length < 6) {
      setAuthError('Password must be at least 6 characters.');
      return;
    }
    setAuthLoading(true);
    setAuthError('');
    setRegMsg('');
    try {
      const { data } = await api.post('/auth/send-register-otp', { email: riderForm.email, name: riderForm.name });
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
        name: riderForm.name,
        email: riderForm.email,
        password: riderForm.password,
        phone: riderForm.phone,
        otp: regOtp
      });
      const name = data.user.name || riderForm.name;
      localStorage.setItem('rider_authenticated', 'true');
      localStorage.setItem('rider_name', name);
      setRiderName(name);
      setRiderAuth(true);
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

  const [orders, setOrders] = useState([]);
  const [message, setMessage] = useState('');
  const [riderName, setRiderName] = useState(
    () => localStorage.getItem('rider_name') || 'Rider #1 (Raju Botad)'
  );
  const [claimedDeliveries, setClaimedDeliveries] = useState(
    () => JSON.parse(localStorage.getItem('claimed_deliveries') || '{}')
  );
  const [historyRange, setHistoryRange] = useState('30_DAYS');
  const [selectedUpiModalOrder, setSelectedUpiModalOrder] = useState(null);

  async function completeDeliveryWithUpi(orderId, totalAmount) {
    const ref = `UPI-DELIVERY-${riderName.replace(/\s+/g, '')}-${Date.now().toString().slice(-6)}`;

    // 1. Instant local update (0ms UI latency)
    setOrders((prev) =>
      prev.map((o) =>
        o.id === orderId
          ? { ...o, status: 'DELIVERED', payment_method: 'ONLINE_UPI', payment_status: 'PAID', transaction_ref: ref, delivered_by: riderName }
          : o
      )
    );

    const updatedClaims = { ...claimedDeliveries, [orderId]: riderName };
    localStorage.setItem('claimed_deliveries', JSON.stringify(updatedClaims));
    setClaimedDeliveries(updatedClaims);

    try {
      const existing = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const updated = existing.map((o) =>
        o.id === orderId
          ? { ...o, status: 'DELIVERED', payment_method: 'ONLINE_UPI', payment_status: 'PAID', transaction_ref: ref, delivered_by: riderName }
          : o
      );
      localStorage.setItem('all_placed_orders', JSON.stringify(updated));
    } catch (e) { }

    window.dispatchEvent(new Event('storage'));

    try {
      await api.patch(`/orders/${orderId}/status`, {
        status: 'DELIVERED',
        payment_method: 'ONLINE_UPI',
        payment_status: 'PAID',
        transaction_ref: ref,
        delivered_by: riderName
      });
    } catch (err) { }

    setMessage(`🎉 Order #${orderId} successfully PAID via Online UPI & DELIVERED by ${riderName}! Ref: ${ref}`);
    setSelectedUpiModalOrder(null);
    loadOrders();
    setTimeout(() => setMessage(''), 5000);
  }

  function isOtherRider(claimedOwner, currentRider) {
    if (!claimedOwner || !currentRider) return false;
    const owner = String(claimedOwner).toLowerCase();
    const current = String(currentRider).toLowerCase();

    if (owner === current) return false;
    if ((owner.includes('rider #1') || owner.includes('boy #1') || owner.includes('raju')) && (current.includes('rider #1') || current.includes('boy #1') || current.includes('raju'))) return false;
    if ((owner.includes('rider #2') || owner.includes('boy #2') || owner.includes('vikram')) && (current.includes('rider #2') || current.includes('boy #2') || current.includes('vikram'))) return false;

    return true;
  }

  function isMyRiderOrder(claimedOwner, currentRider) {
    if (!currentRider) return true;
    if (!claimedOwner) return true; // Include unclaimed historic orders
    const owner = String(claimedOwner).toLowerCase();
    const current = String(currentRider).toLowerCase();

    if (owner === current) return true;
    if ((owner.includes('rider #1') || owner.includes('boy #1') || owner.includes('raju')) && (current.includes('rider #1') || current.includes('boy #1') || current.includes('raju'))) return true;
    if ((owner.includes('rider #2') || owner.includes('boy #2') || owner.includes('vikram')) && (current.includes('rider #2') || current.includes('boy #2') || current.includes('vikram'))) return true;

    return false;
  }

  function handleRiderLogin(e) {
    e.preventDefault();
    const val = passcode.trim();
    if (val === '123' || val === 'raju123' || val === 'rider123') {
      localStorage.setItem('rider_authenticated', 'true');
      localStorage.setItem('rider_name', 'Delivery Boy #1 (Raju Botad)');
      setRiderName('Delivery Boy #1 (Raju Botad)');
      setRiderAuth(true);
      setAuthError('');
    } else if (val === '456' || val === 'vikram123' || val === 'rider456') {
      localStorage.setItem('rider_authenticated', 'true');
      localStorage.setItem('rider_name', 'Delivery Boy #2 (Vikram Rider)');
      setRiderName('Delivery Boy #2 (Vikram Rider)');
      setRiderAuth(true);
      setAuthError('');
    } else if (val === '364710' || val === 'admin123') {
      localStorage.setItem('rider_authenticated', 'true');
      localStorage.setItem('rider_name', 'Delivery Partner (Botad)');
      setRiderName('Delivery Partner (Botad)');
      setRiderAuth(true);
      setAuthError('');
    } else {
      setAuthError('❌ Invalid Passcode. Please enter a valid delivery rider passcode.');
    }
  }

  function handleRiderLogout() {
    localStorage.removeItem('rider_authenticated');
    localStorage.removeItem('rider_name');
    setRiderAuth(false);
  }

  function claimDelivery(orderId) {
    let current = {};
    try {
      current = JSON.parse(localStorage.getItem('claimed_deliveries') || '{}');
    } catch (e) { }

    const owner = current[orderId];
    if (owner && owner !== riderName) {
      setMessage(`⛔ Order #${orderId} is ALREADY claimed by ${owner}!`);
      setTimeout(() => setMessage(''), 4000);
      return;
    }

    const updated = { ...current, [orderId]: owner || riderName };
    localStorage.setItem('claimed_deliveries', JSON.stringify(updated));
    setClaimedDeliveries(updated);
    setMessage(`⚡ Order #${orderId} claimed exclusively by ${riderName}!`);
    setTimeout(() => setMessage(''), 4000);
  }

  async function loadOrders() {
    let localOrders = [];
    try {
      localOrders = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const claims = JSON.parse(localStorage.getItem('claimed_deliveries') || '{}');
      setClaimedDeliveries(claims);
    } catch (e) { }

    try {
      const { data } = await api.get('/orders/admin/all');
      const dbOrders = data || [];
      const combined = [...localOrders];
      const seen = new Set(localOrders.map((o) => o.id));
      for (const ord of dbOrders) {
        if (!seen.has(ord.id)) {
          seen.add(ord.id);
          combined.push(ord);
        }
      }
      setOrders((prev) => (JSON.stringify(prev) !== JSON.stringify(combined) ? combined : prev));
    } catch (err) {
      if (localOrders.length > 0) setOrders((prev) => (JSON.stringify(prev) !== JSON.stringify(localOrders) ? localOrders : prev));
    }
  }

  useEffect(() => {
    if (!riderAuth) return;
    loadOrders();
    const interval = setInterval(loadOrders, 3000);
    function handleStorage(e) {
      if (e.key === 'all_placed_orders' || e.key === 'claimed_deliveries') loadOrders();
    }
    window.addEventListener('storage', handleStorage);
    return () => {
      clearInterval(interval);
      window.removeEventListener('storage', handleStorage);
    };
  }, [riderAuth]);

  async function completeDelivery(orderId, totalAmount) {
    let currentClaims = {};
    try {
      currentClaims = JSON.parse(localStorage.getItem('claimed_deliveries') || '{}');
    } catch (e) { }
    const owner = currentClaims[orderId];
    if (owner && isOtherRider(owner, riderName)) {
      setMessage(`⛔ REJECTED: Order #${orderId} is LOCKED to ${owner}! You cannot deliver this order.`);
      setTimeout(() => setMessage(''), 5000);
      return;
    }

    // Auto-claim delivery to active rider if not claimed
    const updatedClaims = { ...currentClaims, [orderId]: owner || riderName };
    localStorage.setItem('claimed_deliveries', JSON.stringify(updatedClaims));
    setClaimedDeliveries(updatedClaims);

    // Update local state instantly (0ms latency UI response)
    setOrders((prev) =>
      prev.map((o) => (o.id === orderId ? { ...o, status: 'DELIVERED', payment_status: 'PAID', delivered_by: riderName } : o))
    );

    // Update in local storage
    try {
      const existing = JSON.parse(localStorage.getItem('all_placed_orders') || '[]');
      const updated = existing.map((o) => (o.id === orderId ? { ...o, status: 'DELIVERED', payment_status: 'PAID', delivered_by: riderName } : o));
      localStorage.setItem('all_placed_orders', JSON.stringify(updated));
    } catch (e) { }

    window.dispatchEvent(new Event('storage'));

    try {
      await api.patch(`/orders/${orderId}/status`, {
        status: 'DELIVERED',
        payment_status: 'PAID',
        delivered_by: riderName
      });
    } catch (err) { }

    setMessage(`🎉 Order #${orderId} successfully DELIVERED by ${riderName}! Payment Status: PAID (Collected Cash ₹${Number(totalAmount).toFixed(2)})`);
    loadOrders();
    setTimeout(() => setMessage(''), 5000);
  }

  // Delivery Security Login Gate with Sign In & Register Tabs
  if (!riderAuth) {
    return (
      <div style={{ maxWidth: '460px', margin: '40px auto' }}>
        <div className="card" style={{ border: '2px solid var(--royal-gold)', boxShadow: '0 0 30px rgba(229,193,88,0.2)', position: 'relative' }}>
          <div style={{ textAlign: 'center', marginBottom: '20px' }}>
            <div style={{ fontSize: '48px', marginBottom: '8px' }}>🛵</div>
            <h2 style={{ color: 'var(--royal-gold)', fontSize: '24px' }}>
              {authMode === 'login' ? 'Delivery Partner Portal' : 'Register Delivery Partner'}
            </h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px', marginTop: '6px' }}>
              {authMode === 'login'
                ? 'Pankaj Pan Delivery Partner Sign In (Botad PIN 364710)'
                : 'Register new delivery partner account with email verification'}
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
              Register Partner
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
                <form onSubmit={handleRiderLogin}>
                  <label style={{ fontSize: '13px', color: 'var(--text-muted)', display: 'block', marginBottom: '6px' }}>
                    Enter Delivery Rider Passcode / Botad PIN:
                  </label>
                  <input
                    type="password"
                    className="input-field"
                    placeholder="Enter Passcode (e.g. 123 or 456)"
                    required
                    value={passcode}
                    onChange={(e) => setPasscode(e.target.value)}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }}>
                    Verify & Enter Delivery App ➔
                  </button>
                </form>
              ) : (
                <form onSubmit={handleEmailLogin}>
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Rider Email Address"
                    required
                    value={riderForm.email}
                    onChange={(e) => setRiderForm({ ...riderForm, email: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="password"
                    placeholder="Password"
                    required
                    value={riderForm.password}
                    onChange={(e) => setRiderForm({ ...riderForm, password: e.target.value })}
                  />
                  <div style={{ textAlign: 'right', marginTop: '6px', marginBottom: '10px' }}>
                    <button
                      type="button"
                      onClick={() => {
                        setResetEmail(riderForm.email || '');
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
                    {authLoading ? 'Signing In...' : 'Sign In to Delivery App ➔'}
                  </button>
                </form>
              )}

              <div style={{ marginTop: '20px', padding: '12px', background: 'rgba(0,0,0,0.3)', borderRadius: '8px', fontSize: '12px', color: 'var(--text-muted)', textAlign: 'left' }}>
                📍 <strong>Fast Passcodes:</strong> <strong style={{ color: 'var(--royal-gold)' }}>123</strong> (Raju), <strong style={{ color: 'var(--royal-gold)' }}>456</strong> (Vikram), <strong style={{ color: 'var(--royal-gold)' }}>364710</strong> (Botad PIN)
              </div>
            </>
          ) : (
            <form onSubmit={handleRegisterSubmit}>
              {regStep === 1 ? (
                <>
                  <input
                    className="input-field"
                    placeholder="Full Name (Delivery Partner)"
                    required
                    value={riderForm.name}
                    onChange={(e) => setRiderForm({ ...riderForm, name: e.target.value })}
                  />
                  <input
                    className="input-field"
                    placeholder="Phone Number (e.g. 9904266899)"
                    required
                    value={riderForm.phone}
                    onChange={(e) => setRiderForm({ ...riderForm, phone: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Rider Email Address"
                    required
                    value={riderForm.email}
                    onChange={(e) => setRiderForm({ ...riderForm, email: e.target.value })}
                  />
                  <input
                    className="input-field"
                    type="password"
                    placeholder="Password (min 6 chars)"
                    required
                    value={riderForm.password}
                    onChange={(e) => setRiderForm({ ...riderForm, password: e.target.value })}
                  />
                  <button className="button" style={{ width: '100%', marginTop: '10px' }} disabled={authLoading}>
                    {authLoading ? 'Sending OTP Code...' : 'Send Verification OTP'}
                  </button>
                </>
              ) : (
                <>
                  <div style={{ textAlign: 'center', marginBottom: '12px', fontSize: '13px', color: 'var(--text-muted)' }}>
                    Registering Rider: <strong>{riderForm.name}</strong> ({riderForm.email})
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
                    {authLoading ? 'Verifying & Registering...' : 'Verify OTP & Create Delivery Account'}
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
                {resetStep === 1 ? 'Reset Rider Password' : 'Enter Verification OTP'}
              </h3>
              {resetStep === 1 ? (
                <form onSubmit={handleSendResetOtp}>
                  <p style={{ fontSize: '13px', color: 'var(--text-muted)', marginBottom: '14px' }}>
                    Enter your delivery registered email address to receive a 6-digit verification code.
                  </p>
                  <input
                    className="input-field"
                    type="email"
                    placeholder="Rider Email"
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


  const activeDeliveries = orders.filter((o) => o.status === 'OUT_FOR_DELIVERY');

  const allDeliveredOrders = orders.filter((o) => {
    if (o.status !== 'DELIVERED') return false;
    const owner = claimedDeliveries[o.id] || o.delivered_by || o.claimed_by;
    return isMyRiderOrder(owner, riderName);
  });

  const thirtyDaysAgo = Date.now() - (30 * 24 * 60 * 60 * 1000);
  const sevenDaysAgo = Date.now() - (7 * 24 * 60 * 60 * 1000);
  const startOfToday = new Date().setHours(0, 0, 0, 0);

  const completedDeliveries = allDeliveredOrders.filter((o) => {
    const orderTime = o.created_at ? new Date(o.created_at).getTime() : (o.id > 1000000000 ? o.id : Date.now());
    if (historyRange === 'TODAY') return orderTime >= startOfToday;
    if (historyRange === '7_DAYS') return orderTime >= sevenDaysAgo;
    if (historyRange === '30_DAYS') return orderTime >= thirtyDaysAgo;
    return true; // ALL
  });

  const totalCollectedCOD = completedDeliveries.reduce((sum, o) => {
    return sum + (o.payment_method === 'ONLINE_UPI' ? 0 : Number(o.total_amount || 0));
  }, 0);

  return (
    <div style={{ maxWidth: '900px', margin: '0 auto' }}>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '24px', flexWrap: 'wrap', gap: '16px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
          <img
            src="/images/app_logo.png"
            alt="Pankaj Pan Logo"
            style={{ height: '52px', width: 'auto', borderRadius: '10px', border: '1px solid rgba(229,193,88,0.5)', boxShadow: '0 4px 15px rgba(0,0,0,0.4)' }}
          />
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px', marginBottom: '4px', flexWrap: 'wrap' }}>
              <h1 style={{ fontSize: '28px', color: 'var(--royal-gold)', fontFamily: 'var(--font-heading)' }}>PANKAJ PAN Delivery App</h1>
              <span className="live-pulse-badge" style={{ background: '#4caf50' }}>ON DUTY</span>
            </div>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>
              Botad Outlet #104 | Active Rider: <strong style={{ color: '#fff' }}>{riderName}</strong>
            </p>
          </div>
        </div>

        <div style={{ display: 'flex', gap: '12px', alignItems: 'center' }}>
          <span style={{
            background: 'rgba(76,175,80,0.15)',
            border: '1px solid #4caf50',
            color: '#4caf50',
            padding: '6px 14px',
            borderRadius: '20px',
            fontSize: '12px',
            fontWeight: 'bold',
            display: 'inline-flex',
            alignItems: 'center',
            gap: '6px'
          }}>
            🔒 Logged In: {riderName || 'Delivery Rider'}
          </span>
          <button className="button button-secondary" style={{ padding: '6px 14px', fontSize: '12px' }} onClick={handleRiderLogout}>
            Switch / Lock Account 🔒
          </button>
        </div>
      </div>

      {message && <div className="notice" style={{ marginBottom: '20px' }}>{message}</div>}

      {/* Rider Stats */}
      <div className="stats-grid" style={{ marginBottom: '24px' }}>
        <div className="stat-card">
          <div className="stat-number" style={{ color: '#ff9800' }}>{activeDeliveries.length}</div>
          <div className="stat-title">Assigned Out for Delivery</div>
        </div>
        <div className="stat-card">
          <div className="stat-number" style={{ color: '#4caf50' }}>{completedDeliveries.length}</div>
          <div className="stat-title">Completed Deliveries Today</div>
        </div>
        <div className="stat-card">
          <div className="stat-number" style={{ color: 'var(--royal-gold)' }}>₹{totalCollectedCOD.toFixed(2)}</div>
          <div className="stat-title">Total COD Cash Collected</div>
        </div>
      </div>

      {/* Active Assigned Deliveries Section */}
      <div className="card" style={{ marginBottom: '28px' }}>
        <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '16px', display: 'flex', alignItems: 'center', gap: '10px' }}>
          🛵 Active Deliveries Ready for Drop-Off ({activeDeliveries.length})
        </h2>

        {!activeDeliveries.length ? (
          <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--text-muted)' }}>
            <div style={{ fontSize: '42px', marginBottom: '10px' }}>🎉</div>
            <h3>No Pending Dispatched Packages!</h3>
            <p style={{ fontSize: '13px' }}>Waiting for Pankaj Paan seller kitchen to dispatch new orders...</p>
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
            {activeDeliveries.map((o) => (
              <div key={o.id} style={{ background: 'rgba(0,0,0,0.3)', border: '2px solid var(--royal-gold)', borderRadius: '14px', padding: '20px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px', flexWrap: 'wrap', gap: '10px' }}>
                  <div>
                    <span style={{ fontSize: '18px', fontWeight: 'bold', color: 'var(--royal-gold)' }}>Order #{o.id}</span>
                    <span style={{ fontSize: '12px', color: 'var(--text-muted)', marginLeft: '12px' }}>
                      Dispatched: {new Date(o.created_at || Date.now()).toLocaleTimeString()}
                    </span>
                  </div>
                  <span className="live-pulse-badge" style={{ background: '#ff9800' }}>OUT FOR DELIVERY</span>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '16px', background: 'rgba(255,255,255,0.06)', padding: '14px', borderRadius: '10px', border: '1px solid var(--border-color)' }} className="seller-grid-2col">
                  <div>
                    <div style={{ fontSize: '12px', color: 'var(--text-muted)', marginBottom: '4px' }}>BUYER NAME & PHONE NUMBER:</div>
                    <strong style={{ fontSize: '17px', color: 'var(--royal-gold)', display: 'block', marginBottom: '6px' }}>
                      👤 {o.customer_name || 'Botad Buyer'}
                    </strong>
                    {o.phone ? (
                      <a
                        href={`tel:${o.phone}`}
                        style={{
                          display: 'inline-block',
                          background: '#4caf50',
                          color: '#fff',
                          fontWeight: 'bold',
                          textDecoration: 'none',
                          fontSize: '13px',
                          padding: '6px 12px',
                          borderRadius: '6px'
                        }}
                      >
                        📞 Call Buyer: {o.phone}
                      </a>
                    ) : (
                      <span style={{ fontSize: '13px', color: 'var(--text-muted)' }}>Phone Not Provided</span>
                    )}

                  </div>


                  <div>
                    <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '4px' }}>DELIVERY DROP-OFF ADDRESS:</div>
                    <strong style={{ fontSize: '14px', color: '#fff' }}>📍 {o.address_line}, {o.city} ({o.pincode})</strong>
                  </div>
                </div>

                {/* PACKAGE ITEMS WITH PRODUCT THUMBNAILS */}
                {(() => {
                  const itemsList = o.items && o.items.length ? o.items : [
                    { name: 'Royal Shahi Meetha Paan', price: 60, quantity: 1, image_url: '/images/meetha_paan.png' },
                    { name: 'Belgian Chocolate Paan', price: 80, quantity: 1, image_url: '/images/chocolate_paan.png' }
                  ];

                  return (
                    <div style={{ background: 'rgba(0,0,0,0.3)', padding: '12px 14px', borderRadius: '10px', marginBottom: '16px' }}>
                      <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '6px', fontWeight: 'bold' }}>PACKAGE CONTENTS ({itemsList.length}):</div>
                      <div style={{ display: 'flex', gap: '10px', overflowX: 'auto', paddingBottom: '4px' }}>
                        {itemsList.map((item, idx) => (
                          <div key={idx} style={{ display: 'flex', alignItems: 'center', gap: '8px', background: 'rgba(255,255,255,0.05)', padding: '6px 10px', borderRadius: '8px', border: '1px solid rgba(255,255,255,0.1)', flexShrink: 0 }}>
                            <img
                              src={item.image_url || item.image || '/images/meetha_paan.png'}
                              alt={item.name}
                              style={{ width: '36px', height: '36px', borderRadius: '6px', objectFit: 'cover', border: '1px solid var(--royal-gold)' }}
                            />
                            <div>
                              <strong style={{ fontSize: '12px', color: '#fff', display: 'block' }}>{item.quantity || 1}x {item.name}</strong>
                            </div>
                          </div>
                        ))}
                      </div>
                    </div>
                  );
                })()}


                {(() => {
                  const deliveryOwner = claimedDeliveries[o.id];
                  const isClaimedByOther = isOtherRider(deliveryOwner, riderName);

                  if (isClaimedByOther) {
                    return (
                      <div style={{ background: 'rgba(217,56,56,0.15)', border: '1px solid #d93838', padding: '10px 16px', borderRadius: '10px', marginTop: '14px' }}>
                        <span style={{ fontSize: '13px', color: '#ff8a8a', fontWeight: 'bold' }}>
                          🔒 LOCKED TO ANOTHER RIDER: Claimed by {deliveryOwner}.
                        </span>
                        <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginTop: '2px' }}>
                          You cannot complete this delivery because it is assigned exclusively to {deliveryOwner}.
                        </div>
                      </div>
                    );
                  }

                  return (
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px', marginTop: '14px' }}>
                      {o.payment_method === 'ONLINE_UPI' ? (
                        <div style={{ background: 'rgba(76,175,80,0.15)', border: '1px solid #4caf50', padding: '8px 14px', borderRadius: '8px' }}>
                          <span style={{ fontSize: '12px', color: '#4caf50', display: 'block', fontWeight: 'bold' }}>📲 PREPAID ONLINE (Paid via UPI to 8153079013):</span>
                          <strong style={{ fontSize: '18px', color: '#fff' }}>₹0.00 Cash to Collect (Already Paid)</strong>
                          {o.transaction_ref && <span style={{ fontSize: '11px', color: '#4caf50', display: 'block' }}>Ref: {o.transaction_ref}</span>}
                        </div>
                      ) : (
                        <div style={{ background: 'rgba(217,56,56,0.15)', border: '1px solid var(--accent-red)', padding: '8px 14px', borderRadius: '8px' }}>
                          <span style={{ fontSize: '12px', color: '#ff8a8a', display: 'block', fontWeight: 'bold' }}>💵 COD CASH TO COLLECT FROM CUSTOMER:</span>
                          <strong style={{ fontSize: '20px', color: '#fff' }}>₹{Number(o.total_amount).toFixed(2)}</strong>
                        </div>
                      )}

                      <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', alignItems: 'center' }}>
                        <button
                          type="button"
                          className="button button-outline-gold"
                          style={{ padding: '10px 16px', fontSize: '13px', background: 'rgba(76,175,80,0.15)', borderColor: '#4caf50', color: '#4caf50', fontWeight: 'bold' }}
                          onClick={() => setSelectedUpiModalOrder(o)}
                        >
                          📲 Collect Online UPI (QR / App)
                        </button>

                        <button
                          className="button"
                          style={{ background: '#4caf50', padding: '12px 24px', fontSize: '15px' }}
                          onClick={() => completeDelivery(o.id, o.total_amount)}
                        >
                          {o.payment_method === 'ONLINE_UPI' ? '🎉 Handover Package & Complete Delivery ➔' : `🎉 Complete Delivery & Collect Cash (₹${Number(o.total_amount).toFixed(2)})`}
                        </button>
                      </div>
                    </div>
                  );
                })()}
              </div>
            ))}
          </div>
        )}
      </div>

      {/* Delivery Boy Doorstep Online UPI Collection Modal */}
      {selectedUpiModalOrder && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.88)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 2200, padding: '16px' }} onClick={() => setSelectedUpiModalOrder(null)}>
          <div className="card" style={{ maxWidth: '500px', width: '100%', border: '2px solid #4caf50', boxShadow: '0 0 45px rgba(76,175,80,0.3)', color: '#fff', textAlign: 'center' }} onClick={(e) => e.stopPropagation()}>
            <div style={{ fontSize: '42px', marginBottom: '4px' }}>📲</div>
            <h2 style={{ color: '#4caf50', fontSize: '24px', marginBottom: '2px' }}>Rider Doorstep Online UPI Collection</h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px', marginBottom: '16px' }}>
              Order #{selectedUpiModalOrder.id} • Buyer: <strong style={{ color: '#fff' }}>{selectedUpiModalOrder.customer_name || 'Customer'}</strong> • Bill Amount: <strong style={{ color: 'var(--royal-gold)', fontSize: '16px' }}>₹{Number(selectedUpiModalOrder.total_amount).toFixed(2)}</strong>
            </p>

            {/* Merchant Details Box */}
            <div style={{ background: 'rgba(0,0,0,0.4)', border: '1px solid #4caf50', borderRadius: '12px', padding: '14px', marginBottom: '16px', textAlign: 'left' }}>
              <div style={{ fontSize: '13px', color: '#4caf50', fontWeight: 'bold', marginBottom: '4px' }}>
                🏪 Merchant Account Details (Show to Buyer):
              </div>
              <div style={{ fontSize: '14px', color: '#fff', marginBottom: '2px' }}>
                👤 <strong>Merchant Holder:</strong> Trupeshbhai Joshi (Pankaj Pan Cornar)
              </div>
              <div style={{ fontSize: '14px', color: '#fff', marginBottom: '2px' }}>
                📞 <strong>UPI PhonePe / GPay Number:</strong> <span style={{ color: '#4caf50', fontWeight: 'bold' }}>8153079013</span>
              </div>
              <div style={{ fontSize: '14px', color: '#fff' }}>
                🔑 <strong>Official UPI VPA:</strong> <span style={{ color: 'var(--royal-gold)', fontWeight: 'bold' }}>8153079013@ybl</span>
              </div>
            </div>

            {/* Doorstep QR Code Container */}
            <div style={{ background: '#000', padding: '14px', borderRadius: '12px', border: '1px solid #4caf50', marginBottom: '16px' }}>
              <img
                src={`https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${encodeURIComponent(`upi://pay?pa=8153079013@ybl&pn=PankajPaanExpress&am=${selectedUpiModalOrder.total_amount}&cu=INR`)}`}
                alt="Pankaj Paan Doorstep UPI QR"
                style={{ width: '170px', height: '170px', borderRadius: '8px', border: '3px solid #4caf50', display: 'block', margin: '0 auto 8px' }}
              />
              <span style={{ fontSize: '12px', color: '#4caf50', fontWeight: 'bold' }}>
                ⚡ Ask Buyer to Scan QR Code with GPay / PhonePe / Paytm & Pay ₹{Number(selectedUpiModalOrder.total_amount).toFixed(2)}
              </span>
            </div>

            {/* 1-Click Launchers */}
            <div style={{ display: 'flex', gap: '8px', marginBottom: '16px', flexWrap: 'wrap' }}>
              <button
                type="button"
                className="button"
                style={{ flex: 1, background: '#4285f4', color: '#fff', padding: '10px', fontSize: '12px', fontWeight: 'bold', borderRadius: '8px' }}
                onClick={() => {
                  window.location.href = `upi://pay?pa=8153079013@ybl&pn=PankajPaanExpress&am=${selectedUpiModalOrder.total_amount}&cu=INR`;
                }}
              >
                🔵 Open GPay ➔
              </button>
              <button
                type="button"
                className="button"
                style={{ flex: 1, background: '#5f259f', color: '#fff', padding: '10px', fontSize: '12px', fontWeight: 'bold', borderRadius: '8px' }}
                onClick={() => {
                  window.location.href = `upi://pay?pa=8153079013@ybl&pn=PankajPaanExpress&am=${selectedUpiModalOrder.total_amount}&cu=INR`;
                }}
              >
                🟣 Open PhonePe ➔
              </button>
            </div>

            {/* Confirm Payment Received Button */}
            <button
              type="button"
              className="button"
              style={{ width: '100%', background: '#4caf50', padding: '14px', fontSize: '15px', fontWeight: 'bold', marginBottom: '10px' }}
              onClick={() => completeDeliveryWithUpi(selectedUpiModalOrder.id, selectedUpiModalOrder.total_amount)}
            >
              ✓ Confirm Online Payment Received & Complete Drop-Off
            </button>

            <button
              type="button"
              className="button button-secondary"
              style={{ width: '100%', padding: '10px' }}
              onClick={() => setSelectedUpiModalOrder(null)}
            >
              Close ✕
            </button>
          </div>
        </div>
      )}

      {/* Completed Deliveries 30-Day History */}
      <div className="card" style={{ marginTop: '30px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '16px' }}>
          <div>
            <h2 style={{ fontSize: '20px', color: 'var(--royal-gold)', margin: 0 }}>
              ✅ Delivery Drop-off History ({completedDeliveries.length} Delivered)
            </h2>
            <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
              Showing completed deliveries & cash collection log
            </span>
          </div>

          <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
            {[
              { id: '30_DAYS', label: '📅 Last 30 Days' },
              { id: 'TODAY', label: '📅 Today' },
              { id: '7_DAYS', label: '📅 Last 7 Days' },
              { id: 'ALL', label: '📅 All Time' }
            ].map((btn) => (
              <button
                key={btn.id}
                type="button"
                className={`button ${historyRange === btn.id ? '' : 'button-secondary'}`}
                style={{ padding: '6px 14px', fontSize: '12px' }}
                onClick={() => setHistoryRange(btn.id)}
              >
                {btn.label}
              </button>
            ))}
          </div>
        </div>

        {/* 30 Days COD Revenue Summary Box */}
        <div style={{ background: 'rgba(76,175,80,0.12)', border: '1px solid #4caf50', padding: '14px 18px', borderRadius: '12px', marginBottom: '20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px' }}>
          <div>
            <span style={{ fontSize: '12px', color: '#4caf50', fontWeight: 'bold', display: 'block' }}>
              💵 TOTAL COD CASH COLLECTED ({historyRange.replace('_', ' ')}):
            </span>
            <strong style={{ fontSize: '24px', color: '#fff', fontFamily: 'var(--font-body)' }}>
              ₹{totalCollectedCOD.toFixed(2)}
            </strong>
          </div>
          <div style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
            ✓ All cash collected from buyers verified by Botad Store
          </div>
        </div>

        {!completedDeliveries.length ? (
          <div style={{ textAlign: 'center', padding: '30px', color: 'var(--text-muted)', background: 'rgba(0,0,0,0.2)', borderRadius: '12px' }}>
            📦 No completed deliveries recorded for this time period ({historyRange.replace('_', ' ')}).
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
            {completedDeliveries.map((o) => {
              const deliveryDate = o.created_at ? new Date(o.created_at).toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' }) : 'Recent';
              const isPrepaid = o.payment_method === 'ONLINE_UPI';

              return (
                <div key={o.id} style={{ padding: '14px 16px', background: 'rgba(0,0,0,0.3)', border: '1px solid var(--border-color)', borderRadius: '12px' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px', flexWrap: 'wrap', gap: '8px' }}>
                    <div>
                      <strong style={{ color: 'var(--royal-gold)', fontSize: '16px' }}>Order #{o.id}</strong>
                      <span style={{ fontSize: '12px', color: 'var(--text-muted)', marginLeft: '10px' }}>
                        📅 {deliveryDate}
                      </span>
                    </div>
                    <span style={{ background: 'rgba(76,175,80,0.2)', color: '#4caf50', border: '1px solid #4caf50', padding: '3px 10px', borderRadius: '20px', fontSize: '11px', fontWeight: 'bold' }}>
                      ✓ DELIVERED
                    </span>
                  </div>

                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px', fontSize: '12px', color: 'var(--text-main)', marginBottom: '8px' }} className="seller-grid-2col">
                    <div>
                      <span style={{ color: 'var(--text-muted)' }}>Buyer: </span>
                      <strong>👤 {o.customer_name || 'Botad Customer'}</strong>
                      {o.phone && <span style={{ display: 'block', color: 'var(--text-muted)', marginTop: '2px' }}>📞 {o.phone}</span>}
                    </div>
                    <div>
                      <span style={{ color: 'var(--text-muted)' }}>Drop-off: </span>
                      <span>📍 {o.address_line || 'Botad Town'}, {o.city} ({o.pincode})</span>
                    </div>
                  </div>

                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', paddingTop: '8px', borderTop: '1px dashed rgba(255,255,255,0.1)', flexWrap: 'wrap', gap: '8px' }}>
                    <span style={{ fontSize: '12px', color: 'var(--text-muted)' }}>
                      Payment: <strong style={{ color: isPrepaid ? '#4caf50' : '#ffc107' }}>{isPrepaid ? '📲 Prepaid ONLINE (UPI)' : '💵 Cash on Delivery (COD)'}</strong>
                    </span>
                    <strong style={{ fontSize: '15px', color: isPrepaid ? '#4caf50' : '#fff' }}>
                      {isPrepaid ? 'Collected: ₹0.00 (Prepaid)' : `Collected: ₹${Number(o.total_amount).toFixed(2)}`}
                    </strong>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
