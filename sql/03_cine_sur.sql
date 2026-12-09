DROP DATABASE IF EXISTS cine_sur;
CREATE DATABASE cine_sur CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cine_sur;
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS SucursalLocal;
DROP VIEW IF EXISTS EmpleadoLocal;
DROP VIEW IF EXISTS SalaLocal;
DROP VIEW IF EXISTS FuncionLocal;
DROP VIEW IF EXISTS VentaLocal;
DROP VIEW IF EXISTS DetalleLocal;
DROP TABLE IF EXISTS DetalleS;
DROP TABLE IF EXISTS VentaS;
DROP TABLE IF EXISTS FuncionS;
DROP TABLE IF EXISTS SalaS;
DROP TABLE IF EXISTS EmpleadoS;
DROP TABLE IF EXISTS SucursalS;
DROP TABLE IF EXISTS PeliculaReplica;
DROP TABLE IF EXISTS Cliente;
DROP TABLE IF EXISTS RolEmpleado;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE RolEmpleado (id_rol INT PRIMARY KEY, nombre_rol VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE Cliente (id_cliente INT PRIMARY KEY, nombre VARCHAR(80) NOT NULL, email VARCHAR(80) UNIQUE, telefono VARCHAR(20));
CREATE TABLE PeliculaReplica (id_pelicula INT PRIMARY KEY, titulo VARCHAR(80) NOT NULL, duracion_min INT NOT NULL, clasificacion VARCHAR(10) NOT NULL, idioma VARCHAR(20) NOT NULL);
CREATE TABLE SucursalS (id_sucursal INT PRIMARY KEY, nombre VARCHAR(60) NOT NULL UNIQUE, ciudad VARCHAR(60) NOT NULL, direccion VARCHAR(120) NOT NULL, zona VARCHAR(10) NOT NULL);
CREATE TABLE EmpleadoS (
  id_empleado INT PRIMARY KEY, id_sucursal INT NOT NULL, id_rol INT NOT NULL,
  nombre VARCHAR(80) NOT NULL, usuario VARCHAR(40) NOT NULL UNIQUE,
  hash_password VARCHAR(255) NOT NULL, activo BOOLEAN NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalS(id_sucursal), FOREIGN KEY (id_rol) REFERENCES RolEmpleado(id_rol)
);
CREATE TABLE SalaS (
  id_sala INT PRIMARY KEY, id_sucursal INT NOT NULL, nombre VARCHAR(30) NOT NULL,
  capacidad INT NOT NULL, tipo VARCHAR(20) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalS(id_sucursal), UNIQUE (id_sucursal, nombre)
);
CREATE TABLE FuncionS (
  id_funcion INT PRIMARY KEY, id_sala INT NOT NULL, id_pelicula INT NOT NULL,
  fecha_hora DATETIME NOT NULL, precio_base DECIMAL(10,2) NOT NULL, estado VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sala) REFERENCES SalaS(id_sala), FOREIGN KEY (id_pelicula) REFERENCES PeliculaReplica(id_pelicula),
  UNIQUE (id_sala, fecha_hora)
);
-- id_empleado NO lleva FK local: el taquillero puede pertenecer a otro nodo
-- (p. ej. un empleado de Centro vendiendo en una sucursal del Norte). La aplicación
-- valida que el empleado exista y esté activo en el sistema distribuido.
CREATE TABLE VentaS (
  id_venta_boleto INT PRIMARY KEY, id_sucursal INT NOT NULL, id_empleado INT NOT NULL,
  id_cliente INT NULL, fecha_hora DATETIME NOT NULL, total DECIMAL(10,2) NOT NULL,
  metodo_pago VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalS(id_sucursal), FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);
CREATE TABLE DetalleS (
  id_detalle_boleto INT PRIMARY KEY, id_venta_boleto INT NOT NULL, id_funcion INT NOT NULL,
  fila VARCHAR(5) NOT NULL, asiento INT NOT NULL, precio DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_venta_boleto) REFERENCES VentaS(id_venta_boleto), FOREIGN KEY (id_funcion) REFERENCES FuncionS(id_funcion),
  UNIQUE (id_funcion, fila, asiento)
);

