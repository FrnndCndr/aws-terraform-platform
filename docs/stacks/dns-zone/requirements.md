# dns-zone: requisito

## Propósito

Crear una zona de Route 53 para el dominio propio de un producto: el dominio completo, compartido por todos sus entornos, o un subdominio delegado, por ejemplo `dev.<dominio>`. Un producto puede tener varias zonas, una por cada aplicación del stack.

## Qué debe cumplir

1. Crea una zona hospedada pública para el dominio.
2. Entrega como salida los cuatro servidores de nombres de la zona, que se cargan en el registrador del dominio.
3. La zona no se puede destruir por accidente con `terraform destroy`.
4. Guarda su state en el bucket de la cuenta, en una ruta propia del producto y de la zona.

## Paso manual

Después del primer `apply`, los servidores de nombres se cargan donde se delega la zona:

- Dominio completo: en NIC Chile (o el registrador del dominio). Si el dominio ya tiene registros en uso (correo, otro sitio), hay que recrearlos en la zona antes de delegar.
- Subdominio: como cuatro registros `NS` con el nombre del subdominio, en el DNS que hoy administra el dominio. El resto del dominio no cambia.

Hasta que la delegación propaga, nada en internet resuelve los registros de la zona.

## Costo

0,50 USD al mes por la zona, más 0,40 USD por millón de consultas. Las consultas a registros alias hacia recursos de AWS no se cobran.

## Verificación

- `terraform fmt -check -recursive`, `terraform validate` y `tflint` sin errores.
- Tras delegar, `nslookup -type=NS <zona>` devuelve los servidores de nombres de la zona.
