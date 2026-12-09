<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Acceso al sistema</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-5">
    <div class="text-center mb-5">
        <h1>Sistema de Venta de Boletos para Cine</h1>
        <p class="text-muted">Seleccione el tipo de acceso</p>
    </div>

    <div class="row justify-content-center g-4">
        <div class="col-md-4">
            <div class="card shadow-sm text-center p-4">
                <h3 class="mb-3">Empleado</h3>
                <p>Acceso para personal del cine.</p>
                <a href="login" class="btn btn-primary">Ingresar como empleado</a>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm text-center p-4">
                <h3 class="mb-3">Cliente</h3>
                <p>Consulta tu historial de compras con tu correo.</p>
                <a href="cliente-login" class="btn btn-success">Ingresar como cliente</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>