package com.cine.web;

import com.cine.dao.CarteleraDAO;
import com.cine.dao.SucursalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "CarteleraServlet", urlPatterns = {"/cartelera"})
public class CarteleraServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empleadoSesion") == null) {
            response.sendRedirect("login");
            return;
        }

        SucursalDAO sucursalDAO = new SucursalDAO();
        request.setAttribute("sucursales", sucursalDAO.listarSucursales());

        String idSucursalStr = request.getParameter("idSucursal");
        if (idSucursalStr != null && !idSucursalStr.isBlank()) {
            int idSucursal = Integer.parseInt(idSucursalStr);
            CarteleraDAO dao = new CarteleraDAO();
            request.setAttribute("cartelera", dao.obtenerCarteleraPorSucursal(idSucursal));
            request.setAttribute("idSucursalSeleccionada", idSucursal);
        }

        request.getRequestDispatcher("/cartelera.jsp").forward(request, response);
    }
}
