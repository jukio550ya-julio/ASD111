-- ============================================================================
-- 1. LIMPIEZA Y CREACI�N DE LA BASE DE DATOS
-- ============================================================================
USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'BD_LICORIX')
BEGIN
    ALTER DATABASE BD_LICORIX SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BD_LICORIX;
END
GO

CREATE DATABASE BD_LICORIX;
GO

USE BD_LICORIX;
GO

-- ============================================================================
-- 2. CREACI�N DE TABLAS
-- ============================================================================

-- TABLA: Rol
CREATE TABLE Rol
(
    IdRol       INT IDENTITY(1,1) PRIMARY KEY,
    Nombre      VARCHAR(30) NOT NULL UNIQUE,
    Descripcion VARCHAR(100),
    Estado      BIT NOT NULL DEFAULT 1
);
GO

-- TABLA: Usuario
CREATE TABLE Usuario
(
    IdUsuario     INT IDENTITY(1,1) PRIMARY KEY,
    Nombres       VARCHAR(80) NOT NULL,
    Apellidos     VARCHAR(80) NOT NULL,
    Correo        VARCHAR(120) NOT NULL UNIQUE,
    Contrasena    VARCHAR(255) NOT NULL,
    Telefono      VARCHAR(20),
    Direccion     VARCHAR(200),
    FechaRegistro DATETIME NOT NULL DEFAULT GETDATE(),
    Estado        BIT NOT NULL DEFAULT 1,
    IdRol         INT NOT NULL,

    CONSTRAINT FK_Usuario_Rol FOREIGN KEY (IdRol) REFERENCES Rol(IdRol)
);
GO

-- TABLA: Categoria
CREATE TABLE Categoria
(
    IdCategoria INT IDENTITY(1,1) PRIMARY KEY,
    Nombre      VARCHAR(50) NOT NULL UNIQUE,
    Descripcion VARCHAR(200),
    ImagenURL   VARCHAR(200) NULL,
    Estado      BIT NOT NULL DEFAULT 1
);
GO

-- TABLA: Marca
CREATE TABLE Marca
(
    IdMarca     INT IDENTITY(1,1) PRIMARY KEY,
    Nombre      VARCHAR(60) NOT NULL UNIQUE,
    PaisOrigen  VARCHAR(50),
    Descripcion VARCHAR(200),
    Estado      BIT NOT NULL DEFAULT 1
);
GO

-- TABLA: Producto
CREATE TABLE Producto
(
    IdProducto           INT IDENTITY(1,1) PRIMARY KEY,
    Nombre               VARCHAR(120) NOT NULL,
    Descripcion          VARCHAR(MAX),
    Precio               DECIMAL(10,2) NOT NULL,
    Stock                INT NOT NULL,
    ImagenURL            VARCHAR(255),
    GraduacionAlcoholica DECIMAL(4,2),
    VolumenML            INT,
    FechaRegistro        DATETIME NOT NULL DEFAULT GETDATE(),
    Destacado            BIT NOT NULL DEFAULT 0,
    Estado               BIT NOT NULL DEFAULT 1,
    IdCategoria          INT NOT NULL,
    IdMarca              INT NOT NULL,

    CONSTRAINT FK_Producto_Categoria FOREIGN KEY (IdCategoria) REFERENCES Categoria(IdCategoria),
    CONSTRAINT FK_Producto_Marca     FOREIGN KEY (IdMarca)     REFERENCES Marca(IdMarca),
    CONSTRAINT CK_Producto_Precio    CHECK (Precio > 0),
    CONSTRAINT CK_Producto_Stock     CHECK (Stock >= 0),
    CONSTRAINT CK_Producto_Graduacion CHECK (GraduacionAlcoholica >= 0 AND GraduacionAlcoholica <= 100),
    CONSTRAINT CK_Producto_Volumen    CHECK (VolumenML > 0)
);
GO

