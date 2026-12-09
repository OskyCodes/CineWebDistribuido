package com.cine.web;

import com.cine.dao.ClienteDAO;
import com.cine.model.ClienteSesion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "ClienteLoginServlet", urlPatterns = {"/cliente-login"})
public class ClienteLoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/cliente_login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");

        ClienteDAO dao = new ClienteDAO();
        ClienteSesion cliente = dao.buscarPorCorreo(email);

        if (cliente != null) {
            request.getSession().setAttribute("clienteSesion", cliente);
            response.sendRedirect("cliente-historial");
        } else {
            request.setAttribute("error", "No existe un cliente con ese correo.");
            request.getRequestDispatcher("/cliente_login.jsp").forward(request, response);
        }
    }
}