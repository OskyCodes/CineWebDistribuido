package com.cine.model;

public class Sucursal {
    private int idSucursal;
    private String nombre;
    private String ciudad;
    private String direccion;
    private String zona;
    private String nodo;

    public Sucursal() {}

    public Sucursal(int idSucursal, String nombre, String ciudad, String direccion, String zona, String nodo) {
        this.idSucursal = idSucursal;
        this.nombre = nombre;
        this.ciudad = ciudad;
        this.direccion = direccion;
        this.zona = zona;
        this.nodo = nodo;
    }

    public int getIdSucursal() { return idSucursal; }
    public void setIdSucursal(int idSucursal) { this.idSucursal = idSucursal; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getCiudad() { return ciudad; }
    public void setCiudad(String ciudad) { this.ciudad = ciudad; }
    public String getDireccion() { return direccion; }
    public void setDireccion(String direccion) { this.direccion = direccion; }
    public String getZona() { return zona; }
    public void setZona(String zona) { this.zona = zona; }
    public String getNodo() { return nodo; }
    public void setNodo(String nodo) { this.nodo = nodo; }
}
