-- 핵심 쿼리 15개 (SQLite)
-- 실행: sqlite3 -header -column cafe.db ".read sql/queries.sql"  (schema.sql, seed.sql 다음에)
-- 13·14번은 데이터를 바꾸고 15번은 인덱스를 만든다. 다시 돌리려면 cafe.db를 지우고 schema.sql부터 실행한다.

-- SQLite 전용: 외래 키 검사 켜기
PRAGMA foreign_keys = ON;

-- ===== 기본 조회 4개 =====

-- 1. 5,000원 이상인 메뉴를 비싼 순으로 확인한다.
-- 가격이 같으면 이름순으로 정해 결과 순서가 늘 같게 한다.
SELECT name, category, price
FROM menu
WHERE price >= 5000
ORDER BY price DESC, name;

-- 2. 가장 비싼 메뉴 3개를 확인한다.
-- LIMIT은 표준 SQL이 아니다(SQLite·MySQL·PostgreSQL 문법).
SELECT name, price
FROM menu
ORDER BY price DESC, name
LIMIT 3;

-- 3. 12월 둘째 주(8일~14일)에 들어온 주문을 날짜순으로 확인한다.
SELECT order_id, customer_id, ordered_at, status
FROM orders
WHERE ordered_at BETWEEN '2026-12-08' AND '2026-12-14'
ORDER BY ordered_at;

-- 4. 이름에 '라떼'가 들어간 메뉴를 검색한다.
SELECT name, price
FROM menu
WHERE name LIKE '%라떼%'
ORDER BY price;

-- ===== 조인 4개 =====

-- 5. 주문마다 누가 언제 주문했는지 확인한다. (INNER JOIN: 주문이 있는 고객만 나온다)
SELECT c.name, o.order_id, o.ordered_at
FROM customer AS c
INNER JOIN orders AS o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_id;

-- 6. 김주은 고객이 언제 무엇을 몇 잔 샀는지 확인한다. (INNER JOIN으로 테이블 4개 연결)
SELECT o.ordered_at, m.name AS menu, i.quantity, i.quantity * i.unit_price AS amount
FROM customer AS c
INNER JOIN orders     AS o ON o.customer_id = c.customer_id
INNER JOIN order_item AS i ON i.order_id = o.order_id
INNER JOIN menu       AS m ON m.menu_id = i.menu_id
WHERE c.name = '김주은'
ORDER BY o.ordered_at, i.order_item_id;

-- 7. 주문이 없는 고객까지 모두 확인한다. (LEFT JOIN: 5번에 없던 이혜인이 빈 주문으로 남는다)
SELECT c.name, o.order_id, o.ordered_at
FROM customer AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_id;

-- 8. 한 번도 팔리지 않은 메뉴를 찾는다. (LEFT JOIN 뒤 짝이 없는 행만 남긴다)
SELECT m.name, m.category, m.price
FROM menu AS m
LEFT JOIN order_item AS i ON i.menu_id = m.menu_id
WHERE i.order_item_id IS NULL;

-- ===== 집계 3개 =====

-- 9. 고객별 주문 횟수를 많은 순으로 확인한다. (COUNT)
SELECT c.name, COUNT(*) AS order_count
FROM customer AS c
INNER JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY order_count DESC, c.name;

-- 10. 분류별 판매 잔 수와 매출을 확인한다. (SUM)
SELECT m.category, SUM(i.quantity) AS cups, SUM(i.quantity * i.unit_price) AS sales
FROM order_item AS i
INNER JOIN menu AS m ON m.menu_id = i.menu_id
GROUP BY m.category
ORDER BY sales DESC;

-- 11. 분류별 메뉴 수와 평균 가격을 확인한다. (COUNT, AVG)
SELECT category, COUNT(*) AS menu_count, AVG(price) AS avg_price
FROM menu
GROUP BY category
ORDER BY avg_price DESC;

-- ===== 서브쿼리 1개 =====

-- 12. 전체 평균 가격보다 비싼 메뉴를 확인한다.
SELECT name, price
FROM menu
WHERE price > (SELECT AVG(price) FROM menu)
ORDER BY price DESC, name;

-- ===== 수정·삭제 2개 =====

-- 13. 19번 주문의 상태를 '준비중'에서 '완료'로 바꾼다. (UPDATE, 앞뒤 SELECT는 확인용)
SELECT order_id, status FROM orders WHERE order_id = 19;
UPDATE orders SET status = '완료' WHERE order_id = 19;
SELECT order_id, status FROM orders WHERE order_id = 19;

-- 14. 20번 주문에서 딸기 프라페 한 줄을 뺀다. (DELETE, 앞뒤 SELECT는 확인용)
SELECT order_item_id, order_id, menu_id, quantity FROM order_item WHERE order_id = 20;
DELETE FROM order_item WHERE order_item_id = 33;
SELECT order_item_id, order_id, menu_id, quantity FROM order_item WHERE order_id = 20;

-- ===== 인덱스 1개 =====

-- 15. 고객 번호로 주문을 찾을 때 표를 다 읽지 않도록 인덱스를 만든다.
-- 이유: 고객별 주문 조회와 조인이 잦은데, SQLite는 외래 키 칸에 인덱스를 자동으로 만들지 않는다.
-- CREATE INDEX는 표준 SQL에 없지만 주요 DB가 모두 지원한다. EXPLAIN QUERY PLAN은 SQLite 전용이다(앞뒤 확인용).
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 4;
CREATE INDEX idx_orders_customer_id ON orders (customer_id);
EXPLAIN QUERY PLAN SELECT * FROM orders WHERE customer_id = 4;
