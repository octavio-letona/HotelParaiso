package com.hotel.modelo;

import com.hotel.db.Conexion;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;


public class EmpleadoDAO {

    public List<Empleado> listarTodos() {
        List<Empleado> lista = new ArrayList<>();
        Connection con = Conexion.getInstancia();
        if (con == null) return lista;

        String sql = "{call sp_listar_empleado()}";
        try (CallableStatement cs = con.prepareCall(sql);
             ResultSet rs = cs.executeQuery()) {

            while (rs.next()) {
                Empleado e = new Empleado(
                    rs.getString("id_empleado"),
                    rs.getString("cargo"),
                    rs.getString("nombre")
                );
                lista.add(e);
            }
        } catch (SQLException ex) {
            System.err.println("Error al listar empleados: " + ex.getMessage());
        }
        return lista;
    }

    public List<Empleado> listarTodosSQL() {
        List<Empleado> lista = new ArrayList<>();
        Connection con = Conexion.getInstancia();
        if (con == null) return lista;

        String sql = "SELECT id_empleado, cargo, nombre FROM empleado ORDER BY nombre";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                lista.add(new Empleado(
                    rs.getString("id_empleado"),
                    rs.getString("cargo"),
                    rs.getString("nombre")
                ));
            }
        } catch (SQLException ex) {
            System.err.println("Error SQL directo: " + ex.getMessage());
        }
        return lista;
    }
}
