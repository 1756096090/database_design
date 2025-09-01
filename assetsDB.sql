CREATE DATABASE AssetsDB;
GO
USE AssetsDB;
GO

-- Tipos de activo (Laptop, Monitor, etc.)
CREATE TABLE dbo.AssetType (
  PrimaryKey INT IDENTITY(1,1) CONSTRAINT PK_AssetType PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_AssetType_BusinessId UNIQUE DEFAULT NEWSEQUENTIALID(),
  Name        NVARCHAR(80) NOT NULL,       -- Nombre del tipo de activo
  SapCategory NVARCHAR(80) NULL            -- Categoría usada para exportar a SAP
);
GO

-- Ubicaciones (Campus / Edificio / Aula)
CREATE TABLE dbo.Location (
  PrimaryKey INT IDENTITY(1,1) CONSTRAINT PK_Location PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_Location_BusinessId UNIQUE DEFAULT NEWSEQUENTIALID(),
  Site     NVARCHAR(80) NOT NULL,          -- Campus (p.ej. Granados, Colón)
  Building NVARCHAR(80) NULL,              -- Edificio / Torre
  Room     NVARCHAR(80) NULL               -- Aula / Oficina
);
GO

-- Registro maestro de activos
CREATE TABLE dbo.Asset (
  PrimaryKey INT IDENTITY(1,1) CONSTRAINT PK_Asset PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_Asset_BusinessId UNIQUE DEFAULT NEWSEQUENTIALID(), -- Id global de negocio  -- Verificar que siempre tenga codigo sap
  InventoryCode NVARCHAR(80) NULL,            -- Código interno / placa
  SerialNumber  NVARCHAR(120) NULL,           -- Serie del fabricante
  Brand         NVARCHAR(80) NULL,            -- Marca
  Model         NVARCHAR(120) NULL,           -- Modelo
  AssetTypeBusinessId UNIQUEIDENTIFIER NOT NULL, -- Ref lógica a AssetType (sin FK cruzadas)
  CurrentStatus VARCHAR(30) NOT NULL,         -- Flujo operacional: Available | Assigned | Maintenance | Retired
  CurrentHolderExternalId NVARCHAR(120) NULL, -- Usuario actual (AAD/EntraID)
  CurrentLocationBusinessId UNIQUEIDENTIFIER NULL, -- Ubicación actual (ref lógica a Location)
  Status NVARCHAR(120) NULL,                  -- Estado administrativo: 'Activo' | 'Dado de baja'
  ReadyForSap BIT NOT NULL DEFAULT 0,         -- Se marca 1 cuando requiere exportación a SAP
  Notes NVARCHAR(2000) NULL,                  -- Observaciones

  -- Valores válidos para CurrentStatus
  CONSTRAINT CK_Asset_CurrentStatus CHECK (CurrentStatus IN ('Available','Assigned','Maintenance','Retired')),

  -- Valores válidos para Status administrativo
  CONSTRAINT CK_Asset_Status CHECK (Status IS NULL OR Status IN (N'Activo', N'Dado de baja')),

  -- FKs internas
  CONSTRAINT FK_Asset_AssetType FOREIGN KEY (AssetTypeBusinessId) REFERENCES dbo.AssetType(BusinessId),
  CONSTRAINT FK_Asset_Location FOREIGN KEY (CurrentLocationBusinessId) REFERENCES dbo.Location(BusinessId)
);
GO

-- Asignaciones, préstamos, devoluciones y traslados
CREATE TABLE dbo.AssetMovement (
  PrimaryKey INT IDENTITY(1,1) CONSTRAINT PK_AssetMovement PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_AssetMovement_BusinessId UNIQUE DEFAULT NEWSEQUENTIALID(), -- Id global de movimiento -- Verificar que siempre tenga codigo sap
  AssetBusinessId UNIQUEIDENTIFIER NOT NULL,      -- Ref lógica al activo
  Type VARCHAR(30) NOT NULL,                      -- Assign | Loan | Return | Transfer
  RequestedByExternalId NVARCHAR(120) NULL,       -- Usuario que solicitó
  PerformedByExternalId NVARCHAR(120) NULL,       -- Usuario que ejecutó
  FromLocationBusinessId UNIQUEIDENTIFIER NULL,   -- Ubicación origen
  ToLocationBusinessId   UNIQUEIDENTIFIER NULL,   -- Ubicación destino
  FromHolderExternalId NVARCHAR(120) NULL,        -- Responsable anterior
  ToHolderExternalId   NVARCHAR(120) NULL,        -- Nuevo responsable
  StartAtUtc DATETIME2(3) NOT NULL,               -- Inicio (UTC)
  DueAtUtc   DATETIME2(3) NULL,                   -- Vence (para préstamos)
  EndAtUtc   DATETIME2(3) NULL,                   -- Fin (devolución/fin de trámite)
  SysAidTicketId NVARCHAR(80) NULL,               -- ID de ticket de soporte (SysAid)
  GeneratedDocumentBusinessId UNIQUEIDENTIFIER NULL, -- Acta PDF generada (Documents)
  Notes NVARCHAR(2000) NULL,                       -- Observaciones

  -- Valores válidos para Type
  CONSTRAINT CK_AssetMovement_Type CHECK (Type IN ('Assign','Loan','Return','Transfer')),

  -- FKs internas
  CONSTRAINT FK_AssetMovement_Asset FOREIGN KEY (AssetBusinessId) REFERENCES dbo.Asset(BusinessId),
  CONSTRAINT FK_AssetMovement_FromLocation FOREIGN KEY (FromLocationBusinessId) REFERENCES dbo.Location(BusinessId),
  CONSTRAINT FK_AssetMovement_ToLocation FOREIGN KEY (ToLocationBusinessId) REFERENCES dbo.Location(BusinessId)
);
GO

/* ===========================
   Exportación a SAP (cola)
   =========================== */

-- Control de qué activos se exportan a SAP y su resultado
CREATE TABLE dbo.SapExportQueue (
  PrimaryKey INT IDENTITY(1,1) CONSTRAINT PK_SapExportQueue PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL CONSTRAINT UQ_AssetMovement_BusinessId UNIQUE DEFAULT NEWSEQUENTIALID(),
  AssetBusinessId UNIQUEIDENTIFIER NOT NULL,  -- Activo a exportar
  Reason VARCHAR(30) NOT NULL,                -- New | Update | Retire
  PayloadJson NVARCHAR(MAX) NOT NULL,         -- JSON ya mapeado a la plantilla SAP/Excel
  Status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- Pending | Exported | Error
  ErrorMsg NVARCHAR(2000) NULL,               -- Mensaje de error si falla
  ProcessedAtUtc DATETIME2(3) NULL,           -- Fecha/hora de procesamiento

  -- Valores válidos para Reason
  CONSTRAINT CK_SapExportQueue_Reason CHECK (Reason IN ('New','Update','Retire')),

  -- Valores válidos para Status
  CONSTRAINT CK_SapExportQueue_Status CHECK (Status IN ('Pending','Exported','Error')),

  -- FKs internas
  CONSTRAINT FK_SapExportQueue_Asset FOREIGN KEY (AssetBusinessId) REFERENCES dbo.Asset(BusinessId)
);
GO