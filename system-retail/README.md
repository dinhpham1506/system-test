# Backend — System Retail

REST API built with Spring Boot, PostgreSQL, JWT authentication.

## Prerequisites

- Java 17+
- Maven
- PostgreSQL (database `seveneleven`)

## Running locally

**1. Database**

Start PostgreSQL via Docker:

```bash
docker compose up -d postgres
```

**2. Backend**

```bash
mvn spring-boot:run
```

- Port: **8081**
- Swagger UI: http://localhost:8081/swagger-ui/index.html

On first run with an empty database, seed data will be inserted automatically (`app.seed.enabled=true`).

## Test accounts

| Role  | Email           | Password |
|-------|-----------------|----------|
| Admin | admin@test.com  | admin123 |
| User  | user@test.com   | user123  |

All API calls (except login/register) require the header:

```
Authorization: Bearer <token>
```

## API overview

**Auth** (public)

- `POST /api/auth/register`
- `POST /api/auth/login`

**User** (authenticated)

- `GET /api/products` — list available products
- `POST /api/orders` — create order, body: `{ "items": [{ "productId": 1, "quantity": 2 }] }`

**Admin** (role ADMIN)

- `GET /api/admin/products` — list all products (supports `name`, `status` filter + pagination)
- `GET /api/admin/products/{id}`
- `POST /api/admin/products`
- `PUT /api/admin/products/{id}`
- `DELETE /api/admin/products/{id}`
- `GET /api/admin/orders` — list all orders (supports `userId`, `status` filter + pagination)
- `GET /api/admin/orders/{id}`
