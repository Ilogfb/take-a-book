# Take a Book (TAB)

Aplicación web instalable (PWA) para gestionar el **préstamo de libros, revistas y normas** de la Biblioteca ILOG de la carrera, en UTEC. Es independiente de StockLab y solo maneja material bibliográfico, no equipos.

**App en línea:** https://logilabutec.github.io/take-a-book/

## Qué hace

- **Catálogo** con búsqueda y filtros (estado, área, tipo, origen), en vista de tarjetas o de lista tipo planilla ordenable, con exportación a CSV.
- **Obras y ejemplares separados:** una obra (el título) puede tener varias copias físicas, cada una con su propio estado, formato y origen.
- **Pedidos por un solo canal:** docentes y estudiantes piden desde la app; la secretaría de carrera aprueba, entrega y registra la devolución.
- **Historial de movimientos** de cada pedido.
- **Administración real desde la app:** altas, ediciones y bajas de obras y ejemplares, y gestión de usuarios y roles.
- **Modo oscuro** y tema con los colores institucionales de UTEC.
- **Instalable** en celular y computadora, y abre rápido gracias al service worker.

## Códigos

Cada ejemplar tiene un código corto: `B001-1`.

| Parte | Significado |
|---|---|
| Letra | Tipo de material: **B** libro (Book), **M** revista (Magazine), **S** norma (Standard, ISO/UNIT) |
| Número | Obra dentro de su tipo (`B001`, `B002`…) |
| Después del guion | Número de copia de esa obra (`-1`, `-2`…) |

Los códigos antiguos (`LIB-001`…) se conservan en el campo `codigo_anterior` y el buscador los encuentra.

## Roles y acceso

El ingreso es solo con correo institucional, sin cuenta de Google:

- `@utec.edu.uy` → **docente** (o colaborador)
- `@estudiantes.utec.edu.uy` → **estudiante**

| Rol | Puede |
|---|---|
| Estudiante / Docente | Ver el catálogo, pedir un ejemplar y seguir sus pedidos |
| Secretaría (`gestion`) | Todo lo anterior, más gestionar pedidos y el catálogo |
| Administrador | Todo lo anterior, más gestionar usuarios y roles |

El rol inicial se asigna solo según el dominio del correo. La secretaría y otros administradores se asignan desde la pestaña **Usuarios**. Allí también se puede **agregar a alguien antes de su primer ingreso**: al entrar por primera vez recibe el rol y el nombre cargados.

La forma de ingresar es un **código de un solo uso que llega por correo**. También existe ingreso con contraseña para cuentas creadas a mano en Supabase.

## Tecnología

- **Front end:** un único `index.html` en JavaScript puro, sin paso de compilación. Usa `@supabase/supabase-js` desde CDN.
- **Back end:** [Supabase](https://supabase.com) (Postgres, Auth y reglas de seguridad por fila).
- **Alojamiento:** GitHub Pages (rama `main`, raíz del repositorio).
- **Correo de códigos:** Brevo por SMTP, enviado desde la cuenta del laboratorio.
- **PWA:** `manifest.webmanifest`, `sw.js` e íconos en `icons/`.

## Estructura

```
index.html                       Toda la aplicación (interfaz y lógica)
sw.js                            Service worker (caché de la interfaz)
manifest.webmanifest             Datos de instalación de la PWA
icons/                           Íconos de la app
supabase/
  schema.sql                     Esquema inicial (usuarios, pedidos, movimientos, permisos)
  migracion-obras-ejemplares.sql Paso al modelo obras + ejemplares y códigos B/M/S
  migracion-usuarios-previstos.sql Alta de usuarios antes del primer ingreso
```

## Puesta en marcha

### 1. Base de datos (Supabase)

1. Crear un proyecto en Supabase.
2. En **SQL Editor**, ejecutar en este orden:
   1. `supabase/schema.sql`
   2. `supabase/migracion-obras-ejemplares.sql` (contiene los datos del catálogo inicial)
   3. `supabase/migracion-usuarios-previstos.sql`
3. Nota: en proyectos nuevos de Supabase hay que dar permisos explícitos a la tabla (`GRANT`); ya están incluidos en los scripts y las reglas de seguridad por fila limitan el acceso real.

### 2. Conectar la app

En `index.html`, ajustar las constantes `SUPABASE_URL` y `SUPABASE_ANON_KEY` con las del proyecto. La clave es la **publicable** (pública por diseño); la protección está en las reglas de seguridad por fila de la base. Nunca se debe publicar la clave `service_role`.

### 3. Autenticación

En Supabase → **Authentication**:

- **URL Configuration:** en *Site URL* poner la dirección donde se publica la app, y agregarla a *Redirect URLs*.
- **Emails → SMTP Settings:** activar SMTP propio (por ejemplo Brevo: host `smtp-relay.brevo.com`, puerto `587`, usuario y clave SMTP de la cuenta). Sin esto, solo se puede ingresar con contraseña.
- **Email Templates:** la plantilla de "Magic Link" debe mostrar el código con `{{ .Token }}`.

### 4. Publicación (GitHub Pages)

**Settings → Pages →** *Deploy from a branch* → `main` / `(root)`. La app queda en `https://<organización>.github.io/take-a-book/`.

## Mantenimiento

- **Cada vez que se cambie `index.html` u otro archivo de la interfaz,** subir el número de versión de `CACHE` en `sw.js` (`tab-v9` → `tab-v10`). Si no, los equipos con la app instalada siguen mostrando la versión anterior.
- Para ver una versión nueva tras publicar: recarga forzada (`Ctrl+Shift+R`) o reinstalar la PWA.
- Antes de cualquier cambio de estructura de la base, hacer una copia de las tablas afectadas (como se hizo en la migración a obras y ejemplares).

## Privacidad

El repositorio es **público**. Por eso:

- No se publican datos personales de quienes tienen libros prestados. Ese detalle vive solo en Supabase (tabla `prestamos_previos`, visible solo para administración y secretaría).
- No se guardan contraseñas ni claves SMTP en el repositorio.

## Responsables

Proyecto del Laboratorio de Logística, UTEC Fray Bentos (ITR Oeste). Desarrollo: Tecnólogo Richard Castro. Gestión de préstamos: secretaría de carrera.
