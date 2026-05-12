<template>
  <div class="create-order-page">
    <el-card style="max-width:680px; margin:0 auto">
      <template #header>
        <div style="display:flex; justify-content:space-between; align-items:center">
          <span style="font-size:16px; font-weight:600">创建贸易订单</span>
          <el-button @click="$router.back()">返回</el-button>
        </div>
      </template>

      <!-- 填空 E -->
      <el-form
        ref="formRef"
        :model="form"
        :rules="rules"
        label-width="100px"
      >
        <el-form-item label="买方企业" prop="buyerName">
          <el-input v-model="form.buyerName" placeholder="请输入买方企业名称" />
        </el-form-item>

        <el-form-item label="卖方企业" prop="sellerName">
          <el-input v-model="form.sellerName" placeholder="请输入卖方企业名称" />
        </el-form-item>

        <el-form-item label="货物描述" prop="goodsDesc">
          <el-input v-model="form.goodsDesc" type="textarea" :rows="3"
                    placeholder="请描述货物信息" />
        </el-form-item>

        <el-form-item label="金额（分）" prop="amount">
          <el-input-number v-model="form.amount" :min="1" style="width:100%" />
        </el-form-item>

        <el-form-item label="单证哈希">
          <el-input v-model="form.docHash" placeholder="文件 SHA-256 或 IPFS CID（可选）" />
        </el-form-item>

        <el-form-item label="备注">
          <el-input v-model="form.remark" placeholder="备注（可选）" />
        </el-form-item>

        <el-form-item>
          <!-- 填空 F -->
          <el-button type="primary" :loading="submitting" @click="handleSubmit">
            提交上链
          </el-button>
          <el-button @click="$router.back()" style="margin-left:12px">取消</el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { createOrder } from '@/api/trade.js'

const router     = useRouter()
const formRef    = ref(null)
const submitting = ref(false)

const form = reactive({
  buyerName:  '',
  sellerName: '',
  goodsDesc:  '',
  amount:     1000,
  docHash:    '',
  remark:     ''
})

const rules = {
  buyerName:  [{ required: true, message: '请输入买方企业名称', trigger: 'blur' }],
  sellerName: [{ required: true, message: '请输入卖方企业名称', trigger: 'blur' }],
  goodsDesc:  [{ required: true, message: '请输入货物描述',     trigger: 'blur' }],
  amount:     [{ required: true, message: '请输入金额',         trigger: 'change' }]
}

// 填空 G
const handleSubmit = async () => {
  try {
    await formRef.value.validate()
    submitting.value = true
    const res = await createOrder(form)
    ElMessage.success('订单创建成功，已上链存证')
    router.push(`/order/${res.data.id}`)
  } catch (err) {
    ElMessage.error('创建失败：' + (err.message || '表单校验失败'))
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.create-order-page { padding: 16px; }
</style>