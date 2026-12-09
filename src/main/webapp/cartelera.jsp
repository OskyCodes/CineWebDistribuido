<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.PeliculaFuncion"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Cartelera</title>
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
    <h2 class="mb-4">Cartelera por sucursal</h2>

    <form method="get" action="cartelera" class="card p-3 mb-4 shadow-sm">
        <div class="row g-2 align-items-end">
            <div class="col-md-8">
                <label class="form-label">Sucursal</label>
                <select name="idSucursal" class="form-select" required>
                    <option value="">Seleccione una sucursal</option>
                    <%
                        List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
                        Integer seleccionada = (Integer) request.getAttribute("idSucursalSeleccionada");
                        if (sucursales != null) {
                            for (Sucursal s : sucursales) {
                    %>
                    <option value="<%= s.getIdSucursal() %>"
                        <%= (seleccionada != null && seleccionada == s.getIdSucursal()) ? "selected" : "" %>>
                        <%= s.getNombre() %> - <%= s.getCiudad() %> (<%= s.getNodo() %>)
                    </option>
                    <%
                            }
                        }
                    %>
                </select>
            </div>
            <div class="col-md-4">
                <button class="btn btn-primary w-100">Consultar cartelera</button>
            </div>
        </div>
    </form>

    <%
        List<PeliculaFuncion> cartelera = (List<PeliculaFuncion>) request.getAttribute("cartelera");
        if (cartelera != null) {
    %>
    <div class="card shadow-sm">
        <div class="card-header">Funciones disponibles</div>
        <div class="card-body">
            <table class="table table-bordered table-hover">
                <thead>
                    <tr>
                        <th>ID Función</th>
                        <th>Película</th>
                        <th>Clasificación</th>
                        <th>Idioma</th>
                        <th>Fecha/Hora</th>
                        <th>Sala</th>
                        <th>Precio</th>
                        <th>Estado</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    for (PeliculaFuncion pf : cartelera) {
                %>
                    <tr>
                        <td><%= pf.getIdFuncion() %></td>
                        <td><%= pf.getTitulo() %></td>
                        <td><%= pf.getClasificacion() %></td>
                        <td><%= pf.getIdioma() %></td>
                        <td><%= pf.getFechaHora() %></td>
                        <td><%= pf.getSalaNombre() %></td>
                        <td>$<%= pf.getPrecioBase() %></td>
                        <td><%= pf.getEstado() %></td>
                    </tr>
                <%
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
    <%
        }
    %>
</div>
</body>
</html>
