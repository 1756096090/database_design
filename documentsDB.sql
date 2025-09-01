CREATE DATABASE DocumentsDB;
GO
USE DocumentsDB;

CREATE TABLE dbo.Template (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  Name NVARCHAR(100) NOT NULL,
  HtmlBody NVARCHAR(MAX) NOT NULL,
  Version INT NOT NULL
);

CREATE TABLE dbo.Document (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  TemplateBusinessId UNIQUEIDENTIFIER NOT NULL,    -- FK a Template(BusinessId)
  CorrelationType VARCHAR(40) NOT NULL,            -- p.ej. AssetMovement
  CorrelationBusinessId UNIQUEIDENTIFIER NOT NULL,
  FileUri NVARCHAR(500) NOT NULL,
  Hash NVARCHAR(128) NULL,
  Status VARCHAR(20) NOT NULL                      -- Generated | Signed
);

ALTER TABLE dbo.Document
ADD CONSTRAINT FK_Document_Template
FOREIGN KEY (TemplateBusinessId)
REFERENCES dbo.Template(BusinessId);

ALTER TABLE dbo.Document ADD CONSTRAINT CK_Document_Status
CHECK (Status IN ('Generated','Signed'));
