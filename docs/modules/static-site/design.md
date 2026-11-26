# static-site: decisiones de diseño

## El bucket es privado y solo CloudFront lo lee

El bucket no usa el alojamiento web de S3 ni tiene acceso público. CloudFront accede con Origin Access Control: firma cada petición, y la política del bucket acepta únicamente las que vienen de esta distribución. Nadie puede saltarse CloudFront y leer el bucket por su URL.

Origin Access Control reemplaza a Origin Access Identity, el mecanismo anterior, que AWS mantiene solo por compatibilidad.

## Las rutas se resuelven con una CloudFront Function

S3 no sabe que `/ruta/` significa `/ruta/index.html`. Una función en el borde reescribe la ruta antes de pedir el archivo: si termina en `/` agrega `index.html`; si no tiene extensión agrega `/index.html`.

Se prefiere a las respuestas de error personalizadas (devolver `index.html` ante un 403 o 404) porque estas se aplican a toda la distribución: un 404 legítimo de la API se convertiría en la página del sitio con código 200.

## Prefijos que se resuelven en el navegador

Algunas rutas no existen al construir el sitio: `/c/<slug>` depende de los slugs que crean los clientes. El export genera un solo `/c/index.html`, que lee la URL en el navegador y decide qué mostrar. Con la regla general, `/c/mi-local` se convertiría en `/c/mi-local/index.html`, que no existe.

La misma función recibe una lista de prefijos (`spa_path_prefixes`). Para cada petición decide en este orden:

1. Si el último tramo termina en una extensión de archivo conocida, la pide tal cual. Una imagen o un JSON bajo el prefijo siguen siendo archivos.
2. Si la ruta empieza con un prefijo de la lista, o es el prefijo sin su barra final, sirve `<prefijo>index.html`. Así `/c`, `/c/`, `/c/mi-local`, `/c/mi-local/` y `/c/mi-local/t/abc` sirven `/c/index.html`.
3. Si la ruta termina en `/`, agrega `index.html`. Así `/panel/` sirve `/panel/index.html`.
4. Si no, agrega `/index.html`. Así `/panel` y `/c` sirven su `index.html`.

"Archivo" no significa "tiene un punto": una ruta del navegador puede llevar puntos, como un token firmado en `/c/<slug>/t/wf1.<id>.<firma>`. Por eso la función reconoce una lista cerrada de extensiones de los archivos que genera un sitio estático: `html`, `htm`, `txt`, `json`, `xml`, `js`, `mjs`, `map`, `css`, `png`, `jpg`, `jpeg`, `gif`, `svg`, `webp`, `avif`, `ico`, `woff`, `woff2`, `ttf`, `otf`, `eot`, `webmanifest`, `pdf`, `mp4`, `webm`, `wasm`. Cualquier otro tramo con punto se trata como ruta. Un tipo de archivo nuevo en el sitio se agrega a esa lista.

El prefijo va antes que la regla de la barra final porque el navegador o un proveedor de login pueden devolver al usuario a `/c/mi-local/`, con la barra que agrega `trailingSlash`. Con el orden inverso, esa ruta se convertiría en `/c/mi-local/index.html`, que no existe.

Se declaran prefijos y no rutas sueltas porque cada prefijo cubre un número ilimitado de URLs. La URL pública no depende de cómo esté construido el frontend: un QR impreso con `/c/<slug>` sigue funcionando aunque la página pase a generarse por slug o a renderizarse en un servidor.

Cada prefijo empieza y termina con `/`. El `/` final evita que `/c/` capture `/clientes`. La raíz `/` no se acepta como prefijo: convertiría todo el sitio en una sola página y dejaría sin efecto la regla general.

La lista se inserta en el código de la función al aplicar. Cambiarla actualiza la función en el lugar, sin tocar la distribución.

## El enrutamiento de la API vive en este módulo

Una distribución de CloudFront se define completa en un solo recurso, con todos sus orígenes y comportamientos. Para que el sitio y la API compartan dominio, el origen del backend se declara aquí como variable opcional. Si no se indica, la distribución solo sirve el sitio.

Compartir dominio evita configurar CORS entre el sitio y la API, y deja un único punto de entrada con HTTPS.

## La API no se guarda en caché

