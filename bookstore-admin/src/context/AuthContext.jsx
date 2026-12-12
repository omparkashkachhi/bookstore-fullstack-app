import React, { createContext, useContext, useState } from 'react';

const AuthContext = createContext();

export const AuthProvider = ({ children }) => {
  const [admin, setAdmin] = useState(() => {
    const saved = localStorage.getItem('bookstore_admin_user');
    return saved ? JSON.parse(saved) : null;
  });

  const [isAuthenticated, setIsAuthenticated] = useState(() => {
    return Boolean(localStorage.getItem('token') || localStorage.getItem('bookstore_admin_auth') === 'true');
  });

  // Backend se aane wala real token aur user data yahan handle hoga
  const login = (token, userData) => {
    if (token) {
      const tokenStr = typeof token === 'string' ? token : (token.token || '');
      localStorage.setItem('token', tokenStr);
      localStorage.setItem('bookstore_admin_auth', 'true');
    }

    if (userData) {
      localStorage.setItem('bookstore_admin_user', JSON.stringify(userData));
      setAdmin(userData);
    }

    setIsAuthenticated(true);
    return true;
  };

  const logout = () => {
    localStorage.removeItem('token');
    localStorage.removeItem('bookstore_admin_token');
    localStorage.removeItem('bookstore_admin_user');
    localStorage.setItem('bookstore_admin_auth', 'false');
    setAdmin(null);
    setIsAuthenticated(false);
  };

  return (
    <AuthContext.Provider value={{ admin, isAuthenticated, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);