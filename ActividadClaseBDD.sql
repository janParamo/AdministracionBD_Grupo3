CREATE DATABASE SeguridadDB
GO

USE SeguridadDB
--Creacion de logins
-- Crear login para reportes
CREATE LOGIN login_reportes
WITH PASSWORD = '1234';

-- Crear login para auditorías
CREATE LOGIN login_auditorias
WITH PASSWORD = '1234';

-- Crear login para proyectos
CREATE LOGIN login_proyectos
WITH PASSWORD = '1234';

--Creacion de usuarios vinculados a los logins
-- Usuario vinculado al login_reportes
CREATE USER usuario_reportes FOR LOGIN login_reportes;

-- Usuario vinculado al login_auditorias
CREATE USER usuario_auditorias FOR LOGIN login_auditorias;

-- Usuario vinculado al login_proyectos
CREATE USER usuario_proyectos FOR LOGIN login_proyectos;





--Creacion de tablas
--Creacion de tabla Usuaria
CREATE TABLE UsuariosSistema(
UsuarioID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
Nombre VARCHAR(10) NOT NULL,
Apellido VARCHAR(10) NOT NULL,
Correo NVARCHAR(20)NOT NULL,
FechaRegistro DATE DEFAULT CAST(GETDATE() AS DATE) NOT NULL
);
--Creacion de tabla roles sistema
CREATE TABLE RolesSistema(
RolID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
NombreRol VARCHAR(10) NOT NULL,
Descripcion VARCHAR(50) NOT NULL
);
--Creacion tabla permisos
CREATE TABLE Permisos(
PermisosID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
NombrePermisos VARCHAR(10) NOT NULL,
Descripcion VARCHAR(50) NOT NULL
);
--Creacion tabla roles de usuario
CREATE TABLE UsuariosRoles(
UsuarioID INT NOT NULL,
    RolID INT NOT NULL,
    FechaAsignacion DATE DEFAULT CAST(GETDATE() AS DATE) NOT NULL,
    PRIMARY KEY (UsuarioID, RolID),
    FOREIGN KEY (UsuarioID) REFERENCES UsuariosSistema(UsuarioID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (RolID) REFERENCES RolesSistema(RolID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
--Creacion tabla Registro de actividad
CREATE TABLE RegistroActividad(
RegistroID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    UsuarioID INT NOT NULL,
    AccionRealizada VARCHAR(200) NOT NULL,
    FechaAccion DATETIME DEFAULT GETDATE() NOT NULL,
    Estado VARCHAR(50) NOT NULL,
    FOREIGN KEY (UsuarioID) REFERENCES UsuariosSistema(UsuarioID)
        ON DELETE CASCADE ON UPDATE CASCADE
);
-- Tabla de departamentos Jan Paramo
CREATE TABLE Departamentos(
    DepartamentoID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    NombreDepartamento VARCHAR(50) NOT NULL,
    Descripcion VARCHAR(200) NULL,
    Estado VARCHAR(20) DEFAULT 'Activo' NOT NULL
);

-- Tabla de proyectos Pablo Aleman
CREATE TABLE Proyectos(
    ProyectoID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    NombreProyecto VARCHAR(100) NOT NULL,
    FechaInicio DATE NOT NULL,
    FechaFin DATE NULL,
    Estado VARCHAR(20) DEFAULT 'En progreso' NOT NULL
);

-- Tabla de auditorías Dereck Lopez
CREATE TABLE Auditorias(
    AuditoriaID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Responsable VARCHAR(100) NOT NULL,
    FechaAuditoria DATE DEFAULT CAST(GETDATE() AS DATE) NOT NULL,
    Observaciones VARCHAR(300) NULL
);

-- Tabla de configuraciones del sistema Adriano Almanza
CREATE TABLE ConfiguracionesSistema(
    ConfiguracionID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    NombreConfiguracion VARCHAR(50) NOT NULL,
    ValorConfiguracion VARCHAR(200) NOT NULL,
    FechaAplicacion DATETIME DEFAULT GETDATE() NOT NULL
);

-- Tabla de bitácora general Joseph Vargas
CREATE TABLE BitacoraGeneral(
    BitacoraID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    Evento VARCHAR(200) NOT NULL,
    UsuarioResponsable VARCHAR(100) NOT NULL,
    FechaEvento DATETIME DEFAULT GETDATE() NOT NULL,
    NivelCriticidad VARCHAR(20) DEFAULT 'Medio' NOT NULL
);

