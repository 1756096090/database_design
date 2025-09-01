CREATE DATABASE UsersDB;
GO
USE UsersDB;

-- Usuarios del sistema (referencia a EntraID / Office 365 con ExternalId)
CREATE TABLE dbo.[User] (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  ExternalId NVARCHAR(120) NOT NULL,         -- ObjectId de EntraID/AAD o email institucional
  FullName NVARCHAR(200) NOT NULL,
  Email NVARCHAR(200) NOT NULL,
  IsActive BIT NOT NULL
);

-- Roles (ej. Admin, Support, Technician, EndUser)
CREATE TABLE dbo.[Role] (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  Name NVARCHAR(80) NOT NULL UNIQUE,
  Description NVARCHAR(200) NULL
);

-- Perfiles (conjuntos de permisos o configuraciones, opcional) -- Opcional
CREATE TABLE dbo.Profile (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  BusinessId UNIQUEIDENTIFIER NOT NULL UNIQUE DEFAULT NEWSEQUENTIALID(),
  Name NVARCHAR(80) NOT NULL UNIQUE,
  Description NVARCHAR(200) NULL
);

-- Relación N:M Usuarios ↔ Roles
CREATE TABLE dbo.UserRole (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  UserBusinessId UNIQUEIDENTIFIER NOT NULL,
  RoleBusinessId UNIQUEIDENTIFIER NOT NULL
);

ALTER TABLE dbo.UserRole
ADD CONSTRAINT FK_UserRole_User
FOREIGN KEY (UserBusinessId)
REFERENCES dbo.[User](BusinessId);

ALTER TABLE dbo.UserRole
ADD CONSTRAINT FK_UserRole_Role
FOREIGN KEY (RoleBusinessId)
REFERENCES dbo.[Role](BusinessId);

-- Relación N:M Usuarios ↔ Perfiles
CREATE TABLE dbo.UserProfile (
  PrimaryKey INT IDENTITY(1,1) PRIMARY KEY,
  UserBusinessId UNIQUEIDENTIFIER NOT NULL,
  ProfileBusinessId UNIQUEIDENTIFIER NOT NULL
);

ALTER TABLE dbo.UserProfile
ADD CONSTRAINT FK_UserProfile_User
FOREIGN KEY (UserBusinessId)
REFERENCES dbo.[User](BusinessId);

ALTER TABLE dbo.UserProfile
ADD CONSTRAINT FK_UserProfile_Profile
FOREIGN KEY (ProfileBusinessId)
REFERENCES dbo.Profile(BusinessId);
