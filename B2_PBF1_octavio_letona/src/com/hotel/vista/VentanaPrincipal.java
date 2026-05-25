package com.hotel.vista;

import com.hotel.db.Conexion;
import com.hotel.modelo.Empleado;
import com.hotel.modelo.EmpleadoDAO;

import javax.swing.*;
import javax.swing.table.DefaultTableModel;
import javax.swing.table.DefaultTableCellRenderer;
import java.awt.*;
import java.awt.event.*;
import java.util.List;

public class VentanaPrincipal extends JFrame {

    private JTable          tabla;
    private DefaultTableModel modeloTabla;
    private JButton         btnCargar;
    private JButton         btnLimpiar;
    private JLabel          lblEstado;
    private JLabel          lblConteo;


    public VentanaPrincipal() {
        initComponentes();
        cargarDatos();          
    }

    private void initComponentes() {
        setTitle("Sistema Hotel – Empleados  |  ht4db_in4cm  |  Octavio Letona 2026097");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(750, 500);
        setLocationRelativeTo(null);
        setResizable(true);

        JPanel pnlTitulo = new JPanel(new BorderLayout());
        pnlTitulo.setBackground(new Color(33, 97, 140));
        pnlTitulo.setBorder(BorderFactory.createEmptyBorder(12, 16, 12, 16));

        JLabel lblTitulo = new JLabel("Listado de Empleados");
        lblTitulo.setFont(new Font("Segoe UI", Font.BOLD, 20));
        lblTitulo.setForeground(Color.WHITE);

        JLabel lblSub = new JLabel("Base de datos: ht4db_in4cm  •  Tabla: empleado");
        lblSub.setFont(new Font("Segoe UI", Font.PLAIN, 12));
        lblSub.setForeground(new Color(200, 220, 240));

        pnlTitulo.add(lblTitulo, BorderLayout.NORTH);
        pnlTitulo.add(lblSub,   BorderLayout.SOUTH);

        String[] columnas = {"ID Empleado", "Nombre", "Cargo"};
        modeloTabla = new DefaultTableModel(columnas, 0) {
            @Override public boolean isCellEditable(int r, int c) { return false; }
        };

        tabla = new JTable(modeloTabla);
        tabla.setFont(new Font("Segoe UI", Font.PLAIN, 13));
        tabla.setRowHeight(28);
        tabla.getTableHeader().setFont(new Font("Segoe UI", Font.BOLD, 13));
        tabla.getTableHeader().setBackground(new Color(52, 152, 219));
        tabla.getTableHeader().setForeground(Color.WHITE);
        tabla.setSelectionBackground(new Color(174, 214, 241));
        tabla.setGridColor(new Color(220, 220, 220));
        tabla.setShowVerticalLines(true);


        DefaultTableCellRenderer centrado = new DefaultTableCellRenderer();
        centrado.setHorizontalAlignment(SwingConstants.CENTER);
        tabla.getColumnModel().getColumn(0).setCellRenderer(centrado);
        tabla.getColumnModel().getColumn(2).setCellRenderer(centrado);
        tabla.getColumnModel().getColumn(0).setPreferredWidth(110);
        tabla.getColumnModel().getColumn(1).setPreferredWidth(280);
        tabla.getColumnModel().getColumn(2).setPreferredWidth(160);
        tabla.setDefaultRenderer(Object.class, new javax.swing.table.DefaultTableCellRenderer() {
            @Override
            public Component getTableCellRendererComponent(JTable t, Object v,
                    boolean sel, boolean foc, int row, int col) {
                super.getTableCellRendererComponent(t, v, sel, foc, row, col);
                if (!sel) setBackground(row % 2 == 0 ? Color.WHITE : new Color(240, 248, 255));
                if (col == 0 || col == 2) setHorizontalAlignment(SwingConstants.CENTER);
                else setHorizontalAlignment(SwingConstants.LEFT);
                return this;
            }
        });

        JScrollPane scroll = new JScrollPane(tabla);
        scroll.setBorder(BorderFactory.createEmptyBorder(8, 12, 0, 12));

        btnCargar  = new JButton("↻  Recargar");
        btnLimpiar = new JButton("✕  Limpiar");

        estilizarBoton(btnCargar,  new Color(39, 174, 96),  Color.WHITE);
        estilizarBoton(btnLimpiar, new Color(192, 57, 43),  Color.WHITE);

        btnCargar.addActionListener(e -> cargarDatos());
        btnLimpiar.addActionListener(e -> {
            modeloTabla.setRowCount(0);
            lblConteo.setText("Registros: 0");
            lblEstado.setText("Tabla limpiada.");
        });

        JPanel pnlBotones = new JPanel(new FlowLayout(FlowLayout.RIGHT, 10, 8));
        pnlBotones.setBorder(BorderFactory.createEmptyBorder(0, 12, 0, 12));
        pnlBotones.add(btnCargar);
        pnlBotones.add(btnLimpiar);

        JPanel pnlStatus = new JPanel(new BorderLayout());
        pnlStatus.setBorder(BorderFactory.createCompoundBorder(
            BorderFactory.createMatteBorder(1, 0, 0, 0, new Color(200, 200, 200)),
            BorderFactory.createEmptyBorder(4, 12, 4, 12)
        ));
        pnlStatus.setBackground(new Color(245, 245, 245));

        lblEstado = new JLabel("Listo.");
        lblEstado.setFont(new Font("Segoe UI", Font.PLAIN, 11));
        lblEstado.setForeground(new Color(80, 80, 80));

        lblConteo = new JLabel("Registros: 0");
        lblConteo.setFont(new Font("Segoe UI", Font.BOLD, 11));
        lblConteo.setForeground(new Color(33, 97, 140));

        pnlStatus.add(lblEstado,  BorderLayout.WEST);
        pnlStatus.add(lblConteo,  BorderLayout.EAST);

        setLayout(new BorderLayout());
        add(pnlTitulo,  BorderLayout.NORTH);
        add(scroll,     BorderLayout.CENTER);

        JPanel pnlSur = new JPanel(new BorderLayout());
        pnlSur.add(pnlBotones, BorderLayout.NORTH);
        pnlSur.add(pnlStatus,  BorderLayout.SOUTH);
        add(pnlSur, BorderLayout.SOUTH);
    }

