import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard,
  BookOpen,
  Layers,
  Image,
  ShoppingBag,
  Users,
  Settings,
  LogOut,
  Crown,
  ChevronLeft,
  ChevronRight
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import './Sidebar.css';

const Sidebar = ({ collapsed, setCollapsed }) => {
  const { logout } = useAuth();
  const navigate = useNavigate();

  const menuItems = [
    { path: '/dashboard', name: 'Dashboard', icon: <LayoutDashboard size={20} /> },
    { path: '/books', name: 'Manage Books', icon: <BookOpen size={20} /> },
    { path: '/categories', name: 'Categories', icon: <Layers size={20} /> },
    { path: '/banners', name: 'Sale Banners', icon: <Image size={20} /> },
    { path: '/orders', name: 'Manage Orders', icon: <ShoppingBag size={20} /> },
    { path: '/users', name: 'Customers', icon: <Users size={20} /> },
    { path: '/settings', name: 'Store Settings', icon: <Settings size={20} /> },
  ];

  const handleLogout = () => {
    logout();
    navigate('/login');
  };

  return (
    <aside className={`ocean-sidebar ${collapsed ? 'collapsed' : ''}`}>
      <div className="sidebar-brand">
        <div className="brand-icon-box">
          <BookOpen size={24} color="#FFFFFF" />
        </div>
        {!collapsed && (
          <div className="brand-text">
            <h3>
              Book Store <Crown size={15} className="crown-badge" />
            </h3>
            <span>Read • Learn • Grow</span>
          </div>
        )}
        <button
          className="collapse-btn"
          onClick={() => setCollapsed(!collapsed)}
          title={collapsed ? 'Expand Sidebar' : 'Collapse Sidebar'}
        >
          {collapsed ? <ChevronRight size={16} /> : <ChevronLeft size={16} />}
        </button>
      </div>

      <nav className="sidebar-nav">
        {menuItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            className={({ isActive }) =>
              `sidebar-link ${isActive ? 'active' : ''}`
            }
          >
            <span className="link-icon">{item.icon}</span>
            {!collapsed && <span className="link-label">{item.name}</span>}
          </NavLink>
        ))}
      </nav>

      <div className="sidebar-footer">
        <button className="sidebar-logout" onClick={handleLogout}>
          <LogOut size={20} />
          {!collapsed && <span>Logout Admin</span>}
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;
