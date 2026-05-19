# Backend — System Retail

API Spring Boot 4, PostgreSQL, JWT.

## Cần có

- Java 17+
- Maven
- PostgreSQL (database `seveneleven`)

## Chạy local

**1. Database**

Tạo DB `seveneleven`, user/pass khớp file config (mặc định `admin123` / `admin123`).

Chỉ cần Postgres thì:

```bash
docker compose up -d postgres
```

(Service `app` trong compose đang lệch user/port với config local — nên chạy app bằng Maven/IDE cho đỡ phiền.)

**2. Backend**

```bash
mvn spring-boot:run
```

- Port: **8081**
- Swagger: http://localhost:8081/swagger-ui/index.html

Lần đầu DB trống sẽ seed data (`app.seed.enabled=true`).

## Account test

| | Email | Pass |
|---|--------|------|
| Admin | admin@test.com | admin123 |
| User | user@test.com | user123 |

Gọi API (trừ login/register) thêm header:

`Authorization: Bearer <token>`

## API đã có

**Auth** (public)

- `POST /api/auth/register`
- `POST /api/auth/login`

**User** (cần login)

- `GET /api/products` — sản phẩm AVAILABLE
- `POST /api/orders` — tạo đơn, body `{ "items": [{ "productId": 1, "quantity": 2 }] }`

**Admin** (role ADMIN)

- `GET/POST/PUT/DELETE /api/admin/products`
- `GET /api/admin/orders`, `GET /api/admin/orders/{id}`

Response đơn có `items` (tên SP, `unitPrice`, `subtotal`, `totalAmount`).

## Chưa làm / biết trước

- API giỏ hàng (entity có, chưa có controller)
- App Flutter: folder `../mobile/`
- Màn hình UI — test API qua Swagger hoặc mobile sau

## Config

Copy `application.properties.example` → `application-local.properties` nếu muốn đổi pass DB/JWT riêng (file local không commit).

## Tech

Spring Boot 4.0.6 · JPA · Security JWT · springdoc 3.0.3
