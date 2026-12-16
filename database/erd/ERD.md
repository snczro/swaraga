# ERD Swaraga

```mermaid
erDiagram
    USERS ||--o{ USER_DANCE_PROGRESS : memiliki
    USERS ||--o{ USER_BOOKMARKS : menyimpan
    PROVINCES ||--o{ DANCES : memiliki
    PROVINCES ||--o{ ARCHIVES : memiliki
    DANCES ||--o{ DANCE_STEPS : terdiri_dari
    DANCES ||--o{ USER_DANCE_PROGRESS : dicatat
    DANCE_STEPS ||--o{ USER_DANCE_PROGRESS : progres
    ARCHIVES ||--o{ USER_BOOKMARKS : ditandai

    USERS {
        integer id PK
        string name
        string email UK
        string password
    }
    PROVINCES {
        integer id PK
        string name UK
        string island
    }
    DANCES {
        integer id PK
        integer province_id FK
        string title
        string level
        string total_duration
        integer bpm
        string thumbnail_url
        string video_url
        string pose_json_url
        string credit_author
        string credit_license
        string credit_license_url
        string credit_source_url
    }
    DANCE_STEPS {
        integer id PK
        integer dance_id FK
        integer step_number
        string title
        string duration
        text focus_note
        integer start_second
        integer end_second
    }
    USER_DANCE_PROGRESS {
        integer id PK
        integer user_id FK
        integer dance_id FK
        integer dance_step_id FK
        boolean is_completed
        datetime completed_at
    }
    ARCHIVES {
        integer id PK
        integer province_id FK
        string category
        string title
        text subtitle
        string read_time
        string instrument_name
        string instrument_duration
        string audio_url
        text quote
        json paragraphs
        string image_url
        string credit_author
        string credit_license
        string credit_license_url
        string credit_source_url
    }
    USER_BOOKMARKS {
        integer id PK
        integer user_id FK
        integer archive_id FK
    }
```

Tabel pendukung Laravel (`password_reset_tokens`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, `failed_jobs`, dan `personal_access_tokens`) juga tersedia di `../schema/schema.sql`, tetapi tidak ditampilkan pada ERD domain agar diagram tetap terbaca.
