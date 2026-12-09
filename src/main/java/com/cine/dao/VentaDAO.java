package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.VentaItem;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;

public class VentaDAO {

    /** Distribución de asientos que maneja la interfaz (filas A-E, asientos 1-12). */
    public static final Set<String> FILAS_VALIDAS = Set.of("A", "B", "C", "D", "E");
    public static final int ASIENTOS_POR_FILA = 12;

    /**
     * Registra una venta en el nodo dueño de la sucursal (fragmento horizontal).
     *
     * CORRECCIONES respecto a la versión anterior:
     *  1. El empleado que vende puede pertenecer a otro nodo. Antes la llave foránea
     *     VentaX.id_empleado -> EmpleadoX fallaba en Norte/Sur y el error se mostraba como
     *     "asiento ocupado". Ahora el empleado se valida globalmente (ValidacionDAO) y la
     *     FK local se eliminó en los scripts SQL (referencia entre nodos).
     *  2. Solo se informa "asiento ocupado" cuando realmente se viola el UNIQUE
     *     (id_funcion, fila, asiento). Cualquier otro error muestra su causa real.
     *  3. El cliente se replica en el nodo de la venta si le faltaba (reparación perezosa).
     *  4. El precio, la sucursal y el estado de la función se toman de la base de datos,
     *     no del formulario.
     *  5. Los IDs se generan dentro de un rango por nodo y con bloqueo (FOR UPDATE),
     *     así no hay choques entre nodos ni entre dos ventas simultáneas.
     *  6. La fecha/hora la pone la aplicación (zona de México) para que todos los nodos
     *     coincidan, aunque el servidor del nodo esté en UTC.
     */
    public String registrarVenta(int idSucursal, int idEmpleado, Integer idCliente,
            List<VentaItem> items, String metodoPago) {

        if (items == null || items.isEmpty()) {
            return "Error: la venta no tiene boletos.";
        }

        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) {
            return "Error: no se encontró (o no está disponible) el nodo de la sucursal " + idSucursal + ".";
        }

