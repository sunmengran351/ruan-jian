-- 图书信息查询平台数据库表结构
-- 设计3张表：books（图书表）、authors（作者表）、categories（分类表）

-- 创建分类表
CREATE TABLE categories (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建作者表
CREATE TABLE authors (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    biography TEXT,
    birth_date DATE,
    nationality VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建图书表
CREATE TABLE books (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(300) NOT NULL,
    isbn VARCHAR(13) UNIQUE,
    author_id UUID REFERENCES authors(id) ON DELETE SET NULL,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    publish_date DATE,
    publisher VARCHAR(200),
    page_count INTEGER,
    description TEXT,
    cover_image_url VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 插入示例数据到分类表
INSERT INTO categories (name, description) VALUES 
('文学小说', '包括小说、散文、诗歌等文学作品'),
('科学技术', '包括计算机科学、工程技术、自然科学等'),
('历史传记', '历史事件、人物传记类书籍'),
('艺术设计', '艺术理论、设计作品欣赏等'),
('经济管理', '经济学、管理学、商业类书籍');

-- 插入示例数据到作者表
INSERT INTO authors (name, biography, nationality) VALUES 
('鲁迅', '中国现代文学的奠基人', '中国'),
('J.K.罗琳', '哈利·波特系列小说作者', '英国'),
('刘慈欣', '科幻小说《三体》作者', '中国'),
('余华', '《活着》等现实主义作品作者', '中国'),
('村上春树', '日本当代著名作家', '日本');

-- 插入示例数据到图书表
INSERT INTO books (title, isbn, author_id, category_id, publish_date, publisher, page_count, description, rating) VALUES 
('三体', '9787536692930', 
 (SELECT id FROM authors WHERE name = '刘慈欣'),
 (SELECT id FROM categories WHERE name = '科学技术'),
 '2008-01-01', '重庆出版社', 302, '科幻小说经典之作，获得雨果奖', 4.8),

('活着', '9787506365437',
 (SELECT id FROM authors WHERE name = '余华'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '2012-08-01', '作家出版社', 191, '讲述中国农民的苦难与坚韧', 4.7),

('哈利·波特与魔法石', '9787020033430',
 (SELECT id FROM authors WHERE name = 'J.K.罗琳'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '2000-09-01', '人民文学出版社', 191, '魔法世界的入门经典', 4.9),

('呐喊', '9787020002719',
 (SELECT id FROM authors WHERE name = '鲁迅'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '1973-03-01', '人民文学出版社', 256, '鲁迅小说集代表作', 4.6),

('挪威的森林', '9787544258607',
 (SELECT id FROM authors WHERE name = '村上春树'),
 (SELECT id FROM categories WHERE name = '文学小说'),
 '2007-07-01', '上海译文出版社', 395, '村上春树的代表作之一', 4.5);

-- 启用行级安全策略（RLS）
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE authors ENABLE ROW LEVEL SECURITY;
ALTER TABLE books ENABLE ROW LEVEL SECURITY;

-- 创建允许所有人读取的策略（因为我们不需要登录注册）
CREATE POLICY "Allow public read access on categories" ON categories FOR SELECT USING (true);
CREATE POLICY "Allow public read access on authors" ON authors FOR SELECT USING (true);
CREATE POLICY "Allow public read access on books" ON books FOR SELECT USING (true);

-- 创建索引以提高查询性能
CREATE INDEX idx_books_category_id ON books(category_id);
CREATE INDEX idx_books_author_id ON books(author_id);
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_rating ON books(rating DESC);
CREATE INDEX idx_authors_name ON authors(name);
CREATE INDEX idx_categories_name ON categories(name);