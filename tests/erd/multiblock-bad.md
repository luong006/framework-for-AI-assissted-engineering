# ERD

ERD approved: Test Owner, 2026-12-13

Covers: B1, B2, B3. Tables: 4.

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : "appears in"

    customers {
        uuid id PK
        text email UK
        text name
        timestamptz created_at
    }
    orders {
        uuid id PK
        uuid customer_id FK
        text status
        timestamptz placed_at
        timestamptz created_at
    }
    order_items {
        uuid id PK
        uuid order_id FK
        uuid product_id FK
        int quantity
        int unit_price_cents
        timestamptz created_at
    }
    products {
        uuid id PK
        text name
        int price_cents
        boolean is_active
        timestamptz created_at
    }
```

## One row is

| Table | One row is | Serves | Key fields | On delete |
|---|---|---|---|---|
| `customers` | one person who can order | B1 | `id`, `email` | never hard-deleted |
| `orders` | one purchase at one moment | B1, B3 | `id`, `customer_id`, `status` | soft delete |
| `order_items` | one product line in one order | B1, B2 | `order_id`, `product_id`, `quantity`, `unit_price_cents` | cascade with the order |
| `products` | one thing for sale | B1 | `id`, `price_cents`, `is_active` | restrict while referenced |

## Relationships read aloud

- One customer places zero or many orders; one order is placed by exactly one customer.
- One order contains one or many order items; one order item belongs to exactly one order.
- One product appears in zero or many order items; one order item names exactly one product.

## Decisions

- Names: snake_case plural, same in the diagram and the migration.
- Money: integer cents; the line stores `unit_price_cents` at the time of purchase.
- Time: `timestamptz`, stored UTC.
- Delete: order items cascade; orders are soft-deleted; a product in use is restricted.
- Ownership: `customer_id` on orders; the admin reads all, a customer reads their own.
- Not stored: order total, summed from its lines; no total column.

## Not modelled yet

- Discounts (backlog: after ten paid orders).
- Addresses (one address is enough for v1; a second address is a new table).

## Assumptions

- One currency, one region.
- A product price may change; old orders keep the price they paid.

## Domain: billing

```mermaid
erDiagram
    invoices {
        text note
    }
```
