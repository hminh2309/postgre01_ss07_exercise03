CREATE TABLE post (
post_id SERIAL PRIMARY KEY,
user_id INT NOT NULL,
content TEXT,
tags TEXT[],
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
is_public BOOLEAN DEFAULT TRUE
);
CREATE TABLE post_like (
user_id INT NOT NULL,
post_id INT NOT NULL,
liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
PRIMARY KEY (user_id, post_id)
);
INSERT INTO post (user_id, content, tags, is_public, created_at)
SELECT
    (random() * 100)::INT + 1,
    'Trải nghiệm ' || CASE WHEN i % 2 = 0 THEN 'du lịch' ELSE 'ẩm thực' END || ' tuyệt vời số ' || i,
    CASE WHEN i % 3 = 0 THEN ARRAY['travel', 'vacation'] ELSE ARRAY['food', 'review'] END,
    CASE WHEN i % 10 != 0 THEN TRUE ELSE FALSE END, -- 90% là public
    NOW() - (random() * 30 || ' days')::INTERVAL
FROM generate_series(1, 100000) AS i;

-- YÊU CẦU 1:
EXPLAIN ANALYZE
SELECT * FROM post WHERE is_public = TRUE AND content ILIKE '%du lịch%';
--1a:
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_post_content_lower ON post USING GIN (LOWER(content) gin_trgm_ops);
--1b:
EXPLAIN ANALYZE
SELECT * FROM post WHERE is_public = TRUE AND LOWER(content) LIKE '%du lịch%';
--2a;
EXPLAIN ANALYZE
SELECT * FROM post WHERE tags @> ARRAY['travel'];
CREATE INDEX idx_post_tags_gin ON post USING GIN (tags);
--2b:
EXPLAIN ANALYZE
SELECT * FROM post WHERE tags @> ARRAY['travel'];
-- YÊU CẦU 3:
EXPLAIN ANALYZE
SELECT * FROM post WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';

-- 3a.
CREATE INDEX idx_post_recent_public ON post(created_at DESC) WHERE is_public = TRUE;
--3b
EXPLAIN ANALYZE
SELECT * FROM post WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';

CREATE INDEX idx_post_user_created ON post (user_id, created_at DESC);
--4a:
CREATE INDEX idx_post_user_created ON post (user_id, created_at DESC);
-- 4b.
EXPLAIN ANALYZE
SELECT * FROM post
WHERE user_id = 5
ORDER BY created_at DESC
LIMIT 10;
