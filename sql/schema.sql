-- 카페 주문 DB 스키마 (SQLite)
-- 실행: sqlite3 cafe.db ".read sql/schema.sql"
-- 외래 키가 가리키는 테이블(customer, menu)을 먼저 만든다.

-- SQLite 전용: 외래 키 검사가 기본으로 꺼져 있어 접속할 때마다 켜야 한다.
PRAGMA foreign_keys = ON;

-- 고객: 누가 주문했는가
CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY,
    name        TEXT    NOT NULL,          -- 동명이인이 있을 수 있어 UNIQUE를 걸지 않는다
    phone       TEXT    NOT NULL UNIQUE,   -- 숫자로 저장하면 맨 앞 0이 사라져 TEXT로 둔다
    joined_at   DATE    NOT NULL           -- 'YYYY-MM-DD'. 글자로 정렬해도 날짜순이 된다
);

-- 메뉴: 무엇을 파는가
CREATE TABLE menu (
    menu_id  INTEGER PRIMARY KEY,
    name     TEXT    NOT NULL UNIQUE,
    -- 분류에 딸린 정보가 이름뿐이라 테이블로 나누지 않고 칸으로 둔다
    category TEXT    NOT NULL CHECK (category IN ('커피', '프라페', '차')),
    price    INTEGER NOT NULL CHECK (price > 0)   -- 원 단위라 소수점이 없다
);

-- 주문: 누가 언제 주문했는가 (고객 1 : 주문 N)
-- order는 ORDER BY에 쓰이는 예약어라 orders로 짓는다.
CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    ordered_at  DATE    NOT NULL,
    status      TEXT    NOT NULL CHECK (status IN ('준비중', '완료')),
    -- 기본 동작(막기)을 쓴다: 주문이 있는 고객은 지워지지 않아 지난 기록이 남는다
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

-- 주문 상세: 그 주문에 어떤 메뉴를 몇 잔 담았는가 (주문 1 : 상세 N, 메뉴 1 : 상세 N)
CREATE TABLE order_item (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL,
    menu_id       INTEGER NOT NULL,
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    -- 주문 당시 가격을 따로 적어, 메뉴 가격이 올라도 지난 매출이 바뀌지 않게 한다
    unit_price    INTEGER NOT NULL CHECK (unit_price > 0),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (menu_id)  REFERENCES menu (menu_id)
);
