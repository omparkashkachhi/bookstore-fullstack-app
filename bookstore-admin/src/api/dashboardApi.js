import axiosClient from './axiosClient';

const dashboardApi = {
  getStats: () => axiosClient.get('/admin/stats'),
  getRecentOrders: () => axiosClient.get('/admin/recent-orders'),
};

export default dashboardApi;
