import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft, CheckCircle } from 'lucide-react';
import StatusBadge from '../../components/StatusBadge';
import orderApi from '../../api/orderApi'; // Backend orders API

const OrderDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();

  const [order, setOrder] = useState(null);
  const [status, setStatus] = useState('Processing');
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState(null);
  const [successMsg, setSuccessMsg] = useState(null);

  useEffect(() => {
    if (id) {
      fetchOrderDetails();
    }
  }, [id]);

  const fetchOrderDetails = async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await orderApi.getById(id);
      const orderData = res.data?.order || res.data || res;
      setOrder(orderData);
      setStatus(orderData.status || 'Processing');
    } catch (err) {
      setError('Order ki details load karne mein masla ho gaya. Server check karein.');
    } finally {
      setLoading(false);
    }
  };

  const handleSaveStatus = async () => {
    try {
      setSaving(true);
      setError(null);
      setSuccessMsg(null);

      // Backend par status update request bhejo
      await orderApi.updateStatus(id, { status });
      setSuccessMsg('Order status database mein kamiyabi se update ho gaya!');

      setTimeout(() => setSuccessMsg(null), 3000);
    } catch (err) {
      setError('Status update karte waqt error aa gaya.');
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <div style={{ textAlign: 'center', padding: '60px', color: 'var(--text-secondary)' }}>
        Loading live order details from database...
      </div>
    );
  }

  if (error && !order) {
    return (
      <div style={{ padding: '20px', background: '#fee2e2', color: '#b91c1c', borderRadius: '8px', margin: '20px' }}>
        {error}
      </div>
    );
  }

  return (
    <div>
      <div className="page-header">
        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
          <button className="btn-ocean-secondary" onClick={() => navigate('/orders')} style={{ padding: '8px 12px' }}>
            <ArrowLeft size={18} />
          </button>
          <div>
            <h1 className="page-title">
              Order #{order?.orderNumber || (id ? id.slice(-6) : 'ORD')}
            </h1>
            <p className="page-subtitle">
              Placed on {order?.createdAt ? new Date(order.createdAt).toLocaleDateString() : 'N/A'} • {order?.paymentMethod || 'Cash on Delivery'}
            </p>
          </div>
        </div>
        <StatusBadge status={status} />
      </div>

      {successMsg && (
        <div style={{ marginBottom: '16px', padding: '12px', background: '#d1fae5', color: '#065f46', borderRadius: '8px' }}>
          {successMsg}
        </div>
      )}

      {error && (
        <div style={{ marginBottom: '16px', padding: '12px', background: '#fee2e2', color: '#b91c1c', borderRadius: '8px' }}>
          {error}
        </div>
      )}

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '20px' }}>
        {/* Real Ordered Books from Database */}
        <div className="ocean-card">
          <h3 style={{ fontSize: '1.05rem', marginBottom: '14px' }}>Ordered Books</h3>

          {order?.items && order.items.length > 0 ? (
            order.items.map((item, index) => {
              const bookTitle = item.title || 'Book Item';
              const bookAuthor = item.author || '';
              const itemPrice = item.price || 0;
              const quantity = item.quantity || 1;

              return (
                <div key={index} style={{ display: 'flex', justifyContent: 'space-between', padding: '12px 0', borderBottom: '1px solid var(--border-color)' }}>
                  <div>
                    <span>{quantity}x {bookTitle}</span>
                    {bookAuthor && <div style={{ fontSize: '0.78rem', color: 'var(--text-secondary)' }}>by {bookAuthor}</div>}
                  </div>
                  <strong>Rs. {(itemPrice * quantity).toFixed(2)}</strong>
                </div>
              );
            })
          ) : (
            <p style={{ color: 'var(--text-secondary)', padding: '10px 0' }}>Is order mein koi books mojood nahi hain.</p>
          )}

          <div style={{ display: 'flex', justifyContent: 'space-between', paddingTop: '14px', fontSize: '1.05rem' }}>
            <span>Total Paid</span>
            <strong style={{ color: 'var(--accent-sky)' }}>Rs. {order?.totalAmount?.toFixed(2) || '0.00'}</strong>
          </div>
        </div>

        {/* Real Customer & Shipping Details */}
        <div className="ocean-card">
          <h3 style={{ fontSize: '1.05rem', marginBottom: '14px' }}>Shipping & Status Control</h3>
          <p style={{ fontSize: '0.88rem', color: 'var(--text-secondary)', marginBottom: '16px', lineHeight: 1.6 }}>
            <strong>Customer:</strong> {order?.user?.name || order?.shippingAddress?.fullName || 'N/A'}<br />
            <strong>Phone:</strong> {order?.shippingAddress?.phone || order?.user?.phone || 'N/A'}<br />
            <strong>Address:</strong> {order?.shippingAddress ? `${order.shippingAddress.street || ''}, ${order.shippingAddress.city || ''}, ${order.shippingAddress.state || ''} ${order.shippingAddress.postalCode || ''}` : 'N/A'}
          </p>

          <label style={{ display: 'block', fontSize: '0.82rem', marginBottom: '6px' }}>Update Delivery Status</label>
          <select
            className="ocean-select"
            value={status}
            onChange={(e) => setStatus(e.target.value)}
            style={{ marginBottom: '16px' }}
          >
            <option value="Processing">Processing</option>
            <option value="Shipped">Shipped</option>
            <option value="Delivered">Delivered</option>
            <option value="Cancelled">Cancelled</option>
          </select>

          <button
            className="btn-ocean-primary"
            style={{ width: '100%' }}
            onClick={handleSaveStatus}
            disabled={saving}
          >
            <CheckCircle size={16} /> {saving ? 'Saving...' : 'Save Status Update'}
          </button>
        </div>
      </div>
    </div>
  );
};

export default OrderDetail;