import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import api from '../services/api';

/**
 * Verifies the active JWT against /api/auth/me and enforces required portal roles.
 * Never trusts localStorage user objects without backend verification.
 */
export default function PortalAuthGuard({
  portal,
  allowedRoles,
  icon,
  title,
  subtitle,
  children
}) {
  const [checking, setChecking] = useState(true);
  const [authUser, setAuthUser] = useState(null);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [lockedUntil, setLockedUntil] = useState(null);
  const [lockSecondsLeft, setLockSecondsLeft] = useState(0);

  useEffect(() => {
    if (!lockedUntil) {
      setLockSecondsLeft(0);
      return;
    }
    const updateCountdown = () => {
      const diff = Math.ceil((lockedUntil - Date.now()) / 1000);
      if (diff <= 0) {
        setLockedUntil(null);
        setLockSecondsLeft(0);
        setError('');
      } else {
        setLockSecondsLeft(diff);
      }
    };
    updateCountdown();
    const timer = setInterval(updateCountdown, 1000);
    return () => clearInterval(timer);
  }, [lockedUntil]);

  async function verifySession() {
    const token = localStorage.getItem('token');
    if (!token) {
      setAuthUser(null);
      setChecking(false);
      return;
    }

    try {
      const { data } = await api.get('/auth/me');
      const verified = data?.user || null;
      if (verified) {
        localStorage.setItem('user', JSON.stringify(verified));
        setAuthUser(verified);
      } else {
        setAuthUser(null);
      }
    } catch (err) {
      if (err.response?.status === 401) {
        localStorage.removeItem('token');
        localStorage.removeItem('user');
      }
      setAuthUser(null);
    } finally {
      setChecking(false);
    }
  }

  useEffect(() => {
    verifySession();
    function handleAuthExpired() {
      setAuthUser(null);
    }
    window.addEventListener('auth_expired', handleAuthExpired);
    return () => window.removeEventListener('auth_expired', handleAuthExpired);
  }, [portal]);

  async function handleLogin(e) {
    e.preventDefault();
    setSubmitting(true);
    setError('');
    try {
      const { data } = await api.post('/auth/login', {
        email: email.trim(),
        password,
        portal
      });
      if (!data?.token || !data?.user || !allowedRoles.includes(data.user.role)) {
        setError(`Access denied. Required role: ${allowedRoles.join(' or ')}.`);
        return;
      }
      localStorage.setItem('token', data.token);
      localStorage.setItem('user', JSON.stringify(data.user));
      localStorage.removeItem('seller_authenticated');
      localStorage.removeItem('rider_authenticated');
      window.dispatchEvent(new Event('storage'));
      setAuthUser(data.user);
      setPassword('');
      setLockedUntil(null);
    } catch (err) {
      if (err.response?.status === 429 && err.response?.data?.lockedUntil) {
        setLockedUntil(err.response.data.lockedUntil);
      }
      setError(
        err.response?.data?.message ||
        err.userMessage ||
        'Sign in failed. Please check your credentials.'
      );
    } finally {
      setSubmitting(false);
    }
  }

  function handleLogout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    localStorage.removeItem('seller_authenticated');
    localStorage.removeItem('rider_authenticated');
    window.dispatchEvent(new Event('storage'));
    setAuthUser(null);
    setError('');
  }

  if (checking) {
    return (
      <div style={{ maxWidth: '460px', margin: '60px auto', textAlign: 'center' }}>
        <div className="card" style={{ border: '1px solid var(--border-color)' }}>
          <p style={{ color: 'var(--royal-gold)', margin: 0 }}>Verifying session permissions...</p>
        </div>
      </div>
    );
  }

  if (!authUser || !allowedRoles.includes(authUser.role)) {
    const isUnauthorizedCustomer = authUser && !allowedRoles.includes(authUser.role);

    return (
      <div style={{ maxWidth: '460px', margin: '40px auto' }}>
        <div
          className="card"
          style={{
            border: '2px solid var(--royal-gold)',
            boxShadow: '0 0 30px rgba(229,193,88,0.2)'
          }}
        >
          <div style={{ textAlign: 'center', marginBottom: '20px' }}>
            <div style={{ fontSize: '44px', marginBottom: '8px' }}>{icon}</div>
            <h2 style={{ color: 'var(--royal-gold)', fontSize: '24px', marginBottom: '6px' }}>{title}</h2>
            <p style={{ color: 'var(--text-muted)', fontSize: '13px' }}>{subtitle}</p>
          </div>

          {isUnauthorizedCustomer && (
            <div
              className="error"
              style={{ marginBottom: '16px', textAlign: 'center' }}
            >
              Access Denied: Signed in as <strong>{authUser.email}</strong> ({authUser.role}).
              This portal requires <strong>{allowedRoles.join(' / ')}</strong> privileges.
              <div style={{ marginTop: '10px', display: 'flex', gap: '8px', justifyContent: 'center' }}>
                <button
                  type="button"
                  className="button button-secondary"
                  style={{ padding: '6px 12px', fontSize: '12px' }}
                  onClick={handleLogout}
                >
                  Sign Out & Switch Account
                </button>
                <Link
                  to="/"
                  className="button button-outline-gold"
                  style={{ padding: '6px 12px', fontSize: '12px', textDecoration: 'none' }}
                >
                  Back to Store
                </Link>
              </div>
            </div>
          )}

          <form onSubmit={handleLogin}>
            <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>
              Staff / Account ID or Email
            </label>
            <input
              className="input-field"
              type="text"
              placeholder="Enter registered ID or email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
            <label style={{ fontSize: '12px', color: 'var(--text-muted)', display: 'block', marginBottom: '4px' }}>
              Password
            </label>
            <input
              className="input-field"
              type="password"
              placeholder="Enter password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
            <button className="button" style={{ width: '100%', marginTop: '8px' }} disabled={submitting || lockSecondsLeft > 0}>
              {lockSecondsLeft > 0
                ? `Locked (${Math.floor(lockSecondsLeft / 60)}m ${lockSecondsLeft % 60}s)`
                : submitting
                  ? 'Verifying...'
                  : `Sign In to ${title}`}
            </button>
          </form>

          {error && <div className="error" style={{ marginTop: '14px' }}>{error}</div>}
        </div>
      </div>
    );
  }

  return children({ user: authUser, onLogout: handleLogout });
}
