package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoMenu;
import ec.edu.sigh.modelo.CatalogoUsuarios;
import ec.edu.sigh.modelo.Usuario;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

// Protege TODA la aplicación (así una pantalla nueva nunca queda sin sesión ni sin menú):
//  - sin sesión válida → login;  con clave temporal pendiente → /clave;
//  - cada ruta exige su opción (menú dinámico); los administradores (perfil ADMIN001) acceden a todas;
//  - deja en la petición el menú ("menu"), "admin" y "token" para las vistas.
// Quedan fuera: login y salida, y los recursos estáticos (css, js, resources).
@WebFilter("/*")
public final class FiltroAcceso implements Filter {
    private final CatalogoUsuarios seguridad = new CatalogoUsuarios();
    private final CatalogoMenu menu = new CatalogoMenu();

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain cadena)
            throws IOException, ServletException {
        HttpServletRequest solicitud = (HttpServletRequest) req;
        HttpServletResponse respuesta = (HttpServletResponse) res;
        String ruta = solicitud.getServletPath();
        if (esPublica(ruta)) {
            cadena.doFilter(req, res);
            return;
        }
        HttpSession sesion = solicitud.getSession(false);
        Usuario usuario = SesionAcceso.usuario(sesion);
        String destino = null;
        if (usuario == null) {
            destino = "/";
        } else if (pendiente(sesion) && !"/clave".equals(ruta)) {
            destino = "/clave";
        }
        if (destino != null) {
            respuesta.setHeader("Cache-Control", "no-store");
            respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
            respuesta.setHeader("Location", solicitud.getContextPath() + destino);
            return;
        }

        boolean admin = seguridad.esAdministrador(usuario.nombre());
        String requerida = CatalogoMenu.opcionRequerida(ruta,
                solicitud.getParameter("/construccion".equals(ruta) ? "op" : "r"));
        if (requerida != null && !admin && !menu.tienePermiso(usuario.nombre(), requerida)) {
            respuesta.sendError(HttpServletResponse.SC_FORBIDDEN, "Tu perfil no tiene asignada esta opción.");
            return;
        }
        solicitud.setAttribute("admin", admin);
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        if (!pendiente(sesion) && !"/foto".equals(ruta) && !"/reporte".equals(ruta)) {
            solicitud.setAttribute("menu", menu.construir(usuario.nombre(), admin));
        }
        cadena.doFilter(req, res);
    }

    private static boolean pendiente(HttpSession sesion) {
        return sesion.getAttribute(ClaveServlet.PENDIENTE) != null;
    }

    private static boolean esPublica(String ruta) {
        return ruta.isEmpty() || "/".equals(ruta) || "/acceso".equals(ruta) || "/login".equals(ruta)
                || "/salir".equals(ruta) || "/favicon.ico".equals(ruta)
                || ruta.startsWith("/css/") || ruta.startsWith("/js/") || ruta.startsWith("/resources/");
    }
}