-- TABLA: Promocion
CREATE TABLE Promocion
(
    IdPromocion   INT IDENTITY(1,1) PRIMARY KEY,
    Nombre        VARCHAR(100) NOT NULL,
    Descripcion   VARCHAR(250),
    TipoDescuento VARCHAR(1) NOT NULL, -- 'p' (porcentaje) o 'm' (monto)
    ValorDescuento DECIMAL(10,2) NOT NULL,
    FechaInicio   DATE NOT NULL,
    FechaFin      DATE NOT NULL,
    Estado        BIT NOT NULL DEFAULT 1,

    CONSTRAINT CK_Promocion_Fechas CHECK (FechaFin >= FechaInicio),
    CONSTRAINT CK_Promocion_Tipo   CHECK (TipoDescuento IN ('p','m')),
    CONSTRAINT CK_Promocion_Valor  CHECK (ValorDescuento > 0)
);
GO

-- TABLA INTERMEDIA: ProductoPromocion
CREATE TABLE ProductoPromocion
(
    IdProductoPromocion INT IDENTITY(1,1) PRIMARY KEY,
    IdProducto          INT NOT NULL,
    IdPromocion         INT NOT NULL,

    CONSTRAINT UQ_ProductoPromocion UNIQUE(IdProducto, IdPromocion),
    CONSTRAINT FK_PP_Producto       FOREIGN KEY (IdProducto)  REFERENCES Producto(IdProducto),
    CONSTRAINT FK_PP_Promocion      FOREIGN KEY (IdPromocion) REFERENCES Promocion(IdPromocion)
);
GO

-- ============================================================================
-- 3. INSERCI�N ORDENADA DE DATOS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 3.1. ROLES
-- ----------------------------------------------------------------------------
INSERT INTO Rol (Nombre, Descripcion)
VALUES
('Administrador', 'Acceso total al sistema'),
('Cliente',       'Usuario que realiza compras');
GO

-- ----------------------------------------------------------------------------
-- 3.2. USUARIOS
-- ----------------------------------------------------------------------------
INSERT INTO Usuario (Nombres, Apellidos, Correo, Contrasena, Telefono, Direccion, IdRol)
VALUES
('Aarom',  'Capillo Ramos', 'aarom@licorix.com', '123456', '987654321', 'Lima',       1),
('Carlos', 'Lopez',         'carlos@gmail.com',  '123456', '987111111', 'San Isidro', 2),
('Mar�a',  'Torres',        'maria@gmail.com',   '123456', '987222222', 'Miraflores', 2);
GO

-- ----------------------------------------------------------------------------
-- 3.3. CATEGOR�AS
-- ----------------------------------------------------------------------------
INSERT INTO Categoria (Nombre, Descripcion, ImagenURL)
VALUES
('Whisky',      'Whiskies nacionales e importados',    '/img/categorias/whisky.png'),
('Ron',         'Rones a�ejados y premium',           '/img/categorias/ron.png'),
('Vodka',       'Vodkas premium',                     '/img/categorias/vodka.png'),
('Tequila',     'Tequilas reposados y a�ejos',        '/img/categorias/tequila.png'),
('Vino',        'Vinos tintos, blancos y rosados',    '/img/categorias/vino.png'),
('Pisco',       'Piscos premium peruanos',            '/img/categorias/pisco.png'),
('Aguardiente', 'Aguardientes nacionales e importados','/img/categorias/aguardiente.png'),
('Cerveza',     'Cervezas artesanales e importadas',  '/img/categorias/cerveza.png');
GO

-- ----------------------------------------------------------------------------
-- 3.4. MARCAS (Agrupadas por categor�a)
-- ----------------------------------------------------------------------------
INSERT INTO Marca (Nombre, PaisOrigen, Descripcion)
VALUES
-- Whisky
('Johnnie Walker',       'Escocia',       'Marca de whisky escoc�s premium'),
('Jack Daniel''s',      'Estados Unidos','Whisky Tennessee premium'),
('Macallan',             'Escocia',       'Whisky Single Malt de alta gama'),
('Chivas Regal',         'Escocia',       'Whisky escoc�s premium'),

