package com.cine.web;

import com.cine.dao.CarteleraDAO;
import com.cine.dao.ClienteDAO;
import com.cine.dao.SucursalDAO;
import com.cine.dao.ValidacionDAO;
import com.cine.dao.VentaDAO;
import com.cine.model.ClienteSesion;
import com.cine.model.EmpleadoSesion;
import com.cine.model.VentaItem;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "VentaServlet", urlPatterns = {"/venta"})
public class VentaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empleadoSesion") == null) {
            response.sendRedirect("login");
            return;
        }

        // 🔹 AJAX
        String action = request.getParameter("action");

        if ("getFilas".equals(action)) {
            int idSuc = Integer.parseInt(request.getParameter("idSucursal"));
            int idFun = Integer.parseInt(request.getParameter("idFuncion"));

            List<String> filas = new VentaDAO().obtenerFilasDisponibles(idSuc, idFun);

            response.setContentType("text/plain");
            response.getWriter().write(String.join(",", filas));
            return;
        }

        if ("getAsientos".equals(action)) {
            int idSuc = Integer.parseInt(request.getParameter("idSucursal"));
            int idFun = Integer.parseInt(request.getParameter("idFuncion"));
            String fila = request.getParameter("fila");

            List<Integer> asientos = new VentaDAO().obtenerAsientosLibresEnFila(idSuc, idFun, fila);

            String respuesta = asientos.toString().replaceAll("[\\[\\] ]", "");

            response.setContentType("text/plain");
            response.getWriter().write(respuesta);
            return;
        }

        // 🔹 NORMAL
        SucursalDAO sucursalDAO = new SucursalDAO();
        request.setAttribute("sucursales", sucursalDAO.listarSucursales());

        // Mensaje que llega por redirección (venta o registro de cliente).
        String mensajeParam = request.getParameter("mensaje");
        if (mensajeParam != null && !mensajeParam.isBlank()) {
            request.setAttribute("mensaje", mensajeParam);
        }

        String idSucursalStr = request.getParameter("idSucursal");
        if (idSucursalStr != null && idSucursalStr.matches("\\d+")) {
            int idSucursal = Integer.parseInt(idSucursalStr);
            CarteleraDAO dao = new CarteleraDAO();
            request.setAttribute("cartelera", dao.obtenerCarteleraPorSucursal(idSucursal));
            request.setAttribute("idSucursalSeleccionada", idSucursal);
        }

        request.getRequestDispatcher("/venta.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        EmpleadoSesion empleadoSesion = session == null ? null : (EmpleadoSesion) session.getAttribute("empleadoSesion");
        if (empleadoSesion == null) {
            response.sendRedirect("login");
            return;
        }

        String idSucursalStr = request.getParameter("idSucursal");
        String idFuncionStr = request.getParameter("idFuncion");
        String asientoStr = request.getParameter("asiento");
        String fila = request.getParameter("fila");
        String emailCliente = request.getParameter("emailCliente");
        String metodoPago = request.getParameter("metodoPago");

        int idSucursal;
        int idFuncion;
        int asiento;
        try {
            idSucursal = Integer.parseInt(idSucursalStr);
            idFuncion = Integer.parseInt(idFuncionStr);
            asiento = Integer.parseInt(asientoStr);
        } catch (Exception e) {
            redirigir(request, response, idSucursalStr, "Error: faltan datos de la función o el asiento.", false);
            return;
        }

        if (fila == null || fila.isBlank() || emailCliente == null || emailCliente.isBlank()) {
            redirigir(request, response, idSucursalStr, "Error: seleccione fila, asiento y capture el correo del cliente.", true);
            return;
        }
        if (!"Efectivo".equals(metodoPago) && !"Tarjeta".equals(metodoPago)
                && !"App".equals(metodoPago) && !"Puntos".equals(metodoPago)) {
            metodoPago = "Efectivo";
        }

        try {
            // El empleado puede ser de cualquier nodo: se valida globalmente.
            if (!new ValidacionDAO().existeEmpleadoGlobal(empleadoSesion.getIdEmpleado())) {
                redirigir(request, response, idSucursalStr, "Error: el empleado de la sesión no está activo en ningún nodo.", true);
                return;
            }

            ClienteSesion cliente = new ClienteDAO().buscarPorCorreo(emailCliente.trim());
            if (cliente == null) {
                response.sendRedirect("registroCliente?email=" + enc(emailCliente.trim()));
                return;
            }

            VentaItem item = new VentaItem();
            item.setIdFuncion(idFuncion);
            item.setFila(fila);
            item.setAsiento(asiento);
            // El precio ya no se toma del formulario: VentaDAO lo lee de FuncionLocal.

            List<VentaItem> items = new ArrayList<>();
            items.add(item);

            String mensaje = new VentaDAO().registrarVenta(
                    idSucursal,
                    empleadoSesion.getIdEmpleado(),
                    cliente.getIdCliente(),
                    items,
                    metodoPago
            );

            redirigir(request, response, String.valueOf(idSucursal), mensaje, true);

        } catch (Exception e) {
            e.printStackTrace();
            redirigir(request, response, String.valueOf(idSucursal), "Error crítico: " + e.getMessage(), true);
        }
    }

    /**
     * Patrón Post/Redirect/Get: después del POST se redirige con GET. Antes se hacía forward,
     * y al recargar la página (F5) el navegador reenviaba la venta y salía "asiento ocupado".
     * Se conserva la función seleccionada para poder seguir vendiendo.
     */
    private void redirigir(HttpServletRequest request, HttpServletResponse response,
                           String idSucursal, String mensaje, boolean conservarFuncion) throws IOException {
        StringBuilder url = new StringBuilder("venta?mensaje=").append(enc(mensaje));
        if (idSucursal != null && !idSucursal.isBlank()) {
            url.append("&idSucursal=").append(enc(idSucursal));
        }
        if (conservarFuncion) {
            String[][] params = {
                {"funcionSeleccionada", request.getParameter("idFuncion")},
                {"peliculaSeleccionada", request.getParameter("peliculaSeleccionada")},
                {"salaSeleccionada", request.getParameter("salaSeleccionada")},
                {"precioSeleccionado", request.getParameter("precioSeleccionado")}
            };
            for (String[] p : params) {
                if (p[1] != null && !p[1].isBlank()) {
                    url.append('&').append(p[0]).append('=').append(enc(p[1]));
                }
            }
        }
        response.sendRedirect(url.toString());
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }
}
