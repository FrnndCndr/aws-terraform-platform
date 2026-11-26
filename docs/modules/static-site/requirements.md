# static-site: requisito

## Propósito

Publicar un sitio web estático: un bucket S3 privado con los archivos y una distribución de CloudFront que los sirve por HTTPS. La misma distribución puede enrutar las peticiones de la API hacia el backend, para que el sitio y la API compartan dominio.

## Qué debe cumplir

1. Crea un bucket S3 privado, cifrado y con el acceso público bloqueado.
2. Crea una distribución de CloudFront que sirve el contenido del bucket por HTTPS y redirige HTTP a HTTPS.
3. Solo esa distribución puede leer el bucket. Puede listarlo, para que un archivo inexistente responda 404 y no 403.
4. Las rutas del sitio se resuelven a su `index.html`: `/ruta/` y `/ruta` sirven `/ruta/index.html`.
5. De forma opcional, una lista de prefijos de ruta se resuelve en el navegador: toda ruta sin extensión que empieza con uno de ellos sirve el `index.html` del prefijo, con o sin barra final. Con el prefijo `/c/`, `/c/mi-local` y `/c/mi-local/` sirven `/c/index.html`.
6. De forma opcional, con una lista de páginas conocidas, toda ruta sin extensión que no sea la raíz, ni esté bajo un prefijo, ni sea una de esas páginas sirve una página 404 propia del sitio (por defecto `/404.html`) en lugar del error de S3.
7. De forma opcional, envía las peticiones que coinciden con un patrón de ruta (por ejemplo `/api/*`) a un origen de backend, sin caché.
8. De forma opcional, usa un dominio propio con un certificado de ACM, y crea sus registros alias en Route 53. Sin él, usa el dominio de CloudFront.
9. Entrega como salida el nombre del bucket y los datos de la distribución.

## Qué no hace

- No sube los archivos del sitio: eso lo hace el pipeline de despliegue.
- No crea certificados ni zonas DNS.
- No crea el backend ni su balanceador.

## Supuesto sobre el sitio

El sitio se genera como export estático con una carpeta por ruta (`/ruta/index.html`). En Next.js corresponde a `output: 'export'` con `trailingSlash: true`.

Una ruta cuyas subrutas no se conocen al construir el sitio, por ejemplo `/c/<slug>` con un slug que crea cada cliente, se exporta como un único `/c/index.html` que lee la URL en el navegador. Su prefijo se declara en la lista de prefijos.

## Costo

| Recurso | Costo mensual aproximado |
|---|---|
| Bucket S3 | 0,023 USD por GB almacenado |
| CloudFront | Sin costo hasta 1 TB de transferencia y 10 millones de peticiones al mes; después, desde 0,085 USD por GB |
| CloudFront Function | Sin costo hasta 2 millones de invocaciones al mes |

Con poco tráfico, el costo es cercano a cero.

## Verificación

- `terraform fmt -check -recursive`, `terraform validate` y `tflint` sin errores.
- Tras aplicar y subir un `index.html`, el dominio de la distribución lo muestra por HTTPS.
- Con el prefijo `/c/` y un `/c/index.html` subido, `/c/`, `/c/cualquier-slug`, `/c/cualquier-slug/`, `/c/cualquier-slug/t/abc` y `/c/cualquier-slug/t/wf1.<id>.<firma>` (un token con puntos) responden 200 con ese archivo, y `/panel/` sigue sirviendo `/panel/index.html`.
- Sin lista de páginas, una ruta inexistente fuera de los prefijos, por ejemplo `/no-existe`, responde 404.
- Con lista de páginas y un `/404.html` subido, `/no-existe` muestra ese archivo; las páginas de la lista, la raíz, los prefijos y los archivos con extensión se sirven como antes; `/api/no-existe` sigue respondiendo el 404 en JSON de la API.
- El bucket no es accesible por su URL directa.