    private void cargarDatos() {
        modeloTabla.setRowCount(0);
        lblEstado.setText("Conectando a ht4db_in4cm…");

        EmpleadoDAO dao  = new EmpleadoDAO();
        List<Empleado> lista = dao.listarTodos();

        if (lista.isEmpty()) {
            lista = dao.listarTodosSQL();
        }

        for (Empleado e : lista) {
            modeloTabla.addRow(new Object[]{
                e.getIdEmpleado(),
                e.getNombre(),
                e.getCargo()
            });
        }

        int total = lista.size();
        lblConteo.setText("Registros: " + total);
        lblEstado.setText(total > 0
            ? " " + total + " empleados cargados correctamente."
            : "  No se encontraron registros. Verifica la conexión o carga el script SQL.");
    }

    private void estilizarBoton(JButton btn, Color bg, Color fg) {
        btn.setBackground(bg);
        btn.setForeground(fg);
        btn.setFont(new Font("Segoe UI", Font.BOLD, 13));
        btn.setFocusPainted(false);
        btn.setBorderPainted(false);
        btn.setPreferredSize(new Dimension(130, 34));
        btn.setCursor(Cursor.getPredefinedCursor(Cursor.HAND_CURSOR));
    }

    public static void main(String[] args) {
 
        try {
            UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
        } catch (Exception ex) {
   
        }

        SwingUtilities.invokeLater(() -> {
            new VentanaPrincipal().setVisible(true);
        });
    }
}
