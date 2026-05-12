<template>
  <div class="order-detail-page">
    <el-card v-loading="loading" style="max-width:800px; margin:0 auto">
      <template #header>
        <div style="display:flex; justify-content:space-between; align-items:center">
          <span style="font-size:16px; font-weight:600">订单详情</span>
          <el-button @click="$router.back()">返回</el-button>
        </div>
      </template>

      <el-descriptions v-if="order" :column="2" border>
        <el-descriptions-item label="订单号">{{ order.orderNo }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="statusTagType(order.status)">{{ statusLabel(order.status) }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="买方企业">{{ order.buyerName }}</el-descriptions-item>
        <el-descriptions-item label="卖方企业">{{ order.sellerName }}</el-descriptions-item>
        <el-descriptions-item label="货物描述" :span="2">{{ order.goodsDesc }}</el-descriptions-item>
        <el-descriptions-item label="金额（分）">{{ order.amount }}</el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ order.createTime }}</el-descriptions-item>
        <el-descriptions-item label="链上订单ID">{{ order.chainOrderId ?? '—' }}</el-descriptions-item>
        <el-descriptions-item label="上链交易哈希">
          <span style="word-break:break-all; font-size:12px">{{ order.txHash ?? '—' }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="单证哈希" :span="2">
          <span style="word-break:break-all; font-size:12px">{{ order.docHash ?? '—' }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="备注" :span="2">{{ order.remark ?? '—' }}</el-descriptions-item>
      </el-descriptions>

      <el-empty v-else-if="!loading" description="订单不存在" />

      <!-- 状态更新操作 -->
      <div v-if="order" style="margin-top:24px">
        <el-divider>状态流转</el-divider>
        <el-form :inline="true">
          <el-form-item label="新状态">
            <el-select v-model="newStatus" placeholder="选择新状态" style="width:160px">
              <el-option v-for="s in statusOptions" :key="s.value"
                         :label="s.label" :value="s.value" />
            </el-select>
          </el-form-item>
          <el-form-item>
            <el-button type="primary" :loading="updating" @click="handleUpdateStatus">
              更新状态
            </el-button>
          </el-form-item>
        </el-form>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { getOrderDetail, updateOrderStatus } from '@/api/trade.js'

const route    = useRoute()
const router   = useRouter()
const loading  = ref(false)
const updating = ref(false)
const order    = ref(null)
const newStatus = ref(null)

const statusOptions = [
  { value: 0, label: '已创建' },
  { value: 1, label: '已确认' },
  { value: 2, label: '已发运' },
  { value: 3, label: '已清关' },
  { value: 4, label: '已结算' },
  { value: 5, label: '争议中' }
]

const statusLabel = (s) => statusOptions.find(o => o.value === s)?.label ?? '未知'
const statusTagType = (s) => ({ 0:'info', 1:'', 2:'warning', 3:'success', 4:'success', 5:'danger' }[s] ?? 'info')

const loadDetail = async () => {
  loading.value = true
  try {
    const res = await getOrderDetail(route.params.id)
    order.value = res.data
  } catch (e) {
    ElMessage.error('加载订单详情失败')
  } finally {
    loading.value = false
  }
}

const handleUpdateStatus = async () => {
  if (newStatus.value === null) {
    ElMessage.warning('请先选择新状态')
    return
  }
  updating.value = true
  try {
    await updateOrderStatus(order.value.id, newStatus.value)
    ElMessage.success('状态更新成功')
    await loadDetail()
  } catch (e) {
    ElMessage.error('状态更新失败: ' + e.message)
  } finally {
    updating.value = false
  }
}

onMounted(loadDetail)
</script>

<style scoped>
.order-detail-page { padding: 16px; }
</style>
