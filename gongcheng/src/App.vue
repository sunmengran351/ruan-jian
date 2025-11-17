<template>
  <div id="app">
    <!-- 页面头部 -->
    <header class="header">
      <div class="container">
        <h1>📚 图书信息查询平台</h1>
        <p>探索丰富的图书世界，发现经典与新知</p>
      </div>
    </header>

    <!-- 导航栏 -->
    <nav class="nav">
      <div class="container">
        <ul>
          <li><router-link to="/">首页</router-link></li>
          <li><router-link to="/books">图书列表</router-link></li>
          <li><router-link to="/authors">作者信息</router-link></li>
        </ul>
      </div>
    </nav>

    <!-- 主要内容区域 -->
    <main class="container">
      <router-view></router-view>
    </main>
  </div>
</template>

<script>
export default {
  name: 'App'
}
</script>

<style scoped>
/* 样式已包含在全局 style.css 中 */
</style>