import React, { useState, useEffect } from 'react';
import api from './services/api';
import PortalAuthGuard from './components/PortalAuthGuard';

function DeliveryDashboard({ user, onLogout }) {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [historyRange, setHistoryRange] = useState('30_DAYS');
  const [selectedUpiModalOrder, setSelectedUpiModalOrder] = useState(null);

  async function loadOrders() {
    try {
      const { data } = await api.get('/orders/delivery');
      setOrders(Array.isArray(data) ? data : []);
      setError('');
    } catch (err) {
      setError(err.response?.data?.message || err.userMessage || 'Failed to load assigned delivery orders.');
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    loadOrders();
    const interval = setInterval(loadOrders, 5000);
    return () => clearInterval(interval);
  }, []);

  async function markOutForDelivery(orderId) {
    setError('');
    try {
      await api.patch(`/orders/${orderId}/delivery-status`, {
        status: 'OUT_FOR_DELIVERY'
      });
      setMessage(`Order #${orderId} claimed and marked OUT FOR DELIVERY by ${user.name}.`);
      await loadOrders();
      setTimeout(() => setMessage(''), 4000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not update delivery status.');
    }
  }

  async function completeDelivery(orderId, totalAmount, paymentMethod) {
    setError('');
    try {
      await api.patch(`/orders/${orderId}/delivery-status`, {
        status: 'DELIVERED',
        payment_status: 'PAID'
      });
      setMessage(
        paymentMethod === 'ONLINE_UPI'
          ? `Order #${orderId} delivered successfully by ${user.name}.`
          : `Order #${orderId} delivered & COD ₹${Number(totalAmount).toFixed(2)} collected by ${user.name}.`
      );
      await loadOrders();
      setTimeout(() => setMessage(''), 5000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not complete delivery.');
    }
  }

  async function completeDeliveryWithUpi(orderId) {
    setError('');
    const ref = `UPI-DEL-${user.id}-${Date.now().toString().slice(-6)}`;
    try {
      await api.patch(`/orders/${orderId}/delivery-status`, {
        status: 'DELIVERED',
        payment_method: 'ONLINE_UPI',
        payment_status: 'PAID',
        transaction_ref: ref
      });
      setMessage(`Order #${orderId} paid via Online UPI & delivered! Ref: ${ref}`);
      setSelectedUpiModalOrder(null);
      await loadOrders();
      setTimeout(() => setMessage(''), 5000);
    } catch (err) {
      setError(err.response?.data?.message || 'Could not complete UPI delivery.');
    }
  }

  const readyOrActiveDeliveries = orders.filter(
    (o) => o.status === 'PREPARING' || o.status === 'OUT_FOR_DELIVERY'
  );
  const allDeliveredOrders = orders.filter((o) => o.status === 'DELIVERED');

  const thirtyDaysAgo = Date.now() - 30 * 24 * 60 * 60 * 1000;
  const sevenDaysAgo = Date.now() - 7 * 24 * 60 * 60 * 1000;
  const startOfToday = new Date().setHours(0, 0, 0, 0);

  const completedDeliveries = allDeliveredOrders.filter((o) => {
    const orderTime = o.created_at ? new Date(o.created_at).getTime() : Date.now();
    if (historyRange === 'TODAY') return orderTime >= startOfToday;
    if (historyRange === '7_DAYS') return orderTime >= sevenDaysAgo;
    if (historyRange === '30_DAYS') return orderTime >= thirtyDaysAgo;
    return true;
  });

  const totalCollectedCOD = completedDeliveries.reduce(
    (sum, o) => sum + (o.payment_method === 'ONLINE_UPI' ? 0 : Number(o.total_amount || 0)),
    0
  );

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
              Active Rider: <strong style={{ color: 'var(--text-main)' }}>{user.name}</strong> ({user.email}) | Role: <strong>{user.role}</strong>
            </p>
          </div>
        </div>

        <button className="button button-secondary" style={{ padding: '6px 14px', fontSize: '12px' }} onClick={onLogout}>
          Sign Out 🔒
        </button>
      </div>

      {message && <div className="notice" style={{ marginBottom: '20px' }}>{message}</div>}
      {error && <div className="error" style={{ marginBottom: '20px' }}>{error}</div>}

      {/* Rider Stats */}
      <div className="stats-grid" style={{ marginBottom: '24px' }}>
        <div className="stat-card">
          <div className="stat-number" style={{ color: '#ff9800' }}>{readyOrActiveDeliveries.length}</div>
          <div className="stat-title">Assigned / Ready Orders</div>
        </div>
        <div className="stat-card">
          <div className="stat-number" style={{ color: '#4caf50' }}>{completedDeliveries.length}</div>
          <div className="stat-title">Completed Deliveries</div>
        </div>
        <div className="stat-card">
          <div className="stat-number" style={{ color: 'var(--royal-gold)' }}>₹{totalCollectedCOD.toFixed(2)}</div>
          <div className="stat-title">COD Cash Collected</div>
        </div>
      </div>

      {/* Assigned & Ready Deliveries */}
      <div className="card" style={{ marginBottom: '28px' }}>
        <h2 style={{ fontSize: '22px', color: 'var(--royal-gold)', marginBottom: '16px', display: 'flex', alignItems: 'center', gap: '10px' }}>
          🛵 Assigned & Dispatched Deliveries ({readyOrActiveDeliveries.length})
        </h2>

        {loading ? (
          <p style={{ color: 'var(--text-muted)' }}>Loading assigned orders...</p>
        ) : !readyOrActiveDeliveries.length ? (
          <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--text-muted)' }}>
            <div style={{ fontSize: '42px', marginBottom: '10px' }}>🎉</div>
            <h3>No Pending Assigned Packages!</h3>
            <p style={{ fontSize: '13px' }}>Waiting for new orders to be prepared or assigned...</p>
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
            {readyOrActiveDeliveries.map((o) => {
              const itemsList = Array.isArray(o.items) ? o.items : [];
              const isAssignedToOther =
                o.assigned_delivery_id &&
                o.assigned_delivery_id !== user.id &&
                user.role !== 'admin';

              return (
                <div key={o.id} style={{ background: 'rgba(0,0,0,0.3)', border: '2px solid var(--royal-gold)', borderRadius: '14px', padding: '20px' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px', flexWrap: 'wrap', gap: '10px' }}>
                    <div>
                      <span style={{ fontSize: '18px', fontWeight: 'bold', color: 'var(--royal-gold)' }}>Order #{o.id}</span>
                      <span style={{ fontSize: '12px', color: 'var(--text-muted)', marginLeft: '12px' }}>
                        {o.created_at ? new Date(o.created_at).toLocaleString() : ''}
                      </span>
                    </div>
                    <span className="live-pulse-badge" style={{ background: o.status === 'OUT_FOR_DELIVERY' ? '#ff9800' : '#2196f3' }}>
                      {o.status}
                    </span>
                  </div>

                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px', marginBottom: '16px', background: 'rgba(255,255,255,0.06)', padding: '14px', borderRadius: '10px', border: '1px solid var(--border-color)' }} className="seller-grid-2col">
                    <div>
                      <div style={{ fontSize: '12px', color: 'var(--text-muted)', marginBottom: '4px' }}>CUSTOMER NAME & PHONE:</div>
                      <strong style={{ fontSize: '17px', color: 'var(--royal-gold)', display: 'block', marginBottom: '6px' }}>
                        👤 {o.customer_name || 'Customer'}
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
                        <span style={{ fontSize: '13px', color: 'var(--text-muted)' }}>Phone not provided</span>
                      )}
                    </div>

                    <div>
                      <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '4px' }}>DELIVERY ADDRESS:</div>
                      <strong style={{ fontSize: '14px', color: 'var(--text-main)', display: 'block' }}>
                        📍 {o.address_line}
                      </strong>
                      <span style={{ fontSize: '13px', color: 'var(--text-muted)' }}>
                        {o.city}, {o.state} — {o.pincode}
                      </span>
                      {(o.assigned_delivery_name || o.delivered_by) && (
                        <div style={{ fontSize: '12px', color: '#2e7d32', marginTop: '6px' }}>
                          Assigned Rider: <strong>{o.assigned_delivery_name || o.delivered_by}</strong>
                        </div>
                      )}
                    </div>
                  </div>

                  {itemsList.length > 0 && (
                    <div style={{ background: 'rgba(20,107,58,0.07)', border: '1px solid rgba(20,107,58,0.2)', padding: '12px 14px', borderRadius: '10px', marginBottom: '16px' }}>
                      <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '6px', fontWeight: 'bold' }}>
                        PACKAGE CONTENTS ({itemsList.length}):
                      </div>
                      <div style={{ display: 'flex', gap: '10px', overflowX: 'auto', paddingBottom: '4px' }}>
                        {itemsList.map((item, idx) => (
                          <div key={idx} style={{ background: '#ffffff', padding: '6px 10px', borderRadius: '8px', border: '1px solid rgba(20,107,58,0.2)', flexShrink: 0 }}>
                            <strong style={{ fontSize: '12px', color: 'var(--text-main)' }}>
                              {item.quantity}x {item.product_name || item.name}
                            </strong>
                          </div>
                        ))}
                      </div>
                    </div>
                  )}

                  {isAssignedToOther ? (
                    <div style={{ background: 'rgba(217,56,56,0.1)', border: '1px solid #d93838', padding: '10px 16px', borderRadius: '10px' }}>
                      <span style={{ fontSize: '13px', color: '#b71c1c', fontWeight: 'bold' }}>
                        Assigned to another rider ({o.assigned_delivery_name || o.delivered_by}).
                      </span>
                    </div>
                  ) : (
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '14px', marginTop: '14px' }}>
                      {o.payment_method === 'ONLINE_UPI' ? (
                        <div style={{ background: 'rgba(76,175,80,0.12)', border: '1px solid #4caf50', padding: '8px 14px', borderRadius: '8px' }}>
                          <span style={{ fontSize: '12px', color: '#2e7d32', display: 'block', fontWeight: 'bold' }}>📲 PREPAID ONLINE (UPI):</span>
                          <strong style={{ fontSize: '18px', color: 'var(--text-main)' }}>₹0.00 Cash to Collect (Paid)</strong>
                          {o.transaction_ref && <span style={{ fontSize: '11px', color: '#2e7d32', display: 'block' }}>Ref: {o.transaction_ref}</span>}
                        </div>
                      ) : (
                        <div style={{ background: 'rgba(217,56,56,0.1)', border: '1px solid var(--accent-red)', padding: '8px 14px', borderRadius: '8px' }}>
                          <span style={{ fontSize: '12px', color: '#b71c1c', display: 'block', fontWeight: 'bold' }}>💵 COD CASH TO COLLECT:</span>
                          <strong style={{ fontSize: '20px', color: 'var(--text-main)' }}>₹{Number(o.total_amount).toFixed(2)}</strong>
                        </div>
                      )}

                      <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', alignItems: 'center' }}>
                        {o.status === 'PREPARING' && (
                          <button
                            type="button"
                            className="button"
                            style={{ background: '#2196f3', padding: '10px 18px', fontSize: '14px' }}
                            onClick={() => markOutForDelivery(o.id)}
                          >
                            🛵 Pick Up & Start Delivery
                          </button>
                        )}
                        {o.status === 'OUT_FOR_DELIVERY' && (
                          <>
                            {o.payment_method !== 'ONLINE_UPI' && (
                              <button
                                type="button"
                                className="button button-outline-gold"
                                style={{ padding: '10px 16px', fontSize: '13px', background: 'rgba(76,175,80,0.15)', borderColor: '#4caf50', color: '#4caf50', fontWeight: 'bold' }}
                                onClick={() => setSelectedUpiModalOrder(o)}
                              >
                                📲 Collect Online UPI
                              </button>
                            )}
                            <button
                              type="button"
                              className="button"
                              style={{ background: '#4caf50', padding: '12px 24px', fontSize: '15px' }}
                              onClick={() => completeDelivery(o.id, o.total_amount, o.payment_method)}
                            >
                              {o.payment_method === 'ONLINE_UPI'
                                ? '✓ Complete Delivery'
                                : `✓ Mark Delivered & Collect ₹${Number(o.total_amount).toFixed(2)}`}
                            </button>
                          </>
                        )}
                      </div>
                    </div>
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>

      {/* Doorstep Online UPI Modal */}
      {selectedUpiModalOrder && (
        <div style={{ position: 'fixed', top: 0, left: 0, right: 0, bottom: 0, background: 'rgba(0,0,0,0.88)', display: 'flex', justifyContent: 'center', alignItems: 'center', zIndex: 2200, padding: '16px' }} onClick={() => setSelectedUpiModalOrder(null)}>
          <div className="card" style={{ maxWidth: '500px', width: '100%', border: '2px solid #4caf50', color: 'var(--text-main)', textAlign: 'center' }} onClick={(e) => e.stopPropagation()}>
            <h2 style={{ color: '#4caf50', fontSize: '22px', marginBottom: '6px' }}>Doorstep UPI Collection</h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px', marginBottom: '16px' }}>
              Order #{selectedUpiModalOrder.id} • Amount: <strong style={{ color: 'var(--royal-gold)' }}>₹{Number(selectedUpiModalOrder.total_amount).toFixed(2)}</strong>
            </p>
            <div style={{ background: '#000', padding: '14px', borderRadius: '12px', border: '1px solid #4caf50', marginBottom: '16px' }}>
              <img
                src={`https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=${encodeURIComponent(`upi://pay?pa=8153079013@ybl&pn=PankajPaanExpress&am=${selectedUpiModalOrder.total_amount}&cu=INR`)}`}
                alt="UPI QR"
                style={{ width: '170px', height: '170px', borderRadius: '8px', display: 'block', margin: '0 auto 8px' }}
              />
            </div>
            <button
              type="button"
              className="button"
              style={{ width: '100%', background: '#4caf50', marginBottom: '10px' }}
              onClick={() => completeDeliveryWithUpi(selectedUpiModalOrder.id)}
            >
              ✓ Confirm Online Payment Received & Complete Delivery
            </button>
            <button type="button" className="button button-secondary" style={{ width: '100%' }} onClick={() => setSelectedUpiModalOrder(null)}>
              Close
            </button>
          </div>
        </div>
      )}

      {/* Delivery History */}
      <div className="card" style={{ marginTop: '30px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '12px', marginBottom: '16px' }}>
          <h2 style={{ fontSize: '20px', color: 'var(--royal-gold)', margin: 0 }}>
            ✅ Delivery History ({completedDeliveries.length})
          </h2>
          <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
            {[
              { id: '30_DAYS', label: 'Last 30 Days' },
              { id: 'TODAY', label: 'Today' },
              { id: '7_DAYS', label: 'Last 7 Days' },
              { id: 'ALL', label: 'All Time' }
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

        {!completedDeliveries.length ? (
          <div style={{ textAlign: 'center', padding: '24px', color: 'var(--text-muted)' }}>
            No completed deliveries in this range.
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
            {completedDeliveries.map((o) => (
              <div key={o.id} style={{ padding: '14px 16px', background: 'rgba(0,0,0,0.3)', border: '1px solid var(--border-color)', borderRadius: '12px' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px' }}>
                  <strong style={{ color: 'var(--royal-gold)' }}>Order #{o.id}</strong>
                  <span style={{ color: '#4caf50', fontSize: '12px', fontWeight: 'bold' }}>✓ DELIVERED</span>
                </div>
                <div style={{ fontSize: '13px', color: 'var(--text-main)' }}>
                  👤 {o.customer_name || 'Customer'} • 📍 {o.address_line}, {o.city} ({o.pincode})
                </div>
                <div style={{ fontSize: '13px', color: 'var(--text-muted)', marginTop: '4px' }}>
                  Amount: ₹{Number(o.total_amount).toFixed(2)} ({o.payment_method} - {o.payment_status})
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

export default function DeliveryPortal() {
  return (
    <PortalAuthGuard
      portal="delivery"
      allowedRoles={['delivery', 'admin']}
      icon="🛵"
      title="Delivery Partner Portal"
      subtitle="Sign in with your authorized Delivery Partner or Admin account"
    >
      {({ user, onLogout }) => <DeliveryDashboard user={user} onLogout={onLogout} />}
    </PortalAuthGuard>
  );
}
