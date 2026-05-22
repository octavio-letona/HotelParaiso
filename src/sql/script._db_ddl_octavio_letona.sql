-- octavio letona
drop database if exists ht4db_in4cm;
create database if not exists ht4db_in4cm;
use ht4db_in4cm;

create table cliente(
    dpi bigint primary key,
    nombre varchar(100) not null,
    nacionalidad varchar(100) not null,
    telefono varchar(15)
);

create table empleado(
    id_empleado varchar(50) primary key,
    cargo varchar(20),
    nombre varchar(100)
);

create table estado_reserva(
    id_estado int not null primary key auto_increment,
    descripcion varchar(50) not null
);

create table detalle_habitacion(
    id_tipo_habitacion int not null primary key auto_increment,
    descripcion varchar(50) not null
);

create table habitacion (
    num_habitacion varchar(8) primary key,
    id_tipo_habitacion int,
    piso int,
    precio_noche decimal(10,2),
    constraint fk_tipo_habitacion foreign key (id_tipo_habitacion) references detalle_habitacion(id_tipo_habitacion)
);

create table reserva(
    id_reserva int primary key auto_increment,
    fecha_inicio datetime,
    fecha_fin datetime,
    dpi bigint,
    num_habitacion varchar(8),
    id_empleado varchar(50),
    id_estado int,
    constraint fk_cliente foreign key (dpi) references cliente(dpi),
    constraint fk_habitacion foreign key (num_habitacion) references habitacion(num_habitacion),
    constraint fk_empleado foreign key (id_empleado) references empleado(id_empleado),
    constraint fk_estado foreign key (id_estado) references estado_reserva(id_estado)
);

insert into cliente (dpi, nombre, nacionalidad, telefono) values
(3001456780101, 'carlos manuel rodas', 'guatemalteca', '5544-3322'),
(2987554320101, 'ana sofía lópez', 'guatemalteca', '4433-2211'),
(1234567890101, 'john smith', 'estadounidense', '5566-7788'),
(4567890120101, 'maria jimenez', 'mexicana', '3322-1100'),
(9876543210101, 'roberto gómez', 'salvadoreña', '9988-7766');

insert into empleado (id_empleado, cargo, nombre) values
('emp01', 'recepcionista', 'marta quiñonez'),
('emp02', 'gerente', 'pedro alcantara'),
('emp03', 'recepcionista', 'lucia mendez'),
('emp04', 'limpieza', 'juan perez'),
('emp05', 'mantenimiento', 'jose cano');

insert into estado_reserva (descripcion) values
('confirmada'),
('pendiente'),
('cancelada'),
('en curso'),
('finalizada');

insert into detalle_habitacion (descripcion) values
('sencilla'),
('doble'),
('suite'),
('deluxe'),
('presidencial');

insert into habitacion (num_habitacion, id_tipo_habitacion, piso, precio_noche) values
('101', 1, 1, 150.00),
('202', 2, 2, 250.00),
('305', 3, 3, 500.00),
('410', 4, 4, 750.00),
('501', 5, 5, 1200.00);

