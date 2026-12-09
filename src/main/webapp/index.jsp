<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cine Distribuido - Menú</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        :root { --primary-dark: #212529; }
        body { background-color: #f4f7f6; }
        .navbar { background-color: var(--primary-dark); box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .hero-banner {
            background: linear-gradient(45deg, #212529, #343a40);
            color: white;
            padding: 40px;
            border-radius: 12px;
            margin-bottom: 30px;
        }
        .btn-menu {
            border-radius: 12px;
            padding: 20px 10px;
            font-weight: 600;
            transition: all 0.3s;
            border: none;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.05);
        }
        .btn-menu:hover { transform: translateY(-5px); box-shadow: 0 8px 15px rgba(0,0,0,0.1); }
        .btn-menu i { font-size: 1.8rem; }
        .table-card { border-radius: 15px; border: none; overflow: hidden; }
    </style>
</head>
<body>

<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
%>

<nav class="navbar navbar-dark mb-4">
    <div class="container">
        <a class="navbar-brand fw-bold" href="#"><i class="bi bi-film me-2"></i>Sistema CineDistrito</a>
        <div class="d-flex align-items-center">
            <% if (empleadoSesion != null) { %>
                <span class="badge bg-outline-light border me-3">
                    <i class="bi bi-person-circle me-1"></i> <%= empleadoSesion.getNombre() %> (Nodo: <%= empleadoSesion.getNodo() %>)
                </span>
            <% } %>
            <a href="logout" class="btn btn-danger btn-sm rounded-pill px-3">Cerrar sesión</a>
        </div>
    </div>
</nav>

<div class="container">
    <div class="hero-banner shadow-sm">
        <h1 class="fw-bold">Gestión de Cine Distribuido</h1>
        <p class="lead mb-0 opacity-75">Control centralizado de nodos: Norte, Centro y Sur.</p>
    </div>

    <div class="row g-3 mb-5">
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-primary btn-menu w-100" href="cartelera">
                <i class="bi bi-calendar3"></i> Cartelera
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-success btn-menu w-100" href="venta">
                <i class="bi bi-cash-stack"></i> Venta
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-secondary btn-menu w-100" href="reportes">
                <i class="bi bi-file-earmark-bar-graph"></i> Reportes
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-warning btn-menu w-100 text-dark" href="peliculas">
                <i class="bi bi-camera-reels"></i> Películas
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-info btn-menu w-100 text-white" href="asientos" style="background-color: #0dcaf0;">
                <i class="bi bi-grid-3x3"></i> Asientos
            </a>
        </div>
        <div class="col-6 col-md-4 col-lg-2">
            <a class="btn btn-dark btn-menu w-100" href="empleados-zona">
                <i class="bi bi-people"></i> Empleados
            </a>
        </div>
    </div>

    <div class="card table-card shadow-sm mb-5">
        <div class="card-header bg-white py-3">
            <h5 class="mb-0 fw-bold"><i class="bi bi-geo-alt me-2 text-danger"></i>Sucursales Disponibles</h5>
        </div>
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover mb-0 align-middle">
                    <thead class="table-light">
                        <tr>
                            <th class="ps-4">ID</th>
                            <th>Nombre</th>
                            <th>Ciudad</th>
                            <th>Zona</th>
                            <th class="text-center">Nodo</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (sucursales != null) {
                        for (Sucursal s : sucursales) { %>
                        <tr>
                            <td class="ps-4 fw-bold text-muted"><%= s.getIdSucursal() %></td>
                            <td class="fw-bold"><%= s.getNombre() %></td>
                            <td><%= s.getCiudad() %></td>
                            <td><span class="badge bg-light text-dark border"><%= s.getZona() %></span></td>
                            <td class="text-center">
                                <span class="badge bg-success-subtle text-success border border-success-subtle">
                                    <i class="bi bi-hdd-network me-1"></i> <%= s.getNodo() %>
                                </span>
                            </td>
                        </tr>
                    <% } } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<footer class="text-center py-4 text-muted border-top">
    <small>CineDistrito &copy; 2026 - Administración de Bases de Datos Distribuidas</small>
</footer>

</body>
</html>


<%--

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Cine Distribuido</title>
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
            <a href="logout" class="btn btn-outline-danger btn-sm">Cerrar sesión</a>
        </div>
    </div>
</div>
<div class="container py-2">
    <div class="p-4 mb-4 bg-dark text-white rounded">
        <h1 class="mb-2">Sistema de Venta de Boletos para Cine</h1>
        <p class="mb-0">Base de datos distribuida con nodos Norte, Centro y Sur.</p>
    </div>

    <div class="row g-3 mb-4">
        <div class="col-md-3"><a class="btn btn-primary w-100" href="cartelera">Ver cartelera</a></div>
        <div class="col-md-3"><a class="btn btn-success w-100" href="venta">Registrar venta</a></div>
        <div class="col-md-3"><a class="btn btn-secondary w-100" href="reportes">Reporte global</a></div>
        <div class="col-md-3"><a class="btn btn-warning w-100" href="peliculas">Administrar películas</a></div>
    </div>

    <div class="card shadow-sm">
        <div class="card-header">Sucursales disponibles</div>
        <div class="card-body">
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nombre</th>
                        <th>Ciudad</th>
                        <th>Zona</th>
                        <th>Nodo</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
                    if (sucursales != null) {
                        for (Sucursal s : sucursales) {
                %>
                    <tr>
                        <td><%= s.getIdSucursal() %></td>
                        <td><%= s.getNombre() %></td>
                        <td><%= s.getCiudad() %></td>
                        <td><%= s.getZona() %></td>
                        <td><%= s.getNodo() %></td>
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
<div class="row g-3 mb-4">
    <div class="col-md-2"><a class="btn btn-primary w-100" href="cartelera">Cartelera</a></div>
    <div class="col-md-2"><a class="btn btn-success w-100" href="venta">Venta</a></div>
    <div class="col-md-2"><a class="btn btn-secondary w-100" href="reportes">Ventas del día</a></div>
    <div class="col-md-2"><a class="btn btn-warning w-100" href="peliculas">Películas</a></div>
    <div class="col-md-2"><a class="btn btn-info w-100" href="asientos">Asientos</a></div>
    <div class="col-md-2"><a class="btn btn-dark w-100" href="empleados-zona">Empleados</a></div>
</div>
</body>
</html>
--%>