        Connection con = null;
        try {
            con = DbUtil.getConnection(nodo);
            con.setAutoCommit(false);

            // 1) Validar cada boleto contra la función real del nodo y fijar el precio.
            for (VentaItem item : items) {
                String fila = item.getFila() == null ? "" : item.getFila().trim().toUpperCase();
                item.setFila(fila);
                if (!FILAS_VALIDAS.contains(fila) || item.getAsiento() < 1 || item.getAsiento() > ASIENTOS_POR_FILA) {
                    con.rollback();
                    return "Error: el asiento " + fila + item.getAsiento() + " no existe en la sala.";
                }

                String sqlFuncion = "SELECT f.precio_base, f.estado FROM FuncionLocal f "
                        + "JOIN SalaLocal s ON f.id_sala = s.id_sala "
                        + "WHERE f.id_funcion = ? AND s.id_sucursal = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlFuncion)) {
                    ps.setInt(1, item.getIdFuncion());
                    ps.setInt(2, idSucursal);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            return "Error: la función " + item.getIdFuncion()
                                    + " no pertenece a la sucursal seleccionada.";
                        }
                        if ("Cerrada".equalsIgnoreCase(rs.getString("estado"))) {
                            con.rollback();
                            return "Error: la función " + item.getIdFuncion() + " está cerrada; ya no se venden boletos.";
                        }
                        item.setPrecio(rs.getBigDecimal("precio_base"));
                    }
                }
            }

            // 2) Verificar disponibilidad bloqueando los registros (evita la doble venta).
            String sqlCheck = "SELECT 1 FROM DetalleLocal WHERE id_funcion = ? AND fila = ? AND asiento = ? FOR UPDATE";
            for (VentaItem item : items) {
                try (PreparedStatement psCheck = con.prepareStatement(sqlCheck)) {
                    psCheck.setInt(1, item.getIdFuncion());
                    psCheck.setString(2, item.getFila());
                    psCheck.setInt(3, item.getAsiento());
                    try (ResultSet rs = psCheck.executeQuery()) {
                        if (rs.next()) {
                            con.rollback();
                            return "El asiento " + item.getFila() + item.getAsiento() + " ya está ocupado.";
                        }
                    }
                }
            }

            // 3) El cliente debe existir en este nodo (FK local). Si faltaba, se replica.
            if (idCliente != null && !new ClienteDAO().asegurarClienteEnNodo(con, nodo, idCliente)) {
                con.rollback();
                return "Error: el cliente " + idCliente + " no existe en ningún nodo disponible.";
            }

            BigDecimal total = BigDecimal.ZERO;
            for (VentaItem item : items) {
                total = total.add(item.getPrecio());
            }

            // 4) Insertar la venta (encabezado).
            int nuevoIdVenta = siguienteId(con, nodo, "VentaLocal", "id_venta_boleto");
            String sqlVenta = "INSERT INTO VentaLocal "
                    + "(id_venta_boleto, id_sucursal, id_empleado, id_cliente, fecha_hora, total, metodo_pago) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement psVenta = con.prepareStatement(sqlVenta)) {
                psVenta.setInt(1, nuevoIdVenta);
                psVenta.setInt(2, idSucursal);
                psVenta.setInt(3, idEmpleado);
                if (idCliente == null) {
                    psVenta.setNull(4, java.sql.Types.INTEGER);
                } else {
                    psVenta.setInt(4, idCliente);
                }
                psVenta.setObject(5, DbUtil.ahora());
                psVenta.setBigDecimal(6, total);
                psVenta.setString(7, metodoPago);
                psVenta.executeUpdate();
            }

            // 5) Insertar los detalles (boletos).
            int siguienteDetalle = siguienteId(con, nodo, "DetalleLocal", "id_detalle_boleto");
            String sqlDetalle = "INSERT INTO DetalleLocal "
                    + "(id_detalle_boleto, id_venta_boleto, id_funcion, fila, asiento, precio) "
                    + "VALUES (?, ?, ?, ?, ?, ?)";
            try (PreparedStatement psDetalle = con.prepareStatement(sqlDetalle)) {
                for (VentaItem item : items) {
                    psDetalle.setInt(1, siguienteDetalle++);
                    psDetalle.setInt(2, nuevoIdVenta);
                    psDetalle.setInt(3, item.getIdFuncion());
                    psDetalle.setString(4, item.getFila());
                    psDetalle.setInt(5, item.getAsiento());
                    psDetalle.setBigDecimal(6, item.getPrecio());
                    psDetalle.executeUpdate();
                }
            }

            con.commit();
            return "Venta registrada correctamente en nodo " + nodo.getNombreNodo()
                    + ". ID venta: " + nuevoIdVenta + ". Total: $" + total;

        } catch (SQLIntegrityConstraintViolationException e) {
            rollbackSilencioso(con);
            e.printStackTrace();
            String msg = e.getMessage() == null ? "" : e.getMessage();
            // Solo el UNIQUE (id_funcion, fila, asiento) significa que el asiento se ocupó.
            if (e.getErrorCode() == 1062 && msg.contains("id_funcion")) {
                return "El asiento acaba de ser ocupado por otra transacción. Elija otro.";
            }
            return "Error de integridad al registrar la venta en nodo " + nodo.getNombreNodo() + ": " + msg;

        } catch (java.sql.SQLTransactionRollbackException e) {
            // Deadlock / tiempo de espera: dos taquillas intentaron el mismo asiento a la vez.
            rollbackSilencioso(con);
            return "Otra venta para esa función se procesó al mismo tiempo. Verifique el asiento e intente de nuevo.";

        } catch (Exception e) {
            rollbackSilencioso(con);
            e.printStackTrace();
            return "Error al registrar la venta: " + e.getMessage();
        } finally {
            if (con != null) {
                try { con.close(); } catch (SQLException ignored) { }
            }
        }
    }

    /**
     * Siguiente ID dentro del rango del nodo. El FOR UPDATE bloquea el último registro
     * hasta el commit, así dos ventas simultáneas no obtienen el mismo número.
     */
    private int siguienteId(Connection con, DbNode nodo, String tabla, String columna) throws SQLException {
        int base = nodo.getIdBase();
        String sql = "SELECT MAX(" + columna + ") FROM " + tabla
                + " WHERE " + columna + " > ? AND " + columna + " <= ? FOR UPDATE";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, base);
            ps.setInt(2, base + 999_999);
            try (ResultSet rs = ps.executeQuery()) {
                int max = 0;
                if (rs.next()) {
                    max = rs.getInt(1);
                    if (rs.wasNull()) max = 0;
                }
                return Math.max(max, base) + 1;
            }
        }
    }

    private void rollbackSilencioso(Connection con) {
        if (con == null) return;
        try { con.rollback(); } catch (SQLException ignored) { }
    }

    public List<String> obtenerFilasDisponibles(int idSucursal, int idFuncion) {
        List<String> filasLibres = new ArrayList<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) {
            return filasLibres;
        }

        String sql = "SELECT f.letra FROM (SELECT 'A' AS letra UNION SELECT 'B' UNION SELECT 'C' "
                + "UNION SELECT 'D' UNION SELECT 'E') f "
                + "WHERE (SELECT COUNT(*) FROM DetalleLocal d WHERE d.id_funcion = ? AND d.fila = f.letra "
                + "       AND d.asiento BETWEEN 1 AND " + ASIENTOS_POR_FILA + ") < " + ASIENTOS_POR_FILA
                + " ORDER BY f.letra";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idFuncion);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    filasLibres.add(rs.getString("letra"));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return filasLibres;
    }

    public List<Integer> obtenerAsientosLibresEnFila(int idSucursal, int idFuncion, String fila) {
        List<Integer> asientosLibres = new ArrayList<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return asientosLibres;

        String sql = "SELECT n.num FROM ("
                + "SELECT 1 AS num UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 "
                + "UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 "
                + "UNION SELECT 9 UNION SELECT 10 UNION SELECT 11 UNION SELECT 12) n "
                + "WHERE n.num NOT IN ("
                + "  SELECT asiento FROM DetalleLocal WHERE id_funcion = ? AND fila = ?"
                + ") ORDER BY n.num";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idFuncion);
            ps.setString(2, fila);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    asientosLibres.add(rs.getInt("num"));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return asientosLibres;
    }
}
