package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.Pelicula;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * PeliculaReplica es una tabla REPLICADA (copia completa en cada nodo).
 *
 * CORRECCIONES:
 *  - listarPeliculas() juntaba las tres copias y cada película aparecía 3 veces.
 *    Ahora se lee una sola copia (la del primer nodo disponible) y se completan
 *    faltantes de los demás sin duplicar.
 *  - insertar/actualizar/eliminar se hacían nodo por nodo con autocommit: si un nodo fallaba
 *    (por ejemplo, al eliminar una película que tiene funciones en ese nodo) las réplicas
 *    quedaban distintas. Ahora es todo-o-nada (commit en 2 fases simplificado).
 */
public class PeliculaDAO {

    public List<Pelicula> listarPeliculas() {
        Map<Integer, Pelicula> porId = new LinkedHashMap<>();
        for (DbNode nodo : DbRouter.getNodos()) {
            String sql = "SELECT id_pelicula, titulo, duracion_min, clasificacion, idioma FROM PeliculaReplica ORDER BY titulo";
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    int id = rs.getInt("id_pelicula");
                    if (porId.containsKey(id)) continue;
                    Pelicula p = new Pelicula();
                    p.setIdPelicula(id);
                    p.setTitulo(rs.getString("titulo"));
                    p.setDuracionMin(rs.getInt("duracion_min"));
                    p.setClasificacion(rs.getString("clasificacion"));
                    p.setIdioma(rs.getString("idioma"));
                    porId.put(id, p);
                }
            } catch (Exception e) {
                System.err.println("Nodo " + nodo.getNombreNodo() + " no disponible para listar películas: " + e.getMessage());
            }
        }
        List<Pelicula> lista = new ArrayList<>(porId.values());
        lista.sort((a, b) -> a.getTitulo().compareToIgnoreCase(b.getTitulo()));
        return lista;
    }

    public String insertarPelicula(Pelicula p) {
        String sql = "INSERT INTO PeliculaReplica (id_pelicula, titulo, duracion_min, clasificacion, idioma) VALUES (?, ?, ?, ?, ?)";
        return ejecutarEnTodosLosNodos(sql, ps -> {
            ps.setInt(1, p.getIdPelicula());
            ps.setString(2, p.getTitulo());
            ps.setInt(3, p.getDuracionMin());
            ps.setString(4, p.getClasificacion());
            ps.setString(5, p.getIdioma());
        }, "insertada");
    }

    public String actualizarPelicula(Pelicula p) {
        String sql = "UPDATE PeliculaReplica SET titulo=?, duracion_min=?, clasificacion=?, idioma=? WHERE id_pelicula=?";
        return ejecutarEnTodosLosNodos(sql, ps -> {
            ps.setString(1, p.getTitulo());
            ps.setInt(2, p.getDuracionMin());
            ps.setString(3, p.getClasificacion());
            ps.setString(4, p.getIdioma());
            ps.setInt(5, p.getIdPelicula());
        }, "actualizada");
    }

    public String eliminarPelicula(int idPelicula) {
        String sql = "DELETE FROM PeliculaReplica WHERE id_pelicula=?";
        return ejecutarEnTodosLosNodos(sql, ps -> ps.setInt(1, idPelicula), "eliminada");
    }

    @FunctionalInterface
    private interface Parametros {
        void aplicar(PreparedStatement ps) throws SQLException;
    }

    /**
     * Fase 1: abre una transacción en cada nodo y ejecuta la sentencia (sin confirmar).
     * Fase 2: si todos los nodos respondieron bien, commit en todos; si no, rollback en todos.
     */
    private String ejecutarEnTodosLosNodos(String sql, Parametros parametros, String accion) {
        List<Connection> conexiones = new ArrayList<>();
        String nodoActual = "";
        try {
            for (DbNode nodo : DbRouter.getNodos()) {
                nodoActual = nodo.getNombreNodo();
                Connection con = DbUtil.getConnection(nodo);
                con.setAutoCommit(false);
                conexiones.add(con);
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    parametros.aplicar(ps);
                    ps.executeUpdate();
                }
            }
            for (Connection con : conexiones) {
                con.commit();
            }
            return "Película " + accion + " correctamente en todos los nodos.";

        } catch (SQLException e) {
            for (Connection con : conexiones) {
                try { con.rollback(); } catch (SQLException ignored) { }
            }
            System.err.println("Error en nodo " + nodoActual + ": " + e.getMessage());
            String causa = e.getMessage();
            if (e instanceof java.sql.SQLIntegrityConstraintViolationException) {
                causa = (e.getErrorCode() == 1062)
                        ? "ya existe una película con ese ID"
                        : "la película tiene funciones programadas";
            }
            return "No se realizó el cambio en ningún nodo (falló el nodo " + nodoActual + ": " + causa + ").";
        } finally {
            for (Connection con : conexiones) {
                try { con.close(); } catch (SQLException ignored) { }
            }
        }
    }
}