-- Vodka
('Absolut',              'Suecia',        'Vodka premium sueco'),
('Grey Goose',           'Francia',       'Vodka franc�s premium'),

-- Ron
('Bacardi',              'Puerto Rico',   'Ron internacional'),
('Cartavio',             'Per�',          'Ron peruano premium'),
('Zacapa',               'Guatemala',     'Ron a�ejado premium'),

-- Vino
('Casillero del Diablo', 'Chile',         'Vinos premium chilenos'),
('Marqu�s de Riscal',    'Espa�a',        'Vinos reserva espa�oles'),
('Trapiche',             'Argentina',     'Vinos argentinos'),

-- Pisco
('Tabernero',            'Per�',          'Pisco peruano premium'),
('Santiago Queirolo',    'Per�',          'Pisco y vinos premium'),
('Barsol',               'Per�',          'Pisco premium de exportaci�n'),

-- Aguardiente
('N�ctar',               'Colombia',      'Aguardiente colombiano tradicional'),
('Antioque�o',           'Colombia',      'Aguardiente premium colombiano'),

-- Cerveza
('Corona',               'M�xico',        'Cerveza premium mexicana'),
('Heineken',             'Pa�ses Bajos',  'Cerveza lager premium');
GO

-- ----------------------------------------------------------------------------
-- 3.5. PRODUCTOS (Organizados por Categor�a)
-- ----------------------------------------------------------------------------
INSERT INTO Producto 
(Nombre, Descripcion, Precio, Stock, ImagenURL, GraduacionAlcoholica, VolumenML, FechaRegistro, Destacado, Estado, IdCategoria, IdMarca)
VALUES
-- WHISKY (IdCategoria: 1)
('Johnnie Walker Black Label',          'Whisky escoc�s de 12 a�os.',           180.00, 35,  'blacklabel.png',       40.00, 750, GETDATE(), 1, 1, 1, 1),
('Johnnie Walker Blue Label',           'Whisky premium de edici�n especial.',  950.00,  8,  'bluelabel.png',        40.00, 750, GETDATE(), 1, 1, 1, 1),
('Jack Daniel''s Old No.7',             'Whisky Tennessee cl�sico.',            170.00, 25,  'jackdaniels.png',      40.00, 750, GETDATE(), 1, 1, 1, 2),
('Macallan 18 Years',                   'Whisky Single Malt a�ejado.',         1850.00,  5,  'macallan18.png',       43.00, 750, GETDATE(), 1, 1, 1, 3),
('Chivas Regal 18',                     'Whisky escoc�s premium.',              420.00, 12,  'chivas18.png',         40.00, 750, GETDATE(), 1, 1, 1, 4),

-- RON (IdCategoria: 2)
('Bacardi Reserva Ocho',                'Ron a�ejado 8 a�os.',                  185.00, 15,  'bacardi8.png',         40.00, 750, GETDATE(), 0, 1, 2, 7),
('Cartavio XO',                         'Ron premium peruano.',                 120.00, 18,  'cartavioxo.png',       40.00, 750, GETDATE(), 1, 1, 2, 8),
('Ron Zacapa 23',                       'Ron guatemalteco premium.',            320.00, 10,  'zacapa23.png',         40.00, 750, GETDATE(), 1, 1, 2, 9),

-- VODKA (IdCategoria: 3)
('Absolut Original',                    'Vodka sueco premium.',                  95.00, 40,  'absolut.png',          40.00, 750, GETDATE(), 0, 1, 3, 5),
('Grey Goose Original',                 'Vodka franc�s ultra premium.',         220.00, 20,  'greygoose.png',        40.00, 750, GETDATE(), 1, 1, 3, 6),

-- TEQUILA (IdCategoria: 4)
('Tequila Reposado',                    'Tequila reposado premium.',            165.00, 12,  'tequilareposado.png',  38.00, 750, GETDATE(), 0, 1, 4, 7),

