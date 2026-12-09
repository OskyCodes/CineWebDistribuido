DROP DATABASE IF EXISTS cine_centro;
CREATE DATABASE cine_centro CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cine_centro;
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS SucursalLocal;
DROP VIEW IF EXISTS EmpleadoLocal;
DROP VIEW IF EXISTS SalaLocal;
DROP VIEW IF EXISTS FuncionLocal;
DROP VIEW IF EXISTS VentaLocal;
DROP VIEW IF EXISTS DetalleLocal;
DROP TABLE IF EXISTS DetalleC;
DROP TABLE IF EXISTS VentaC;
DROP TABLE IF EXISTS FuncionC;
DROP TABLE IF EXISTS SalaC;
DROP TABLE IF EXISTS EmpleadoC;
DROP TABLE IF EXISTS SucursalC;
DROP TABLE IF EXISTS PeliculaReplica;
DROP TABLE IF EXISTS Cliente;
DROP TABLE IF EXISTS RolEmpleado;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE RolEmpleado (id_rol INT PRIMARY KEY, nombre_rol VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE Cliente (id_cliente INT PRIMARY KEY, nombre VARCHAR(80) NOT NULL, email VARCHAR(80) UNIQUE, telefono VARCHAR(20));
CREATE TABLE PeliculaReplica (id_pelicula INT PRIMARY KEY, titulo VARCHAR(80) NOT NULL, duracion_min INT NOT NULL, clasificacion VARCHAR(10) NOT NULL, idioma VARCHAR(20) NOT NULL);
CREATE TABLE SucursalC (id_sucursal INT PRIMARY KEY, nombre VARCHAR(60) NOT NULL UNIQUE, ciudad VARCHAR(60) NOT NULL, direccion VARCHAR(120) NOT NULL, zona VARCHAR(10) NOT NULL);
CREATE TABLE EmpleadoC (
  id_empleado INT PRIMARY KEY, id_sucursal INT NOT NULL, id_rol INT NOT NULL,
  nombre VARCHAR(80) NOT NULL, usuario VARCHAR(40) NOT NULL UNIQUE,
  hash_password VARCHAR(255) NOT NULL, activo BOOLEAN NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalC(id_sucursal), FOREIGN KEY (id_rol) REFERENCES RolEmpleado(id_rol)
);
CREATE TABLE SalaC (
  id_sala INT PRIMARY KEY, id_sucursal INT NOT NULL, nombre VARCHAR(30) NOT NULL,
  capacidad INT NOT NULL, tipo VARCHAR(20) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalC(id_sucursal), UNIQUE (id_sucursal, nombre)
);
CREATE TABLE FuncionC (
  id_funcion INT PRIMARY KEY, id_sala INT NOT NULL, id_pelicula INT NOT NULL,
  fecha_hora DATETIME NOT NULL, precio_base DECIMAL(10,2) NOT NULL, estado VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sala) REFERENCES SalaC(id_sala), FOREIGN KEY (id_pelicula) REFERENCES PeliculaReplica(id_pelicula),
  UNIQUE (id_sala, fecha_hora)
);
-- id_empleado NO lleva FK local: el taquillero puede pertenecer a otro nodo
-- (p. ej. un empleado de Centro vendiendo en una sucursal del Norte). La aplicación
-- valida que el empleado exista y esté activo en el sistema distribuido.
CREATE TABLE VentaC (
  id_venta_boleto INT PRIMARY KEY, id_sucursal INT NOT NULL, id_empleado INT NOT NULL,
  id_cliente INT NULL, fecha_hora DATETIME NOT NULL, total DECIMAL(10,2) NOT NULL,
  metodo_pago VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalC(id_sucursal), FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);
