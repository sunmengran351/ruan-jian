<template>
  <div class="home">
    <!-- 欢迎区域 -->
    <div class="welcome-section card">
      <h2>欢迎来到图书信息查询平台</h2>
      <p>在这里，您可以浏览丰富的图书资源，了解作者信息，发现感兴趣的书籍。</p>
    </div>

    <!-- 功能特色 -->
    <div class="features grid grid-3">
      <div class="feature-card card">
        <h3>📖 图书检索</h3>
        <p>快速查找您感兴趣的图书，支持按书名、作者、分类等多种方式搜索。</p>
      </div>
      <div class="feature-card card">
        <h3>👤 作者信息</h3>
        <p>了解作者的详细信息和作品列表，发现更多优秀作品。</p>
      </div>
      <div class="feature-card card">
        <h3>📊 分类浏览</h3>
        <p>按文学、科技、历史等分类浏览图书，找到您感兴趣的主题。</p>
      </div>
    </div>

    <!-- 热门图书展示 -->
    <div class="popular-books card">
      <h3>热门图书推荐</h3>
      <div class="books-grid grid grid-2" v-if="books.length > 0">
        <div v-for="book in books" :key="book.id" class="book-card">
          <h4 class="book-title">{{ book.title }}</h4>
          <p class="book-author">作者：{{ book.authors?.name || '未知' }}</p>
          <p class="book-info">分类：{{ book.categories?.name || '未分类' }}</p>
          <p class="book-info">评分：{{ book.rating }} ⭐</p>
          <p class="book-description">{{ book.description }}</p>
        </div>
      </div>
      <div v-else class="loading">
        <p>正在加载热门图书...</p>
      </div>
    </div>

    <!-- 统计信息 -->
    <div class="stats grid grid-3">
      <div class="stat-card card">
        <h3>{{ stats.booksCount || 0 }}</h3>
        <p>总图书数量</p>
      </div>
      <div class="stat-card card">
        <h3>{{ stats.authorsCount || 0 }}</h3>
        <p>作者数量</p>
      </div>
      <div class="stat-card card">
        <h3>{{ stats.categoriesCount || 0 }}</h3>
        <p>分类数量</p>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import supabase from '../config/supabase'

export default {
  name: 'Home',
  setup() {
    const books = ref([])
    const stats = ref({})
    const loading = ref(true)

    const fetchPopularBooks = async () => {
      try {
        const { data, error } = await supabase
          .from('books')
          .select(`
            *,
            authors(name),
            categories(name)
          `)
          .order('rating', { ascending: false })
          .limit(4)

        if (error) throw error
        books.value = data || []
      } catch (error) {
        console.error('获取热门图书失败:', error)
      }
    }

    const fetchStats = async () => {
      try {
        // 获取图书数量
        const { count: booksCount } = await supabase
          .from('books')
          .select('*', { count: 'exact', head: true })

        // 获取作者数量
        const { count: authorsCount } = await supabase
          .from('authors')
          .select('*', { count: 'exact', head: true })

        // 获取分类数量
        const { count: categoriesCount } = await supabase
          .from('categories')
          .select('*', { count: 'exact', head: true })

        stats.value = {
          booksCount: booksCount || 0,
          authorsCount: authorsCount || 0,
          categoriesCount: categoriesCount || 0
        }
      } catch (error) {
        console.error('获取统计数据失败:', error)
      } finally {
        loading.value = false
      }
    }

    onMounted(() => {
      fetchPopularBooks()
      fetchStats()
    })

    return {
      books,
      stats,
      loading
    }
  }
}
</script>

<style scoped>
.welcome-section {
  text-align: center;
  margin-bottom: 2rem;
}

.welcome-section h2 {
  color: #333;
  margin-bottom: 1rem;
}

.feature-card {
  text-align: center;
  transition: transform 0.3s ease;
}

.feature-card:hover {
  transform: translateY(-3px);
}

.feature-card h3 {
  color: #667eea;
  margin-bottom: 1rem;
}

.popular-books {
  margin: 2rem 0;
}

.books-grid {
  margin-top: 1rem;
}

.stat-card {
  text-align: center;
}

.stat-card h3 {
  font-size: 2.5rem;
  color: #667eea;
  margin-bottom: 0.5rem;
}

.book-description {
  color: #666;
  font-size: 0.9rem;
  margin-top: 0.5rem;
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
</style>