-- VINOS (IdCategoria: 5)
('Casillero del Diablo Cabernet Sauv.', 'Vino tinto chileno.',                   65.00, 35,  'casillerocabernet.png',13.50, 750, GETDATE(), 0, 1, 5, 10),
('Marqu�s de Riscal Reserva',           'Vino espa�ol reserva.',                180.00, 12,  'riscalreserva.png',    14.00, 750, GETDATE(), 1, 1, 5, 11),
('Trapiche Malbec',                     'Vino argentino Malbec.',                72.00, 20,  'trapichemalbec.png',   13.80, 750, GETDATE(), 0, 1, 5, 12),

-- PISCO (IdCategoria: 6)
('Pisco Tabernero Acholado',            'Pisco peruano premium.',                68.00, 28,  'tabernero.png',        42.00, 750, GETDATE(), 0, 1, 6, 13),
('Santiago Queirolo Italia',            'Pisco de uva Italia.',                  82.00, 18,  'queiroloitalia.png',   42.00, 750, GETDATE(), 1, 1, 6, 14),
('Barsol Quebranta',                    'Pisco quebranta premium.',              95.00, 14,  'barsol.png',           42.00, 750, GETDATE(), 1, 1, 6, 15),

-- AGUARDIENTE (IdCategoria: 7)
('Aguardiente N�ctar Club',             'Aguardiente colombiano.',               58.00, 30,  'nectarclub.png',       29.00, 750, GETDATE(), 0, 1, 7, 16),
('Aguardiente Antioque�o Azul',         'Aguardiente premium.',                  62.00, 25,  'antioqueno.png',       29.00, 750, GETDATE(), 0, 1, 7, 17),

-- CERVEZAS (IdCategoria: 8)
('Corona Extra',                        'Cerveza lager mexicana.',               12.00, 120, 'corona.png',            4.50, 355, GETDATE(), 0, 1, 8, 18),
('Heineken Lager',                      'Cerveza lager premium.',                11.50, 150, 'heineken.png',          5.00, 355, GETDATE(), 0, 1, 8, 19);
GO

-- ----------------------------------------------------------------------------
-- 3.6. PROMOCIONES Y DETALLES
-- ----------------------------------------------------------------------------
INSERT INTO Promocion (Nombre, Descripcion, TipoDescuento, ValorDescuento, FechaInicio, FechaFin)
VALUES
('Cyber Days',     'Descuentos especiales durante Cyber Days', 'p', 20.00, '2026-08-01', '2026-08-07'),
('Fiestas Patrias', 'Promoci�n nacional',                       'p', 15.00, '2026-07-20', '2026-07-31');
GO

INSERT INTO ProductoPromocion (IdProducto, IdPromocion)
VALUES
(1, 1), -- Johnnie Walker Black Label en Cyber Days
(2, 1), -- Johnnie Walker Blue Label en Cyber Days
(4, 2); -- Macallan 18 Years en Fiestas Patrias
GO

-- ============================================================================
-- 4. PROCEDIMIENTOS ALMACENADOS
-- ============================================================================

CREATE PROCEDURE sp_ListarProductos
AS
BEGIN
    SELECT
        P.IdProducto,
        P.Nombre,
        C.Nombre AS Categoria,
        M.Nombre AS Marca,
        P.Precio,
        P.Stock,
        P.Destacado,
        P.Estado
    FROM Producto P
    INNER JOIN Categoria C ON P.IdCategoria = C.IdCategoria
    INNER JOIN Marca M     ON P.IdMarca     = M.IdMarca
    ORDER BY P.Nombre;
END;
GO

CREATE PROCEDURE sp_ObtenerProductoPorId
(
    @IdProducto INT
)
AS
BEGIN
    SELECT * FROM Producto WHERE IdProducto = @IdProducto;
END;
GO

