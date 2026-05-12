<template>
  <div class="order-list-page">
    <el-card>
      <template #header>
        <div style="display:flex; justify-content:space-between; align-items:center">
          <span style="font-size:16px; font-weight:600">贸易订单列表</span>
          <el-button type="primary" @click="$router.push('/create')">
            <el-icon><Plus /></el-icon>创建订单
          </el-button>
        </div>
      </template>

      <!-- 筛选工具栏 -->
      <el-form :inline="true" style="margin-bottom:16px">
        <el-form-item label="订单状态">
          <el-select v-model="filterStatus" placeholder="全部" clearable style="width:140px"
                     @change="loadOrders">
            <el-option v-for="s in statusOptions" :key="s.value" :label="s.label" :value="s.value" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button @click="loadOrders">刷新</el-button>
        </el-form-item>
      </el-form>

      <!-- 表格 -->
      <el-table v-loading="loading" :data="orderList" border style="width:100%;margin-bottom:16px">
        <el-table-column label="订单号" prop="orderNo" width="180" />
        <el-table-column label="买方" prop="buyerName" min-width="120" />
        <el-table-column label="卖方" prop="sellerName" min-width="120" />
        <el-table-column label="货物描述" prop="goodsDesc" min-width="180" show-overflow-tooltip />
        <el-table-column label="金额（分）" prop="amount" width="120" align="right" />
        <el-table-column label="状态">
          <template #default="{ row }">
            <el-tag :type="statusTagType(row.status)">{{ statusLabel(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" prop="createTime" width="170" />
        <el-table-column label="操作" width="100">
          <template #default="{ row }">
            <el-button type="text" @click="$router.push(`/order/${row.id}`)">详情</el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :total="total"
        layout="total, prev, pager, next, jumper"
        background
        @current-change="handlePageChange"
        style="margin-top: 16px; justify-content: flex-end; display: flex;"
      />
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getOrderList } from '@/api/trade.js'

const router      = useRouter()
const loading     = ref(false)
const orderList   = ref([])
const filterStatus = ref(null)
const currentPage = ref(1)
const pageSize    = ref(10)
const total       = ref(0)

// 订单状态选项
const statusOptions = [
  { value: 0, label: '已创建' },
  { value: 1, label: '已确认' },
  { value: 2, label: '已发运' },
  { value: 3, label: '已清关' },
  { value: 4, label: '已结算' },
  { value: 5, label: '争议中' }
]

const statusLabel = (status) => {
  const opt = statusOptions.find(o => o.value === status)
  return opt ? opt.label : '未知'
}

const statusTagType = (status) => {
  const map = { 0: 'info', 1: '', 2: 'warning', 3: 'success', 4: 'success', 5: 'danger' }
  return map[status] ?? 'info'
}

// 加载订单列表
const loadOrders = async () => {
  loading.value = true
  try {
    const res = await getOrderList({ status: filterStatus.value })

    // ✅ 关键修复：如果返回的不是数组，就给空数组，避免报错
    if (!Array.isArray(res.data)) {
      orderList.value = []
      return
    }

    orderList.value = res.data
  } catch (error) {
    ElMessage.error('加载失败')
    orderList.value = [] // 失败也给空数组
  } finally {
    loading.value = false
  }
}
const handlePageChange = (page) => {
  currentPage.value = page
  loadOrders()
}

// 页面挂载自动加载
onMounted(() => {
  loadOrders()
})
</script>

<style scoped>
.order-list-page { padding: 16px; }
</style>