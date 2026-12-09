<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.VentaResumen"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reporte global</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
%>
<div class="container py-3">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
            <% if (empleadoSesion != null) { %>
                <span class="badge bg-primary">
                    Sesión: <%= empleadoSesion.getNombre() %> - <%= empleadoSesion.getUsuario() %> - Nodo <%= empleadoSesion.getNodo() %>
                </span>
            <% } %>
        </div>
        <div>
            <a href="home" class="btn btn-outline-secondary btn-sm">Inicio</a>
            <a href="logout" class="btn btn-outline-danger btn-sm">Cerrar sesión</a>
        </div>
    </div>
</div>
<div class="container py-2">
    <h2 class="mb-4">Reporte global de ventas</h2>

    <div class="card shadow-sm">
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead>
                    <tr>
                        <th>ID Venta</th>
                        <th>Sucursal</th>
                        <th>Empleado</th>
                        <th>Cliente</th>
                        <th>Fecha/Hora</th>
                        <th>Total</th>
                        <th>Método</th>
                        <th>Nodo</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    List<VentaResumen> ventas = (List<VentaResumen>) request.getAttribute("ventas");
                    if (ventas != null) {
                        for (VentaResumen v : ventas) {
                %>
                    <tr>
                        <td><%= v.getIdVenta() %></td>
                        <td><%= v.getIdSucursal() %></td>
                        <td><%= v.getIdEmpleado() %></td>
                        <td><%= v.getIdCliente() == null ? "-" : v.getIdCliente() %></td>
                        <td><%= v.getFechaHora() %></td>
                        <td>$<%= v.getTotal() %></td>
                        <td><%= v.getMetodoPago() %></td>
                        <td><%= v.getNodo() %></td>
                    </tr>
                <%
                        }
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</div>
</body>
</html>
