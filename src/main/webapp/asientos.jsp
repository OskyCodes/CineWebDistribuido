<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*, com.cine.model.*"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Taquilla - Mapa de Asientos</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        .info-card { background: #e9ecef; border-left: 5px solid #0d6efd; }
        .escenario { background: #343a40; color: white; padding: 10px; text-align: center; border-radius: 4px; margin-bottom: 30px; font-weight: bold; letter-spacing: 5px; box-shadow: inset 0 0 10px rgba(0,0,0,0.5); }
        .asiento { width: 35px; height: 35px; border-radius: 4px; display: inline-block; font-size: 10px; line-height: 35px; text-align: center; margin: 3px; border: 1px solid #dee2e6; transition: 0.2s; }
        .disponible { background-color: #198754; color: white; cursor: pointer; }
        .disponible:hover { transform: scale(1.1); background-color: #157347; }
        .ocupado { background-color: #dc3545; color: white; opacity: 0.5; cursor: not-allowed; }
        .letra-fila { width: 30px; font-weight: bold; color: #6c757d; }
    </style>
</head>
<body class="bg-light">

<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
    List<Integer> listaFunciones = (List<Integer>) request.getAttribute("listaFunciones");
    Map<String, String> info = (Map<String, String>) request.getAttribute("infoFuncion");
    Set<String> ocupados = (Set<String>) request.getAttribute("asientosOcupados");
    
    String sucursalSel = (String) request.getAttribute("idSucursalSeleccionada");
    String funcionSel = (String) request.getAttribute("idFuncionSeleccionada");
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
        <h2 class="fw-bold text-primary">Verificación de disponibilidad de asientos</h2>
    </div>

    <div class="card shadow-sm mb-4 border-0">
        <div class="card-body p-4">
            <form method="get" action="asientos">
                <div class="row g-3 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label fw-bold">1. Sucursal</label>
                        <select id="selectSucursal" name="idSucursal" class="form-select" required onchange="cargarFunciones(this.value)">
                            <option value="">Seleccione una sucursal</option>
                            <% if (sucursales != null) {
                                for (Sucursal s : sucursales) { 
                                    String sel = (sucursalSel != null && sucursalSel.equals(String.valueOf(s.getIdSucursal()))) ? "selected" : "";
                            %>
                                <option value="<%= s.getIdSucursal() %>" <%= sel %>><%= s.getNombre() %> - <%= s.getCiudad() %> (<%= s.getNodo() %>)</option>
                            <% }} %>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-bold">2. Función</label>
                        <select id="selectFuncion" name="idFuncion" class="form-select" required>
                            <option value="">-- Seleccione Función --</option>
                            <% if (listaFunciones != null) {
                                for (Integer fId : listaFunciones) {
                                    String sel = (funcionSel != null && funcionSel.equals(String.valueOf(fId))) ? "selected" : "";
                            %>
                                <option value="<%= fId %>" <%= sel %>>Función #<%= fId %></option>
                            <% }} %>
                        </select>
                    </div>
                    <div class="col-md-3">
                        <button type="submit" class="btn btn-primary w-100 fw-bold">Consultar disponibilidad</button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <% if (info != null && !info.isEmpty()) { %>
        <div class="card info-card mb-4 shadow-sm border-0">
            <div class="card-body">
                <div class="row text-center">
                    <div class="col-md-4 border-end">
                        <small class="text-muted d-block text-uppercase fw-bold">Película</small>
                        <span class="fs-5 fw-bold text-primary"><%= info.get("titulo") %></span>
                    </div>
                    <div class="col-md-4 border-end">
                        <small class="text-muted d-block text-uppercase fw-bold">Horario</small>
                        <span class="fs-5"><%= info.get("horario") %></span>
                    </div>
                    <div class="col-md-4">
                        <small class="text-muted d-block text-uppercase fw-bold">Sala</small>
                        <span class="fs-5"><%= info.get("sala") %></span>
                    </div>
                </div>
            </div>
        </div>
    <% } %>

    <div id="contenedorMapa">
    <% if (ocupados != null) { %>
        <div class="card border-0 shadow-lg p-5 bg-white text-center">
            <div class="escenario shadow">PANTALLA</div>
            <% String[] filas = {"A", "B", "C", "D", "E"};
               for (String f : filas) { %>
                <div class="d-flex justify-content-center align-items-center mb-1">
                    <div class="letra-fila"><%= f %></div>
                    <% for (int i = 1; i <= 12; i++) { 
                        String idAsiento = f + "-" + i;
                        boolean isSold = ocupados.contains(idAsiento);
                    %>
                        <div class="asiento <%= isSold ? "ocupado" : "disponible" %>" 
                             onclick="<%= isSold ? "" : "alert('Has seleccionado el asiento: "+f+i+"')" %>"><%= i %></div>
                    <% } %>
                </div>
            <% } %>
            
            <div class="mt-4 d-flex justify-content-center gap-4 border-top pt-3">
                <div><span class="asiento disponible m-0" style="width:20px; height:20px; vertical-align:middle"></span> <small class="text-muted">Disponible</small></div>
                <div><span class="asiento ocupado m-0" style="width:20px; height:20px; vertical-align:middle"></span> <small class="text-muted">Vendido / Ocupado</small></div>
            </div>
        </div>
    <% } %>
    </div>
</div>

<script>
function cargarFunciones(idSucursal) {
    const selectFun = document.getElementById('selectFuncion');
    if (!idSucursal) {
        selectFun.innerHTML = '<option value="">-- Seleccione Función --</option>';
        return;
    }
    fetch('asientos?ajax=true&idSucursal=' + idSucursal)
        .then(response => response.text())
        .then(data => {
            selectFun.innerHTML = '<option value="">-- Seleccione Función --</option>';
            if (data.trim() !== "") {
                data.split(',').forEach(id => {
                    const opt = document.createElement('option');
                    opt.value = id.trim();
                    opt.textContent = 'Función #' + id.trim();
                    selectFun.appendChild(opt);
                });
            }
        });
}
</script>

<footer class="text-center py-4 text-muted border-top mt-5">
    <small>CineDistrito &copy; 2026 - Gestión de Taquilla Distribuida</small>
</footer>

</body>
</html>
<%--
ORIGINAL
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Disponibilidad de asientos</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
    String resultado = (String) request.getAttribute("resultadoAsiento");
%>

<div class="container py-4">
    <h3 class="mb-4">Verificación de disponibilidad de asientos</h3>

    <form method="get" action="asientos" class="card p-3 shadow-sm">
        <div class="mb-2">
            <label class="form-label">Sucursal</label>
            <select name="idSucursal" class="form-select" required>
                <option value="">Seleccione</option>
                <% if (sucursales != null) {
                    for (Sucursal s : sucursales) { %>
                    <option value="<%= s.getIdSucursal() %>">
                        <%= s.getNombre() %> - <%= s.getCiudad() %>
                    </option>
                <% }} %>
            </select>
        </div>

        <div class="mb-2">
            <label class="form-label">ID Función</label>
            <input type="number" name="idFuncion" class="form-control" required>
        </div>

        <div class="mb-2">
            <label class="form-label">Fila</label>
            <input type="text" name="fila" class="form-control" required>
        </div>

        <div class="mb-3">
            <label class="form-label">Asiento</label>
            <input type="number" name="asiento" class="form-control" required>
        </div>

        <button class="btn btn-primary">Consultar</button>
    </form>

    <% if (resultado != null) { %>
        <div class="alert alert-info mt-3">
            Resultado: <strong><%= resultado %></strong>
        </div>
    <% } %>
</div>

</body>
</html>
    
--%>