package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class ValidacionDAO {

    public boolean existeEmpleadoEnSucursal(int idSucursal, int idEmpleado) {
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return false;

        String sql = "SELECT 1 FROM EmpleadoLocal WHERE id_empleado = ? AND id_sucursal = ? AND activo = 1";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idEmpleado);
            ps.setInt(2, idSucursal);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    /**
     * El empleado puede estar en cualquier nodo (fragmentación por sucursal), por eso
     * la venta lo valida contra todos los nodos en lugar de usar una FK local.
     */
    public boolean existeEmpleadoGlobal(int idEmpleado) {
        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT 1 FROM EmpleadoLocal WHERE id_empleado = ? AND activo = 1";
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idEmpleado);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return true;
                }
            } catch (Exception e) {
                System.err.println("Nodo " + nodo.getNombreNodo() + " no disponible: " + e.getMessage());
            }
        }
        return false;
    }

    public boolean existeClienteGlobal(Integer idCliente) {
        if (idCliente == null) return true;

        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT 1 FROM Cliente WHERE id_cliente = ?";

            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, idCliente);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return true;
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return false;
    }
}
