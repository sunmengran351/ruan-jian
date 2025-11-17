<template>
  <div class="authors">
    <!-- 作者搜索区域 -->
    <div class="search-section card">
      <h2>作者信息</h2>
      <div class="search-controls">
        <input 
          v-model="searchQuery" 
          type="text" 
          placeholder="搜索作者姓名..." 
          class="input"
          @input="handleSearch"
        >
        <select v-model="sortBy" @change="handleSort" class="input">
          <option value="name">按姓名排序</option>
          <option value="nationality">按国籍排序</option>
        </select>
      </div>
    </div>

    <!-- 作者列表 -->
    <div class="authors-list">
      <div v-if="loading" class="loading">
        <p>正在加载作者数据...</p>
      </div>

      <div v-else-if="authors.length === 0" class="empty-state">
        <p>没有找到符合条件的作者</p>
      </div>

      <div v-else class="authors-grid grid grid-2">
        <div v-for="author in authors" :key="author.id" class="author-card card">
          <div class="author-header">
            <h3 class="author-name">{{ author.name }}</h3>
            <span class="author-nationality">{{ author.nationality || '未知' }}</span>
          </div>
          
          <div class="author-info">
            <p v-if="author.birth_date" class="author-birthdate">
              <strong>出生日期：</strong>{{ formatDate(author.birth_date) }}
            </p>
            <p v-if="author.biography" class="author-biography">
              <strong>简介：</strong>{{ author.biography }}
            </p>
          </div>

          <!-- 作者作品列表 -->
          <div class="author-books">
            <h4>主要作品</h4>
            <div v-if="author.books && author.books.length > 0">
              <div 
                v-for="book in author.books.slice(0, 3)" 
                :key="book.id" 
                class="book-item"
              >
                <span class="book-title">{{ book.title }}</span>
                <span class="book-rating">{{ book.rating }} ⭐</span>
              </div>
              <p v-if="author.books.length > 3" class="more-books">
                还有 {{ author.books.length - 3 }} 部作品...
              </p>
            </div>
            <p v-else class="no-books">暂无作品信息</p>
          </div>
        </div>
      </div>
    </div>

    <!-- 分页控制 -->
    <div v-if="authors.length > 0" class="pagination card">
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
        :disabled="authors.length < pageSize"
        class="btn"
      >
        下一页
      </button>
    </div>

    <!-- 作者统计信息 -->
    <div class="author-stats card">
      <h3>作者统计</h3>
      <div class="stats-grid grid grid-3">
        <div class="stat-item">
          <strong>总作者数：</strong>{{ stats.totalAuthors || 0 }}
        </div>
        <div class="stat-item">
          <strong>不同国籍：</strong>{{ stats.nationalitiesCount || 0 }}
        </div>
        <div class="stat-item">
          <strong>平均作品数：</strong>{{ stats.avgBooksPerAuthor || 0 }}
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import supabase from '../config/supabase'

