# B2 – Proyecto Bimestre Fase 1
**Octavio Javier Letona – 2026097**

---

## Descripción
Aplicación Java Swing que se conecta a la base de datos MySQL `ht4db_in4cm`
y muestra el contenido completo de la tabla **`empleado`** (tabla independiente).

---

## Estructura del proyecto
```
B2_PBF1_octavio_letona_2026097/
├── src/
│   └── com/hotel/
│       ├── db/
│       │   └── Conexion.java          ← Singleton de conexión JDBC
│       ├── modelo/
│       │   ├── Empleado.java          ← POJO / modelo
│       │   └── EmpleadoDAO.java       ← Acceso a datos (SP + SQL directo)
│       └── vista/
│           └── VentanaPrincipal.java  ← Ventana Swing con JTable
├── lib/
│   └── mysql-connector-j-8.0.33.jar  ← ⚠ DEBES COLOCARLO AQUÍ (ver paso 2)
├── nbproject/
│   ├── project.xml
│   └── project.properties
├── manifest.mf
└── README.md
```

---

## Pasos para abrir en NetBeans

### 1. Cargar el script SQL
Abre MySQL Workbench (o tu cliente preferido) y ejecuta:
```
B2_PBF1_octavio_letona_2026097.sql
```
Esto crea la base de datos `ht4db_in4cm` con todas sus tablas y datos.

### 2. Agregar el driver MySQL (JDBC)
Descarga el conector desde:
- https://dev.mysql.com/downloads/connector/j/
- Elige *"Platform Independent"* → descarga el ZIP → extrae el `.jar`

Coloca el archivo `mysql-connector-j-X.X.X.jar` en la carpeta **`lib/`** del proyecto.

### 3. Abrir en NetBeans
1. **File → Open Project** → selecciona la carpeta del proyecto.
2. Clic derecho en el proyecto → **Properties → Libraries**.
3. Haz clic en **Add JAR/Folder** → selecciona el `.jar` dentro de `lib/`.
4. Acepta y cierra.

### 4. Configurar la conexión (si es necesario)
Edita `src/com/hotel/db/Conexion.java`:
```java
private static final String USER = "root";   // tu usuario MySQL
private static final String PASS = "";        // tu contraseña MySQL
```

### 5. Ejecutar
Clic derecho en el proyecto → **Run Project** (o `F6`).

---

## Tabla mostrada: `empleado`
| Campo        | Tipo         | Descripción              |
|--------------|-------------|--------------------------|
| id_empleado  | VARCHAR(50) | Clave primaria           |
| cargo        | VARCHAR(50) | Puesto del empleado      |
| nombre       | VARCHAR(100)| Nombre completo          |

La aplicación usa el stored procedure `sp_listar_empleado()` definido en el script SQL.
Si el SP no está disponible, automáticamente ejecuta un `SELECT` directo.

---

## Tecnologías usadas
- Java SE 8+ con Swing
- JDBC + MySQL Connector/J 8.x
- Patrón Singleton (conexión) y DAO (acceso a datos)
- Stored Procedures de MySQL
