<template>
  <div class="books">
    <!-- 搜索和筛选区域 -->
    <div class="search-section card">
      <h2>图书列表</h2>
      <div class="search-controls">
        <input 
          v-model="searchQuery" 
          type="text" 
          placeholder="搜索图书标题..." 
          class="input"
          @input="handleSearch"
        >
        <select v-model="selectedCategory" @change="handleFilter" class="input">
          <option value="">所有分类</option>
          <option v-for="category in categories" :key="category.id" :value="category.id">
            {{ category.name }}
          </option>
        </select>
        <select v-model="sortBy" @change="handleSort" class="input">
          <option value="rating">按评分排序</option>
          <option value="title">按书名排序</option>
          <option value="publish_date">按出版日期排序</option>
        </select>
      </div>
    </div>

    <!-- 图书列表 -->
    <div class="books-list">
      <div v-if="loading" class="loading">
        <p>正在加载图书数据...</p>
      </div>

      <div v-else-if="books.length === 0" class="empty-state">
        <p>没有找到符合条件的图书</p>
      </div>

      <div v-else class="books-grid grid grid-3">
        <div v-for="book in books" :key="book.id" class="book-card">
          <div class="book-header">
            <h3 class="book-title">{{ book.title }}</h3>
            <span class="book-rating">{{ book.rating }} ⭐</span>
          </div>
          <p class="book-author">作者：{{ book.authors?.name || '未知' }}</p>
          <p class="book-category">分类：{{ book.categories?.name || '未分类' }}</p>
          <p class="book-publisher">出版社：{{ book.publisher || '未知' }}</p>
          <p class="book-publish-date">出版日期：{{ formatDate(book.publish_date) }}</p>
          <p class="book-pages">页数：{{ book.page_count || '未知' }} 页</p>
          <p class="book-isbn">ISBN：{{ book.isbn || '未提供' }}</p>
          <p class="book-description">{{ book.description }}</p>
        </div>
      </div>
    </div>

    <!-- 分页控制 -->
    <div v-if="books.length > 0" class="pagination card">
      <button 
        @click="previousPage" 
        :disabled="currentPage === 1"
        class="btn"
      >
        上一页
      </button>
      <span>第 {{ currentPage }} 页</span>
      <button 
        @click="nextPage" 
        :disabled="books.length < pageSize"
        class="btn"
      >
        下一页
      </button>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import supabase from '../config/supabase'

export default {
  name: 'Books',
  setup() {
    const books = ref([])
    const categories = ref([])
    const loading = ref(true)
    const searchQuery = ref('')
    const selectedCategory = ref('')
    const sortBy = ref('rating')
    const currentPage = ref(1)
    const pageSize = ref(9)

    const fetchBooks = async () => {
      try {
        loading.value = true
        
        let query = supabase
          .from('books')
          .select(`
            *,
            authors(name),
            categories(name)
          `)

        // 应用搜索条件
        if (searchQuery.value) {
          query = query.ilike('title', `%${searchQuery.value}%`)
        }

        // 应用分类筛选
        if (selectedCategory.value) {
          query = query.eq('category_id', selectedCategory.value)
        }

        // 应用排序
        query = query.order(sortBy.value, { 
          ascending: sortBy.value === 'title' 
        })

        // 应用分页
        const from = (currentPage.value - 1) * pageSize.value
        const to = from + pageSize.value - 1
        query = query.range(from, to)

        const { data, error } = await query

        if (error) throw error
        books.value = data || []
      } catch (error) {
        console.error('获取图书数据失败:', error)
      } finally {
        loading.value = false
      }
    }

    const fetchCategories = async () => {
      try {
        const { data, error } = await supabase
          .from('categories')
          .select('*')
          .order('name')

        if (error) throw error
        categories.value = data || []
      } catch (error) {
        console.error('获取分类数据失败:', error)
      }
    }

    const handleSearch = () => {
      currentPage.value = 1
      fetchBooks()
    }

    const handleFilter = () => {
      currentPage.value = 1
      fetchBooks()
    }

    const handleSort = () => {
      currentPage.value = 1
      fetchBooks()
    }

    const previousPage = () => {
      if (currentPage.value > 1) {
        currentPage.value--
        fetchBooks()
      }
    }

    const nextPage = () => {
      currentPage.value++
      fetchBooks()
    }

    const formatDate = (dateString) => {
      if (!dateString) return '未知'
      return new Date(dateString).toLocaleDateString('zh-CN')
    }

    onMounted(() => {
      fetchCategories()
      fetchBooks()
    })

    return {
      books,
      categories,
      loading,
      searchQuery,
      selectedCategory,
      sortBy,
      currentPage,
      pageSize,
      handleSearch,
      handleFilter,
      handleSort,
      previousPage,
      nextPage,
      formatDate
    }
  }
}
</script>

<style scoped>
.search-section {
  margin-bottom: 2rem;
}

.search-controls {
  display: grid;
  grid-template-columns: 1fr auto auto;
  gap: 1rem;
  margin-top: 1rem;
}

.book-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 1rem;
}

.book-title {
  margin: 0;
  flex: 1;
}

.book-rating {
  background: #ffd700;
  color: #333;
  padding: 0.2rem 0.5rem;
  border-radius: 10px;
  font-weight: bold;
  font-size: 0.8rem;
}

.book-author,
.book-category,
.book-publisher,
.book-publish-date,
.book-pages,
.book-isbn {
  margin: 0.3rem 0;
  color: #666;
  font-size: 0.9rem;
}

.book-description {
  margin-top: 1rem;
  color: #888;
  font-size: 0.85rem;
  line-height: 1.4;
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.pagination {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 1rem;
  margin-top: 2rem;
}

.pagination button:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.empty-state {
  text-align: center;
  padding: 3rem;
  color: #666;
}

@media (max-width: 768px) {
  .search-controls {
    grid-template-columns: 1fr;
  }
}
</style>