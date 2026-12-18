# EventGo

Proyecto de Navidad de Desarrollo de Interfaces.

Autor: Rafael Monge Pampara
Curso: 2º DAM - PROMETEO

## Descripción

EventGo es una aplicación de gestión de eventos,
asistentes y entradas, desarrollada en Dart y conectada
a una base de datos PostgreSQL en Supabase.

El proyecto incluye un prototipo móvil en Figma.

## Funcionalidades

- Gestión de eventos y asistentes.
- Operaciones CRUD.
- Búsqueda, filtrado y ordenación.
- Venta de entradas con descuentos.
- Control de aforo.
- Estadísticas de ventas, ocupación e ingresos.
- Autenticación y seguridad mediante RLS.

## Tecnologías

- Figma
- Dart
- PostgreSQL
- Supabase
- Visual Studio Code

## Configuración de Supabase

Para reproducir el proyecto en una base de datos nueva:

1. Ejecutar supabase/schema.sql.
2. Crear y confirmar el usuario admin@eventgo.test
   en Supabase Authentication.
3. Ejecutar supabase/policies.sql.
4. Ejecutar supabase/datos_prueba.sql.

## Ejecución

Abrir una terminal dentro de la carpeta dart.

Instalar las dependencias:

```powershell
dart pub get
```

Configurar la conexión:

```powershell
$env:SUPABASE_URL = "URL_DEL_PROYECTO"
$env:SUPABASE_KEY = "CLAVE_PUBLICABLE"
```

Ejecutar la aplicación:

```powershell
dart run bin/main.dart
```

Iniciar sesión con el usuario administrador configurado
en Supabase.

Por seguridad, las contraseñas y claves secretas
no se incluyen en el repositorio.

## Documentación

La memoria técnica, los diagramas y las evidencias
se encuentran en la carpeta documentacion.

El enlace al prototipo está en figma/enlace_figma.txt.