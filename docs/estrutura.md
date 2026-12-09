supermercado-api/
├── cmd/
│ └── api/
│ └── main.go # Punto de entrada de la API
├── internal/
│ ├── database/ # Conexión pgxpool / database/sql
│ ├── domain/ # Entidades (structs de Go)
│ ├── repository/ # Consultas SQL (postgres)
│ ├── service/ # Lógica de negocio (casos de uso)
│ └── handler/ # Controladores HTTP (REST)
├── migrations/ # Scripts SQL versionados para Git
│ ├── 000001_init_catalogos.up.sql
│ ├── 000001_init_catalogos.down.sql
│ ├── 000002_create_productos.up.sql
│ ├── 000002_create_productos.down.sql
│ ├── 000003_create_compras_inventario.up.sql
│ ├── 000003_create_compras_inventario.down.sql
│ ├── 000004_create_ventas_pos.up.sql
│ └── 000004_create_ventas_pos.down.sql
├── scripts/
│ └── migrate.sh # Script de ejecución local
├── .env.example # Variables de entorno de ejemplo
├── .gitignore # Ignorar binarios y .env
├── Makefile # Comandos rápidos de migración y ejecución
├── go.mod
└── go.sum
