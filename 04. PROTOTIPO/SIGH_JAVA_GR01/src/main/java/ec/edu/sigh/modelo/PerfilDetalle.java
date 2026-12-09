package ec.edu.sigh.modelo;

// Perfil para el mantenimiento: datos de xeper_perfi y cuántos usuarios/opciones lo usan hoy.
public final class PerfilDetalle {
    private final String codigo;
    private final String descripcion;
    private final String observacion;
    private final int usuarios;
    private final int opciones;

    public PerfilDetalle(String codigo, String descripcion, String observacion, int usuarios, int opciones) {
        this.codigo = codigo;
        this.descripcion = descripcion;
        this.observacion = observacion;
        this.usuarios = usuarios;
        this.opciones = opciones;
    }

    public String getCodigo() {
        return codigo;
    }

    public String getDescripcion() {
        return descripcion;
    }

    public String getObservacion() {
        return observacion;
    }

    public int getUsuarios() {
        return usuarios;
    }

    public int getOpciones() {
        return opciones;
    }

    public boolean isProtegido() {
        return CatalogoUsuarios.PERFIL_ADMIN.equals(codigo);
    }
}