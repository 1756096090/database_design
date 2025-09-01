CREATE DATABASE TicketsDB;
GO
USE TicketsDB;

CREATE TABLE dbo.SysAidTicket (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  SysAidTicketId NVARCHAR(80) NOT NULL UNIQUE,
  Subject NVARCHAR(300) NULL,
  Status NVARCHAR(50) NULL,
  Priority NVARCHAR(30) NULL,
  RequesterExternalId NVARCHAR(120) NULL,
  TechnicianExternalId NVARCHAR(120) NULL,
  Category NVARCHAR(120) NULL,
  LastSyncAtUtc DATETIME2(3) NOT NULL,
  ExpiresAtUtc DATETIME2(3) NOT NULL
);

CREATE TABLE dbo.TicketLink (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  SysAidTicketId NVARCHAR(80) NOT NULL,           -- FK a SysAidTicket(SysAidTicketId)
  TargetType VARCHAR(30) NOT NULL,                -- Asset | Maintenance
  TargetBusinessId UNIQUEIDENTIFIER NOT NULL
);

ALTER TABLE dbo.TicketLink
ADD CONSTRAINT FK_TicketLink_Ticket
FOREIGN KEY (SysAidTicketId)
REFERENCES dbo.SysAidTicket(SysAidTicketId);

ALTER TABLE dbo.TicketLink ADD CONSTRAINT CK_TicketLink_TargetType
CHECK (TargetType IN ('Asset','Maintenance'));
