package com.cine.model;

import java.math.BigDecimal;

public class VentaItem {
    private int idFuncion;
    private String fila;
    private int asiento;
    private BigDecimal precio;

    public int getIdFuncion() { return idFuncion; }
    public void setIdFuncion(int idFuncion) { this.idFuncion = idFuncion; }
    public String getFila() { return fila; }
    public void setFila(String fila) { this.fila = fila; }
    public int getAsiento() { return asiento; }
    public void setAsiento(int asiento) { this.asiento = asiento; }
    public BigDecimal getPrecio() { return precio; }
    public void setPrecio(BigDecimal precio) { this.precio = precio; }
}
