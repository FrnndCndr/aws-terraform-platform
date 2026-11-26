# dns-zone: decisiones de diseño

## Un stack aparte

La zona pertenece al cliente, no a un entorno: `dev` usa `dev.<dominio>` y `prod` usa el dominio principal. Si la zona viviera en el stack de `dev`, destruir `dev` la borraría y dejaría a `prod` sin dominio. Por eso tiene su propio stack y su propio state, que se aplican una vez.

## Dominio completo o subdominio delegado

Si el cliente administra su dominio con otro proveedor (correo, sitio institucional), mover todo el dominio a Route 53 obliga a recrear sus registros y a hacerse cargo de ellos. En ese caso se delega solo un subdominio, por ejemplo `dev.<dominio>`: el proveedor actual agrega cuatro registros `NS` y conserva el resto del dominio. Cada subdominio delegado es una zona aparte.

El sitio puede usar el nombre de la zona: el stack `web-app` admite que `site_domain_name` y `dns_zone_name` sean iguales y crea el alias en la raíz de la zona.

## Un state por zona

La ruta del state incluye el nombre de la zona: `<product>/dns-zone/<zona>/terraform.tfstate`. Así un producto puede tener el dominio completo, o varios subdominios delegados, sin que una zona pise el state de otra.

## Delegación

La zona responde las consultas solo cuando quien administra el nivel superior la señala como autoritativa. Para el dominio completo, eso es cargar sus servidores de nombres en NIC Chile. Para un subdominio, es agregar los registros `NS` en el DNS del dominio. Es el único paso que no hace Terraform, porque ni NIC Chile ni el DNS de terceros ofrecen integración.

Los servidores de nombres los asigna AWS al crear la zona. Si la zona se destruye y se vuelve a crear, cambian, y hay que repetir la delegación. Por eso la zona tiene `prevent_destroy`.

## Los registros los crean los entornos

Este stack solo crea la zona. Cada entorno crea sus propios registros (el subdominio del sitio y la validación del certificado) en su stack, junto con los recursos a los que apuntan. Destruir un entorno borra sus registros y deja intactos los del otro.

## Sin tag de entorno

La zona lleva los tags `product`, `client`, `project` y `managed_by`, sin `environment`, porque es compartida.
