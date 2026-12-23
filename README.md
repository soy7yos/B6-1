# B6-1 카페 주문 데이터베이스

카페의 고객·메뉴·주문을 테이블 4개로 나눠 저장하고, SQL 쿼리 15개로 필요한 정보를 뽑는 SQLite 실습이다.

| 결과물 | 위치 |
|---|---|
| 데이터베이스 설계 | 아래 [설계](#설계), [docs/erd.png](docs/erd.png) |
| 스키마 생성 스크립트 | [sql/schema.sql](sql/schema.sql) |
| 샘플 데이터 스크립트 | [sql/seed.sql](sql/seed.sql) |
| 핵심 쿼리 15개와 실행 결과 | [sql/queries.sql](sql/queries.sql), [results/](results) |
| 보너스 과제 | [sql/bonus.sql](sql/bonus.sql), [docs/bonus.md](docs/bonus.md) |

## 설계

![ERD](docs/erd.png)

### 테이블 4개

| 테이블 | 역할 | 행 수 |
|---|---|---|
| `customer` | 누가 주문했는가 (고객 명부) | 10 |
| `menu` | 무엇을 파는가 (메뉴판) | 13 |
| `orders` | 누가 언제 주문했는가 (영수증 한 장) | 20 |
| `order_item` | 그 주문에 무엇을 몇 잔 담았는가 (영수증의 한 줄) | 33 |

### 1:N 관계 3개

- 고객 1 : 주문 N — 한 고객이 여러 번 주문한다 (`orders.customer_id`)
- 주문 1 : 주문 상세 N — 한 주문에 여러 메뉴를 담는다. 1번 주문에는 아메리카노와 딸기 프라페 두 줄이 있다 (`order_item.order_id`)
- 메뉴 1 : 주문 상세 N — 한 메뉴가 여러 주문에 들어간다 (`order_item.menu_id`)

### PK와 FK의 역할

PK(기본 키)는 자기 테이블에서 행 하나를 구별하고, FK(외래 키)는 다른 테이블의 PK를 가리켜 두 행을 잇는다.

| | PK | FK |
|---|---|---|
| 하는 일 | 이 행이 누구인지 정한다 | 이 행이 어느 행에 딸렸는지 알려 준다 |
| 같은 값 | 겹칠 수 없다 | 겹쳐도 된다. 그래서 1:N이 된다 |
| 막는 것 | 이미 있는 번호를 또 넣는 것 | 가리키는 테이블에 없는 번호를 넣는 것 |
| 이 DB의 칸 | `customer.customer_id`, `menu.menu_id`, `orders.order_id`, `order_item.order_item_id` | `orders.customer_id`, `order_item.order_id`, `order_item.menu_id` |

예를 들어 `customer`에서 4번은 김주은 한 명뿐이다(PK). `orders`에는 `customer_id`가 4인 주문이 네 건(1·5·11·20번) 있고, 모두 김주은의 주문이다(FK).

### 왜 이렇게 만들었나

| 선택 | 이유 |
|---|---|
| 주문과 주문 상세를 나눴다 | 주문 하나에 메뉴가 여러 개다. 한 테이블에 두면 고객과 날짜를 메뉴 수만큼 되풀이해 적어야 한다 |
| 분류는 테이블이 아니라 `menu`의 칸이다 | 분류에 딸린 정보가 이름뿐이다. `CHECK`로 커피·프라페·차만 받는다 |
| `order_item`에 `unit_price`를 따로 둔다 | 메뉴 가격이 올라도 지난 매출이 바뀌지 않는다 |
| 전화번호는 `TEXT` | 숫자로 저장하면 맨 앞 0이 사라진다 |
| 가격과 수량은 `INTEGER` | 원과 잔은 소수점이 없고, 더하고 곱해야 한다 |
| 날짜는 `DATE`에 `YYYY-MM-DD` | 칸의 뜻이 드러나고, 이 모양은 글자로 정렬해도 날짜순이 된다 |
| 주문이 있는 고객은 지울 수 없다 | 외래 키의 기본 동작이다. 지난 기록이 말없이 사라지지 않는다 |

### 엑셀과 무엇이 다른가

| | 엑셀 | 이 DB |
|---|---|---|
| 관계 | `VLOOKUP`으로 다른 시트의 값을 찾아올 수는 있지만, 없는 고객 번호를 적어도 기본으로는 막지 않는다 | 외래 키가 없는 고객 99번의 주문을 거부한다 |
| 무결성 | 유효성 검사를 걸 수 있지만 다른 값을 붙여넣으면 풀릴 수 있다 | `NOT NULL`·`UNIQUE`·`CHECK`를 테이블에 정해 두어 어떤 도구로 넣든 막는다 |
| 중복 | 한 시트에 모두 적으면 주문마다 이름과 전화번호를 되풀이하고, 번호가 바뀌면 그 행을 모두 고쳐야 한다 | 고객 정보는 `customer`에 한 번만 있어 한 행만 고친다 |
| 꺼내기 | 시트를 오가며 수식과 필터를 만든다 | `JOIN`으로 잇고 `GROUP BY`로 묶어 쿼리 하나로 뽑는다 |

## 실행 방법

DB는 SQLite이고, 터미널 도구 `sqlite3`로 실행한다. 이 도구는 Mac에 이미 들어 있고, Windows에서는 `winget install SQLite.SQLite`로 설치한다. 명령은 Mac 터미널과 Windows PowerShell에서 같다.

```bash
git clone https://github.com/soy7yos/B6-1.git
cd B6-1
sqlite3 cafe.db ".read sql/schema.sql"
sqlite3 cafe.db ".read sql/seed.sql"
sqlite3 -header -column cafe.db ".read sql/queries.sql"
sqlite3 -header -column cafe.db ".read sql/bonus.sql"
```

- 쿼리 13·14번은 데이터를 바꾸고 15번은 인덱스를 만든다. 처음부터 다시 하려면 `rm cafe.db`로 지우고 `schema.sql`부터 실행한다.
- `bonus.sql`에서 나오는 `FOREIGN KEY constraint failed` 한 줄은 일부러 낸 에러다.
- 직접 접속해 시험할 때는 `PRAGMA foreign_keys = ON;`을 먼저 실행한다. 이유는 [어려웠던 점과 해결](#어려웠던-점과-해결)에 적었다.

## 쿼리 15개

| 범주 | 요구 | 작성 | 번호 |
|---|---|---|---|
| 기본 조회 (`WHERE`·`ORDER BY`·`LIMIT`) | 4 | 4 | 1~4 |
| 조인 (`INNER JOIN` 2, `LEFT JOIN` 2) | 4 | 4 | 5~8 |
| 집계 (`COUNT`·`SUM`·`AVG` + `GROUP BY`) | 3 | 3 | 9~11 |
| 서브쿼리 | 1 | 1 | 12 |
| 수정·삭제 (`UPDATE` 1, `DELETE` 1) | 2 | 2 | 13~14 |
| 인덱스 | 1 | 1 | 15 |

실행 결과는 쿼리마다 텍스트 파일로 남겼다(요구사항은 스크린샷과 결과 텍스트를 모두 허용한다).

| 번호 | 무엇을 확인하나 | 결과 |
|---|---|---|
| 1 | 5,000원 이상인 메뉴 | [q01](results/q01_price_over_5000.txt) |
| 2 | 가장 비싼 메뉴 3개 | [q02](results/q02_top3_price.txt) |
| 3 | 12월 8일~14일에 들어온 주문 | [q03](results/q03_orders_second_week.txt) |
| 4 | 이름에 "라떼"가 들어간 메뉴 | [q04](results/q04_search_latte.txt) |
| 5 | 주문마다 누가 언제 주문했는지 (INNER) | [q05](results/q05_orders_with_customer.txt) |
| 6 | 김주은 고객이 산 메뉴와 금액 (INNER, 테이블 4개) | [q06](results/q06_customer_order_detail.txt) |
| 7 | 주문이 없는 고객까지 모두 (LEFT) | [q07](results/q07_customers_with_no_order.txt) |
| 8 | 한 번도 팔리지 않은 메뉴 (LEFT) | [q08](results/q08_menu_never_sold.txt) |
| 9 | 고객별 주문 횟수 | [q09](results/q09_order_count_by_customer.txt) |
| 10 | 분류별 판매 잔 수와 매출 | [q10](results/q10_sales_by_category.txt) |
| 11 | 분류별 메뉴 수와 평균 가격 | [q11](results/q11_avg_price_by_category.txt) |
| 12 | 전체 평균보다 비싼 메뉴 | [q12](results/q12_above_avg_price.txt) |
| 13 | 19번 주문을 `완료`로 변경 | [q13](results/q13_update_order_status.txt) |
| 14 | 20번 주문에서 딸기 프라페 한 줄 삭제 | [q14](results/q14_delete_order_item.txt) |
| 15 | 고객 번호 인덱스 생성 | [q15](results/q15_create_index.txt) |

## 쿼리 풀이

### INNER JOIN과 LEFT JOIN (5번, 7번)

5번과 7번은 같은 칸을 뽑는다. `INNER JOIN`은 짝이 있는 행만 남겨 20줄이고, `LEFT JOIN`은 왼쪽 테이블(고객)을 모두 남겨 주문이 없는 이혜인까지 21줄이다.

5번(`INNER JOIN`)의 마지막 4줄

```text
 name   order_id  ordered_at
------  --------  ----------
김민경        10  2026-12-11
이은재        13  2026-12-14
박하니         9  2026-12-10
박하니        15  2026-12-16
```

7번(`LEFT JOIN`)의 마지막 4줄

```text
 name   order_id  ordered_at
------  --------  ----------
이은재        13  2026-12-14
박하니         9  2026-12-10
박하니        15  2026-12-16
이혜인
```

### GROUP BY와 집계 함수 (9~11번)

`GROUP BY`는 값이 같은 행끼리 묶고, 집계 함수는 묶음마다 값 하나를 계산한다. 그래서 결과는 묶음 수만큼 나온다. 10번은 주문 상세 33줄을 분류로 묶어 3줄로 줄인다.

```text
category  cups  sales
--------  ----  ------
커피        23  105500
프라페      11   69300
차           7   28000
```

- `SUM`은 더한다. 프라페 묶음은 10줄이고, 수량을 더하면 11잔이다.
- `COUNT`는 행을 센다. 9번에서 김주은의 주문 네 줄이 4가 된다.
- `AVG`는 평균을 낸다. 11번에서 프라페 네 메뉴의 가격 6,200·5,900·6,300·6,500원이 6,225원이 된다.

### 가장 복잡했던 쿼리 (6번)

"김주은 고객이 언제 무엇을 몇 잔 샀나"에 답하려면 테이블 4개를 모두 이어야 한다. 이름은 `customer`, 날짜는 `orders`, 수량은 `order_item`, 메뉴 이름은 `menu`에 있기 때문이다.

```sql
SELECT o.ordered_at, m.name AS menu, i.quantity, i.quantity * i.unit_price AS amount
FROM customer AS c
INNER JOIN orders     AS o ON o.customer_id = c.customer_id
INNER JOIN order_item AS i ON i.order_id = o.order_id
INNER JOIN menu       AS m ON m.menu_id = i.menu_id
WHERE c.name = '김주은'
ORDER BY o.ordered_at, i.order_item_id;
```

1. `customer`에서 시작한다. 이름이 김주은인 고객은 1줄이다.
2. `orders`를 고객 번호로 잇는다. 주문이 4건이라 4줄이 된다.
3. `order_item`을 주문 번호로 잇는다. 주문마다 담은 메뉴만큼 늘어 7줄이 된다.
4. `menu`를 메뉴 번호로 잇는다. 번호에 이름이 붙을 뿐이라 그대로 7줄이다.
5. 수량 × 주문 당시 가격으로 금액을 구하고 날짜순으로 정렬한다.

위 순서는 이해하기 쉽게 나눈 것이고, 실제로 어떤 테이블부터 읽을지는 DB가 정한다.

### 인덱스 (15번)

`orders.customer_id`에 걸었다. 고객별 주문 조회와 조인이 이 칸으로 행을 찾는데, SQLite는 외래 키 칸에 인덱스를 자동으로 만들지 않는다. 실행 계획이 `SCAN orders`(전부 읽기)에서 `SEARCH orders USING INDEX`(필요한 행만 찾기)로 바뀌었다.

## 어려웠던 점과 해결

**문제** — 스키마에 외래 키를 적었는데도 없는 고객 99번의 주문이 에러 없이 저장됐다.

**원인** — SQLite는 외래 키 검사가 기본으로 꺼져 있고, 접속할 때마다 다시 켜야 한다.

**확인** — `PRAGMA foreign_keys = ON;`을 실행하기 전과 후에 같은 `INSERT`를 넣어 비교했다. 켠 뒤에는 `FOREIGN KEY constraint failed`로 막혔다.

**해결** — 모든 SQL 파일 맨 위에 `PRAGMA foreign_keys = ON;`을 넣었다.

## 검증

| 확인한 것 | 결과 |
|---|---|
| 빈 DB에 `schema.sql` → `seed.sql` 실행 | 에러 없음, 행 수 10·13·20·33 |
| 없는 고객 번호로 주문 넣기 | `FOREIGN KEY constraint failed` |
| 주문이 있는 고객 지우기 | `FOREIGN KEY constraint failed` |
| 이름을 비운 고객 넣기 | `NOT NULL constraint failed: customer.name` |
| 이미 있는 전화번호 넣기 | `UNIQUE constraint failed: customer.phone` |
| 정해지지 않은 분류 넣기 | `CHECK constraint failed` |
| `queries.sql`을 한 번에 돌린 결과와 `results/` 15개 | 일치 |
