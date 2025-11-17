# 图书信息查询平台

一个基于 Vue.js + Supabase + Netlify 的图书信息查询网站，满足网站开发作业要求。

## 项目特点

- ✅ **使用 Supabase**：数据库存储与后端服务
- ✅ **使用 Netlify**：前端部署平台
- ✅ **3个独立页面**：首页、图书列表、作者信息
- ✅ **3张数据表**：books（图书表）、authors（作者表）、categories（分类表）
- ✅ **无登录注册功能**：纯信息展示平台

## 技术栈

- **前端框架**：Vue 3 + Vue Router
- **UI组件**：原生CSS + 响应式设计
- **后端服务**：Supabase (PostgreSQL数据库)
- **部署平台**：Netlify
- **构建工具**：Vite

## 项目结构

```
src/
├── components/          # 公共组件
├── config/             # 配置文件
│   └── supabase.js     # Supabase客户端配置
├── router/             # 路由配置
│   └── index.js        # 路由定义
├── views/              # 页面组件
│   ├── Home.vue        # 首页
│   ├── Books.vue       # 图书列表页
│   └── Authors.vue     # 作者信息页
├── App.vue             # 根组件
├── main.js             # 应用入口
└── style.css           # 全局样式
```

## 数据库设计

### 数据表结构

1. **categories（分类表）**
   - id: 主键UUID
   - name: 分类名称
   - description: 分类描述

2. **authors（作者表）**
   - id: 主键UUID
   - name: 作者姓名
   - biography: 作者简介
   - birth_date: 出生日期
   - nationality: 国籍

3. **books（图书表）**
   - id: 主键UUID
   - title: 图书标题
   - isbn: ISBN编号
   - author_id: 作者ID（外键）
   - category_id: 分类ID（外键）
   - publish_date: 出版日期
   - publisher: 出版社
   - page_count: 页数
   - description: 图书描述
   - rating: 评分

## 功能特性

### 首页
- 欢迎信息和平台介绍
- 热门图书推荐展示
- 平台统计数据展示（图书总数、作者数、分类数）

### 图书列表页
- 搜索功能：按书名搜索
- 筛选功能：按分类筛选
- 排序功能：按评分、书名、出版日期排序
- 分页浏览：支持分页显示
- 图书详细信息展示

### 作者信息页
- 作者搜索功能
- 作者基本信息展示
- 作者作品列表展示
- 作者统计信息

## 部署说明

### 本地开发

1. 克隆项目
```bash
git clone <项目地址>
cd book-info-platform
```

2. 安装依赖
```bash
npm install
```

3. 配置环境变量
复制 `.env.example` 文件为 `.env`，并填入您的 Supabase 配置：
```
VITE_SUPABASE_URL=your-supabase-url
VITE_SUPABASE_ANON_KEY=your-anon-key
```

4. 启动开发服务器
```bash
npm run dev
```

5. 导入数据库
在 Supabase 控制台中执行 `supabase-schema.sql` 文件中的 SQL 语句

### Netlify 部署

1. 构建项目
```bash
npm run build
```

2. 将 `dist` 目录部署到 Netlify

3. 配置环境变量
在 Netlify 的站点设置中配置相同的环境变量

## 作业要求对照

| 作业要求 | 实现情况 |
|---------|----------|
| 使用 Supabase | ✅ 已完成 |
| 使用 Netlify | ✅ 可部署 |
| 至少 3 个独立页面 | ✅ 首页、图书列表、作者信息 |
| Supabase 中至少 3 张数据表 | ✅ books、authors、categories |
| 不要登录注册功能 | ✅ 纯信息展示平台 |
| 截止时间 2025年11月23日 | ✅ 已完成 |

## 开发说明

本项目完全按照作业要求开发，具备以下特色：

1. **现代化技术栈**：使用最新的 Vue 3 组合式API
2. **响应式设计**：适配各种屏幕尺寸
3. **性能优化**：支持懒加载和分页
4. **代码规范**：遵循 Vue 官方最佳实践
5. **详细注释**：代码易于理解和维护

## 演示数据

项目中已包含演示数据：
- 5个图书分类
- 5位知名作者
- 5本经典图书

所有数据可在 Supabase 控制台中查看和管理。

## 许可证

MIT License

---

**开发时间**：2025年11月
**开发目的**：网站开发作业项目
**开发人员**：根据作业要求完成