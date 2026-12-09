package com.cine.web;

import com.cine.dao.AsientoDAO;
import com.cine.dao.SucursalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
// AGREGA ESTE IMPORT
import java.util.Set;

@WebServlet(name = "AsientoServlet", urlPatterns = {"/asientos"})
public class AsientoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idSucStr = request.getParameter("idSucursal");
        String idFunStr = request.getParameter("idFuncion");
        String ajax = request.getParameter("ajax");
        AsientoDAO dao = new AsientoDAO();

        // 1. Manejo de AJAX (igual que antes)
        if ("true".equals(ajax) && idSucStr != null) {
            List<Integer> funciones = dao.listarIdFuncionesPorSucursal(Integer.parseInt(idSucStr));
            response.setContentType("text/plain");
            response.getWriter().write(funciones.toString().replace("[", "").replace("]", ""));
            return;
        }

        // 2. Carga inicial de sucursales
        SucursalDAO sucursalDAO = new SucursalDAO();
        request.setAttribute("sucursales", sucursalDAO.listarSucursales());

        // 3. Si hay una búsqueda activa
        if (idSucStr != null && !idSucStr.isEmpty()) {
            int idSucursal = Integer.parseInt(idSucStr);

            // RE-CARGAR LISTA DE FUNCIONES para que el ComboBox no quede vacío al volver
            request.setAttribute("listaFunciones", dao.listarIdFuncionesPorSucursal(idSucursal));

            if (idFunStr != null && !idFunStr.isEmpty()) {
                int idFuncion = Integer.parseInt(idFunStr);

                // Traer ocupados y detalles de la película
                request.setAttribute("asientosOcupados", dao.obtenerAsientosOcupados(idSucursal, idFuncion));
                request.setAttribute("infoFuncion", dao.obtenerDetallesFuncion(idSucursal, idFuncion));

                request.setAttribute("idSucursalSeleccionada", idSucStr);
                request.setAttribute("idFuncionSeleccionada", idFunStr);
            }
        }
        request.getRequestDispatcher("/asientos.jsp").forward(request, response);
    }
}

/**
 *
 * package com.cine.web;
 *
 * import com.cine.dao.AsientoDAO; import com.cine.dao.SucursalDAO; import
 * jakarta.servlet.ServletException; import
 * jakarta.servlet.annotation.WebServlet; import jakarta.servlet.http.*; import
 * java.io.IOException;
 *
 * @WebServlet(name = "AsientoServlet", urlPatterns = {"/asientos"}) public
 * class AsientoServlet extends HttpServlet {
 *
 * @Override protected void doGet(HttpServletRequest request,
 * HttpServletResponse response) throws ServletException, IOException {
 *
 * SucursalDAO sucursalDAO = new SucursalDAO();
 * request.setAttribute("sucursales", sucursalDAO.listarSucursales());
 *
 * String idSucursal = request.getParameter("idSucursal"); String idFuncion =
 * request.getParameter("idFuncion"); String fila =
 * request.getParameter("fila"); String asiento =
 * request.getParameter("asiento");
 *
 * if (idSucursal != null && idFuncion != null && fila != null && asiento !=
 * null && !idSucursal.isBlank() && !idFuncion.isBlank() && !fila.isBlank() &&
 * !asiento.isBlank()) {
 *
 * AsientoDAO dao = new AsientoDAO();
 *
 * // 🔹 NUEVO: obtener asientos ocupados java.util.Set<String> ocupados =
 * dao.obtenerAsientosOcupados( Integer.parseInt(idSucursal),
 * Integer.parseInt(idFuncion) ); request.setAttribute("asientosOcupados",
 * ocupados);
 *
 * // 🔹 Ya existente: verificar asiento específico String resultado =
 * dao.verificarDisponibilidad( Integer.parseInt(idSucursal),
 * Integer.parseInt(idFuncion), fila, Integer.parseInt(asiento) );
 * request.setAttribute("resultadoAsiento", resultado); }
 *
 * request.getRequestDispatcher("/asientos.jsp").forward(request, response); } }
 *
 *
 *
 */
