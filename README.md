# Striim — Oracle XE CDC → MongoDB

Entorno local Docker Compose para replicar datos desde Oracle XE 21c hacia MongoDB usando Striim como motor CDC.

## Flujo de datos

```
Oracle XE (LogMiner CDC) → Striim → MongoDB
```

## Prerequisitos

- Docker Desktop con al menos **6 GB de RAM** asignados
- Cuenta trial de Striim en Docker Hub (para `striim/evalversion`)
- El archivo `striim/lib/ojdbc8.jar` debe existir antes de iniciar (ver estructura)

## Estructura del proyecto

```
.
├── docker-compose.yml
├── .env                          ← credenciales (no se commitea)
├── .gitignore
├── init-oracle/
│   ├── 01_enable_supplemental_logging.sh
│   └── 02_create_striim_user.sh
├── striim/
│   └── lib/
│       └── ojdbc8.jar            ← driver Oracle (no se commitea)
└── README.md
```

## Quick Start

### 1. Configurar credenciales

Edita `.env` con tus valores:

```dotenv
ORACLE_PASSWORD=OracleXEPass123!
MONGO_INITDB_ROOT_USERNAME=admin
MONGO_INITDB_ROOT_PASSWORD=MongoPass123!
STRIIM_FIRST_NAME=John
STRIIM_LAST_NAME=Doe
STRIIM_COMPANY_NAME=MyCompany
STRIIM_COMPANY_EMAIL=your.email@example.com
```

### 2. Login en Docker Hub

```bash
docker login
```

### 3. Iniciar el entorno

```bash
docker compose up -d
```

Oracle XE tarda **3-5 minutos** en la primera ejecución. Striim no arranca hasta que Oracle y MongoDB pasen sus healthchecks.

```bash
# Monitorear progreso
docker compose logs -f

# Ver estado
docker compose ps
```

### 4. Acceder a Striim UI

```
http://localhost:9080
```

Credenciales por defecto: `admin` / `admin`

## Configurar pipeline en Striim UI

### Source — Oracle CDC Reader

| Campo | Valor |
|---|---|
| Host | `oracle-xe` |
| Port | `1521` |
| SID | `XE` |
| Username | `striim_cdc` |
| Password | `StriimPass123` |

### Target — MongoDB Writer

| Campo | Valor |
|---|---|
| Connection URL | `mongodb://admin:MongoPass123!@mongodb:27017` |
| Database | (nombre de tu elección) |

## Teardown

```bash
# Detener (mantiene volúmenes de datos)
docker compose down

# Detener y borrar todo, incluyendo datos
docker compose down -v
```

## Troubleshooting

**Oracle demora más de 7 minutos** — Aumenta `retries` en el healthcheck de `oracle-xe` en `docker-compose.yml`.

**Striim no encuentra ojdbc8.jar** — Verifica que el archivo exista en `striim/lib/ojdbc8.jar`.

**No se puede descargar `striim/evalversion`** — Ejecuta `docker login` con tu cuenta de Docker Hub vinculada a tu trial de Striim.
