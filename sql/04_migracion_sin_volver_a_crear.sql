-- =====================================================================
-- MIGRACIÓN para bases que YA existen (no borra datos).
-- Úsala solo si no quieres volver a ejecutar 01/02/03 (que hacen DROP DATABASE).
--
-- Quita la llave foránea VentaX.id_empleado -> EmpleadoX.id_empleado.
-- Esa FK impedía vender en una sucursal de otro nodo: el empleado con sesión
-- (p. ej. 101 de Centro) no existe en EmpleadoN / EmpleadoS, el INSERT fallaba
-- y la aplicación lo reportaba como "asiento ocupado".
--
-- Ejecuta cada bloque en el servidor que corresponde:
--   cine_centro -> MySQL local (puerto 3307)
--   cine_norte  -> MySQL local (puerto 3306)
--   cine_sur    -> AWS RDS
-- Si una base no está en ese servidor, la llamada simplemente no hace nada.
-- Ejecútalo con una base seleccionada (por ejemplo: USE cine_norte;) porque el
-- procedimiento temporal se crea en la base activa y se borra al final.
-- =====================================================================

DROP PROCEDURE IF EXISTS tmp_quitar_fk_empleado;
DELIMITER $$
CREATE PROCEDURE tmp_quitar_fk_empleado(IN p_db VARCHAR(64), IN p_tabla VARCHAR(64))
BEGIN
    DECLARE v_fk VARCHAR(64) DEFAULT NULL;

    SELECT CONSTRAINT_NAME INTO v_fk
      FROM information_schema.KEY_COLUMN_USAGE
     WHERE TABLE_SCHEMA = p_db
       AND LOWER(TABLE_NAME) = LOWER(p_tabla)
       AND COLUMN_NAME = 'id_empleado'
       AND REFERENCED_TABLE_NAME IS NOT NULL
     LIMIT 1;

    IF v_fk IS NOT NULL THEN
        SELECT TABLE_NAME INTO p_tabla FROM information_schema.TABLES
         WHERE TABLE_SCHEMA = p_db AND LOWER(TABLE_NAME) = LOWER(p_tabla) LIMIT 1;
        SET @sql_fk = CONCAT('ALTER TABLE `', p_db, '`.`', p_tabla, '` DROP FOREIGN KEY `', v_fk, '`');
        PREPARE st FROM @sql_fk;
        EXECUTE st;
        DEALLOCATE PREPARE st;
        SELECT CONCAT('FK ', v_fk, ' eliminada de ', p_db, '.', p_tabla) AS resultado;
    ELSE
        SELECT CONCAT('Sin FK de empleado en ', p_db, '.', p_tabla, ' (nada que hacer)') AS resultado;
    END IF;
END$$
DELIMITER ;

CALL tmp_quitar_fk_empleado('cine_centro', 'VentaC');
CALL tmp_quitar_fk_empleado('cine_norte',  'VentaN');
CALL tmp_quitar_fk_empleado('cine_sur',    'VentaS');

DROP PROCEDURE IF EXISTS tmp_quitar_fk_empleado;
