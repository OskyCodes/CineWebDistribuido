package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.Sucursal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class SucursalDAO {

    public List<Sucursal> listarSucursales() {
        List<Sucursal> lista = new ArrayList<>();

        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT id_sucursal, nombre, ciudad, direccion, zona FROM SucursalLocal ORDER BY nombre";

            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    Sucursal s = new Sucursal();
                    s.setIdSucursal(rs.getInt("id_sucursal"));
                    s.setNombre(rs.getString("nombre"));
                    s.setCiudad(rs.getString("ciudad"));
                    s.setDireccion(rs.getString("direccion"));
                    s.setZona(rs.getString("zona"));
                    s.setNodo(nodo.getNombreNodo());
                    lista.add(s);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return lista;
    }
}