CREATE PROCEDURE sp_InsertarProducto
(
    @Nombre               VARCHAR(120),
    @Descripcion          VARCHAR(MAX),
    @Precio               DECIMAL(10,2),
    @Stock                INT,
    @ImagenURL            VARCHAR(255),
    @GraduacionAlcoholica DECIMAL(4,2),
    @VolumenML            INT,
    @Destacado            BIT,
    @IdCategoria          INT,
    @IdMarca              INT
)
AS
BEGIN
    INSERT INTO Producto
    (
        Nombre, Descripcion, Precio, Stock, ImagenURL,
        GraduacionAlcoholica, VolumenML, Destacado, IdCategoria, IdMarca
    )
    VALUES
    (
        @Nombre, @Descripcion, @Precio, @Stock, @ImagenURL,
        @GraduacionAlcoholica, @VolumenML, @Destacado, @IdCategoria, @IdMarca
    );
END;
GO

CREATE PROCEDURE sp_ActualizarProducto
(
    @IdProducto           INT,
    @Nombre               VARCHAR(120),
    @Descripcion          VARCHAR(MAX),
    @Precio               DECIMAL(10,2),
    @Stock                INT,
    @ImagenURL            VARCHAR(255),
    @GraduacionAlcoholica DECIMAL(4,2),
    @VolumenML            INT,
    @Destacado            BIT,
    @IdCategoria          INT,
    @IdMarca              INT
)
AS
BEGIN
    UPDATE Producto
    SET
        Nombre               = @Nombre,
        Descripcion          = @Descripcion,
        Precio               = @Precio,
        Stock                = @Stock,
        ImagenURL            = @ImagenURL,
        GraduacionAlcoholica = @GraduacionAlcoholica,
        VolumenML            = @VolumenML,
        Destacado            = @Destacado,
        IdCategoria          = @IdCategoria,
        IdMarca              = @IdMarca
    WHERE IdProducto = @IdProducto;
END;
GO

CREATE PROCEDURE sp_EliminarProducto
(
    @IdProducto INT
)
AS
BEGIN
    UPDATE Producto SET Estado = 0 WHERE IdProducto = @IdProducto;
END;
GO

CREATE PROCEDURE sp_ListarProductosDestacados
AS
BEGIN
    SELECT * FROM Producto WHERE Destacado = 1 AND Estado = 1;
END;
GO

CREATE PROCEDURE sp_ListarNuevosIngresos
AS
BEGIN
    SELECT * FROM Producto WHERE FechaRegistro >= DATEADD(DAY, -7, GETDATE()) AND Estado = 1;
END;
GO

CREATE PROCEDURE sp_ListarProductosEnOferta
AS
BEGIN
    SELECT
        P.IdProducto,
        P.Nombre,
        P.Precio,
        PR.Nombre AS Promocion,
        PR.TipoDescuento,
        PR.ValorDescuento
    FROM Producto P
    INNER JOIN ProductoPromocion PP ON P.IdProducto  = PP.IdProducto
    INNER JOIN Promocion PR         ON PP.IdPromocion = PR.IdPromocion
    WHERE PR.Estado = 1 AND GETDATE() BETWEEN PR.FechaInicio AND PR.FechaFin;
END;
GO

CREATE PROCEDURE sp_BuscarProductos
(
    @Texto VARCHAR(100)
)
AS
BEGIN
    SELECT * FROM Producto WHERE Nombre LIKE '%' + @Texto + '%' AND Estado = 1;
END;
GO

CREATE PROCEDURE sp_ListarProductosPorCategoria
(
    @IdCategoria INT
)
AS
BEGIN
    SELECT * FROM Producto WHERE IdCategoria = @IdCategoria AND Estado = 1;
END;
GO

CREATE PROCEDURE sp_ListarCategorias
AS
BEGIN
    SELECT 
        IdCategoria,
        Nombre,
        Descripcion,
        ImagenURL,
        Estado
    FROM Categoria
    WHERE Estado = 1
    ORDER BY Nombre;
END;
GO

