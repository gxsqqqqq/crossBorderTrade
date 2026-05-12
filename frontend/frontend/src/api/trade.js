import axios from 'axios'
import { ElMessage } from 'element-plus'

/**
 * axios 实例
 * baseURL 已设置为 /api，Vite proxy 将请求转发到 http://localhost:8080
 */
const request = axios.create({
  baseURL: '/api',
  timeout: 10000,
  headers: { 'Content-Type': 'application/json' }
})

// 响应拦截器：统一处理错误提示
request.interceptors.response.use(
  response => response.data,
  error => {
    ElMessage.error(error.message || '请求失败')
    return Promise.reject(error)
  }
)

// ─────────────────────────────────────────────────────────────
//  ★ 题目 3-1 填空 A ★  已修正
// ─────────────────────────────────────────────────────────────
export const getOrderList = (params) => {
  return request.get('/orders', { params });
}

// ─────────────────────────────────────────────────────────────
//  ★ 题目 3-1 填空 B ★  已修正
// ─────────────────────────────────────────────────────────────
export const createOrder = (data) => {
  return request.post('/orders', data);
}

// ─────────────────────────────────────────────────────────────
//  ★ 题目 3-1 填空 C ★  已修正
// ─────────────────────────────────────────────────────────────
export const getOrderDetail = (id) => {
  return request.get(`/orders/${id}`);
}

/**
 * 更新订单状态
 * 此函数已完整实现，供参考
 */
export const updateOrderStatus = (id, status) => {
  return request.put(`/orders/${id}/status`, null, { params: { status } })
}