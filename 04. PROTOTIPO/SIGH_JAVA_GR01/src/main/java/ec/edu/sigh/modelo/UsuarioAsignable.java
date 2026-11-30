package ec.edu.sigh.modelo;

// Usuario mostrado en las listas de asignación (el identificador visible es el login).
public record UsuarioAsignable(String login, String persona, String estado) {
    public String getLogin() {
        return login;
    }

    public String getPersona() {
        return persona;
    }

    public String getEstado() {
        return estado;
    }
}