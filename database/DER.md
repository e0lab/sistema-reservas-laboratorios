# diagrama Entidad_relación (DER)

```mermaid
erDiagram
    LABORATORIOS ||--o{ EQUIPOS : contiene
    USUARIOS ||--o{ PRESTAMOS : solicita
    EQUIPOS ||--o{ PRESTAMOS : "es prestado en"

    LABORATORIOS {
        int id PK
        varchar codigo UK
        varchar nombre
        varchar pabellon
        smallint capacidad
        timestamp creado_en
    }

    EQUIPOS {
        int id PK
        varchar codigo_patrimonial UK
        varchar nombre
        enum categoria
        enum estado
        int laboratorio_id FK
        timestamp creado_en
    }

    USUARIOS {
        int id PK
        varchar codigo_universitario UK
        varchar nombres
        varchar apellidos
        varchar correo UK
        enum rol
        timestamp creado_en
    }

    PRESTAMOS {
        int id PK
        int usuario_id FK
        int equipo_id FK
        datetime fecha_prestamo
        datetime fecha_devolucion_esperada
        datetime fecha_devolucion_real
        enum estado
        varchar observaciones
    }
```