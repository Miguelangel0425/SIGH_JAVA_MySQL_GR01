package ec.edu.sigh.modelo;

public final class Paciente {
    private final int codigo;
    private final String historia;
    private final String tipoDoc;
    private final String numDoc;
    private final String nombre;
    private final String apellido;
    private final String fecNac;
    private final String sexo;
    private final String direccion;
    private final String telefono;
    private final String email;
    private final String contacto;
    private final String telContacto;
    private final boolean provisional;
    private final String estado;
    private final String fecReg;

    public Paciente(int codigo, String historia, String tipoDoc, String numDoc, String nombre, String apellido,
                    String fecNac, String sexo, String direccion, String telefono, String email,
                    String contacto, String telContacto, boolean provisional, String estado, String fecReg) {
        this.codigo = codigo;
        this.historia = historia;
        this.tipoDoc = tipoDoc;
        this.numDoc = numDoc;
        this.nombre = nombre;
        this.apellido = apellido;
        this.fecNac = fecNac;
        this.sexo = sexo;
        this.direccion = direccion;
        this.telefono = telefono;
        this.email = email;
        this.contacto = contacto;
        this.telContacto = telContacto;
        this.provisional = provisional;
        this.estado = estado;
        this.fecReg = fecReg;
    }

    public int getCodigo() { return codigo; }
    public String getHistoria() { return historia; }
    public String getTipoDoc() { return tipoDoc; }
    public String getNumDoc() { return numDoc; }
    public String getNombre() { return nombre; }
    public String getApellido() { return apellido; }
    public String getFecNac() { return fecNac; }
    public String getSexo() { return sexo; }
    public String getDireccion() { return direccion; }
    public String getTelefono() { return telefono; }
    public String getEmail() { return email; }
    public String getContacto() { return contacto; }
    public String getTelContacto() { return telContacto; }
    public boolean isProvisional() { return provisional; }
    public String getEstado() { return estado; }
    public String getFecReg() { return fecReg; }

    public String getNombreCompleto() {
        return apellido + " " + nombre;
    }

    public String getTipoDocTexto() {
        return switch (tipoDoc == null ? "" : tipoDoc) {
            case "C" -> "Cédula";
            case "P" -> "Pasaporte";
            case "R" -> "Refugiado";
            case "X" -> "Provisional";
            default -> "";
        };
    }
}