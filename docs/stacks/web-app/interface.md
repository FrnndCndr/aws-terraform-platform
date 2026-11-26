# web-app: interfaz

## Variables

### Entorno

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `product` | `string` | Sí | — | Producto SaaS. Forma parte de cada nombre. Solo minúsculas, números y guiones. |
| `client` | `string` | Sí | — | Empresa dueña del producto. Va como tag. Solo minúsculas, números y guiones. |
| `environment` | `string` | Sí | — | Entorno: `dev` o `prod`. |
| `aws_profile` | `string` | Sí | — | Perfil de la AWS CLI con el que Terraform se conecta a la cuenta del cliente. |
| `region` | `string` | No | `us-east-1` | Región de los recursos. |
| `project` | `string` | No | `aws-terraform-platform` | Valor del tag `project`. |
| `log_retention_days` | `number` | No | `7` | Días que se conservan los registros del backend y de la API. |

### Red

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `vpc_cidr` | `string` | Sí | — | Rango de direcciones de la VPC, con máscara `/16`. |
| `az_count` | `number` | No | `2` | Cantidad de zonas de disponibilidad. |
| `excluded_zone_ids` | `list(string)` | No | `["use1-az3"]` | Zonas de disponibilidad (por id) que no se usan. |
| `enable_nat_gateway` | `bool` | No | `false` | Crea NAT Gateway. Con NAT, las tareas del backend pasan a las subnets privadas, sin IP pública. |
| `single_nat_gateway` | `bool` | No | `true` | Con NAT activo, uno solo para todas las zonas. |

### Sitio y dominio

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `site_force_destroy` | `bool` | No | `false` | Permite destruir el bucket del sitio aunque tenga archivos. |
| `site_price_class` | `string` | No | `PriceClass_100` | Conjunto de ubicaciones de CloudFront. |
| `site_spa_path_prefixes` | `list(string)` | No | `[]` | Prefijos de ruta del sitio que se resuelven en el navegador, por ejemplo `["/c/"]`. Ver `docs/modules/static-site/design.md`. |
| `site_page_paths` | `list(string)` | No | `[]` | Páginas de primer nivel del sitio. Con la lista no vacía, las rutas desconocidas sirven `site_not_found_path`. Ver `docs/modules/static-site/design.md`. |
| `site_not_found_path` | `string` | No | `/404.html` | Página 404 del sitio, usada solo con `site_page_paths` no vacía. |
| `dns_zone_name` | `string` | No | `null` | Zona de Route 53 del dominio, creada por el stack `dns-zone`. |
| `site_domain_name` | `string` | No | `null` | Dominio del sitio en este entorno, por ejemplo `dev.ejemplo.cl`. Requiere `dns_zone_name`. Sin él, se usa el dominio de CloudFront. |

### Backend

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `backend_service_name` | `string` | No | `backend` | Propósito del servicio del backend en los nombres, y nombre de su contenedor. |
| `backend_image` | `string` | No | `null` | Imagen inicial completa del backend. `null` usa el repositorio ECR del entorno con `backend_image_tag`. |
| `backend_image_tag` | `string` | No | `latest` | Etiqueta de la imagen inicial en el repositorio ECR. Las versiones siguientes las despliega el pipeline. |
| `backend_container_port` | `number` | No | `8080` | Puerto en el que escucha el backend. |
| `backend_cpu` | `number` | No | `256` | CPU de la tarea (1024 = 1 vCPU). |
| `backend_memory` | `number` | No | `512` | Memoria de la tarea, en MB. |
| `backend_cpu_architecture` | `string` | No | `X86_64` | `X86_64` o `ARM64`. |
| `backend_desired_count` | `number` | No | `1` | Cantidad de tareas. |
| `backend_environment` | `map(string)` | No | `{}` | Variables de entorno adicionales del backend, no secretas. |
| `backend_env_names` | `object` | No | Nombres de la tabla de abajo | Nombres con que el backend recibe los datos de la base y del bucket. Cada campo es opcional. |
| `backend_secrets` | `list(string)` | No | `[]` | Variables de entorno que se leen de un secreto creado vacío en Secrets Manager, por ejemplo `JWT_KEY`. |
| `secrets_recovery_window_days` | `number` | No | `7` | Días que AWS conserva un secreto borrado. `0` en entornos de prueba. |
| `backend_health_check` | `object` | No | `null` | Health check del contenedor. Ver `ecs-service`. |
| `backend_enable_execute_command` | `bool` | No | `false` | Permite abrir una terminal en el contenedor con ECS Exec. |
| `ecr_image_tag_mutability` | `string` | No | `MUTABLE` | `MUTABLE` o `IMMUTABLE`. |
| `ecr_force_delete` | `bool` | No | `false` | Permite destruir el repositorio aunque tenga imágenes. |
| `api_throttling_rate_limit` | `number` | No | `50` | Peticiones por segundo sostenidas en API Gateway. |
| `api_throttling_burst_limit` | `number` | No | `100` | Ráfaga máxima en API Gateway. |

