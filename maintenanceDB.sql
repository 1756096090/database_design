CREATE DATABASE MaintenanceDB;
GO
USE MaintenanceDB;

CREATE TABLE dbo.MaintenanceOrder (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  AssetBusinessId UNIQUEIDENTIFIER NOT NULL,       -- ref lógica a AssetsDB.Asset
  RequestedByExternalId NVARCHAR(120) NULL,
  TechnicianExternalId NVARCHAR(120) NULL,
  MaintenanceType VARCHAR(20) NOT NULL,            -- Preventive | Corrective
  Title NVARCHAR(200) NOT NULL,
  ProblemDescription NVARCHAR(4000) NULL,
  SolutionDescription NVARCHAR(4000) NULL,
  SysAidTicketId NVARCHAR(80) NULL,
  StartedAtUtc DATETIME2(3) NULL,
  FinishedAtUtc DATETIME2(3) NULL,
  Status VARCHAR(20) NOT NULL                      -- Open | InProgress | Closed | Canceled
);

ALTER TABLE dbo.MaintenanceOrder ADD CONSTRAINT CK_MaintenanceOrder_Type
CHECK (MaintenanceType IN ('Preventive','Corrective'));

ALTER TABLE dbo.MaintenanceOrder ADD CONSTRAINT CK_MaintenanceOrder_Status
CHECK (Status IN ('Open','InProgress','Closed','Canceled'));

CREATE TABLE dbo.MaintenanceEvidence (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  MaintenanceBusinessId UNIQUEIDENTIFIER NOT NULL, -- FK a MaintenanceOrder (BusinessId)
  Kind VARCHAR(20) NOT NULL,                       -- PhotoBefore | PhotoAfter | Doc
  FileUri NVARCHAR(500) NOT NULL,
  Notes NVARCHAR(1000) NULL
);

ALTER TABLE dbo.MaintenanceEvidence
ADD CONSTRAINT FK_MaintenanceEvidence_Order
FOREIGN KEY (MaintenanceBusinessId)
REFERENCES dbo.MaintenanceOrder(BusinessId);