El comportamiento de la API usa la política administrada `CachingDisabled` y reenvía al backend todas las cabeceras, cookies y parámetros, salvo la cabecera `Host`. Admite todos los métodos HTTP. El contenido del sitio usa `CachingOptimized`.

## HTTPS hacia el backend por defecto

CloudFront habla con el backend por HTTPS (`https-only`), que es lo que exige API Gateway. `http-only` queda para un origen sin certificado, como un balanceador sin dominio propio. El usuario siempre usa HTTPS contra CloudFront.

## Dominio propio opcional

Sin dominio, la distribución usa su dominio `*.cloudfront.net` y el certificado por defecto de CloudFront. Con dominio, recibe el ARN de un certificado de ACM, que debe estar en `us-east-1` porque CloudFront solo acepta certificados de esa región. El certificado se crea fuera de este módulo.

Si recibe `dns_zone_id`, el módulo crea los registros alias (`A` e `AAAA`) de cada dominio hacia la distribución. El registro vive junto al recurso al que apunta: se crea y se borra con él. Un registro alias apunta a un recurso de AWS en vez de a una IP, sigue funcionando si CloudFront cambia sus direcciones, y sus consultas no se cobran.

## `PriceClass_100` por defecto

CloudFront cobra distinto según las ubicaciones desde las que entrega. `PriceClass_100` usa solo Norteamérica y Europa, las más baratas. Los usuarios de otras regiones reciben el contenido desde esas ubicaciones, con algo más de latencia. Se cambia cuando el tráfico lo justifique.

## `force_destroy` desactivado por defecto

Un bucket con archivos no se puede destruir salvo que `force_destroy` esté activo. En entornos de prueba se activa para poder destruir y recrear el stack; en producción se deja desactivado para no perder el sitio por un `destroy` accidental.

## Página 404 propia con una lista de páginas conocidas

Una ruta inexistente termina en el XML de error de S3, que el usuario no entiende. Las respuestas de error personalizadas de CloudFront servirían una página propia, pero se aplican a toda la distribución y reemplazarían también los 404 en JSON de la API.

La función resuelve el caso sin S3: si recibe una lista de páginas (`page_paths`, por ejemplo `["/panel/", "/login/"]`), toda ruta sin extensión que no sea la raíz, ni esté bajo un prefijo de navegador, ni sea una de esas páginas, se sirve desde `not_found_path` (por defecto `/404.html`). El orden completo queda:

1. Último tramo con una extensión conocida: sin cambios.
2. Prefijo de navegador: `<prefijo>index.html`.
3. Raíz `/`: `/index.html`.
4. Página de la lista, con o sin barra final: `<página>index.html`.
5. Cualquier otra ruta: `not_found_path`.

Con la lista vacía, los pasos 3 a 5 se reemplazan por la regla general de siempre (barra final → `index.html`, resto → `/index.html`), y el comportamiento no cambia para quien no la usa.

La función no puede preguntar a S3 si un archivo existe, por eso necesita la lista. La lista es del producto, no del módulo: vive en el `.tfvars` del entorno, y una página nueva de primer nivel se agrega ahí en el mismo cambio que la crea en el frontend. Las subrutas que resuelve el navegador dentro de una página no se declaran.

La página 404 se entrega con código 200: una función de viewer-request cambia qué archivo se pide, no el código que devuelve S3. Para una aplicación detrás de login no tiene efecto; un sitio que dependa de buscadores necesitaría otra solución.

## CloudFront puede listar el bucket para distinguir 404 de 403

Sin permiso de listar, S3 responde 403 tanto a "no existe" como a "no autorizado", y una ruta inexistente aparece como un error de acceso. La política del bucket da a la distribución `s3:ListBucket` sobre el bucket, además de `s3:GetObject` sobre sus objetos, con la misma condición `AWS:SourceArn`. Así S3 responde 404 cuando falta un archivo.

Ningún visitante obtiene el listado del bucket por esta vía: la función de rutas nunca deja pasar la raíz `/` sin convertirla en `/index.html`, y la política de caché del sitio no reenvía la query string, de modo que CloudFront siempre pide un objeto concreto y nunca el listado.

Una ruta inexistente devuelve el 404 de S3 en XML, no una página 404 del sitio: no se usan respuestas de error personalizadas, porque se aplicarían también a la API.
