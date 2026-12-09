<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.ClienteSesion"%>
<%@page import="com.cine.model.CompraCliente"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Historial de compras</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<%
    ClienteSesion cliente = (ClienteSesion) session.getAttribute("clienteSesion");
    List<CompraCliente> compras = (List<CompraCliente>) request.getAttribute("compras");
%>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h3>Historial de compras</h3>
            <% if (cliente != null) { %>
                <p class="mb-0"><strong>Cliente:</strong> <%= cliente.getNombre() %> - <%= cliente.getEmail() %></p>
            <% } %>
        </div>
        <div>
            <a href="cliente-logout" class="btn btn-outline-danger">Salir</a>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead>
                    <tr>
                        <th>ID Venta</th>
                        <th>Película</th>
                        <th>Fecha Venta</th>
                        <th>Fecha Función</th>
                        <th>Total</th>
                        <th>Método</th>
                        <th>Nodo</th>
                    </tr>
                </thead>
                <tbody>
                <% if (compras != null) {
                    for (CompraCliente c : compras) { %>
                    <tr>
                        <td><%= c.getIdVenta() %></td>
                        <td><%= c.getPelicula() %></td>
                        <td><%= c.getFechaHoraVenta() %></td>
                        <td><%= c.getFechaHoraFuncion() %></td>
                        <td>$<%= c.getTotal() %></td>
                        <td><%= c.getMetodoPago() %></td>
                        <td><%= c.getNodo() %></td>
                    </tr>
                <% }} %>
                </tbody>
            </table>
        </div>
    </div>
</div>

</body>
</html>