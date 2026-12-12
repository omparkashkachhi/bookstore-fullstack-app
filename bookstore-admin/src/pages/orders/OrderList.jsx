import React, { useState, useEffect, useCallback } from 'react';
import {
  Eye,
  X,
  Printer,
  Package,
  MapPin,
  CreditCard,
  User as UserIcon,
  RefreshCw,
} from 'lucide-react';
import DataTable from '../../components/DataTable';
import StatusBadge from '../../components/StatusBadge';
import orderApi from '../../api/orderApi';

const OrderList = () => {
  const [filter, setFilter] = useState('All');
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);

  // Modal state
  const [selectedOrder, setSelectedOrder] = useState(null);
  const [isModalOpen, setIsModalOpen] = useState(false);

  const fetchOrders = useCallback(async (statusTab, isBackground = false) => {
    try {
      if (!isBackground) setLoading(true);
      else setRefreshing(true);
      setError(null);

      const params = statusTab && statusTab !== 'All' ? { status: statusTab } : {};
      const res = await orderApi.getAll(params);

      let ordersData = [];
      const responseData = res?.data || res;

      if (Array.isArray(responseData)) {
        ordersData = responseData;
      } else if (responseData?.orders && Array.isArray(responseData.orders)) {
        ordersData = responseData.orders;
      } else if (responseData?.data && Array.isArray(responseData.data)) {
        ordersData = responseData.data;
      } else if (responseData && typeof responseData === 'object') {
        const foundArray = Object.values(responseData).find((val) => Array.isArray(val));
        ordersData = foundArray || [];
      }

      // Newest orders sab se upar sort karein
      const sorted = [...ordersData].sort(
        (a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0)
      );

      setOrders(sorted);

      // Agar koi order modal mein khula hai to usay bhi real-time sync rakhein
      setSelectedOrder((prevSelected) => {
        if (!prevSelected) return null;
        const prevId = prevSelected._id || prevSelected.id;
        const updatedMatch = sorted.find((o) => (o._id || o.id) === prevId);
        return updatedMatch || prevSelected;
      });
    } catch (err) {
      console.error('FETCH ORDERS ERROR:', err);
      setError('Orders load karne mein masla ho gaya.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  // Initial load + 15-second real-time auto-polling
  useEffect(() => {
    fetchOrders(filter, false);

    const interval = setInterval(() => {
      fetchOrders(filter, true);
    }, 15000);

    return () => clearInterval(interval);
  }, [filter, fetchOrders]);

  const handleStatusChange = async (orderId, newStatus) => {
    try {
      await orderApi.updateStatus(orderId, { status: newStatus });

      // Table list mein foran update karein
      setOrders((prev) =>
        prev.map((order) => {
          const id = order._id || order.id;
          return id === orderId ? { ...order, status: newStatus } : order;
        })
      );

      // Agar modal khula hai to us mein bhi foran update karein
      setSelectedOrder((prev) => {
        if (!prev) return null;
        const id = prev._id || prev.id;
        return id === orderId ? { ...prev, status: newStatus } : prev;
      });
    } catch (err) {
      alert('Order status update karte waqt error aa gaya.');
    }
  };

  const openOrderDetails = (order) => {
    setSelectedOrder(order);
    setIsModalOpen(true);
  };

  const closeModal = () => {
    setSelectedOrder(null);
    setIsModalOpen(false);
  };

  const handlePrintInvoice = () => {
    window.print();
  };

  const columns = [
    {
      key: 'orderNumber',
      label: 'Order ID',
      render: (row) => (
        <span style={{ fontWeight: 600, color: 'var(--accent-sky, #0284C7)' }}>
          #{row.orderNumber || (row._id ? row._id.slice(-6) : row.id)}
        </span>
      ),
    },
    {
      key: 'customer',
      label: 'Customer Name',
      render: (row) => <span>{row.user?.name || row.shippingAddress?.fullName || 'Customer'}</span>,
    },
    {
      key: 'items',
      label: 'Books Qty',
      render: (row) => (
        <span>{row.items?.reduce((acc, item) => acc + (item.quantity || 1), 0) || 1}</span>
      ),
    },
    {
      key: 'createdAt',
      label: 'Order Date',
      render: (row) => (
        <span>{row.createdAt ? new Date(row.createdAt).toLocaleDateString() : 'N/A'}</span>
      ),
    },
    {
      key: 'totalAmount',
      label: 'Total Price',
      render: (row) => <strong>Rs. {Number(row.totalAmount || 0).toLocaleString()}</strong>,
    },
    {
      key: 'status',
      label: 'Status',
      render: (row) => <StatusBadge status={row.status} />,
    },
    {
      key: 'updateStatus',
      label: 'Change Status',
      render: (row) => {
        const orderId = row._id || row.id;
        return (
          <select
            className="ocean-select"
            style={{ padding: '5px 8px', fontSize: '0.82rem', borderRadius: '6px' }}
            value={row.status}
            onChange={(e) => handleStatusChange(orderId, e.target.value)}
          >
            <option value="Processing">Processing</option>
            <option value="Shipped">Shipped</option>
            <option value="Delivered">Delivered</option>
            <option value="Cancelled">Cancelled</option>
          </select>
        );
      },
    },
    {
      key: 'action',
      label: 'Details',
      render: (row) => (
        <button
          className="btn-ocean-secondary"
          style={{ padding: '6px 12px' }}
          onClick={() => openOrderDetails(row)}
        >
          <Eye size={15} /> View
        </button>
      ),
    },
  ];

  return (
    <div style={{ width: '100%' }}>
      {/* Page Header */}
      <div
        className="page-header"
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '14px',
          marginBottom: '20px',
        }}
      >
        <div>
          <h1 className="page-title">Manage Orders</h1>
          <p className="page-subtitle">
            Track customer orders, invoices, and delivery statuses in real time
          </p>
        </div>

        <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap', alignItems: 'center' }}>
          <button
            type="button"
            onClick={() => fetchOrders(filter, true)}
            disabled={refreshing}
            className="btn-ocean-secondary"
            style={{ borderRadius: '9999px', padding: '7px 14px', fontSize: '0.82rem' }}
          >
            <RefreshCw size={14} className={refreshing ? 'spin' : ''} />
            {refreshing ? 'Syncing...' : 'Live Sync'}
          </button>

          {['All', 'Processing', 'Shipped', 'Delivered', 'Cancelled'].map((tab) => (
            <button
              key={tab}
              onClick={() => setFilter(tab)}
              className={filter === tab ? 'btn-ocean-primary' : 'btn-ocean-secondary'}
              style={{ borderRadius: '9999px', padding: '7px 16px', fontSize: '0.82rem' }}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      {error && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#fee2e2',
            color: '#b91c1c',
            borderRadius: '10px',
            fontSize: '0.9rem',
          }}
        >
          {error}
        </div>
      )}

      {loading ? (
        <div className="ocean-card" style={{ textAlign: 'center', padding: '40px', color: 'var(--text-secondary)' }}>
          Loading live orders...
        </div>
      ) : (
        <DataTable columns={columns} data={orders} searchPlaceholder="Search by Order ID or Customer..." />
      )}

      {/* Theme-Adaptive & Responsive Order Details Modal */}
      {isModalOpen && selectedOrder && (
        <div
          onClick={closeModal}
          style={{
            position: 'fixed',
            inset: 0,
            background: 'rgba(15, 23, 42, 0.55)',
            backdropFilter: 'blur(4px)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            zIndex: 1000,
            padding: '16px',
          }}
        >
          <div
            onClick={(e) => e.stopPropagation()}
            className="ocean-card"
            style={{
              background: 'var(--bg-card, #ffffff)',
              color: 'var(--text-primary, #0f172a)',
              width: '100%',
              maxWidth: '720px',
              borderRadius: '16px',
              padding: 'clamp(16px, 3vw, 24px)',
              maxHeight: '90vh',
              overflowY: 'auto',
              boxShadow: '0 24px 48px rgba(2, 132, 199, 0.22)',
              border: '1px solid var(--border-color, rgba(148, 163, 184, 0.25))',
            }}
          >
            {/* Modal Header */}
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'flex-start',
                flexWrap: 'wrap',
                gap: '12px',
                borderBottom: '1px solid var(--border-color, rgba(148, 163, 184, 0.22))',
                paddingBottom: '14px',
                marginBottom: '18px',
              }}
            >
              <div>
                <h2 style={{ fontSize: 'clamp(1.15rem, 2.5vw, 1.35rem)', fontWeight: 700, color: 'var(--text-primary)' }}>
                  Order #{selectedOrder.orderNumber || selectedOrder._id?.slice(-6)}
                </h2>
                <span style={{ fontSize: '0.82rem', color: 'var(--text-secondary)' }}>
                  Placed on: {selectedOrder.createdAt ? new Date(selectedOrder.createdAt).toLocaleString() : 'N/A'}
                </span>
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <button
                  onClick={handlePrintInvoice}
                  className="btn-ocean-secondary"
                  style={{ padding: '7px 14px', display: 'inline-flex', alignItems: 'center', gap: '6px', fontSize: '0.84rem' }}
                >
                  <Printer size={15} /> Print
                </button>
                <button
                  onClick={closeModal}
                  title="Close"
                  style={{
                    background: 'var(--bg-hover, rgba(148, 163, 184, 0.15))',
                    border: 'none',
                    borderRadius: '10px',
                    width: '34px',
                    height: '34px',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    cursor: 'pointer',
                    color: 'var(--text-primary)',
                  }}
                >
                  <X size={18} />
                </button>
              </div>
            </div>

            {/* Responsive Customer & Shipping Grid (Auto-stacks on mobile) */}
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 260px), 1fr))',
                gap: '14px',
                marginBottom: '16px',
              }}
            >
              {/* Customer Info */}
              <div
                style={{
                  background: 'var(--bg-hover, #f8fafc)',
                  padding: '14px 16px',
                  borderRadius: '12px',
                  border: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
                }}
              >
                <h4
                  style={{
                    fontSize: '0.88rem',
                    fontWeight: 700,
                    marginBottom: '8px',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '6px',
                    color: '#0284C7',
                  }}
                >
                  <UserIcon size={16} /> Customer Details
                </h4>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)' }}>
                  <strong>Name:</strong> {selectedOrder.user?.name || selectedOrder.shippingAddress?.fullName || 'Customer'}
                </p>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)', wordBreak: 'break-word' }}>
                  <strong>Email:</strong> {selectedOrder.user?.email || 'N/A'}
                </p>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)' }}>
                  <strong>Phone:</strong> {selectedOrder.shippingAddress?.phone || 'N/A'}
                </p>
              </div>

              {/* Shipping Address */}
              <div
                style={{
                  background: 'var(--bg-hover, #f8fafc)',
                  padding: '14px 16px',
                  borderRadius: '12px',
                  border: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
                }}
              >
                <h4
                  style={{
                    fontSize: '0.88rem',
                    fontWeight: 700,
                    marginBottom: '8px',
                    display: 'flex',
                    alignItems: 'center',
                    gap: '6px',
                    color: '#0284C7',
                  }}
                >
                  <MapPin size={16} /> Shipping Address
                </h4>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)' }}>
                  {selectedOrder.shippingAddress?.street || 'N/A'}
                </p>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)' }}>
                  {selectedOrder.shippingAddress?.city}
                  {selectedOrder.shippingAddress?.state ? `, ${selectedOrder.shippingAddress.state}` : ''}{' '}
                  {selectedOrder.shippingAddress?.postalCode || ''}
                </p>
                <p style={{ fontSize: '0.85rem', margin: '4px 0', color: 'var(--text-primary)' }}>
                  {selectedOrder.shippingAddress?.country || 'Pakistan'}
                </p>
              </div>
            </div>

            {/* Payment & Live Status Switcher Bar */}
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                flexWrap: 'wrap',
                gap: '12px',
                background: 'var(--bg-hover, #f8fafc)',
                padding: '14px 16px',
                borderRadius: '12px',
                marginBottom: '18px',
                border: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
              }}
            >
              <div>
                <span style={{ fontSize: '0.78rem', color: 'var(--text-secondary)', display: 'flex', alignItems: 'center', gap: '5px', marginBottom: '3px' }}>
                  <CreditCard size={14} style={{ color: '#0284C7' }} /> Payment Method
                </span>
                <strong style={{ fontSize: '0.9rem', color: 'var(--text-primary)' }}>
                  {selectedOrder.paymentMethod || 'COD'} ({selectedOrder.paymentInfo || 'Pending'})
                </strong>
              </div>

              <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
                <div>
                  <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', display: 'block', marginBottom: '3px' }}>
                    Current Status
                  </span>
                  <StatusBadge status={selectedOrder.status} />
                </div>

                <select
                  className="ocean-select"
                  style={{ padding: '6px 10px', fontSize: '0.82rem', borderRadius: '8px' }}
                  value={selectedOrder.status}
                  onChange={(e) =>
                    handleStatusChange(selectedOrder._id || selectedOrder.id, e.target.value)
                  }
                >
                  <option value="Processing">Processing</option>
                  <option value="Shipped">Shipped</option>
                  <option value="Delivered">Delivered</option>
                  <option value="Cancelled">Cancelled</option>
                </select>
              </div>
            </div>

            {/* Ordered Items Table (Responsive Horizontal Scroll) */}
            <h4
              style={{
                fontSize: '0.92rem',
                fontWeight: 700,
                marginBottom: '10px',
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                color: '#0284C7',
              }}
            >
              <Package size={16} /> Ordered Items
            </h4>

            <div
              style={{
                border: '1px solid var(--border-color, rgba(148, 163, 184, 0.25))',
                borderRadius: '12px',
                overflowX: 'auto',
                marginBottom: '18px',
              }}
            >
              <table style={{ width: '100%', minWidth: '480px', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
                <thead>
                  <tr
                    style={{
                      background: 'var(--bg-hover, #f1f5f9)',
                      textAlign: 'left',
                      color: 'var(--text-secondary)',
                    }}
                  >
                    <th style={{ padding: '10px 12px' }}>Book Title</th>
                    <th style={{ padding: '10px 12px' }}>Author</th>
                    <th style={{ padding: '10px 12px' }}>Price</th>
                    <th style={{ padding: '10px 12px' }}>Qty</th>
                    <th style={{ padding: '10px 12px' }}>Subtotal</th>
                  </tr>
                </thead>
                <tbody>
                  {selectedOrder.items?.map((item, idx) => (
                    <tr
                      key={idx}
                      style={{
                        borderTop: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
                        color: 'var(--text-primary)',
                      }}
                    >
                      <td style={{ padding: '10px 12px', fontWeight: 600 }}>{item.title}</td>
                      <td style={{ padding: '10px 12px', color: 'var(--text-secondary)' }}>{item.author || 'N/A'}</td>
                      <td style={{ padding: '10px 12px' }}>Rs. {Number(item.price || 0).toLocaleString()}</td>
                      <td style={{ padding: '10px 12px' }}>{item.quantity}</td>
                      <td style={{ padding: '10px 12px', fontWeight: 700, color: '#0284C7' }}>
                        Rs. {(Number(item.price || 0) * Number(item.quantity || 1)).toLocaleString()}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Footer Total + Close Button */}
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                flexWrap: 'wrap',
                gap: '12px',
                paddingTop: '12px',
                borderTop: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
              }}
            >
              <div style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--text-primary)' }}>
                Total Amount:{' '}
                <span style={{ color: '#0284C7' }}>
                  Rs. {Number(selectedOrder.totalAmount || 0).toLocaleString()}
                </span>
              </div>

              <button onClick={closeModal} className="btn-ocean-primary" style={{ padding: '9px 20px' }}>
                Close
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default OrderList;