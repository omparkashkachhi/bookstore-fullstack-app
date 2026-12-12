import axios from 'axios';

const axiosClient = axios.create({
  // Agar Vite env file nahi mil rahi toh localhost:5000/api direct use hoga
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:5000/api',
  headers: {
    'Content-Type': 'application/json',
  },
});

axiosClient.interceptors.request.use(
  (config) => {
    // Yahan check kar lein ke aapka token kis key se save ho raha hai
    const token = localStorage.getItem('token') || localStorage.getItem('bookstore_admin_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

axiosClient.interceptors.response.use(
  (response) => response.data,
  (error) => {
    if (error.response && error.response.status === 401) {
      localStorage.removeItem('token');
      localStorage.removeItem('bookstore_admin_token');
    }
    return Promise.reject(error);
  }
);

export default axiosClient;