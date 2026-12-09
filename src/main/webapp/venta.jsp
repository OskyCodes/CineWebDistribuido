<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.PeliculaFuncion"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registrar Venta - CineDistrito</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        body { background-color: #f4f7f6; }
        .card { border: none; border-radius: 12px; }
        .card-header { background-color: #212529; color: white; border-radius: 12px 12px 0 0 !important; }
        .sticky-form { position: sticky; top: 20px; }
        .table-hover tbody tr:hover { cursor: pointer; background-color: #e9ecef; }
    </style>
</head>
<body>

<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
    Integer seleccionada = (Integer) request.getAttribute("idSucursalSeleccionada");
    List<PeliculaFuncion> cartelera = (List<PeliculaFuncion>) request.getAttribute("cartelera");
    String mensaje = (String) request.getAttribute("mensaje");

    // Datos de la función seleccionada
    String funcionId = request.getParameter("funcionSeleccionada");
    String peliculaNom = request.getParameter("peliculaSeleccionada");
    String salaNom = request.getParameter("salaSeleccionada");
    String precioBase = request.getParameter("precioSeleccionado");
    if (funcionId != null && !funcionId.matches("\\d+")) funcionId = null;
%>
<%!
    // Escapa texto que llega por parámetros (evita romper el HTML / inyección de scripts).
    private static String esc(Object o) {
        if (o == null) return "";
        return o.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <a href="home" class="btn btn-outline-secondary"><i class="bi bi-house-door"></i> Inicio</a>
        <div class="d-flex align-items-center">
            <% if (empleadoSesion != null) { %>
                <span class="badge bg-primary rounded-pill me-3 p-2 px-3">
                    <i class="bi bi-person-circle"></i> <%= esc(empleadoSesion.getNombre()) %> (Nodo <%= esc(empleadoSesion.getNodo()) %>)
                </span>
            <% } %>
            <a href="logout" class="btn btn-outline-danger">Cerrar sesión</a>
        </div>
    </div>

    <h2 class="fw-bold mb-4 text-success"><i class="bi bi-cart-check-fill"></i> Registrar Venta</h2>

    <% if (mensaje != null) { %>
        <div class="alert alert-<%= mensaje.contains("correctamente") ? "success" : "warning" %> alert-dismissible fade show shadow-sm">
            <%= esc(mensaje) %><button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>

    <div class="card shadow-sm mb-4">
        <div class="card-body">
            <form method="get" action="venta" class="row g-3">
                <div class="col-md-10">
                    <label class="form-label fw-bold">Sucursal</label>
                    <select name="idSucursal" class="form-select" required onchange="this.form.submit()">
                        <option value="">-- Seleccione sucursal --</option>
                        <% if (sucursales != null) {
                            for (Sucursal s : sucursales) { %>
                            <option value="<%= s.getIdSucursal() %>" <%= (seleccionada != null && seleccionada == s.getIdSucursal()) ? "selected" : "" %>>
                                <%= esc(s.getNombre()) %> - <%= esc(s.getCiudad()) %> (Nodo <%= esc(s.getNodo()) %>)
                            </option>
                        <% } } %>
                    </select>
                </div>
                <div class="col-md-2 d-flex align-items-end">
                    <button type="submit" class="btn btn-dark w-100 fw-bold">Actualizar</button>
                </div>
            </form>
        </div>
    </div>

    <% if (cartelera != null && seleccionada != null) { %>
    <div class="row g-4">
        <div class="col-lg-7">
            <div class="card shadow-sm h-100">
                <div class="card-header py-3 fw-bold">Funciones Disponibles</div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead>
                            <tr>
                                <th class="ps-3">Película</th>
                                <th>Sala</th>
                                <th>Precio</th>
                                <th class="text-end pe-3">Acción</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (cartelera.isEmpty()) { %>
                            <tr><td colspan="4" class="text-center text-muted py-4">Esta sucursal no tiene funciones programadas.</td></tr>
                        <% } %>
                        <% for (PeliculaFuncion pf : cartelera) {
                               boolean cerrada = "Cerrada".equalsIgnoreCase(pf.getEstado());
                               boolean activa = String.valueOf(pf.getIdFuncion()).equals(funcionId); %>
                            <tr class="<%= activa ? "table-primary" : "" %>">
                                <td class="ps-3">
                                    <div class="fw-bold"><%= esc(pf.getTitulo()) %></div>
                                    <small class="text-muted"><%= pf.getFechaHora() %></small>
                                    <span class="badge <%= cerrada ? "bg-secondary" : "bg-success" %> ms-1"><%= esc(pf.getEstado()) %></span>
                                </td>
                                <td><%= esc(pf.getSalaNombre()) %></td>
                                <td class="text-success fw-bold text-nowrap">$<%= pf.getPrecioBase() %></td>
                                <td class="text-end pe-3">
                                    <form method="get" action="venta">
                                        <input type="hidden" name="idSucursal" value="<%= seleccionada %>">
                                        <input type="hidden" name="funcionSeleccionada" value="<%= pf.getIdFuncion() %>">
                                        <input type="hidden" name="peliculaSeleccionada" value="<%= esc(pf.getTitulo()) %>">
                                        <input type="hidden" name="salaSeleccionada" value="<%= esc(pf.getSalaNombre()) %>">
                                        <input type="hidden" name="precioSeleccionado" value="<%= pf.getPrecioBase() %>">
                                        <button type="submit" class="btn btn-sm btn-primary" <%= cerrada ? "disabled" : "" %>><%= cerrada ? "Cerrada" : "Seleccionar" %></button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="card shadow-sm sticky-form">
                <div class="card-header py-3 fw-bold bg-success text-white">Detalles del Boleto</div>
                <div class="card-body">
                    <form method="post" action="venta">
                        <input type="hidden" name="idSucursal" value="<%= seleccionada %>">
                        <input type="hidden" name="idFuncion" value="<%= funcionId != null ? funcionId : "" %>">
                        <input type="hidden" name="peliculaSeleccionada" value="<%= esc(peliculaNom) %>">
                        <input type="hidden" name="salaSeleccionada" value="<%= esc(salaNom) %>">
                        <input type="hidden" name="precioSeleccionado" value="<%= esc(precioBase) %>">

                        <div class="mb-3">
                            <label class="form-label fw-bold small text-uppercase text-muted">Película</label>
                            <div class="p-2 border rounded bg-light fw-bold">
                                <%= peliculaNom != null ? esc(peliculaNom) + (salaNom != null ? " — " + esc(salaNom) : "") : "Seleccione una función" %>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-bold">Correo del Cliente</label>
                            <input type="email" name="emailCliente" class="form-control" placeholder="correo@ejemplo.com" required>
                            <div class="form-text">Si no existe, se le redirigirá al registro.</div>
                        </div>

                        <div class="row">
                            <div class="col-6 mb-3">
                                <label class="form-label fw-bold">Fila</label>
                                <select name="fila" id="comboFila" class="form-select" required onchange="actualizarAsientos()">
                                    <option value="">-- Fila --</option>
                                </select>
                            </div>
                            <div class="col-6 mb-3">
                                <label class="form-label fw-bold">Asiento</label>
                                <select name="asiento" id="comboAsiento" class="form-select" required>
                                    <option value="">-- Asiento --</option>
                                </select>
                            </div>
                        </div>

                        <div class="row">
                            <div class="col-6 mb-3">
                                <label class="form-label fw-bold">Método Pago</label>
                                <select name="metodoPago" class="form-select" required>
                                    <option value="Efectivo">Efectivo</option>
                                    <option value="Tarjeta">Tarjeta</option>
                                    <option value="App">App</option>
                                    <option value="Puntos">Puntos</option>
                                </select>
                            </div>
                            <div class="col-6 mb-3">
                                <label class="form-label fw-bold">Precio</label>
                                <input type="text" class="form-control fw-bold text-success"
                                       value="<%= precioBase != null ? esc(precioBase) : "0.00" %>" readonly>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-success w-100 py-3 fw-bold mt-2" <%= funcionId == null ? "disabled" : "" %>>
                            <i class="bi bi-printer me-2"></i> REGISTRAR VENTA
                        </button>
                    </form>
                </div>
            </div>
        </div>
    </div>
    <% } %>
</div>

<footer class="text-center py-5 text-muted">
    <small>CineDistrito &copy; 2026 - Sistema Distribuido de Ventas</small>
</footer>

<script>
window.onload = function() {
    const fId = '<%= funcionId != null ? funcionId : "" %>';
    const sId = '<%= seleccionada != null ? seleccionada : "" %>';
    if (fId && fId !== 'null') {
        cargarFilas(sId, fId);
    }
};

function cargarFilas(idSuc, idFun) {
    const comboF = document.getElementById('comboFila');
    comboF.innerHTML = '<option>Cargando...</option>';
    fetch('venta?action=getFilas&idSucursal=' + idSuc + '&idFuncion=' + idFun)
        .then(res => res.text()).then(data => {
            comboF.innerHTML = '<option value="">-- Fila --</option>';
            if (!data.trim()) {
                comboF.innerHTML = '<option value="">Función llena</option>';
            } else {
                data.split(',').forEach(f => {
                    let opt = document.createElement('option');
                    opt.value = f; opt.textContent = f;
                    comboF.appendChild(opt);
                });
            }
        });
}

function actualizarAsientos() {
    const sId = '<%= seleccionada != null ? seleccionada : "" %>';
    const fId = '<%= funcionId != null ? funcionId : "" %>';
    const fila = document.getElementById('comboFila').value;
    const comboA = document.getElementById('comboAsiento');
    if (!fila) return;
    
    comboA.innerHTML = '<option>...</option>';
    fetch('venta?action=getAsientos&idSucursal=' + sId + '&idFuncion=' + fId + '&fila=' + fila)
        .then(res => res.text()).then(data => {
            comboA.innerHTML = '<option value="">-- Asiento --</option>';
            if(data.trim()) {
                data.split(',').forEach(n => {
                    let opt = document.createElement('option');
                    opt.value = n; opt.textContent = n;
                    comboA.appendChild(opt);
                });
            }
        });
}
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

<%--%

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.cine.model.Sucursal"%>
<%@page import="com.cine.model.PeliculaFuncion"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Registrar Venta</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<%
    EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    List<Sucursal> sucursales = (List<Sucursal>) request.getAttribute("sucursales");
    Integer seleccionada = (Integer) request.getAttribute("idSucursalSeleccionada");
    List<PeliculaFuncion> cartelera = (List<PeliculaFuncion>) request.getAttribute("cartelera");
    String mensaje = (String) request.getAttribute("mensaje");

    String funcionSeleccionada = request.getParameter("funcionSeleccionada");
    String peliculaSeleccionada = request.getParameter("peliculaSeleccionada");
    String fechaSeleccionada = request.getParameter("fechaSeleccionada");
    String salaSeleccionada = request.getParameter("salaSeleccionada");
    String precioSeleccionado = request.getParameter("precioSeleccionado");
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
    <h2 class="mb-4">Registrar venta</h2>

    <% if (mensaje != null) { %>
        <div class="alert alert-info"><%= mensaje %></div>
    <% } %>

    <form method="get" action="venta" class="card p-3 mb-4 shadow-sm">
        <div class="row g-2 align-items-end">
            <div class="col-md-8">
                <label class="form-label">Sucursal</label>
                <select name="idSucursal" class="form-select" required>
                    <option value="">Seleccione una sucursal</option>
                    <%
                        if (sucursales != null) {
                            for (Sucursal s : sucursales) {
                    %>
                    <option value="<%= s.getIdSucursal() %>"
                        <%= (seleccionada != null && seleccionada.intValue() == s.getIdSucursal()) ? "selected" : "" %>>
                        <%= s.getNombre() %> - <%= s.getCiudad() %> (<%= s.getNodo() %>)
                    </option>
                    <%
                            }
                        }
                    %>
                </select>
            </div>
            <div class="col-md-4">
                <button class="btn btn-primary w-100">Cargar funciones</button>
            </div>
        </div>
    </form>

    <% if (cartelera != null && seleccionada != null) { %>
    <div class="row">
        <div class="col-md-7">
            <div class="card shadow-sm">
                <div class="card-header">Funciones disponibles</div>
                <div class="card-body">
                    <table class="table table-sm table-striped align-middle">
                        <thead>
                            <tr>
                                <th>ID Función</th>
                                <th>Película</th>
                                <th>Fecha/Hora</th>
                                <th>Sala</th>
                                <th>Precio</th>
                                <th>Seleccionar</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (PeliculaFuncion pf : cartelera) { %>
                            <tr>
                                <td><%= pf.getIdFuncion() %></td>
                                <td><%= pf.getTitulo() %></td>
                                <td><%= pf.getFechaHora() %></td>
                                <td><%= pf.getSalaNombre() %></td>
                                <td>$<%= pf.getPrecioBase() %></td>
                                <td>
                                    <form method="get" action="venta">
                                        <input type="hidden" name="idSucursal" value="<%= seleccionada %>">
                                        <input type="hidden" name="funcionSeleccionada" value="<%= pf.getIdFuncion() %>">
                                        <input type="hidden" name="peliculaSeleccionada" value="<%= pf.getTitulo() %>">
                                        <input type="hidden" name="fechaSeleccionada" value="<%= pf.getFechaHora() %>">
                                        <input type="hidden" name="salaSeleccionada" value="<%= pf.getSalaNombre() %>">
                                        <input type="hidden" name="precioSeleccionado" value="<%= pf.getPrecioBase() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-success">
                                            Seleccionar
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="col-md-5">
            <form method="post" action="venta" class="card p-3 shadow-sm">
                <input type="hidden" name="idSucursal" value="<%= seleccionada %>">

                <div class="mb-2">
                    <label class="form-label">Empleado autenticado</label>
                    <input type="text" class="form-control"
                           value="<%= empleadoSesion != null ? empleadoSesion.getNombre() + " (" + empleadoSesion.getUsuario() + ")" : "" %>"
                           disabled>
                </div>

                <div class="mb-2">
                    <label class="form-label">Película seleccionada</label>
                    <input type="text" class="form-control"
                           value="<%= peliculaSeleccionada != null ? peliculaSeleccionada : "" %>"
                           disabled>
                </div>

                <div class="mb-2">
                    <label class="form-label">Fecha y hora</label>
                    <input type="text" class="form-control"
                           value="<%= fechaSeleccionada != null ? fechaSeleccionada : "" %>"
                           disabled>
                </div>

                <div class="mb-2">
                    <label class="form-label">Sala</label>
                    <input type="text" class="form-control"
                           value="<%= salaSeleccionada != null ? salaSeleccionada : "" %>"
                           disabled>
                </div>

                <div class="mb-2">
                    <label class="form-label">ID Cliente (opcional)</label>
                    <input type="number" name="idCliente" class="form-control">
                    <div class="form-text">Si la venta no está asociada a cliente, puedes dejarlo vacío.</div>
                </div>

                <div class="mb-2">
                    <label class="form-label">ID Función</label>
                    <input type="number" name="idFuncion" class="form-control"
                           value="<%= funcionSeleccionada != null ? funcionSeleccionada : "" %>"
                           readonly required>
                </div>

                <div class="mb-2">
                    <label class="form-label">Fila</label>
                    <input type="text" name="fila" class="form-control" maxlength="5" required>
                </div>

                <div class="mb-2">
                    <label class="form-label">Asiento</label>
                    <input type="number" name="asiento" class="form-control" required>
                </div>

                <div class="mb-2">
                    <label class="form-label">Precio</label>
                    <input type="number" step="0.01" name="precio" class="form-control"
                           value="<%= precioSeleccionado != null ? precioSeleccionado : "" %>"
                           readonly required>
                </div>

                <div class="mb-3">
                    <label class="form-label">Método de pago</label>
                    <select name="metodoPago" class="form-select" required>
                        <option value="Efectivo">Efectivo</option>
                        <option value="Tarjeta">Tarjeta</option>
                        <option value="App">App</option>
                        <option value="Puntos">Puntos</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-success">Registrar venta</button>
            </form>
        </div>
    </div>
    <% } %>
</div>

</body>
</html>

--%>