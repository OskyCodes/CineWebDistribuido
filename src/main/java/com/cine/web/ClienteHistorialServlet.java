package com.cine.web;

import com.cine.dao.HistorialClienteDAO;
import com.cine.model.ClienteSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "ClienteHistorialServlet", urlPatterns = {"/cliente-historial"})
public class ClienteHistorialServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("clienteSesion") == null) {
            response.sendRedirect("cliente-login");
            return;
        }

        ClienteSesion cliente = (ClienteSesion) session.getAttribute("clienteSesion");

        HistorialClienteDAO dao = new HistorialClienteDAO();
        request.setAttribute("compras", dao.obtenerHistorial(cliente.getIdCliente()));

        request.getRequestDispatcher("/cliente_historial.jsp").forward(request, response);
    }
}