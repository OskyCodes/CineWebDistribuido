package com.cine.config;

public class DbNode {
    private final String nombreNodo;
    private final String host;
    private final int port;
    private final String database;
    private final String user;
    private final String password;

    /**
     * Base del rango de llaves primarias que genera este nodo (ventas y detalles).
     * Cada nodo usa un rango disjunto, así los IDs son únicos en todo el sistema
     * distribuido y la reconstrucción con UNION de los fragmentos no tiene choques.
     *   Centro: 1,000,001 .. 1,999,999
     *   Norte : 2,000,001 .. 2,999,999
     *   Sur   : 3,000,001 .. 3,999,999
     */
    private final int idBase;

    public DbNode(String nombreNodo, String host, int port, String database,
                  String user, String password, int idBase) {
        this.nombreNodo = nombreNodo;
        this.host = host;
        this.port = port;
        this.database = database;
        this.user = user;
        this.password = password;
        this.idBase = idBase;
    }

    public String getNombreNodo() { return nombreNodo; }
    public String getHost() { return host; }
    public int getPort() { return port; }
    public String getDatabase() { return database; }
    public String getUser() { return user; }
    public String getPassword() { return password; }
    public int getIdBase() { return idBase; }
}
