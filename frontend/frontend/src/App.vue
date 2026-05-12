<template>
  <el-container style="min-height: 100vh">
    <!-- 顶部导航 -->
    <el-header style="background:#1a4fa0; display:flex; align-items:center; padding:0 24px">
      <span style="color:#fff; font-size:18px; font-weight:600">
        数字丝路跨境贸易供应链协同系统
      </span>
      <el-menu
        :router="true"
        mode="horizontal"
        background-color="#1a4fa0"
        text-color="#cce"
        active-text-color="#fff"
        style="margin-left:auto; border-bottom:none"
      >
        <el-menu-item index="/">订单列表</el-menu-item>
        <el-menu-item index="/create">创建订单</el-menu-item>
      </el-menu>
    </el-header>

    <!-- 主内容 -->
    <el-main>
      <router-view />
    </el-main>
  </el-container>
</template>

<script setup>
// 根组件，仅提供布局框架
</script>
