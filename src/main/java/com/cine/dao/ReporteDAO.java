package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.VentaResumen;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class ReporteDAO {

    public List<VentaResumen> listarVentasGlobalesDelDia() {
        List<VentaResumen> lista = new ArrayList<>();
        LocalDate hoy = LocalDate.now(DbUtil.ZONA_NEGOCIO);

        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT id_venta_boleto, id_sucursal, id_empleado, id_cliente, fecha_hora, total, metodo_pago " +
                         "FROM VentaLocal " +
                         "WHERE fecha_hora >= ? AND fecha_hora < ? " +
                         "ORDER BY fecha_hora DESC";

            // CORRECCIÓN: antes se usaba CURDATE() de cada servidor. El nodo Sur (AWS RDS) está
            // en UTC, así que después de las 6 p.m. (hora de México) su "hoy" ya era mañana
            // y sus ventas no salían en el reporte. Ahora "hoy" lo define la aplicación.
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setObject(1, hoy.atStartOfDay());
                ps.setObject(2, hoy.plusDays(1).atStartOfDay());
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        VentaResumen v = new VentaResumen();
                        v.setIdVenta(rs.getInt("id_venta_boleto"));
                        v.setIdSucursal(rs.getInt("id_sucursal"));
                        v.setIdEmpleado(rs.getInt("id_empleado"));
                        int idCliente = rs.getInt("id_cliente");
                        v.setIdCliente(rs.wasNull() ? null : idCliente);
                        v.setFechaHora(rs.getTimestamp("fecha_hora"));
                        v.setTotal(rs.getBigDecimal("total"));
                        v.setMetodoPago(rs.getString("metodo_pago"));
                        v.setNodo(nodo.getNombreNodo());
                        lista.add(v);
                    }
                }

            } catch (Exception e) {
                // Nodo no disponible: logueamos y continuamos
                System.err.println("No se pudo consultar el nodo " + nodo.getNombreNodo() +
                                   ": " + e.getMessage());
                // opcional: podrías agregar un objeto "vacío" o marcador en lista para mostrar que falló
            }
        }

        lista.sort((a, b) -> b.getFechaHora().compareTo(a.getFechaHora()));
        return lista;
    }
}