package com.cine.model;

public class EmpleadoZona {
    private int idEmpleado;
    private int idSucursal;
    private int idRol;
    private String nombre;
    private String usuario;
    private String nodo;

    public int getIdEmpleado() { return idEmpleado; }
    public void setIdEmpleado(int idEmpleado) { this.idEmpleado = idEmpleado; }

    public int getIdSucursal() { return idSucursal; }
    public void setIdSucursal(int idSucursal) { this.idSucursal = idSucursal; }

    public int getIdRol() { return idRol; }
    public void setIdRol(int idRol) { this.idRol = idRol; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getUsuario() { return usuario; }
    public void setUsuario(String usuario) { this.usuario = usuario; }

    public String getNodo() { return nodo; }
    public void setNodo(String nodo) { this.nodo = nodo; }
}