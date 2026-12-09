package com.cine.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

public class CompraCliente {
    private int idVenta;
    private int idSucursal;
    private int idFuncion;
    private String pelicula;
    private Timestamp fechaHoraVenta;
    private Timestamp fechaHoraFuncion;
    private BigDecimal total;
    private String metodoPago;
    private String nodo;

    public int getIdVenta() { return idVenta; }
    public void setIdVenta(int idVenta) { this.idVenta = idVenta; }

    public int getIdSucursal() { return idSucursal; }
    public void setIdSucursal(int idSucursal) { this.idSucursal = idSucursal; }

    public int getIdFuncion() { return idFuncion; }
    public void setIdFuncion(int idFuncion) { this.idFuncion = idFuncion; }

    public String getPelicula() { return pelicula; }
    public void setPelicula(String pelicula) { this.pelicula = pelicula; }

    public Timestamp getFechaHoraVenta() { return fechaHoraVenta; }
    public void setFechaHoraVenta(Timestamp fechaHoraVenta) { this.fechaHoraVenta = fechaHoraVenta; }

    public Timestamp getFechaHoraFuncion() { return fechaHoraFuncion; }
    public void setFechaHoraFuncion(Timestamp fechaHoraFuncion) { this.fechaHoraFuncion = fechaHoraFuncion; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getMetodoPago() { return metodoPago; }
    public void setMetodoPago(String metodoPago) { this.metodoPago = metodoPago; }

    public String getNodo() { return nodo; }
    public void setNodo(String nodo) { this.nodo = nodo; }
}