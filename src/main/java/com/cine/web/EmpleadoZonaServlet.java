package com.cine.web;

import com.cine.dao.EmpleadoDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet(name = "EmpleadoZonaServlet", urlPatterns = {"/empleados-zona"})
public class EmpleadoZonaServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String zona = request.getParameter("zona");
        if (zona != null && !zona.isBlank()) {
            EmpleadoDAO dao = new EmpleadoDAO();
            request.setAttribute("empleados", dao.listarPorZona(zona));
            request.setAttribute("zonaSeleccionada", zona);
        }

        request.getRequestDispatcher("/empleados_zona.jsp").forward(request, response);
    }
}