### Base de datos

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `db_name` | `string` | No | `app` | Nombre de la base. |
| `db_engine_version` | `string` | No | `17` | Versión mayor de PostgreSQL. |
| `db_instance_class` | `string` | No | `db.t4g.micro` | Clase de instancia. |
| `db_allocated_storage_gb` | `number` | No | `20` | Almacenamiento inicial, en GB. |
| `db_max_allocated_storage_gb` | `number` | No | `null` | Límite del crecimiento automático del almacenamiento. |
| `db_multi_az` | `bool` | No | `false` | Copia en otra zona. |
| `db_backup_retention_days` | `number` | No | `7` | Días de respaldos automáticos. |
| `db_deletion_protection` | `bool` | No | `true` | Impide borrar la base. |
| `db_skip_final_snapshot` | `bool` | No | `false` | Borra la base sin respaldo final. |
| `db_apply_immediately` | `bool` | No | `false` | Aplica los cambios de la base al momento. |
| `db_password_rotation_days` | `number` | No | `365` | Días entre rotaciones de la contraseña administrada. |

### Archivos subidos

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `uploads_versioning` | `bool` | No | `false` | Versionado del bucket de archivos. |
| `uploads_force_destroy` | `bool` | No | `false` | Permite destruir el bucket de archivos aunque tenga contenido. |

### Despliegue desde GitHub Actions

| Nombre | Tipo | Obligatoria | Valor por defecto | Descripción |
|---|---|---|---|---|
| `github_owner` | `string` | No | `null` | Organización o usuario de GitHub dueño de los repositorios. `null` no crea roles de despliegue. |
| `github_backend_repository` | `string` | No | `null` | Repositorio del backend, sin el owner. `null` no crea el rol del backend. |
| `github_frontend_repository` | `string` | No | `null` | Repositorio del frontend, sin el owner. `null` no crea el rol del frontend. |
| `github_environment` | `string` | No | `null` | Environment de GitHub desde el que se despliega. `null` usa el valor de `environment`. |
| `github_owner_id` | `string` | No | `null` | Id numérico de la organización. Con él, los roles usan el formato inmutable del `sub`. Ver `docs/modules/github-oidc/design.md`. |
| `github_backend_repository_id` | `string` | No | `null` | Id numérico del repositorio del backend. Obligatorio con `github_owner_id`. |
| `github_frontend_repository_id` | `string` | No | `null` | Id numérico del repositorio del frontend. Obligatorio con `github_owner_id`. |

Con `github_owner`, al menos uno de los dos repositorios es obligatorio, y la cuenta debe tener el proveedor OIDC de GitHub (ver `bootstrap`). Si los repositorios emiten el formato inmutable del `sub`, se agregan los tres id.

## Variables de entorno que recibe el backend

| Campo de `backend_env_names` | Nombre por defecto | Origen |
|---|---|---|
| `db_host` | `DB_HOST` | Dirección de la base |
| `db_port` | `DB_PORT` | Puerto de la base |
| `db_name` | `DB_NAME` | Nombre de la base |
| `db_username` | `DB_USERNAME` | Secreto de la base, campo `username` |
| `db_password` | `DB_PASSWORD` | Secreto de la base, campo `password` |
| `uploads_bucket` | `UPLOADS_BUCKET` | Nombre del bucket de archivos |

Cada aplicación usa sus propios nombres: `backend_env_names` los cambia sin tocar el código de la aplicación. Por ejemplo, para una aplicación que lee las variables de la imagen oficial de PostgreSQL:

