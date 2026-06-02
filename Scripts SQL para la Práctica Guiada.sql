USE master
GO;

CREATE DATABASE tienda_db;
GO

USE tienda_db;
GO

CREATE TABLE  clientes(
id_clientes INT PRIMARY KEY,
nombres VARCHAR(100) NOT NULL,
apellidos VARCHAR(100) NOT NULL,
correo VARCHAR(150) NOT NULL UNIQUE CONSTRAINT CHK_clientes_correo CHECK(correo not like '% %' AND (correo LIKE '%@gmail.com' OR correo LIKE '%@uamv.edu.ni' OR correo LIKE '%@uam.edu.ni')),
telefono VARCHAR(20),
CONSTRAINT chk_telefono CHECK (telefono LIKE '[0-9]%')
);

CREATE TABLE  pedidos(
id_pedido INT PRIMARY KEY,
fecha_pedido DATE NOT NULL,
monto_total DECIMAL (10,2) NOT NULL CHECK (monto_total >= 0),
id_clientes INT NOT NULL,
CONSTRAINT fk_pedidos_clientes
	FOREIGN KEY(id_clientes)
	REFERENCES clientes(id_clientes)
	ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE auditoria_pedidos(
id_auditoria INT IDENTITY(1,1) PRIMARY KEY,
    id_pedido INT NOT NULL,
    accion VARCHAR(50) NOT NULL CHECK (accion IN ('INSERT','UPDATE','DELETE')), 
    fecha_cambio DATETIME NOT NULL DEFAULT GETDATE(), 
    usuario VARCHAR(100) NOT NULL,
    CONSTRAINT fk_auditoria_pedidos
        FOREIGN KEY(id_pedido)
        REFERENCES pedidos(id_pedido)
        ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO clientes VALUES 
(1, 'Juan','Perez','juan@gmail.com','9199191'),
(2,'Maria','Gomez','Maria@gmail,com','190100')

INSERT INTO pedidos VALUES
(101,'2026-04-20',250.00,1),
(102,'2026-04-20',180.50,2)

SELECT c.nombres,c.apellidos, p.id_pedido,p.fecha_pedido, p.monto_total
FROM clientes c
INNER JOIN pedidos p
	ON c.id_clientes = p.id_clientes;

CREATE INDEX idx_pedidos_cliente
ON pedidos(id_clientes);

CREATE TRIGGER trg_actualizar_pedido
ON pedidos
AFTER UPDATE
AS
BEGIN
	INSERT INTO auditoria_pedidos(
	id_pedido,
	accion,
	fecha_cambio,
	usuario
	)
	SELECT
		id_pedido,
		'UPDATE',
		GETDATE(),
		SYSTEM_USER
	FROM inserted;
END;

UPDATE pedidos
SET monto_total = 300.00
WHERE id_pedido =101;

SELECT * FROM auditoria_pedidos;

--Actualizacion de pedido
INSERT INTO auditoria_pedidos VALUES 
(101, 'UPDATE', '2026-04-20 10:30:00', 'admin');

SELECT * FROM pedidos
WHERE id_clientes = 1;