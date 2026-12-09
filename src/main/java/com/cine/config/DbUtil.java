package com.cine.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.ZoneId;

public class DbUtil {

    /**
     * Zona horaria del negocio. Los nodos pueden estar en servidores con distinta zona
     * (el nodo Sur está en AWS RDS, que trabaja en UTC), así que la fecha/hora de las ventas
     * la pone la aplicación y no NOW() de cada servidor.
     */
    public static final ZoneId ZONA_NEGOCIO = ZoneId.of("America/Mexico_City");

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("No se encontró el driver MySQL", e);
        }
    }

    public static Connection getConnection(DbNode nodo) throws SQLException {
        // connectionTimeZone=LOCAL: los DATETIME se leen/escriben tal cual, sin desplazarlos
        //   (con serverTimezone=UTC se mostraban horas recorridas 6 h).
        // connectTimeout: si un nodo está caído no se congela toda la aplicación.
        String url = "jdbc:mysql://" + nodo.getHost() + ":" + nodo.getPort() + "/" + nodo.getDatabase()
                + "?useSSL=false&allowPublicKeyRetrieval=true"
                + "&connectionTimeZone=LOCAL&forceConnectionTimeZoneToSession=false"
                + "&characterEncoding=UTF-8"
                + "&connectTimeout=4000";

        return DriverManager.getConnection(url, nodo.getUser(), nodo.getPassword());
    }

    public static LocalDateTime ahora() {
        return LocalDateTime.now(ZONA_NEGOCIO).withNano(0);
    }
}