INSERT INTO RolEmpleado VALUES
(1,'Gerente General'),(2,'Gerente Sucursal'),(3,'Taquillero'),(4,'Dulcería'),(5,'Proyeccionista'),
(6,'Limpieza'),(7,'Seguridad'),(8,'Soporte TI'),(9,'Recursos Humanos'),(10,'Supervisor Piso');
INSERT INTO Cliente VALUES
(1,'Roberto Gómez','chavo@vecindad.com','5512345678'),(2,'Florinda Meza','florinda@cafe.com','5587654321'),
(3,'Ramón Valdés','ron@damon.com','8112345678'),(4,'Carlos Villagrán','kiko@tesoro.com','3312345678'),
(5,'Rubén Aguirre','profe@jirafales.com','5599887766'),(6,'María Antonieta','chilindrina@nieves.com','8199887766'),
(7,'Angelines Fdez','bruja@71.com','3399887766'),(8,'Édgar Vivar','senor@barriga.com','5566554433'),
(9,'Horacio Gómez','godinez@escuela.com','8166554433'),(10,'Raúl Padilla','jaimito@cartero.com','3366554433');
INSERT INTO PeliculaReplica VALUES
(501,'Dune',166,'B','Inglés/Sub'),(502,'Kung Fu Panda',94,'A','Español'),(503,'Godzilla y Kong',115,'B','Español'),
(504,'Civil War',109,'C','Inglés/Sub'),(505,'Challengers',131,'B15','Inglés/Sub'),(506,'Intensamente 2',100,'AA','Español'),
(507,'Deadpool',120,'C','Inglés/Sub'),(508,'Mad Max',148,'C','Inglés/Sub'),(509,'Garfield',101,'A','Español'),
(510,'El Planeta de los Simios',145,'B','Inglés/Sub');
INSERT INTO SucursalS VALUES
(3,'CineDistrito Sur','Oaxaca','Av. Vallarta 2440, Arcos Vallarta','Sur'),
(7,'CineDistrito Playas','Cancún','Blvd. Kukulcan Km 12, Zona Hotelera','Sur'),
(9,'CineDistrito Puerto','Veracruz','Blvd. Adolfo Ruiz Cortines 300','Sur');
INSERT INTO EmpleadoS VALUES
(107,3,2,'Alejandro Fdz','alexf','x',1),(108,3,3,'Vicente Fdz','chente','x',1);
INSERT INTO SalaS VALUES
(301,3,'Sala Gold 1',40,'Platino'),(302,3,'Sala Gold 2',40,'Platino'),(303,3,'Sala Trad 1',200,'Tradicional');
/*INSERT INTO FuncionS VALUES
(3001,301,507,'2026-04-16 22:00:00',200.00,'Abierta'),(3002,303,510,'2026-04-16 18:30:00',95.00,'Abierta');*/
INSERT INTO FuncionS VALUES
(3001,301,507,'2026-04-16 22:00:00',200.00,'Abierta'),(3002,303,510,'2026-04-16 18:30:00',95.00,'Abierta');
INSERT INTO VentaS VALUES
(5008,3,108,6,'2026-02-16 13:10:00',400.00,'App'),(5009,3,108,7,'2026-02-16 13:30:00',200.00,'Tarjeta');
INSERT INTO DetalleS VALUES
(9009,5008,3001,'D',4,200.00),(9010,5008,3001,'D',5,200.00);

CREATE OR REPLACE VIEW SucursalLocal AS SELECT * FROM SucursalS;
CREATE OR REPLACE VIEW EmpleadoLocal AS SELECT * FROM EmpleadoS;
CREATE OR REPLACE VIEW SalaLocal AS SELECT * FROM SalaS;
CREATE OR REPLACE VIEW FuncionLocal AS SELECT * FROM FuncionS;
CREATE OR REPLACE VIEW VentaLocal AS SELECT * FROM VentaS;
CREATE OR REPLACE VIEW DetalleLocal AS SELECT * FROM DetalleS;

UPDATE EmpleadoS SET hash_password = SHA2('alexf123', 256) WHERE usuario = 'alexf';
UPDATE EmpleadoS SET hash_password = SHA2('chente123', 256) WHERE usuario = 'chente';