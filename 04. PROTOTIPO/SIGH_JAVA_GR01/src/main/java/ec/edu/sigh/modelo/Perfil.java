package ec.edu.sigh.modelo;

public record Perfil(String codigo, String descripcion) {
    public String getCodigo() {
        return codigo;
    }

    public String getDescripcion() {
        return descripcion;
    }
}