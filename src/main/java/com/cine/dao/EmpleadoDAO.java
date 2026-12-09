package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.EmpleadoZona;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class EmpleadoDAO {

    public List<EmpleadoZona> listarPorZona(String zona) {
        List<EmpleadoZona> lista = new ArrayList<>();
        DbNode nodo = null;

        for (DbNode n : DbRouter.getNodos()) {
            if (n.getNombreNodo().equalsIgnoreCase(zona)) {
                nodo = n;
                break;
            }
        }

        if (nodo == null) return lista;

        String sql = "SELECT id_empleado, id_sucursal, id_rol, nombre, usuario FROM EmpleadoLocal ORDER BY nombre";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                EmpleadoZona e = new EmpleadoZona();
                e.setIdEmpleado(rs.getInt("id_empleado"));
                e.setIdSucursal(rs.getInt("id_sucursal"));
                e.setIdRol(rs.getInt("id_rol"));
                e.setNombre(rs.getString("nombre"));
                e.setUsuario(rs.getString("usuario"));
                e.setNodo(nodo.getNombreNodo());
                lista.add(e);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }
}