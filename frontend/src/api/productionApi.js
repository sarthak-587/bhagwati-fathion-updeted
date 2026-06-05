import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const productionApi = {
  create: async (data) => {
    const response = await api.post('/api/production', data);
    return response.data;
  },

  list: async (params = {}) => {
    const response = await api.get('/api/production', { params });
    return response.data;
  },

  getById: async (id) => {
    const response = await api.get(`/api/production/${id}`);
    return response.data;
  },

  update: async (id, data) => {
    const response = await api.put(`/api/production/${id}`, data);
    return response.data;
  },

  delete: async (id) => {
    const response = await api.delete(`/api/production/${id}`);
    return response.data;
  },

  getDashboardStats: async (date) => {
    const response = await api.get('/api/production/dashboard', {
      params: date ? { date } : {},
    });
    return response.data;
  },

  getWorkers: async () => {
    const response = await api.get('/api/workers');
    return response.data;
  },

  createWorker: async (name) => {
    const response = await api.post('/api/workers', { name });
    return response.data;
  },

  deleteWorker: async (id) => {
    const response = await api.delete(`/api/workers/${id}`);
    return response.data;
  },
};

export default productionApi;
