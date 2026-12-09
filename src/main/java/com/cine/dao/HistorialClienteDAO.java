package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.CompraCliente;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class HistorialClienteDAO {

    public List<CompraCliente> obtenerHistorial(int idCliente) {
        List<CompraCliente> lista = new ArrayList<>();

        for (DbNode nodo : DbRouter.getNodos()) {
            String sql =
                "SELECT v.id_venta_boleto, v.id_sucursal, d.id_funcion, p.titulo, " +
                "v.fecha_hora AS fecha_venta, f.fecha_hora AS fecha_funcion, " +
                "v.total, v.metodo_pago " +
                "FROM VentaLocal v " +
                "JOIN DetalleLocal d ON v.id_venta_boleto = d.id_venta_boleto " +
                "JOIN FuncionLocal f ON d.id_funcion = f.id_funcion " +
                "JOIN PeliculaReplica p ON f.id_pelicula = p.id_pelicula " +
                "WHERE v.id_cliente = ? " +
                "ORDER BY v.fecha_hora DESC";

            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, idCliente);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        CompraCliente c = new CompraCliente();
                        c.setIdVenta(rs.getInt("id_venta_boleto"));
                        c.setIdSucursal(rs.getInt("id_sucursal"));
                        c.setIdFuncion(rs.getInt("id_funcion"));
                        c.setPelicula(rs.getString("titulo"));
                        c.setFechaHoraVenta(rs.getTimestamp("fecha_venta"));
                        c.setFechaHoraFuncion(rs.getTimestamp("fecha_funcion"));
                        c.setTotal(rs.getBigDecimal("total"));
                        c.setMetodoPago(rs.getString("metodo_pago"));
                        c.setNodo(nodo.getNombreNodo());
                        lista.add(c);
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return lista;
    }
}