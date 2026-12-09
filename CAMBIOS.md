# Correcciones – CineDistribuidoWeb

## 1. Venta en otro nodo marcaba "asiento ocupado" (falla reportada)

**Causa:** la venta guardaba el `id_empleado` del usuario con sesión iniciada, pero cada nodo tenía
`FOREIGN KEY (id_empleado) REFERENCES EmpleadoX`. Si un empleado del Centro vendía en una sucursal
del Norte o del Sur, su ID no existía en `EmpleadoN`/`EmpleadoS` y el INSERT fallaba. `VentaDAO`
atrapaba **cualquier** `SQLIntegrityConstraintViolationException` y respondía "El asiento acaba de
ser ocupado por otra transacción".

**Solución:**
- Se quitó esa FK en los scripts `01/02/03` (es una referencia entre nodos) y se agregó
  `04_migracion_sin_volver_a_crear.sql` para bases que ya existen.
- `ValidacionDAO.existeEmpleadoGlobal()` valida al empleado contra los 3 nodos.
- `VentaDAO` solo responde "asiento ocupado" cuando se viola el `UNIQUE (id_funcion, fila, asiento)`;
  cualquier otro error muestra su causa real.

## 2. Otras fallas corregidas

| # | Falla | Archivo(s) | Corrección |
|---|-------|-----------|------------|
| 2 | Nombres de nodo invertidos: "Centro" apuntaba a `cine_norte` y "Norte" a `cine_centro` (mensajes, reportes y *empleados por zona* mostraban el nodo equivocado) | `DbRouter` | Etiquetas corregidas (mismo host/puerto por base) |
| 3 | IDs con `MAX()+1` por nodo: se repetían entre nodos (5008 en Norte y en Sur) y dos ventas simultáneas podían tomar el mismo ID | `VentaDAO`, `DbNode` | Rango de IDs por nodo (Centro 1M, Norte 2M, Sur 3M) + `FOR UPDATE` |
| 4 | Si el cliente faltaba en el nodo de la venta, la FK de cliente también fallaba (y salía "asiento ocupado") | `ClienteDAO`, `VentaDAO` | Se replica el cliente al nodo de la venta si le falta |
| 5 | Registro de cliente: ID tomado solo del primer nodo y réplica parcial si un nodo fallaba | `ClienteDAO` | ID = máximo global + 1; inserción todo-o-nada en los 3 nodos; valida correo repetido |
| 6 | El precio se tomaba del formulario (se podía alterar) y no se validaba que la función fuera de esa sucursal ni que estuviera abierta | `VentaDAO`, `VentaServlet`, `venta.jsp` | Precio y estado se leen de `FuncionLocal`; funciones "Cerrada" no se pueden vender |
| 7 | Al recargar (F5) tras una venta se reenviaba el POST y salía "asiento ocupado" | `VentaServlet` | Patrón Post/Redirect/Get |
| 8 | El mensaje "Cliente registrado correctamente" nunca se mostraba y la URL no iba codificada | `RegistroClienteServlet`, `venta.jsp` | Se codifica y se muestra; también se muestran errores en el registro |
| 9 | Películas aparecían 3 veces (una por réplica) | `PeliculaDAO` | Se lee una sola copia |
| 10 | Alta/cambio/baja de película podía quedar aplicada en unos nodos sí y en otros no | `PeliculaDAO` | Transacción en los 3 nodos, commit solo si todos responden (2 fases simplificado) |
| 11 | Hora de venta con `NOW()` de cada servidor; el nodo Sur (AWS, UTC) guardaba +6 h y sus ventas no salían en "ventas del día" | `VentaDAO`, `ReporteDAO`, `DbUtil` | La fecha la pone la app (zona `America/Mexico_City`); `connectionTimeZone=LOCAL` |
| 12 | `/asientos`, `/empleados-zona` y `/registroCliente` se podían abrir sin iniciar sesión | `AuthFilter` | Agregados al filtro |
| 13 | Acentos/ñ capturados en formularios se guardaban mal | `web.xml` | Codificación UTF-8 |
| 14 | Un nodo caído congelaba la página; cada consulta buscaba la sucursal en los 3 nodos | `DbUtil`, `DbRouter` | `connectTimeout` y caché sucursal→nodo |
| 15 | Mensajes de la URL se pintaban sin escapar (inyección de HTML) | `venta.jsp`, `registro_cliente.jsp` | Se escapan |

## Cómo aplicar

1. **Opción A (recomendada):** vuelve a ejecutar `01_cine_norte.sql`, `02_cine_centro.sql` y
   `03_cine_sur.sql` en su servidor (borran y recrean la base).
   **Opción B:** si no quieres perder datos, ejecuta `04_migracion_sin_volver_a_crear.sql` en cada servidor.
2. Revisa en `DbRouter` que los puertos coincidan con tu instalación
   (`cine_centro` → 3307, `cine_norte` → 3306, `cine_sur` → RDS).
3. `mvn clean package` y despliega el `.war` en Tomcat 10.

## Contraseñas fuera del código

Los datos de conexión ya no están en `DbRouter.java`. Ahora se leen de
`src/main/resources/db.properties`, que está en `.gitignore` y **no se sube a GitHub**.
En el repositorio solo va `db.properties.example` como plantilla: quien clone el proyecto
la copia como `db.properties` y pone sus datos.
