# ERD

Covers: B1. Tables: 8. Scale follows the project, not a fixed cap.

```mermaid
erDiagram
    users ||--o| profiles : has
    users ||--o{ posts : writes
    posts ||--o{ comments : receives
    users ||--o{ comments : writes
    posts ||--o{ post_tags : tagged
    tags ||--o{ post_tags : labels
    users ||--o{ media : uploads
    users ||--|| settings : keeps

    users {
        uuid id PK
        text email UK
        timestamptz created_at
    }
    profiles {
        uuid id PK
        uuid user_id FK
        text display_name
        timestamptz created_at
    }
    posts {
        uuid id PK
        uuid user_id FK
        text title
        timestamptz created_at
    }
    comments {
        uuid id PK
        uuid post_id FK
        uuid user_id FK
        text body
        timestamptz created_at
    }
    tags {
        uuid id PK
        text name UK
        timestamptz created_at
    }
    post_tags {
        uuid id PK
        uuid post_id FK
        uuid tag_id FK
        timestamptz created_at
    }
    media {
        uuid id PK
        uuid user_id FK
        text url
        timestamptz created_at
    }
    settings {
        uuid id PK
        uuid user_id FK
        boolean is_public
        timestamptz created_at
    }
```

## One row is

| Table | One row is | Serves | Key fields | On delete |
|---|---|---|---|---|
| `users` | one account | B1 | `id`, `email` | soft delete |
| `profiles` | one public profile | B1 | `user_id` | cascade with the user |
| `posts` | one article | B1 | `user_id`, `title` | soft delete |
| `comments` | one reply on a post | B1 | `post_id`, `user_id` | cascade with the post |
| `tags` | one label | B1 | `name` | restrict while used |
| `post_tags` | one tag on one post | B1 | `post_id`, `tag_id` | cascade with the post |
| `media` | one uploaded file | B1 | `user_id`, `url` | cascade with the user |
| `settings` | one account's preferences | B1 | `user_id` | cascade with the user |

## Decisions

- Engine and names are chosen at step 4; this fixture only proves the shape checker.
- Money, time and delete rules are recorded in the real ERD.

## Not modelled yet

- Nothing; this is a test fixture.
