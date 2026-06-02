-- Creacion de la base de datos
CREATE DATABASE SmartEnergy;
GO
USE SmartEnergy;
CREATE TABLE Usuario (
    id INT PRIMARY KEY IDENTITY,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL,
    rol NVARCHAR(50) NOT NULL,  -- Administrador, Soporte, Guest
    password NVARCHAR(200) NOT NULL, -- encriptable
    activo BIT DEFAULT 1
);
CREATE TABLE Edificio (
    id INT PRIMARY KEY IDENTITY,
    nombre NVARCHAR(100) NOT NULL
);
CREATE TABLE Aula (
    id INT PRIMARY KEY IDENTITY,
    nombre NVARCHAR(100) NOT NULL,
    edificioId INT NOT NULL,
    FOREIGN KEY (edificioId) REFERENCES Edificio(id)
);
CREATE TABLE Equipo (
    id INT PRIMARY KEY IDENTITY,
    modelo NVARCHAR(100),
    potenciaMinima FLOAT,
    potenciaNominal FLOAT,
    operativo BIT DEFAULT 1,
    aulaId INT NOT NULL,
    FOREIGN KEY (aulaId) REFERENCES Aula(id)
);
CREATE TABLE HorarioAcademico (
    id INT PRIMARY KEY IDENTITY,
    aulaId INT NOT NULL,
    asignatura NVARCHAR(100),
    diaSemana INT, -- 1=Lunes, 7=Domingo
    horaInicio TIME,
    horaFin TIME,
    FOREIGN KEY (aulaId) REFERENCES Aula(id)
);
CREATE TABLE Alerta (
    id INT PRIMARY KEY IDENTITY,
    aulaId INT NOT NULL,
    tipoAlerta NVARCHAR(50), -- Desperdicio / Falta de climatización
    atendida BIT DEFAULT 0,
    fecha DATE DEFAULT GETDATE(),
    hora TIME DEFAULT CONVERT(TIME, GETDATE()),
    FOREIGN KEY (aulaId) REFERENCES Aula(id)
);
CREATE TABLE ReporteIncidencia (
    id INT PRIMARY KEY IDENTITY,
    usuarioId INT NOT NULL,
    aulaId INT NOT NULL,
    descripcion NVARCHAR(500),
    foto VARBINARY(MAX), -- evidencia fotográfica
    fecha DATE DEFAULT GETDATE(),
    hora TIME DEFAULT CONVERT(TIME, GETDATE()),
    tipoIncidencia NVARCHAR(50),
    FOREIGN KEY (usuarioId) REFERENCES Usuario(id),
    FOREIGN KEY (aulaId) REFERENCES Aula(id)
);
CREATE TABLE RegistroConsumo (
    id INT PRIMARY KEY IDENTITY,
    equipoId INT NOT NULL,
    consumo FLOAT,
    fecha DATE DEFAULT GETDATE(),
    horaInicio TIME,
    horaFin TIME,
    FOREIGN KEY (equipoId) REFERENCES Equipo(id)
);




-- Creacion login y usuarios
-- Crear login a nivel de servidor
CREATE LOGIN soporteUAM WITH PASSWORD = 'Soporte2026', CHECK_POLICY = ON;

-- Login y usuario para Administrador
CREATE LOGIN adminUAM WITH PASSWORD = 'Admin#2026', CHECK_POLICY = ON;
USE SmartEnergy;
CREATE USER adminUser FOR LOGIN adminUAM;
-- Crear usuario dentro de la base de datos SmartEnergy
USE SmartEnergy;
CREATE USER soporteUser FOR LOGIN soporteUAM;

-- Otro ejemplo: usuario invitado
CREATE LOGIN guestUAM WITH PASSWORD = 'Guest2026', CHECK_POLICY = ON;
CREATE USER guestUser FOR LOGIN guestUAM;

-- Implementacion de roles predefinidos y personalizados
-- Rol predefinido: db_datareader (solo lectura)
ALTER ROLE db_datareader ADD MEMBER guestUser;

-- Rol personalizado para soporte técnico
CREATE ROLE RolSoporteTecnico;
ALTER ROLE RolSoporteTecnico ADD MEMBER soporteUser;

-- Asignacion de permisos
-- Permisos para soporte técnico
GRANT SELECT, INSERT, UPDATE ON ReporteIncidencia TO RolSoporteTecnico;
GRANT SELECT ON Alerta TO RolSoporteTecnico;

-- Permisos para administrador (control total)
ALTER ROLE db_owner ADD MEMBER adminUser;

-- Permisos para invitado (solo lectura en reportes)
GRANT SELECT ON ReporteIncidencia TO guestUser;

-- Auditoria basica de accesos
-- Crear auditoría de accesos
CREATE SERVER AUDIT AuditoriaAccesos
TO FILE (FILEPATH = 'C:\Respaldos');

-- Especificación de auditoría: logins exitosos y fallidos
CREATE SERVER AUDIT SPECIFICATION AuditoriaLogin
FOR SERVER AUDIT AuditoriaAccesos
ADD (SUCCESSFUL_LOGIN_GROUP),
ADD (FAILED_LOGIN_GROUP);

-- Activar auditoría
ALTER SERVER AUDIT AuditoriaAccesos WITH (STATE = ON);

--Aplicacion de politicas de seguridad
-- Contraseñas seguras y políticas de complejidad
ALTER LOGIN soporteUAM WITH CHECK_POLICY = ON, CHECK_EXPIRATION = ON;

-- Bloquear acceso si hay intentos fallidos repetidos (ejemplo con política de cuenta)
ALTER LOGIN guestUAM DISABLE;  -- se puede deshabilitar temporalmente

-- Crear copia de seguridad del certificado y su clave privada
BACKUP CERTIFICATE CertificadoSmartEnergy
TO FILE = 'C:\Respaldos\CertificadoSmartEnergy.cer'
WITH PRIVATE KEY (
    FILE = 'C:\Respaldos\CertificadoSmartEnergy.pvk',
    ENCRYPTION BY PASSWORD = 'ClavePrivada#2026'
);
GO

-- Encriptación de datos sensibles (ejemplo con TDE)
USE master;
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'ClaveSegura#2026';
CREATE CERTIFICATE CertificadoSmartEnergy WITH SUBJECT = 'Certificado BD SmartEnergy';
USE SmartEnergy;
CREATE DATABASE ENCRYPTION KEY
WITH ALGORITHM = AES_256
ENCRYPTION BY SERVER CERTIFICATE CertificadoSmartEnergy;
ALTER DATABASE SmartEnergy SET ENCRYPTION ON;

