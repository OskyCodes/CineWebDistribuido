package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.ClienteSesion;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class ClienteDAO {

    public ClienteSesion buscarPorCorreo(String email) {
        if (email == null || email.isBlank()) return null;
        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT id_cliente, nombre, email FROM Cliente WHERE email = ?";
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, email.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        ClienteSesion c = new ClienteSesion();
                        c.setIdCliente(rs.getInt("id_cliente"));
                        c.setNombre(rs.getString("nombre"));
                        c.setEmail(rs.getString("email"));
                        return c;
                    }
                }
            } catch (Exception e) {
                System.err.println("Nodo " + nodo.getNombreNodo() + " no disponible para búsqueda de cliente: " + e.getMessage());
            }
        }
        return null;
    }

    /**
     * Inserta el cliente en TODOS los nodos (tabla replicada) de forma atómica:
     * se abre una transacción por nodo, se inserta en todos y solo si todos responden bien
     * se hace commit en todos; si alguno falla se hace rollback en todos (commit en 2 fases
     * simplificado).
     *
     * Antes: el ID salía solo del primer nodo (si ese nodo había perdido un registro se repetía
     * el ID) y si un nodo fallaba el cliente quedaba en unos nodos y en otros no.
     */
    public int registrarClienteReplicado(String nombre, String email, String telefono) throws Exception {
        if (buscarPorCorreo(email) != null) {
            throw new Exception("Ya existe un cliente con el correo " + email + ".");
        }

        List<Connection> conexiones = new ArrayList<>();
        try {
            for (DbNode nodo : DbRouter.getNodos()) {
                try {
                    Connection con = DbUtil.getConnection(nodo);
                    con.setAutoCommit(false);
                    conexiones.add(con);
                } catch (SQLException e) {
                    throw new Exception("El nodo " + nodo.getNombreNodo()
                            + " no está disponible; no se puede replicar el cliente.", e);
                }
            }

            // ID global = máximo de todos los nodos + 1 (bloqueando para evitar duplicados).
            int nuevoId = 0;
            for (Connection con : conexiones) {
                try (Statement st = con.createStatement();
                     ResultSet rs = st.executeQuery("SELECT COALESCE(MAX(id_cliente),0) FROM Cliente FOR UPDATE")) {
                    if (rs.next()) nuevoId = Math.max(nuevoId, rs.getInt(1));
                }
            }
            nuevoId++;

            String sql = "INSERT INTO Cliente (id_cliente, nombre, email, telefono) VALUES (?, ?, ?, ?)";
            for (Connection con : conexiones) {
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, nuevoId);
                    ps.setString(2, nombre);
                    ps.setString(3, email.trim());
                    ps.setString(4, telefono);
                    ps.executeUpdate();
                }
            }

            for (Connection con : conexiones) {
                con.commit();
            }
            return nuevoId;

        } catch (Exception e) {
            for (Connection con : conexiones) {
                try { con.rollback(); } catch (SQLException ignored) { }
            }
            throw e;
        } finally {
            for (Connection con : conexiones) {
                try { con.close(); } catch (SQLException ignored) { }
            }
        }
    }

    /**
     * Garantiza que el cliente exista en el nodo indicado, usando la conexión/transacción
     * de la venta. Si no está, lo copia desde otro nodo (reparación perezosa de la réplica).
     */
    public boolean asegurarClienteEnNodo(Connection conDestino, DbNode nodoDestino, int idCliente) throws SQLException {
        try (PreparedStatement ps = conDestino.prepareStatement("SELECT 1 FROM Cliente WHERE id_cliente = ?")) {
            ps.setInt(1, idCliente);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return true;
            }
        }

        for (DbNode otro : DbRouter.getNodos()) {
            if (otro == nodoDestino) continue;
            String sql = "SELECT id_cliente, nombre, email, telefono FROM Cliente WHERE id_cliente = ?";
            try (Connection con = DbUtil.getConnection(otro);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idCliente);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        String ins = "INSERT INTO Cliente (id_cliente, nombre, email, telefono) VALUES (?, ?, ?, ?)";
                        try (PreparedStatement psIns = conDestino.prepareStatement(ins)) {
                            psIns.setInt(1, rs.getInt("id_cliente"));
                            psIns.setString(2, rs.getString("nombre"));
                            psIns.setString(3, rs.getString("email"));
                            psIns.setString(4, rs.getString("telefono"));
                            psIns.executeUpdate();
                        }
                        System.out.println("Cliente " + idCliente + " replicado de " + otro.getNombreNodo()
                                + " a " + nodoDestino.getNombreNodo());
                        return true;
                    }
                }
            } catch (SQLException e) {
                if (e instanceof java.sql.SQLIntegrityConstraintViolationException) throw e;
                System.err.println("Nodo " + otro.getNombreNodo() + " no disponible: " + e.getMessage());
            }
        }
        return false;
    }
}
