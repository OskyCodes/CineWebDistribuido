<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Pelicula"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Administración de películas</title>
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
    <h2 class="mb-4">Administración de películas</h2>

    <% String mensaje = (String) request.getAttribute("mensaje"); %>
    <% if (mensaje != null) { %>
        <div class="alert alert-info"><%= mensaje %></div>
    <% } %>

    <div class="card p-3 mb-4 shadow-sm">
        <h5>Alta de película</h5>
        <form method="post" action="peliculas">
            <input type="hidden" name="accion" value="insertar">
            <div class="row g-2">
                <div class="col-md-2">
                    <input class="form-control" type="number" name="idPelicula" placeholder="ID" required>
                </div>
                <div class="col-md-3">
                    <input class="form-control" type="text" name="titulo" placeholder="Título" required>
                </div>
                <div class="col-md-2">
                    <input class="form-control" type="number" name="duracionMin" placeholder="Duración" required>
                </div>
                <div class="col-md-2">
                    <input class="form-control" type="text" name="clasificacion" placeholder="Clasificación" required>
                </div>
                <div class="col-md-2">
                    <input class="form-control" type="text" name="idioma" placeholder="Idioma" required>
                </div>
                <div class="col-md-1">
                    <button class="btn btn-success w-100">Alta</button>
                </div>
            </div>
        </form>
    </div>

    <div class="card shadow-sm">
        <div class="card-body">
            <h5 class="mb-3">Películas registradas</h5>
            <table class="table table-bordered table-hover align-middle">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Título</th>
                        <th>Duración</th>
                        <th>Clasificación</th>
                        <th>Idioma</th>
                        <th>Actualizar</th>
                        <th>Eliminar</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    List<Pelicula> peliculas = (List<Pelicula>) request.getAttribute("peliculas");
                    if (peliculas != null) {
                        for (Pelicula p : peliculas) {
                %>
                    <tr>
                        <form method="post" action="peliculas">
                            <input type="hidden" name="accion" value="actualizar">
                            <td>
                                <input type="number" name="idPelicula" class="form-control" value="<%= p.getIdPelicula() %>" readonly>
                            </td>
                            <td>
                                <input type="text" name="titulo" class="form-control" value="<%= p.getTitulo() %>" required>
                            </td>
                            <td>
                                <input type="number" name="duracionMin" class="form-control" value="<%= p.getDuracionMin() %>" required>
                            </td>
                            <td>
                                <input type="text" name="clasificacion" class="form-control" value="<%= p.getClasificacion() %>" required>
                            </td>
                            <td>
                                <input type="text" name="idioma" class="form-control" value="<%= p.getIdioma() %>" required>
                            </td>
                            <td>
                                <button class="btn btn-warning btn-sm w-100">Actualizar</button>
                            </td>
                        </form>
                        <td>
                            <form method="post" action="peliculas" style="display:inline;">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="idPelicula" value="<%= p.getIdPelicula() %>">
                                <button class="btn btn-danger btn-sm w-100"
                                        onclick="return confirm('¿Eliminar película?');">
                                    Eliminar
                                </button>
                            </form>
                        </td>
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
