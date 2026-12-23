-- 보너스 과제 (SQLite)
-- 실행: sqlite3 -header -column cafe.db ".read sql/bonus.sql"  (queries.sql까지 실행한 다음에)
-- 2번의 첫 INSERT는 일부러 에러를 낸다. 에러 한 줄이 나오는 것이 정상이다.

-- SQLite 전용: 외래 키 검사 켜기
PRAGMA foreign_keys = ON;

-- ===== 보너스 1. 같은 요구를 두 방식으로: 프라페를 주문한 적이 있는 고객 =====

-- 1-1. JOIN: 산 횟수만큼 같은 이름이 겹쳐 나오므로 DISTINCT로 한 번만 남긴다.
SELECT DISTINCT c.customer_id, c.name
FROM customer AS c
INNER JOIN orders     AS o ON o.customer_id = c.customer_id
INNER JOIN order_item AS i ON i.order_id = o.order_id
INNER JOIN menu       AS m ON m.menu_id = i.menu_id
WHERE m.category = '프라페'
ORDER BY c.customer_id;

-- 1-2. 서브쿼리: 고객 테이블에서만 뽑으므로 겹치지 않는다.
SELECT customer_id, name
FROM customer
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders AS o
    INNER JOIN order_item AS i ON i.order_id = o.order_id
    INNER JOIN menu       AS m ON m.menu_id = i.menu_id
    WHERE m.category = '프라페'
)
ORDER BY customer_id;

-- 1-3. 1-1에서 DISTINCT를 빼면 몇 줄이 나오는지 확인한다.
SELECT COUNT(*) AS rows_without_distinct
FROM orders AS o
INNER JOIN order_item AS i ON i.order_id = o.order_id
INNER JOIN menu       AS m ON m.menu_id = i.menu_id
WHERE m.category = '프라페';

-- ===== 보너스 2. 데이터 정합성 깨뜨려 보기 =====

-- 2-1. 없는 고객 99번의 주문을 넣는다. 외래 키 에러가 나야 한다.
INSERT INTO orders (order_id, customer_id, ordered_at, status)
VALUES (21, 99, '2026-12-23', '준비중');

-- 2-2. 고친 입력: 실제로 있는 고객 10번으로 바꾼다.
-- 연습이라 확인만 하고 ROLLBACK으로 되돌린다.
BEGIN;
INSERT INTO orders (order_id, customer_id, ordered_at, status)
VALUES (21, 10, '2026-12-23', '준비중');
SELECT order_id, customer_id, ordered_at, status FROM orders WHERE order_id = 21;
ROLLBACK;

-- ===== 보너스 3. 핵심 지표 3개 =====

-- 3-1. 총매출
SELECT SUM(quantity * unit_price) AS total_sales
FROM order_item;

-- 3-2. 많이 팔린 메뉴 3위까지
-- LIMIT은 표준 SQL이 아니다(SQLite·MySQL·PostgreSQL 문법).
SELECT m.name, SUM(i.quantity) AS cups
FROM order_item AS i
INNER JOIN menu AS m ON m.menu_id = i.menu_id
GROUP BY m.menu_id, m.name
ORDER BY cups DESC, m.name
LIMIT 3;

-- 3-3. 주문당 평균 금액: 총매출을 주문 수로 나눈다.
-- AVG(quantity * unit_price)는 주문이 아니라 상세 한 줄의 평균이라 쓰지 않는다.
SELECT SUM(quantity * unit_price) / COUNT(DISTINCT order_id) AS avg_order_amount
FROM order_item;
