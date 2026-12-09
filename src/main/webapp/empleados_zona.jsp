<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.EmpleadoZona"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Personal por Zona - Cine Distribuido</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">

<%
    // Recuperamos la sesión del empleado
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
%>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <a href="home" class="btn btn-outline-secondary">
                <i class="bi bi-house-door"></i> Inicio
            </a>
        </div>
        <div class="d-flex align-items-center">
            <% if (empleadoSesion != null) { %>
                <span class="badge bg-primary rounded-pill me-3 shadow-sm p-2 px-3">
                    <i class="bi bi-person-circle"></i> Sesión: <%= empleadoSesion.getNombre() %> - <%= empleadoSesion.getUsuario() %> - Nodo <%= empleadoSesion.getNodo() %>
                </span>
            <% } %>
            <a href="logout" class="btn btn-outline-danger">
                <i class="bi bi-box-arrow-right"></i> Cerrar sesión
            </a>
        </div>
    </div>

    <div class="text-center mb-4">
        <h2 class="fw-bold"><i class="bi bi-people-fill text-dark"></i> Listado de empleados por zona</h2>
        <p class="text-muted">Consulta el personal activo en las regiones operativas</p>
    </div>

    <div class="card shadow-sm mb-4 border-0">
        <div class="card-body p-4">
            <form method="get" action="empleados-zona">
                <div class="row g-3 align-items-end justify-content-center">
                    <div class="col-md-7">
                        <label class="form-label fw-bold">Seleccionar Región Geográfica</label>
                        <div class="input-group">
                            <span class="input-group-text bg-white"><i class="bi bi-geo-alt"></i></span>
                            <select name="zona" class="form-select" required>
                                <option value="">Seleccione zona</option>
                                <option value="Norte">Norte</option>
                                <option value="Centro">Centro</option>
                                <option value="Sur">Sur</option>
                            </select>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <button class="btn btn-primary w-100 fw-bold shadow-sm">
                            <i class="bi bi-search"></i> Consultar
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <%
        List<EmpleadoZona> empleados = (List<EmpleadoZona>) request.getAttribute("empleados");
        if (empleados != null) {
    %>
    <div class="card shadow border-0 overflow-hidden">
        <div class="card-header bg-dark text-white py-3 fw-bold">
            <i class="bi bi-list-check me-2"></i> Personal Encontrado
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover mb-0 align-middle">
                    <thead class="table-light">
                        <tr>
                            <th class="ps-3">ID Empleado</th>
                            <th>Nombre</th>
                            <th>Usuario</th>
                            <th class="text-center">ID Rol</th>
                            <th class="text-center">ID Sucursal</th>
                            <th class="text-center">Nodo Origen</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (!empleados.isEmpty()) {
                        for (EmpleadoZona e : empleados) { %>
                        <tr>
                            <td class="ps-3 fw-bold text-muted">#<%= e.getIdEmpleado() %></td>
                            <td class="fw-bold"><%= e.getNombre() %></td>
                            <td><i class="bi bi-person me-1"></i><%= e.getUsuario() %></td>
                            <td class="text-center">
                                <span class="badge bg-secondary-subtle text-secondary border"><%= e.getIdRol() %></span>
                            </td>
                            <td class="text-center"><%= e.getIdSucursal() %></td>
                            <td class="text-center">
                                <span class="badge bg-info-subtle text-info border border-info-subtle">
                                    <i class="bi bi-hdd-network me-1"></i> <%= e.getNodo() %>
                                </span>
                            </td>
                        </tr>
                    <% } } else { %>
                        <tr>
                            <td colspan="6" class="text-center py-5 text-muted">
                                <i class="bi bi-person-exclamation fs-2 d-block mb-2"></i>
                                No se encontraron empleados registrados en esta zona.
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <% } %>
</div>

<footer class="text-center py-4 text-muted border-top mt-5">
    <small>CineDistrito &copy; 2026 - Gestión de Recursos Humanos Distribuida</small>
</footer>

</body>
</html>

<%--

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.EmpleadoZona"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Empleados por zona</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-4">
    <h3 class="mb-4">Listado de empleados por zona</h3>

    <form method="get" action="empleados-zona" class="card p-3 shadow-sm mb-3">
        <div class="row g-2">
            <div class="col-md-8">
                <select name="zona" class="form-select" required>
                    <option value="">Seleccione zona</option>
                    <option value="Norte">Norte</option>
                    <option value="Centro">Centro</option>
                    <option value="Sur">Sur</option>
                </select>
            </div>
            <div class="col-md-4">
                <button class="btn btn-primary w-100">Consultar</button>
            </div>
        </div>
    </form>

    <%
        List<EmpleadoZona> empleados = (List<EmpleadoZona>) request.getAttribute("empleados");
        if (empleados != null) {
    %>
    <div class="card shadow-sm">
        <div class="card-body">
            <table class="table table-bordered">
                <thead>
                    <tr>
                        <th>ID Empleado</th>
                        <th>Nombre</th>
                        <th>Usuario</th>
                        <th>ID Rol</th>
                        <th>ID Sucursal</th>
                        <th>Nodo</th>
                    </tr>
                </thead>
                <tbody>
                <% for (EmpleadoZona e : empleados) { %>
                    <tr>
                        <td><%= e.getIdEmpleado() %></td>
                        <td><%= e.getNombre() %></td>
                        <td><%= e.getUsuario() %></td>
                        <td><%= e.getIdRol() %></td>
                        <td><%= e.getIdSucursal() %></td>
                        <td><%= e.getNodo() %></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <% } %>
</div>
</body>
</html>


--%>