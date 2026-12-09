package com.cine.dao;

import com.cine.config.DbNode;
import com.cine.config.DbRouter;
import com.cine.config.DbUtil;
import com.cine.model.PeliculaFuncion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class CarteleraDAO {

    public List<PeliculaFuncion> obtenerCarteleraPorSucursal(int idSucursal) {
        List<PeliculaFuncion> lista = new ArrayList<>();
        DbNode nodo = DbRouter.encontrarNodoPorSucursalId(idSucursal);

        if (nodo == null) {
            return lista;
        }

        String sql =
            "SELECT f.id_funcion, f.id_sala, f.id_pelicula, p.titulo, p.clasificacion, p.idioma, " +
            "f.fecha_hora, f.precio_base, f.estado, s.nombre AS sala_nombre " +
            "FROM FuncionLocal f " +
            "JOIN SalaLocal s ON f.id_sala = s.id_sala " +
            "JOIN PeliculaReplica p ON f.id_pelicula = p.id_pelicula " +
            "WHERE s.id_sucursal = ? " +
            "ORDER BY f.fecha_hora";

        try (Connection con = DbUtil.getConnection(nodo);
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idSucursal);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PeliculaFuncion pf = new PeliculaFuncion();
                    pf.setIdFuncion(rs.getInt("id_funcion"));
                    pf.setIdSala(rs.getInt("id_sala"));
                    pf.setIdPelicula(rs.getInt("id_pelicula"));
                    pf.setTitulo(rs.getString("titulo"));
                    pf.setClasificacion(rs.getString("clasificacion"));
                    pf.setIdioma(rs.getString("idioma"));
                    pf.setFechaHora(rs.getTimestamp("fecha_hora"));
                    pf.setPrecioBase(rs.getBigDecimal("precio_base"));
                    pf.setEstado(rs.getString("estado"));
                    pf.setSalaNombre(rs.getString("sala_nombre"));
                    lista.add(pf);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return lista;
    }
}
