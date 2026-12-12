import axiosClient from './axiosClient';

const authApi = {
    // Admin login ke liye naya endpoint
    adminLogin: (credentials) => axiosClient.post('/auth/admin-login', credentials),
    login: (credentials) => axiosClient.post('/auth/login', credentials),
    getMe: () => axiosClient.get('/auth/me'),
};

export default authApi;