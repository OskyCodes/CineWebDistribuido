package com.cine.web;

import com.cine.dao.ReporteDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "ReporteServlet", urlPatterns = {"/reportes"})
public class ReporteServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empleadoSesion") == null) {
            response.sendRedirect("login");
            return;
        }

        ReporteDAO dao = new ReporteDAO();
        request.setAttribute("ventas", dao.listarVentasGlobalesDelDia());
        request.getRequestDispatcher("/reportes.jsp").forward(request, response);
    }
}
