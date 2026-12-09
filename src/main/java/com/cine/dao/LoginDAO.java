package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.EmpleadoSesion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class LoginDAO {

    public EmpleadoSesion autenticar(String usuario, String hashPassword) {
        for (DbNode nodo : DbRouter.getNodos()) {
            String sql =
                "SELECT id_empleado, id_sucursal, id_rol, nombre, usuario " +
                "FROM EmpleadoLocal " +
                "WHERE usuario = ? AND hash_password = ? AND activo = 1";

            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, usuario);
                ps.setString(2, hashPassword);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        EmpleadoSesion emp = new EmpleadoSesion();
                        emp.setIdEmpleado(rs.getInt("id_empleado"));
                        emp.setIdSucursal(rs.getInt("id_sucursal"));
                        emp.setIdRol(rs.getInt("id_rol"));
                        emp.setNombre(rs.getString("nombre"));
                        emp.setUsuario(rs.getString("usuario"));
                        emp.setNodo(nodo.getNombreNodo());
                        return emp;
                    }
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return null;
    }
}
