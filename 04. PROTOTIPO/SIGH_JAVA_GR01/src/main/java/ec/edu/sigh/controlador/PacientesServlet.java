package ec.edu.sigh.controlador;

import ec.edu.sigh.modelo.CatalogoPacientes;
import ec.edu.sigh.modelo.Paciente;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

// Gestión hospitalaria: pacientes e historia clínica.
@WebServlet("/pacientes")
public final class PacientesServlet extends HttpServlet {
    private static final String RUTA = "/pacientes";
    private final CatalogoPacientes catalogo = new CatalogoPacientes();

    @Override
    protected void doGet(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession();
        String modo = solicitud.getParameter("modo");
        Paciente actual = null;
        if ("editar".equals(modo) || "eliminar".equals(modo)) {
            actual = catalogo.buscar(entero(solicitud.getParameter("codigo")));
            if (actual == null) {
                mostrar(solicitud, respuesta, sesion, "lista", null, 404, "El paciente no existe.");
                return;
            }
        } else if ("crear".equals(modo)) {
            actual = vacio();
        }
        mostrar(solicitud, respuesta, sesion, actual == null ? "lista" : modo, actual, 200, "");
    }

    @Override
    protected void doPost(HttpServletRequest solicitud, HttpServletResponse respuesta)
            throws ServletException, IOException {
        HttpSession sesion = solicitud.getSession(false);
        solicitud.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (solicitud.getContentLengthLong() > 8192 || sesion == null
                || !SesionAcceso.token(sesion).equals(solicitud.getParameter("token"))) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST, "Formulario inválido o vencido.");
            return;
        }
        String modo = solicitud.getParameter("modo");
        if (!"crear".equals(modo) && !"editar".equals(modo) && !"eliminar".equals(modo)) {
            respuesta.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        int codigo = entero(solicitud.getParameter("codigo"));
        if ("eliminar".equals(modo)) {
            String resultado = catalogo.eliminar(codigo);
            if ("ok".equals(resultado)) {
                redirigir(solicitud, respuesta, "borrado");
            } else if ("enuso".equals(resultado)) {
                mostrar(solicitud, respuesta, sesion, "lista", null, 409,
                        "No se puede eliminar: el paciente tiene citas, atenciones u otros registros. Inactívalo en su lugar.");
            } else {
                mostrar(solicitud, respuesta, sesion, "lista", null, 404, "El paciente no existe.");
            }
            return;
        }

        Paciente anterior = "editar".equals(modo) ? catalogo.buscar(codigo) : null;
        if ("editar".equals(modo) && anterior == null) {
            mostrar(solicitud, respuesta, sesion, "lista", null, 404, "El paciente no existe.");
            return;
        }
        String tipo = texto(solicitud, "tipoDoc");
        String doc = vacioANulo(texto(solicitud, "numDoc"));
        Paciente paciente = new Paciente(codigo, anterior == null ? "" : anterior.getHistoria(), tipo, doc,
                texto(solicitud, "nombre"), texto(solicitud, "apellido"),
                vacioANulo(texto(solicitud, "fecNac")), texto(solicitud, "sexo"),
                vacioANulo(texto(solicitud, "direccion")), vacioANulo(texto(solicitud, "telefono")),
                vacioANulo(texto(solicitud, "email")), vacioANulo(texto(solicitud, "contacto")),
                vacioANulo(texto(solicitud, "telContacto")), "X".equals(tipo), texto(solicitud, "estado"),
                anterior == null ? "" : anterior.getFecReg());
        String error = validar(paciente);
        if (error != null) {
            mostrar(solicitud, respuesta, sesion, modo, paciente, 400, error);
            return;
        }
        if ("crear".equals(modo)) {
            if (catalogo.crear(paciente) == CatalogoPacientes.DOCUMENTO_REPETIDO) {
                mostrar(solicitud, respuesta, sesion, modo, paciente, 409, "Ya existe un paciente con ese documento.");
                return;
            }
            redirigir(solicitud, respuesta, "guardado");
            return;
        }
        String resultado = catalogo.editar(codigo, paciente);
        if ("ok".equals(resultado)) {
            redirigir(solicitud, respuesta, "guardado");
        } else if ("documento".equals(resultado)) {
            mostrar(solicitud, respuesta, sesion, modo, paciente, 409, "Ya existe otro paciente con ese documento.");
        } else {
            mostrar(solicitud, respuesta, sesion, "lista", null, 404, "El paciente no existe.");
        }
    }

    private static String validar(Paciente p) {
        if (!p.getTipoDoc().matches("[CPRX]")) {
            return "Selecciona el tipo de documento.";
        }
        String doc = p.getNumDoc();
        if (doc == null && !"X".equals(p.getTipoDoc())) {
            return "El número de documento es obligatorio (usa «Provisional» si no lo tiene).";
        }
        if (doc != null) {
            if ("C".equals(p.getTipoDoc())) {
                if (!PersonaServlet.cedulaValida(doc)) {
                    return "La cédula no es válida (10 dígitos, verificación módulo 10).";
                }
            } else if (!doc.matches("[A-Za-z0-9]{1,20}")) {
                return "El documento debe tener hasta 20 letras o números.";
            }
        }
        if (!p.getNombre().matches("[\\p{L}][\\p{L} .'-]{0,59}") || !p.getApellido().matches("[\\p{L}][\\p{L} .'-]{0,59}")) {
            return "Nombres y apellidos son obligatorios (solo letras, hasta 60 caracteres).";
        }
        if (!p.getSexo().matches("[MF]")) {
            return "Selecciona el sexo.";
        }
        if (p.getFecNac() != null) {
            try {
                LocalDate fecha = LocalDate.parse(p.getFecNac());
                if (fecha.isAfter(LocalDate.now()) || fecha.getYear() < 1900) {
                    return "La fecha de nacimiento no es válida.";
                }
            } catch (DateTimeParseException e) {
                return "La fecha de nacimiento no es válida.";
            }
        }
        if (p.getDireccion() != null && p.getDireccion().length() > 200) {
            return "La dirección admite hasta 200 caracteres.";
        }
        if ((p.getTelefono() != null && !p.getTelefono().matches("[0-9+ ()-]{5,15}"))
                || (p.getTelContacto() != null && !p.getTelContacto().matches("[0-9+ ()-]{5,15}"))) {
            return "Los teléfonos admiten de 5 a 15 dígitos (puede llevar + - ( ) y espacios).";
        }
        if (p.getEmail() != null && (p.getEmail().length() > 100 || !p.getEmail().matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+"))) {
            return "El correo electrónico no es válido.";
        }
        if (p.getContacto() != null && p.getContacto().length() > 100) {
            return "El nombre del contacto admite hasta 100 caracteres.";
        }
        if (!p.getEstado().matches("[AI]")) {
            return "Selecciona el estado.";
        }
        return null;
    }

    private static Paciente vacio() {
        return new Paciente(0, "", "C", null, "", "", null, "", null, null, null, null, null, false, "A", "");
    }

    private static String texto(HttpServletRequest s, String nombre) {
        String v = s.getParameter(nombre);
        return v == null ? "" : v.strip();
    }

    private static String vacioANulo(String v) {
        return v.isEmpty() ? null : v;
    }

    private static int entero(String texto) {
        try {
            return texto == null ? 0 : Integer.parseInt(texto.strip());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static void redirigir(HttpServletRequest solicitud, HttpServletResponse respuesta, String ok) {
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(HttpServletResponse.SC_SEE_OTHER);
        respuesta.setHeader("Location", solicitud.getContextPath() + RUTA + "?ok=" + URLEncoder.encode(ok, StandardCharsets.UTF_8));
    }

    private void mostrar(HttpServletRequest solicitud, HttpServletResponse respuesta, HttpSession sesion,
                         String modo, Paciente paciente, int estado, String error)
            throws ServletException, IOException {
        String q = solicitud.getParameter("q");
        solicitud.setAttribute("pacientes", catalogo.listar(q));
        solicitud.setAttribute("q", q == null ? "" : q);
        solicitud.setAttribute("paciente", paciente);
        solicitud.setAttribute("modo", modo);
        solicitud.setAttribute("error", error);
        String ok = solicitud.getParameter("ok");
        if ("guardado".equals(ok)) {
            solicitud.setAttribute("mensaje", "Paciente guardado.");
        } else if ("borrado".equals(ok)) {
            solicitud.setAttribute("mensaje", "Paciente eliminado.");
        }
        solicitud.setAttribute("token", SesionAcceso.token(sesion));
        respuesta.setHeader("Cache-Control", "no-store");
        respuesta.setStatus(estado);
        solicitud.getRequestDispatcher("/WEB-INF/frmpacientes.jsp").forward(solicitud, respuesta);
    }
}