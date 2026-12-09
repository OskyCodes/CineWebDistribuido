package com.cine.web;

import com.cine.dao.ClienteDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/registroCliente")
public class RegistroClienteServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        request.setAttribute("emailPre", email);
        request.getRequestDispatcher("/registro_cliente.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String nombre = request.getParameter("nombre");
        String email = request.getParameter("email");
        String telefono = request.getParameter("telefono");

        if (nombre == null || nombre.isBlank() || email == null || email.isBlank()) {
            request.setAttribute("emailPre", email);
            request.setAttribute("mensaje", "Nombre y correo son obligatorios.");
            request.getRequestDispatcher("/registro_cliente.jsp").forward(request, response);
            return;
        }

        ClienteDAO dao = new ClienteDAO();
        try {
            // Registra en los 3 nodos (Norte, Centro, Sur) de forma atómica.
            int id = dao.registrarClienteReplicado(nombre.trim(), email.trim(), telefono);

            // CORRECCIÓN: el mensaje se codifica para la URL (antes los espacios/acentos rompían
            // la redirección) y venta.jsp ahora sí lo muestra.
            String msg = "Cliente registrado correctamente en todos los nodos (ID " + id
                    + "). Vuelva a capturar la venta con el correo " + email.trim() + ".";
            response.sendRedirect("venta?mensaje=" + URLEncoder.encode(msg, StandardCharsets.UTF_8));
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("emailPre", email);
            request.setAttribute("mensaje", "Error al replicar cliente: " + e.getMessage());
            request.getRequestDispatcher("/registro_cliente.jsp").forward(request, response);
        }
    }
}