ALTER PROCEDURE sp_ListarProductos AS BEGIN SELECT P.IdProducto, 
P.Nombre, 
C.Nombre AS Categoria, 
M.Nombre AS Marca, 
P.Precio, P.Stock, 
P.ImagenURL, 
P.Destacado, 
P.Estado FROM Producto P INNER JOIN Categoria C ON P.IdCategoria = C.IdCategoria INNER JOIN Marca M ON P.IdMarca = M.IdMarca ORDER BY P.Nombre; END;

UPDATE Producto SET ImagenURL = '/imagenes/productos/johnnie_walker_black_label.jpg' WHERE IdProducto = 1; 
UPDATE Producto SET ImagenURL = '/imagenes/productos/johnnie_walker_blue_label.jpg' WHERE IdProducto = 2; 
UPDATE Producto SET ImagenURL = '/imagenes/productos/jack_daniels_old_n7.jpg' WHERE IdProducto = 3; 
UPDATE Producto SET ImagenURL = '/imagenes/productos/macallan_18_years.jpg' WHERE IdProducto = 4;
UPDATE Producto SET ImagenURL = '/imagenes/productos/absolut.jpg' WHERE IdProducto = 9;
UPDATE Producto SET ImagenURL = '/imagenes/productos/Grey_Goose_Original.jpg' WHERE IdProducto = 10;
UPDATE Producto SET ImagenURL = '/imagenes/productos/Aguardiente_Antioqueño_Azul.jpg' WHERE IdProducto = 19;
UPDATE Producto SET ImagenURL = '/imagenes/productos/Aguardiente_Nectar_Club.jpg' WHERE IdProducto = 18;
UPDATE Producto SET ImagenURL = '/imagenes/productos/BacardiReservaOcho.jpg' WHERE IdProducto = 6;
UPDATE Producto SET ImagenURL = '/imagenes/productos/BarsolQuebranta.jpg' WHERE IdProducto = 17;
UPDATE Producto SET ImagenURL = '/imagenes/productos/CartavioXO.jpg' WHERE IdProducto = 7;
UPDATE Producto SET ImagenURL = '/imagenes/productos/CasillerodelDiabloCabernetSauv..jpg' WHERE IdProducto = 12;
UPDATE Producto SET ImagenURL = '/imagenes/productos/ChivasRegal18.jpg' WHERE IdProducto = 5;
UPDATE Producto SET ImagenURL = '/imagenes/productos/CoronaExtra.jpg' WHERE IdProducto = 20;
UPDATE Producto SET ImagenURL = '/imagenes/productos/HeinekenLager.jpg' WHERE IdProducto = 21;
UPDATE Producto SET ImagenURL = '/imagenes/productos/MarquesdeRiscalReserva.jpg' WHERE IdProducto = 13;
UPDATE Producto SET ImagenURL = '/imagenes/productos/PiscoTaberneroAcholado.jpg' WHERE IdProducto = 15;
UPDATE Producto SET ImagenURL = '/imagenes/productos/RonZacapa23.jpg' WHERE IdProducto = 8;
UPDATE Producto SET ImagenURL = '/imagenes/productos/SantiagoQueiroloItalia.jpeg' WHERE IdProducto = 16;
UPDATE Producto SET ImagenURL = '/imagenes/productos/TequilaReposado.jpg' WHERE IdProducto = 11;
UPDATE Producto SET ImagenURL = '/imagenes/productos/TrapicheMalbec.jpg' WHERE IdProducto = 14;





UPDATE Categoria SET ImagenURL = '/imagenes/productos/whisky.jpg' WHERE IdCategoria = 1; 
UPDATE Categoria SET ImagenURL = '/imagenes/productos/vino.jpg' WHERE IdCategoria = 5; 
UPDATE Categoria SET ImagenURL = '/imagenes/productos/cerveza.jpg' WHERE IdCategoria = 8;



SELECT IdProducto, Nombre, ImagenURL FROM Producto ORDER BY IdProducto;