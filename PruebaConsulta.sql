USE PruebaDB;

DELETE FROM Ciudades;

INSERT INTO Ciudades (nombreCiudad)
VALUES
('Managua'),
('Diriamba'),
('Jinotepe'),
('San Marcos'),
('Granda')

SELECT * FROM Ciudades;

SELECT * FROM Ciudades ORDER BY nombreCiudad ASC;
SELECT * FROM Ciudades ORDER BY nombreCiudad DESC;