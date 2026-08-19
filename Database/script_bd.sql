/* ============================================================
   MINIMARKET ABC - SCRIPT DE BASE DE DATOS (SQL SERVER)
   Etapa I - Proyecto Final
   ============================================================ */

CREATE DATABASE MinimarketABC_DB;
GO
USE MinimarketABC_DB;
GO

/* ============================================================
   1. TABLAS MAESTRAS
   ============================================================ */

CREATE TABLE Marca (
    MarcaId        INT IDENTITY(1,1) PRIMARY KEY,
    Nombre         NVARCHAR(100)   NOT NULL UNIQUE,
    Estado         BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE Producto (
    ProductoId     INT IDENTITY(1,1) PRIMARY KEY,
    Codigo         NVARCHAR(20)    NOT NULL UNIQUE,
    Descripcion    NVARCHAR(150)   NOT NULL,
    Precio         DECIMAL(10,2)   NOT NULL CHECK (Precio >= 0),
    MarcaId        INT             NOT NULL,
    ManejaLote     BIT             NOT NULL DEFAULT 0,
    Estado         BIT             NOT NULL DEFAULT 1,
    CONSTRAINT FK_Producto_Marca FOREIGN KEY (MarcaId) REFERENCES Marca(MarcaId)
);
GO

CREATE TABLE Proveedor (
    ProveedorId       INT IDENTITY(1,1) PRIMARY KEY,
    RazonSocial       NVARCHAR(150)   NOT NULL,
    NumeroDocumento   NVARCHAR(20)    NOT NULL UNIQUE,
    Direccion         NVARCHAR(200)   NULL,
    Telefono          NVARCHAR(20)    NULL,
    Correo            NVARCHAR(100)   NULL,
    Estado            BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE Lote (
    LoteId              INT IDENTITY(1,1) PRIMARY KEY,
    CodigoLote          NVARCHAR(30)    NOT NULL,
    ProductoId          INT             NOT NULL,
    ProveedorId         INT             NOT NULL,
    FechaIngreso        DATE            NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    FechaVencimiento    DATE            NULL,
    CantidadIngresada   INT             NOT NULL CHECK (CantidadIngresada >= 0),
    CantidadDisponible  INT             NOT NULL CHECK (CantidadDisponible >= 0),
    PrecioCompra        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    Estado              BIT             NOT NULL DEFAULT 1,
    CONSTRAINT FK_Lote_Producto  FOREIGN KEY (ProductoId)  REFERENCES Producto(ProductoId),
    CONSTRAINT FK_Lote_Proveedor FOREIGN KEY (ProveedorId) REFERENCES Proveedor(ProveedorId)
);
GO

CREATE TABLE Cliente (
    ClienteId           INT IDENTITY(1,1) PRIMARY KEY,
    TipoDocumento       NVARCHAR(20)    NOT NULL,      -- DNI, RUC
    NumeroDocumento     NVARCHAR(20)    NOT NULL UNIQUE,
    NombreRazonSocial   NVARCHAR(150)   NOT NULL,
    Direccion           NVARCHAR(200)   NULL,
    Telefono            NVARCHAR(20)    NULL,
    Estado              BIT             NOT NULL DEFAULT 1
);
GO

CREATE TABLE Trabajador (
    TrabajadorId      INT IDENTITY(1,1) PRIMARY KEY,
    Nombres           NVARCHAR(100)   NOT NULL,
    Apellidos         NVARCHAR(100)   NOT NULL,
    NumeroDocumento   NVARCHAR(20)    NOT NULL UNIQUE,
    Usuario           NVARCHAR(50)    NOT NULL UNIQUE,
    PasswordHash      NVARCHAR(300)   NOT NULL,
    Rol               NVARCHAR(30)    NOT NULL DEFAULT 'Vendedor',   -- Administrador, Vendedor
    Estado             BIT            NOT NULL DEFAULT 1
);
GO

CREATE TABLE TipoComprobante (
    TipoComprobanteId  INT IDENTITY(1,1) PRIMARY KEY,
    Nombre             NVARCHAR(20)    NOT NULL UNIQUE     -- Boleta, Factura, Ticket
);
GO

CREATE TABLE FormaPago (
    FormaPagoId    INT IDENTITY(1,1) PRIMARY KEY,
    Nombre         NVARCHAR(30)    NOT NULL UNIQUE         -- Efectivo, Tarjeta, Transferencia
);
GO

/* ============================================================
   2. TABLAS TRANSACCIONALES
   ============================================================ */

CREATE TABLE Venta (
    VentaId             INT IDENTITY(1,1) PRIMARY KEY,
    NumeroComprobante   NVARCHAR(20)    NOT NULL,
    Fecha               DATETIME        NOT NULL DEFAULT GETDATE(),
    ClienteId           INT             NULL,       -- opcional segun tipo de comprobante
    TrabajadorId        INT             NOT NULL,
    TipoComprobanteId   INT             NOT NULL,
    FormaPagoId         INT             NOT NULL,
    ImporteTotal        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    Estado              NVARCHAR(20)    NOT NULL DEFAULT 'Emitida',   -- Emitida, Anulada
    CONSTRAINT FK_Venta_Cliente         FOREIGN KEY (ClienteId)         REFERENCES Cliente(ClienteId),
    CONSTRAINT FK_Venta_Trabajador      FOREIGN KEY (TrabajadorId)      REFERENCES Trabajador(TrabajadorId),
    CONSTRAINT FK_Venta_TipoComprobante FOREIGN KEY (TipoComprobanteId) REFERENCES TipoComprobante(TipoComprobanteId),
    CONSTRAINT FK_Venta_FormaPago       FOREIGN KEY (FormaPagoId)       REFERENCES FormaPago(FormaPagoId)
);
GO

CREATE TABLE DetalleVenta (
    DetalleVentaId  INT IDENTITY(1,1) PRIMARY KEY,
    VentaId         INT             NOT NULL,
    ProductoId      INT             NOT NULL,
    LoteId          INT             NULL,           -- solo si el producto maneja lote
    Cantidad        INT             NOT NULL CHECK (Cantidad > 0),
    PrecioVenta     DECIMAL(10,2)   NOT NULL CHECK (PrecioVenta >= 0),
    Importe         AS (Cantidad * PrecioVenta) PERSISTED,
    CONSTRAINT FK_DetalleVenta_Venta    FOREIGN KEY (VentaId)    REFERENCES Venta(VentaId),
    CONSTRAINT FK_DetalleVenta_Producto FOREIGN KEY (ProductoId) REFERENCES Producto(ProductoId),
    CONSTRAINT FK_DetalleVenta_Lote     FOREIGN KEY (LoteId)     REFERENCES Lote(LoteId)
);
GO

/* ============================================================
   3. DATOS BASICOS (catalogos)
   ============================================================ */

INSERT INTO TipoComprobante (Nombre) VALUES ('Boleta'), ('Factura'), ('Ticket');
INSERT INTO FormaPago (Nombre) VALUES ('Efectivo'), ('Tarjeta'), ('Transferencia');
GO

/* ============================================================
   4. DISPARADORES (TRIGGERS)
   ============================================================ */

-- 4.1 Al insertar el detalle de venta: valida stock del lote,
--     descuenta stock y recalcula el importe total de la venta.
CREATE OR ALTER TRIGGER trg_DetalleVenta_Insert
ON DetalleVenta
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validar stock suficiente en el lote (cuando aplica)
    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN Lote l ON l.LoteId = i.LoteId
        WHERE i.LoteId IS NOT NULL AND l.CantidadDisponible < i.Cantidad
    )
    BEGIN
        RAISERROR('Stock insuficiente en el lote para completar la venta.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    -- Descontar stock del lote
    UPDATE l
    SET l.CantidadDisponible = l.CantidadDisponible - i.Cantidad
    FROM Lote l
    INNER JOIN inserted i ON i.LoteId = l.LoteId
    WHERE i.LoteId IS NOT NULL;

    -- Recalcular importe total de la venta afectada
    UPDATE v
    SET v.ImporteTotal = (
        SELECT SUM(dv.Importe)
        FROM DetalleVenta dv
        WHERE dv.VentaId = v.VentaId
    )
    FROM Venta v
    WHERE v.VentaId IN (SELECT DISTINCT VentaId FROM inserted);
END
GO

-- 4.2 Al anular una venta (Estado = 'Anulada'): devuelve stock a los lotes.
CREATE OR ALTER TRIGGER trg_Venta_Anular
ON Venta
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(Estado)
    BEGIN
        UPDATE l
        SET l.CantidadDisponible = l.CantidadDisponible + dv.Cantidad
        FROM Lote l
        INNER JOIN DetalleVenta dv ON dv.LoteId = l.LoteId
        INNER JOIN inserted i ON i.VentaId = dv.VentaId
        INNER JOIN deleted d ON d.VentaId = i.VentaId
        WHERE i.Estado = 'Anulada' AND d.Estado <> 'Anulada' AND dv.LoteId IS NOT NULL;
    END
END
GO

/* ============================================================
   5. PROCEDIMIENTOS ALMACENADOS
   ============================================================ */

-- 5.1 Productos proximos a vencer (dentro de N dias)
CREATE OR ALTER PROCEDURE sp_ProductosProximosAVencer
    @Dias INT = 30
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Codigo, p.Descripcion, l.CodigoLote, l.FechaVencimiento,
           l.CantidadDisponible, DATEDIFF(DAY, GETDATE(), l.FechaVencimiento) AS DiasParaVencer
    FROM Lote l
    INNER JOIN Producto p ON p.ProductoId = l.ProductoId
    WHERE l.FechaVencimiento IS NOT NULL
      AND l.CantidadDisponible > 0
      AND l.FechaVencimiento <= DATEADD(DAY, @Dias, GETDATE())
    ORDER BY l.FechaVencimiento ASC;
END
GO

-- 5.2 Productos con mayor movimiento (mas vendidos) en un rango de fechas
CREATE OR ALTER PROCEDURE sp_ProductosMasVendidos
    @FechaInicio DATE,
    @FechaFin    DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Codigo, p.Descripcion, m.Nombre AS Marca,
           SUM(dv.Cantidad) AS CantidadVendida,
           SUM(dv.Importe)  AS TotalGenerado
    FROM DetalleVenta dv
    INNER JOIN Venta v     ON v.VentaId = dv.VentaId
    INNER JOIN Producto p  ON p.ProductoId = dv.ProductoId
    INNER JOIN Marca m     ON m.MarcaId = p.MarcaId
    WHERE v.Estado = 'Emitida'
      AND CAST(v.Fecha AS DATE) BETWEEN @FechaInicio AND @FechaFin
    GROUP BY p.Codigo, p.Descripcion, m.Nombre
    ORDER BY CantidadVendida DESC;
END
GO

-- 5.3 Ventas realizadas por trabajador en un rango de fechas
CREATE OR ALTER PROCEDURE sp_VentasPorTrabajador
    @TrabajadorId INT,
    @FechaInicio  DATE,
    @FechaFin     DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT v.VentaId, v.NumeroComprobante, v.Fecha, tc.Nombre AS Comprobante,
           c.NombreRazonSocial AS Cliente, v.ImporteTotal, fp.Nombre AS FormaPago
    FROM Venta v
    INNER JOIN TipoComprobante tc ON tc.TipoComprobanteId = v.TipoComprobanteId
    INNER JOIN FormaPago fp       ON fp.FormaPagoId = v.FormaPagoId
    LEFT JOIN Cliente c           ON c.ClienteId = v.ClienteId
    WHERE v.TrabajadorId = @TrabajadorId
      AND CAST(v.Fecha AS DATE) BETWEEN @FechaInicio AND @FechaFin
    ORDER BY v.Fecha DESC;
END
GO

-- 5.4 Historial de ventas de un cliente
CREATE OR ALTER PROCEDURE sp_HistorialVentasCliente
    @ClienteId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT v.VentaId, v.NumeroComprobante, v.Fecha, tc.Nombre AS Comprobante,
           t.Nombres + ' ' + t.Apellidos AS Trabajador, v.ImporteTotal
    FROM Venta v
    INNER JOIN TipoComprobante tc ON tc.TipoComprobanteId = v.TipoComprobanteId
    INNER JOIN Trabajador t       ON t.TrabajadorId = v.TrabajadorId
    WHERE v.ClienteId = @ClienteId
    ORDER BY v.Fecha DESC;
END
GO

-- 5.5 Detalle completo de una venta (para consulta historica)
CREATE OR ALTER PROCEDURE sp_DetalleVentaPorId
    @VentaId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.Codigo, p.Descripcion, dv.Cantidad, dv.PrecioVenta, dv.Importe, l.CodigoLote
    FROM DetalleVenta dv
    INNER JOIN Producto p ON p.ProductoId = dv.ProductoId
    LEFT JOIN Lote l      ON l.LoteId = dv.LoteId
    WHERE dv.VentaId = @VentaId;
END
GO

/* ============================================================
   6. USUARIO INICIAL (Administrador)
   Password real: Admin123$  -> hash generado con PasswordHasher<T> de ASP.NET Core
   (se genera/actualiza desde la app la primera vez, ver Seed en Program.cs)
   ============================================================ */
INSERT INTO Trabajador (Nombres, Apellidos, NumeroDocumento, Usuario, PasswordHash, Rol)
VALUES ('Admin', 'Sistema', '00000000', 'admin', 'PENDIENTE_HASH', 'Administrador');
GO
