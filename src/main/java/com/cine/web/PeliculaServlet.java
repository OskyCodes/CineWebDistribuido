package com.cine.web;

import com.cine.dao.PeliculaDAO;
import com.cine.model.EmpleadoSesion;
import com.cine.model.Pelicula;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "PeliculaServlet", urlPatterns = {"/peliculas"})
public class PeliculaServlet extends HttpServlet {

    private boolean tienePermiso(EmpleadoSesion empleadoSesion) {
        return empleadoSesion != null &&
               (empleadoSesion.getIdRol() == 1 || empleadoSesion.getIdRol() == 2);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empleadoSesion") == null) {
            response.sendRedirect("login");
            return;
        }

        EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
        if (!tienePermiso(empleadoSesion)) {
            response.sendRedirect("home");
            return;
        }

        PeliculaDAO dao = new PeliculaDAO();
        request.setAttribute("peliculas", dao.listarPeliculas());
        request.getRequestDispatcher("/peliculas.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("empleadoSesion") == null) {
            response.sendRedirect("login");
            return;
        }

        EmpleadoSesion empleadoSesion = (EmpleadoSesion) session.getAttribute("empleadoSesion");
        if (!tienePermiso(empleadoSesion)) {
            response.sendRedirect("home");
            return;
        }

        String accion = request.getParameter("accion");
        PeliculaDAO dao = new PeliculaDAO();
        String mensaje;

        try {
            if ("insertar".equals(accion)) {
                Pelicula p = new Pelicula();
                p.setIdPelicula(Integer.parseInt(request.getParameter("idPelicula")));
                p.setTitulo(request.getParameter("titulo"));
                p.setDuracionMin(Integer.parseInt(request.getParameter("duracionMin")));
                p.setClasificacion(request.getParameter("clasificacion"));
                p.setIdioma(request.getParameter("idioma"));
                mensaje = dao.insertarPelicula(p);
            } else if ("actualizar".equals(accion)) {
                Pelicula p = new Pelicula();
                p.setIdPelicula(Integer.parseInt(request.getParameter("idPelicula")));
                p.setTitulo(request.getParameter("titulo"));
                p.setDuracionMin(Integer.parseInt(request.getParameter("duracionMin")));
                p.setClasificacion(request.getParameter("clasificacion"));
                p.setIdioma(request.getParameter("idioma"));
                mensaje = dao.actualizarPelicula(p);
            } else if ("eliminar".equals(accion)) {
                int idPelicula = Integer.parseInt(request.getParameter("idPelicula"));
                mensaje = dao.eliminarPelicula(idPelicula);
            } else {
                mensaje = "Acción no válida.";
            }
        } catch (Exception e) {
            mensaje = "Error al procesar la solicitud: " + e.getMessage();
        }

        request.setAttribute("mensaje", mensaje);
        request.setAttribute("peliculas", dao.listarPeliculas());
        request.getRequestDispatcher("/peliculas.jsp").forward(request, response);
    }
}
