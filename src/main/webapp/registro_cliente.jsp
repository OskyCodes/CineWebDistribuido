<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.cine.model.EmpleadoSesion"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Registro de Cliente Nuevo - CineDistrito</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">
<%
    EmpleadoSesion emp = (EmpleadoSesion) session.getAttribute("empleadoSesion");
    String emailPre = (String) request.getAttribute("emailPre");
    String mensaje = (String) request.getAttribute("mensaje");
    if (emailPre != null) {
        emailPre = emailPre.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card shadow">
                <div class="card-header bg-primary text-white d-flex justify-content-between">
                    <h5 class="mb-0">Nuevo Cliente</h5>
                    <a href="venta" class="btn-close btn-close-white"></a>
                </div>
                <div class="card-body p-4">
                    <p class="text-muted small">El correo no existe en el sistema distribuido. Por favor, registre al cliente para continuar con la venta.</p>
                    <% if (mensaje != null) { %>
                        <div class="alert alert-warning"><%= mensaje.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;") %></div>
                    <% } %>
                    <form method="post" action="registroCliente">
                        <div class="mb-3">
                            <label class="form-label fw-bold">Nombre Completo</label>
                            <input type="text" name="nombre" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Correo Electrónico</label>
                            <input type="email" name="email" class="form-control" value="<%= emailPre != null ? emailPre : "" %>" required readonly>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Teléfono</label>
                            <input type="text" name="telefono" class="form-control" 
                                   pattern="[0-9]{10}" 
                                   title="El teléfono debe tener 10 dígitos numéricos" 
                                   placeholder="Ej: 5512345678" required>
                            <div class="form-text">Ingrese 10 dígitos sin espacios ni guiones.</div>
                        </div>
                        <div class="d-grid gap-2">
                            <button type="submit" class="btn btn-success fw-bold">Registrar y Volver a Venta</button>
                            <a href="venta" class="btn btn-outline-secondary">Cancelar y volver</a>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>