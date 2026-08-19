# Minimarket ABC — Etapa I

## 1. Análisis breve

El documento describe un negocio manejado manualmente, con 4 problemas centrales:
1. No hay trazabilidad de qué se vendió, cuándo, quién lo vendió y a quién.
2. No hay control de lotes ni de fechas de vencimiento.
3. La información de clientes y proveedores está dispersa.
4. No existe un histórico consultable de ventas ni reportes de gestión.

**Solución propuesta:** modelo relacional normalizado (Marca–Producto–Lote–Proveedor,
Cliente–Venta–DetalleVenta–Trabajador–TipoComprobante–FormaPago) donde:
- Cada venta queda enlazada a un trabajador, un comprobante y (opcionalmente) un cliente.
- Cada detalle de venta descuenta stock de un lote específico vía trigger, garantizando
  trazabilidad de vencimientos y evitando vender sin stock.
- Los procedimientos almacenados resuelven directamente las 15 necesidades de información
  de la gerencia (punto 17 del documento): ventas por periodo, por trabajador, por cliente,
  productos más vendidos, próximos a vencer, etc.
- El login con Cookie Authentication + `PasswordHasher` asegura que solo trabajadores
  autenticados accedan al sistema, y el rol (`Administrador`/`Vendedor`) queda disponible
  para restringir módulos en la Etapa II.

## 2. Cómo levantar el proyecto

1. Ejecutar `Database/script_bd.sql` en SQL Server Management Studio (crea la BD,
   tablas, triggers, procedimientos y el usuario `admin`).
2. Ajustar `appsettings.json` → `ConnectionStrings:DefaultConnection` con tu instancia.
3. Restaurar paquetes NuGet: `dotnet restore`.
4. Ejecutar: `dotnet run`. El seed en `Program.cs` genera el hash real de la contraseña
   del usuario `admin` en el primer arranque.
5. Ingresar con:
   - **Usuario:** `admin`
   - **Contraseña:** `Admin123$`

## 3. Qué incluye esta entrega (Etapa I)

- ✅ Script SQL completo (tablas, FKs, triggers, 5 stored procedures).
- ✅ Proyecto ASP.NET Core MVC con EF Core (`ApplicationDbContext` mapeado 1:1 al script).
- ✅ Login funcional con Cookie Authentication y hash seguro de contraseña.
- ✅ `_Layout.cshtml` con menú lateral (sidebar) organizado según las entidades del modelo.
- ✅ Dashboard base protegido con `[Authorize]`.

## 4. Pendiente para Etapa II

- Controladores y vistas CRUD de cada entidad (Producto, Marca, Lote, Cliente, Proveedor,
  Trabajador, Venta con su detalle).
- Conectar el dashboard y los reportes a los stored procedures vía `FromSqlRaw`/Dapper.
- Validaciones funcionales de cada pantalla.
