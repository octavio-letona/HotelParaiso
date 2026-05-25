package com.hotel.modelo;
public class Empleado {
    private String idEmpleado;
    private String cargo;
    private String nombre;
    public Empleado() {}

    public Empleado(String idEmpleado, String cargo, String nombre) {
        this.idEmpleado = idEmpleado;
        this.cargo      = cargo;
        this.nombre     = nombre;
    }

    public String getIdEmpleado() { return idEmpleado; }
    public void   setIdEmpleado(String idEmpleado) { this.idEmpleado = idEmpleado; }

    public String getCargo() { return cargo; }
    public void   setCargo(String cargo) { this.cargo = cargo; }

    public String getNombre() { return nombre; }
    public void   setNombre(String nombre) { this.nombre = nombre; }

    @Override
    public String toString() {
        return "[" + idEmpleado + "] " + nombre + " – " + cargo;
    }
}
