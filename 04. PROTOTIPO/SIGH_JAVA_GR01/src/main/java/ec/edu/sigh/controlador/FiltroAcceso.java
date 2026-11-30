package ec.edu.sigh.controlador;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import ec.edu.sigh.modelo.CatalogoUsuarios;
import java.io.IOException;

// Protege los módulos: sin sesión válida se redirige al login;
// con clave temporal pendiente se redirige a /clave; usuarios y asignación son solo para administradores.
@WebFilter({"/departamentos", "/cargos", "/foto", "/persona", "/reporte", "/asignacion", "/usuarios"})
public final class FiltroAcceso implements Filter {
    private final CatalogoUsuarios seguridad = new CatalogoUsuarios();

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain cadena)
            throws IOException, ServletException {
        HttpServletRequest solicitud = (HttpServletRequest) req;
        HttpServletResponse respuesta = (HttpServletResponse) res;
        String destino = null;
        if (SesionAcceso.usuario(solicitud.getSession(false)) == null) {
            destino = "/";
        } else if (solicitud.getSession(false).getAttribute(ClaveServlet.PENDIENTE) != null) {
            destino = "/clave";
        }
        if (destino != null) {
            respuesta.setHeader("Cache-Control", "no-store");
            respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
            respuesta.setHeader("Location", solicitud.getContextPath() + destino);
            return;
        }
        String ruta = solicitud.getServletPath();
        if (("/usuarios".equals(ruta) || "/asignacion".equals(ruta))
                && !seguridad.esAdministrador(SesionAcceso.usuario(solicitud.getSession(false)).nombre())) {
            respuesta.sendError(HttpServletResponse.SC_FORBIDDEN, "Solo los administradores pueden usar este módulo.");
            return;
        }
        cadena.doFilter(req, res);
    }
}