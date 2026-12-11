package ec.edu.sigh.modelo;

public final class Especialidad {
    private final int codigo;
    private final String nombre;
    private final String estado;
    private final int profesionales;

    public Especialidad(int codigo, String nombre, String estado, int profesionales) {
        this.codigo = codigo;
        this.nombre = nombre;
        this.estado = estado;
        this.profesionales = profesionales;
    }

    public int getCodigo() {
        return codigo;
    }

    public String getNombre() {
        return nombre;
    }

    public String getEstado() {
        return estado;
    }

    public int getProfesionales() {
        return profesionales;
    }
    
}