export default {
  name: 'Authors',
  setup() {
    const authors = ref([])
    const loading = ref(true)
    const searchQuery = ref('')
    const sortBy = ref('name')
    const currentPage = ref(1)
    const pageSize = ref(6)
    const stats = ref({})

    const fetchAuthors = async () => {
      try {
        loading.value = true
        
        let query = supabase
          .from('authors')
          .select(`
            *,
            books(title, rating)
          `)

        // 应用搜索条件
        if (searchQuery.value) {
          query = query.ilike('name', `%${searchQuery.value}%`)
        }

        // 应用排序
        query = query.order(sortBy.value, { ascending: true })

        // 应用分页
        const from = (currentPage.value - 1) * pageSize.value
        const to = from + pageSize.value - 1
        query = query.range(from, to)

        const { data, error } = await query

        if (error) throw error
        
        // 对每个作者的作品按评分排序
        authors.value = (data || []).map(author => ({
          ...author,
          books: (author.books || []).sort((a, b) => b.rating - a.rating)
        }))
      } catch (error) {
        console.error('获取作者数据失败:', error)
      } finally {
        loading.value = false
      }
    }

    const fetchAuthorStats = async () => {
      try {
        // 获取总作者数
        const { count: totalAuthors } = await supabase
          .from('authors')
          .select('*', { count: 'exact', head: true })

        // 获取不同国籍数量
        const { data: nationalities } = await supabase
          .from('authors')
          .select('nationality')
          .not('nationality', 'is', null)

        const nationalitiesCount = new Set(nationalities?.map(a => a.nationality) || []).size

        // 获取每个作者的作品数量
        const { data: booksByAuthor } = await supabase
          .from('books')
          .select('author_id')

        const authorBooksCount = {}
        booksByAuthor?.forEach(book => {
          if (book.author_id) {
            authorBooksCount[book.author_id] = (authorBooksCount[book.author_id] || 0) + 1
          }
        })

        const bookCounts = Object.values(authorBooksCount)
        const avgBooksPerAuthor = bookCounts.length > 0 
          ? (bookCounts.reduce((a, b) => a + b, 0) / bookCounts.length).toFixed(1)
          : 0

        stats.value = {
          totalAuthors: totalAuthors || 0,
          nationalitiesCount,
          avgBooksPerAuthor
        }
      } catch (error) {
        console.error('获取作者统计信息失败:', error)
      }
    }

    const handleSearch = () => {
      currentPage.value = 1
      fetchAuthors()
    }

    const handleSort = () => {
      currentPage.value = 1
      fetchAuthors()
    }

    const previousPage = () => {
      if (currentPage.value > 1) {
        currentPage.value--
        fetchAuthors()
      }
    }

    const nextPage = () => {
      currentPage.value++
      fetchAuthors()
    }

    const formatDate = (dateString) => {
      if (!dateString) return '未知'
      return new Date(dateString).toLocaleDateString('zh-CN')
    }

    onMounted(() => {
      fetchAuthors()
      fetchAuthorStats()
    })

    return {
      authors,
      loading,
      searchQuery,
      sortBy,
      currentPage,
      pageSize,
      stats,
      handleSearch,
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
  grid-template-columns: 1fr auto;
  gap: 1rem;
  margin-top: 1rem;
}

.author-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 1rem;
  border-bottom: 1px solid #eee;
  padding-bottom: 0.5rem;
}

.author-name {
  margin: 0;
  color: #333;
}

.author-nationality {
  background: #667eea;
  color: white;
  padding: 0.3rem 0.8rem;
  border-radius: 15px;
  font-size: 0.8rem;
  font-weight: bold;
}

.author-info {
  margin-bottom: 1rem;
}

.author-birthdate,
.author-biography {
  margin: 0.5rem 0;
  color: #666;
  font-size: 0.9rem;
}

.author-biography {
  line-height: 1.4;
}

.author-books {
  margin-top: 1rem;
  padding-top: 1rem;
  border-top: 1px solid #eee;
}

.author-books h4 {
  margin-bottom: 0.5rem;
  color: #333;
}

.book-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin: 0.3rem 0;
  padding: 0.3rem 0.5rem;
  background: #f8f9fa;
  border-radius: 5px;
}

.book-title {
  font-size: 0.9rem;
  color: #333;
}

.book-rating {
  font-size: 0.8rem;
  color: #ffa500;
  font-weight: bold;
}

.more-books,
.no-books {
  font-style: italic;
  color: #888;
  font-size: 0.9rem;
  margin-top: 0.5rem;
}

.pagination {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 1rem;
  margin: 2rem 0;
}

.author-stats {
  margin-top: 2rem;
}

.stats-grid {
  margin-top: 1rem;
}

.stat-item {
  text-align: center;
  padding: 1rem;
  background: #f8f9fa;
  border-radius: 5px;
}

.stat-item strong {
  color: #667eea;
}

@media (max-width: 768px) {
  .search-controls {
    grid-template-columns: 1fr;
  }
  
  .author-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 0.5rem;
  }
}
</style>