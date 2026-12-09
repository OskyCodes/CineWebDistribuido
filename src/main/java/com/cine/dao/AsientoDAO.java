package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class AsientoDAO {

    /**
     * Lista los IDs de funciones filtrando estrictamente por la sucursal.
     * Esto corrige la inconsistencia de ver funciones de Monterrey en Hermosillo.
     */
    public List<Integer> listarIdFuncionesPorSucursal(int idSucursal) {
        List<Integer> funciones = new ArrayList<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return funciones;

        // SE AGREGA JOIN CON SALALOCAL PARA FILTRAR POR ID_SUCURSAL
        String sql = "SELECT f.id_funcion " +
                     "FROM FuncionLocal f " +
                     "JOIN SalaLocal s ON f.id_sala = s.id_sala " +
                     "WHERE s.id_sucursal = ?";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, idSucursal);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    funciones.add(rs.getInt("id_funcion"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return funciones;
    }

    /**
     * Obtiene los detalles de la película, sala y horario para el panel informativo.
     */
    public Map<String, String> obtenerDetallesFuncion(int idSucursal, int idFuncion) {
        Map<String, String> detalles = new HashMap<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return detalles;

        String sql = "SELECT p.titulo, f.fecha_hora, s.nombre as sala " +
                     "FROM FuncionLocal f " +
                     "JOIN PeliculaReplica p ON f.id_pelicula = p.id_pelicula " +
                     "JOIN SalaLocal s ON f.id_sala = s.id_sala " +
                     "WHERE f.id_funcion = ? AND s.id_sucursal = ?";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, idFuncion);
            ps.setInt(2, idSucursal);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    detalles.put("titulo", rs.getString("titulo"));
                    detalles.put("horario", rs.getString("fecha_hora"));
                    detalles.put("sala", rs.getString("sala"));
                }
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return detalles;
    }

    /**
     * Obtiene el conjunto de asientos ocupados para dibujar el mapa (Rojo/Verde).
     */
    public Set<String> obtenerAsientosOcupados(int idSucursal, int idFuncion) {
        Set<String> ocupados = new HashSet<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return ocupados;

        String sql = "SELECT CONCAT(fila, '-', asiento) as posicion FROM DetalleLocal WHERE id_funcion = ?";

        try (Connection con = DbUtil.getConnection(nodo); 
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idFuncion);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ocupados.add(rs.getString("posicion"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ocupados;
    }

    /**
     * Verifica si una función específica existe en el nodo.
     */
    public boolean existeFuncionEnSucursal(int idSucursal, int idFuncion) {
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);
        if (nodo == null) return false;

        String sql = "SELECT 1 FROM FuncionLocal f JOIN SalaLocal s ON f.id_sala = s.id_sala "
                   + "WHERE f.id_funcion = ? AND s.id_sucursal = ?";
        try (Connection con = DbUtil.getConnection(nodo); 
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, idFuncion);
            ps.setInt(2, idSucursal);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            return false;
        }
    }

    public String verificarDisponibilidad(int idSucursal, int idFuncion, String fila, int asiento) {
        // Mantenido para compatibilidad con versiones anteriores
        Set<String> ocupados = obtenerAsientosOcupados(idSucursal, idFuncion);
        if (ocupados.contains(fila + "-" + asiento)) {
            return "Ocupado";
        }
        return "Disponible";
    }
}

