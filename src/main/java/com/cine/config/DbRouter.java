package com.cine.config;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.concurrent.ConcurrentHashMap;

public class DbRouter {

    private static final List<DbNode> NODOS = new ArrayList<>();

    /** Caché sucursal -> nodo (la fragmentación horizontal no cambia en tiempo de ejecución). */
    private static final Map<Integer, DbNode> CACHE_SUCURSAL = new ConcurrentHashMap<>();

    static {
        Properties cfg = new Properties();
        try (InputStream in = DbRouter.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in == null) {
                throw new IllegalStateException("No se encontró db.properties. Copia "
                        + "src/main/resources/db.properties.example como db.properties y llena tus datos.");
            }
            cfg.load(new InputStreamReader(in, StandardCharsets.UTF_8));
        } catch (IOException e) {
            throw new IllegalStateException("No se pudo leer db.properties", e);
        }

        // Rangos de IDs por nodo (ver DbNode): Centro 1M, Norte 2M, Sur 3M.
        agregarNodo(cfg, "centro", "Centro", 1_000_000);
        agregarNodo(cfg, "norte",  "Norte",  2_000_000);
        agregarNodo(cfg, "sur",    "Sur",    3_000_000);
    }

    private static void agregarNodo(Properties cfg, String clave, String nombre, int idBase) {
        String host = requerido(cfg, clave + ".host");
        int port = Integer.parseInt(cfg.getProperty(clave + ".port", "3306").trim());
        String db = requerido(cfg, clave + ".database");
        String user = requerido(cfg, clave + ".user");
        String pass = cfg.getProperty(clave + ".password", "");
        NODOS.add(new DbNode(nombre, host, port, db, user, pass, idBase));
    }

    private static String requerido(Properties cfg, String llave) {
        String v = cfg.getProperty(llave);
        if (v == null || v.isBlank()) {
            throw new IllegalStateException("Falta '" + llave + "' en db.properties");
        }
        return v.trim();
    }

    public static List<DbNode> getNodos() {
        return Collections.unmodifiableList(NODOS);
    }

    public static DbNode encontrarNodoPorNombre(String nombreNodo) {
        if (nombreNodo == null) return null;
        for (DbNode n : NODOS) {
            if (n.getNombreNodo().equalsIgnoreCase(nombreNodo.trim())) return n;
        }
        return null;
    }

    public static DbNode encontrarNodoPorSucursalId(int idSucursal) {
        DbNode enCache = CACHE_SUCURSAL.get(idSucursal);
        if (enCache != null) return enCache;

        for (DbNode nodo : NODOS) {
            String sql = "SELECT id_sucursal FROM SucursalLocal WHERE id_sucursal = ?";
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, idSucursal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        CACHE_SUCURSAL.put(idSucursal, nodo);
                        return nodo;
                    }
                }
            } catch (Exception e) {
                System.err.println("Nodo no disponible: " + nodo.getNombreNodo() + " -> " + e.getMessage());
            }
        }
        return null;
    }

    public static DbNode encontrarNodoPorNombreSucursal(String nombreSucursal) {
        for (DbNode nodo : NODOS) {
            String sql = "SELECT id_sucursal FROM SucursalLocal WHERE nombre = ?";
            try (Connection con = DbUtil.getConnection(nodo);
                 PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, nombreSucursal);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) return nodo;
                }
            } catch (Exception e) {
                System.err.println("Nodo no disponible: " + nodo.getNombreNodo() + " -> " + e.getMessage());
            }
        }
        return null;
    }
}