```hcl
backend_env_names = {
  db_host        = "POSTGRES_HOST"
  db_port        = "POSTGRES_PORT"
  db_name        = "POSTGRES_DB"
  db_username    = "POSTGRES_USER"
  db_password    = "POSTGRES_PASSWORD"
  uploads_bucket = "AWS_S3_BUCKET"
}
```

Además recibe:

| Origen | Variables |
|---|---|
| `backend_secrets` | Una por nombre de la lista, con el valor cargado a mano en Secrets Manager |
| `backend_environment` | Las variables no secretas de la aplicación |
| ECS | `AWS_REGION` |

Si `backend_environment` repite un nombre de la tabla de arriba, prevalece el de la tabla. Nada secreto va en `backend_environment`: queda en texto plano en la definición de la tarea.

## Salidas

| Nombre | Descripción |
|---|---|
| `vpc_id` | Identificador de la VPC. |
| `public_subnet_ids` | Subnets públicas. |
| `private_subnet_ids` | Subnets privadas. |
| `site_bucket_name` | Bucket donde se suben los archivos del sitio. |
| `site_distribution_id` | Distribución de CloudFront, para invalidar la caché. |
| `site_url` | URL del sitio. |
| `ecr_repository_url` | Destino de `docker push` del backend. |
| `ecs_cluster_name` | Cluster del backend. |
| `ecs_service_name` | Servicio del backend. Se usa para forzar un nuevo despliegue. |
| `backend_log_group_name` | Registros del backend en CloudWatch. |
| `api_endpoint` | Endpoint de API Gateway. |
| `db_address` | Dirección de la base. |
| `db_secret_arn` | Secreto con el usuario y la contraseña de la base. |
| `uploads_bucket_name` | Bucket de archivos subidos. |
| `ecs_task_definition_family` | Familia de la definición de tarea del backend. El despliegue toma su última revisión. |
| `backend_container_name` | Contenedor del backend dentro de la definición de tarea. |
| `github_backend_role_arn` | Rol que asume el workflow del backend. `null` sin despliegue desde GitHub. |
| `github_frontend_role_arn` | Rol que asume el workflow del frontend. `null` sin despliegue desde GitHub. |

## Archivos de variables

Cada despliegue combina un perfil, el naming del producto y el archivo del entorno. Ver `docs/architecture/environments.md`.

`clientes/<product>/naming.tfvars`:

```hcl
product = "ejemplo"
client  = "ejemplo-corp"

backend_service_name = "api"
db_name              = "app"
```

`clientes/<product>/dev.tfvars`:

```hcl
environment = "dev"
aws_profile = "ejemplo-dev"

vpc_cidr = "10.20.0.0/16"

backend_image          = "public.ecr.aws/nginx/nginx:stable"
backend_container_port = 80
```

`backend_image` apunta a una imagen pública de `nginx` mientras no exista la imagen propia en ECR. Con dominio propio se agregan:

```hcl
dns_zone_name    = "ejemplo.cl"
site_domain_name = "dev.ejemplo.cl"
```

Con despliegue desde GitHub Actions se agregan:

```hcl
github_owner               = "ejemplo-org"
github_backend_repository  = "ejemplo-api"
github_frontend_repository = "ejemplo-web"
```

Si los repositorios emiten el formato inmutable del `sub`, se agregan sus id:

```hcl
github_owner_id               = "100000001"
github_backend_repository_id  = "200000001"
github_frontend_repository_id = "200000002"
```

Solo `clientes/ejemplo/` se versiona. Los archivos de productos reales quedan fuera del repositorio.

## Uso

Inicializar el backend, una vez por producto y entorno:

```
terraform -chdir=stacks/web-app init \
  -backend-config="bucket=<bucket del state>" \
  -backend-config="key=<product>/<environment>/terraform.tfstate" \
  -backend-config="region=<region>" \
  -backend-config="profile=<aws_profile>"
```

Planificar y aplicar:

```
terraform -chdir=stacks/web-app plan \
  -var-file=../../profiles/<perfil>.tfvars \
  -var-file=../../clientes/<product>/naming.tfvars \
  -var-file=../../clientes/<product>/<environment>.tfvars
```

`apply` usa los mismos tres archivos. Para cambiar de producto o entorno en el mismo directorio de trabajo, se repite `init` con la nueva configuración y la opción `-reconfigure`.
