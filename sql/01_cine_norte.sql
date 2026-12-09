DROP DATABASE IF EXISTS cine_norte;
CREATE DATABASE cine_norte CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cine_norte;
SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS SucursalLocal;
DROP VIEW IF EXISTS EmpleadoLocal;
DROP VIEW IF EXISTS SalaLocal;
DROP VIEW IF EXISTS FuncionLocal;
DROP VIEW IF EXISTS VentaLocal;
DROP VIEW IF EXISTS DetalleLocal;
DROP TABLE IF EXISTS DetalleN;
DROP TABLE IF EXISTS VentaN;
DROP TABLE IF EXISTS FuncionN;
DROP TABLE IF EXISTS SalaN;
DROP TABLE IF EXISTS EmpleadoN;
DROP TABLE IF EXISTS SucursalN;
DROP TABLE IF EXISTS PeliculaReplica;
DROP TABLE IF EXISTS Cliente;
DROP TABLE IF EXISTS RolEmpleado;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE RolEmpleado (id_rol INT PRIMARY KEY, nombre_rol VARCHAR(50) NOT NULL UNIQUE);
CREATE TABLE Cliente (id_cliente INT PRIMARY KEY, nombre VARCHAR(80) NOT NULL, email VARCHAR(80) UNIQUE, telefono VARCHAR(20));
CREATE TABLE PeliculaReplica (id_pelicula INT PRIMARY KEY, titulo VARCHAR(80) NOT NULL, duracion_min INT NOT NULL, clasificacion VARCHAR(10) NOT NULL, idioma VARCHAR(20) NOT NULL);
CREATE TABLE SucursalN (id_sucursal INT PRIMARY KEY, nombre VARCHAR(60) NOT NULL UNIQUE, ciudad VARCHAR(60) NOT NULL, direccion VARCHAR(120) NOT NULL, zona VARCHAR(10) NOT NULL);
CREATE TABLE EmpleadoN (
  id_empleado INT PRIMARY KEY, id_sucursal INT NOT NULL, id_rol INT NOT NULL,
  nombre VARCHAR(80) NOT NULL, usuario VARCHAR(40) NOT NULL UNIQUE,
  hash_password VARCHAR(255) NOT NULL, activo BOOLEAN NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalN(id_sucursal),
  FOREIGN KEY (id_rol) REFERENCES RolEmpleado(id_rol)
);
CREATE TABLE SalaN (
  id_sala INT PRIMARY KEY, id_sucursal INT NOT NULL, nombre VARCHAR(30) NOT NULL,
  capacidad INT NOT NULL, tipo VARCHAR(20) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalN(id_sucursal), UNIQUE (id_sucursal, nombre)
);
CREATE TABLE FuncionN (
  id_funcion INT PRIMARY KEY, id_sala INT NOT NULL, id_pelicula INT NOT NULL,
  fecha_hora DATETIME NOT NULL, precio_base DECIMAL(10,2) NOT NULL, estado VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sala) REFERENCES SalaN(id_sala),
  FOREIGN KEY (id_pelicula) REFERENCES PeliculaReplica(id_pelicula),
  UNIQUE (id_sala, fecha_hora)
);
-- id_empleado NO lleva FK local: el taquillero puede pertenecer a otro nodo
-- (p. ej. un empleado de Centro vendiendo en una sucursal del Norte). La aplicación
-- valida que el empleado exista y esté activo en el sistema distribuido.
CREATE TABLE VentaN (
  id_venta_boleto INT PRIMARY KEY, id_sucursal INT NOT NULL, id_empleado INT NOT NULL,
  id_cliente INT NULL, fecha_hora DATETIME NOT NULL, total DECIMAL(10,2) NOT NULL,
  metodo_pago VARCHAR(15) NOT NULL,
  FOREIGN KEY (id_sucursal) REFERENCES SucursalN(id_sucursal),
  FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);
CREATE TABLE DetalleN (
  id_detalle_boleto INT PRIMARY KEY, id_venta_boleto INT NOT NULL, id_funcion INT NOT NULL,
  fila VARCHAR(5) NOT NULL, asiento INT NOT NULL, precio DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_venta_boleto) REFERENCES VentaN(id_venta_boleto),
  FOREIGN KEY (id_funcion) REFERENCES FuncionN(id_funcion),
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

INSERT INTO SucursalN VALUES
(2,'CineDistrito Norte','Monterrey','Av. Lázaro Cárdenas 100, Valle Oriente','Norte'),
(8,'CineDistrito Frontera','Tijuana','Paseo de los Héroes 99, Zona Río','Norte'),
(10,'CineDistrito Desierto','Hermosillo','Blvd. Luis Encinas J. 305','Norte');

INSERT INTO EmpleadoN VALUES
(104,2,2,'Ricardo Salinas','rsalinas','x',1),
(105,2,3,'Selena Quintanilla','selenaq','x',1),
(106,2,5,'Guillermo del Toro','memotoro','x',1),
(110,2,4,'Thalía Sodi','thalia','x',1);

INSERT INTO SalaN VALUES
(201,2,'Sala A Macro',250,'Macro XE'),(202,2,'Sala B Trad',120,'Tradicional'),(203,2,'Sala C Junior',60,'Junior');
/*INSERT INTO FuncionN VALUES
(2001,201,503,'2026-04-16 19:00:00',110.00,'Abierta'),
(2002,202,506,'2026-04-16 17:00:00',85.00,'Cerrada'),
(2003,203,509,'2026-04-17 11:00:00',70.00,'Programada');*/
INSERT INTO FuncionN VALUES
(2001,201,503,'2026-04-16 19:00:00',110.00,'Abierta'),
(2002,202,506,'2026-04-16 17:00:00',85.00,'Cerrada'),
(2003,203,509,'2026-04-17 11:00:00',70.00,'Programada');
INSERT INTO VentaN VALUES
(5005,2,105,3,'2026-02-16 12:00:00',220.00,'Efectivo'),
(5006,2,105,5,'2026-02-16 12:20:00',110.00,'Tarjeta'),
(5007,2,105,10,'2026-02-16 12:45:00',170.00,'Efectivo');
INSERT INTO DetalleN VALUES
(9007,5005,2001,'H',15,110.00),(9008,5005,2001,'H',16,110.00);

CREATE OR REPLACE VIEW SucursalLocal AS SELECT * FROM SucursalN;
CREATE OR REPLACE VIEW EmpleadoLocal AS SELECT * FROM EmpleadoN;
CREATE OR REPLACE VIEW SalaLocal AS SELECT * FROM SalaN;
CREATE OR REPLACE VIEW FuncionLocal AS SELECT * FROM FuncionN;
CREATE OR REPLACE VIEW VentaLocal AS SELECT * FROM VentaN;
CREATE OR REPLACE VIEW DetalleLocal AS SELECT * FROM DetalleN;

UPDATE EmpleadoN SET hash_password = SHA2('rsalinas123', 256) WHERE usuario = 'rsalinas';
UPDATE EmpleadoN SET hash_password = SHA2('selenaq123', 256) WHERE usuario = 'selenaq';
UPDATE EmpleadoN SET hash_password = SHA2('memotoro123', 256) WHERE usuario = 'memotoro';
UPDATE EmpleadoN SET hash_password = SHA2('thalia123', 256) WHERE usuario = 'thalia';