CREATE TABLE DetalleC (
  id_detalle_boleto INT PRIMARY KEY, id_venta_boleto INT NOT NULL, id_funcion INT NOT NULL,
  fila VARCHAR(5) NOT NULL, asiento INT NOT NULL, precio DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_venta_boleto) REFERENCES VentaC(id_venta_boleto), FOREIGN KEY (id_funcion) REFERENCES FuncionC(id_funcion),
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
INSERT INTO SucursalC VALUES
(1,'CineDistrito Centro','CDMX','Av. Reforma 222, Col. Juárez','Centro'),
(4,'CineDistrito Poniente','CDMX','Av. Santa Fe 450, Lomas de Santa Fe','Centro'),
(5,'CineDistrito Oriente','Puebla','Blvd. del Niño Poblano 2510','Centro'),
(6,'CineDistrito Bajío','León','Blvd. Aeropuerto 101, Cerrito de Jerez','Centro');
INSERT INTO EmpleadoC VALUES
(101,1,2,'Carlos Slim','cslim','x',1),(102,1,3,'Ana Polvoros','apolvo','x',1),(103,1,3,'Juan Gabriel','jgabriel','x',1),(109,1,8,'Bill Gates','bgates','x',1);
INSERT INTO SalaC VALUES
(101,1,'Sala 1 IMAX',300,'IMAX'),(102,1,'Sala 2 Trad',150,'Tradicional'),(103,1,'Sala 3 VIP',50,'VIP'),(104,1,'Sala 4 DX',80,'4DX');
/*INSERT INTO FuncionC VALUES
(1001,101,501,'2026-04-16 18:00:00',180.00,'Abierta'),(1002,101,504,'2026-04-16 21:30:00',180.00,'Abierta'),
(1003,102,502,'2026-04-16 16:00:00',90.00,'Cerrada'),(1004,103,505,'2026-04-16 20:00:00',250.00,'Abierta'),
(3003,102,508,'2026-04-17 19:00:00',90.00,'Programada');*/
INSERT INTO FuncionC VALUES
(1001,101,501,'2026-04-16 18:00:00',180.00,'Abierta'),(1002,101,504,'2026-04-16 21:30:00',180.00,'Abierta'),
(1003,102,502,'2026-04-16 16:00:00',90.00,'Cerrada'),(1004,103,505,'2026-04-16 20:00:00',250.00,'Abierta'),
(3003,102,508,'2026-04-17 19:00:00',90.00,'Programada');
INSERT INTO VentaC VALUES
(5001,1,102,1,'2026-02-16 10:05:00',360.00,'Tarjeta'),(5002,1,103,2,'2026-02-16 10:15:00',180.00,'Efectivo'),
(5003,1,102,9,'2026-02-16 11:00:00',90.00,'Tarjeta'),(5004,1,103,4,'2026-02-16 11:30:00',500.00,'App'),
(5010,1,102,8,'2026-02-16 14:00:00',180.00,'Puntos');
INSERT INTO DetalleC VALUES
(9001,5001,1001,'F',10,180.00),(9002,5001,1001,'F',11,180.00),(9003,5002,1002,'G',5,180.00),
(9004,5003,1003,'C',8,90.00),(9005,5004,1004,'A',1,250.00),(9006,5004,1004,'A',2,250.00);

CREATE OR REPLACE VIEW SucursalLocal AS SELECT * FROM SucursalC;
CREATE OR REPLACE VIEW EmpleadoLocal AS SELECT * FROM EmpleadoC;
CREATE OR REPLACE VIEW SalaLocal AS SELECT * FROM SalaC;
CREATE OR REPLACE VIEW FuncionLocal AS SELECT * FROM FuncionC;
CREATE OR REPLACE VIEW VentaLocal AS SELECT * FROM VentaC;
CREATE OR REPLACE VIEW DetalleLocal AS SELECT * FROM DetalleC;

UPDATE EmpleadoC SET hash_password = SHA2('cslim123', 256) WHERE usuario = 'cslim';
UPDATE EmpleadoC SET hash_password = SHA2('apolvo123', 256) WHERE usuario = 'apolvo';
UPDATE EmpleadoC SET hash_password = SHA2('jgabriel123', 256) WHERE usuario = 'jgabriel';
UPDATE EmpleadoC SET hash_password = SHA2('bgates123', 256) WHERE usuario = 'bgates';