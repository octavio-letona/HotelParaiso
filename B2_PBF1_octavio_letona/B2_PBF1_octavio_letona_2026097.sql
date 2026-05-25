--  Proyecto de Bimestre - Fase 1
--  Por: Octavio Javier Letona 2026097


drop database if exists ht4db_in4cm;
create database if not exists ht4db_in4cm;
use ht4db_in4cm;

create table cliente (
    dpi         bigint        not null,
    nombre      varchar(100)  not null,
    nacionalidad varchar(100) not null,
    telefono    varchar(15),
    constraint pk_cliente primary key (dpi)
);

create table empleado (
    id_empleado varchar(50)  not null,
    cargo       varchar(50),
    nombre      varchar(100),
    constraint pk_empleado primary key (id_empleado)
);

create table estado_reserva (
    id_estado   int          not null auto_increment,
    descripcion varchar(50)  not null,
    constraint pk_estado_reserva primary key (id_estado)
);

create table detalle_habitacion (
    id_tipo_habitacion int         not null auto_increment,
    descripcion        varchar(50) not null,
    constraint pk_detalle_habitacion primary key (id_tipo_habitacion)
);

create table habitacion (
    num_habitacion     varchar(8)     not null,
    id_tipo_habitacion int            not null,
    piso               int            not null,
    precio_noche       decimal(10,2)  not null,
    constraint pk_habitacion        primary key (num_habitacion),
    constraint fk_tipo_habitacion   foreign key (id_tipo_habitacion)
        references detalle_habitacion (id_tipo_habitacion)
        on delete restrict
        on update cascade
);

create table reserva (
    id_reserva     int          not null auto_increment,
    fecha_inicio   datetime     not null,
    fecha_fin      datetime     not null,
    dpi            bigint       not null,
    num_habitacion varchar(8)   not null,
    id_empleado    varchar(50)  not null,
    id_estado      int          not null,
    constraint pk_reserva      primary key (id_reserva),
    constraint fk_cliente      foreign key (dpi)
        references cliente (dpi)
        on delete restrict
        on update cascade,
    constraint fk_habitacion   foreign key (num_habitacion)
        references habitacion (num_habitacion)
        on delete restrict
        on update cascade,
    constraint fk_empleado     foreign key (id_empleado)
        references empleado (id_empleado)
        on delete restrict
        on update cascade,
    constraint fk_estado       foreign key (id_estado)
        references estado_reserva (id_estado)
        on delete restrict
        on update cascade
);


delimiter //


create procedure sp_insertar_cliente (
    in p_dpi          bigint,
    in p_nombre       varchar(100),
    in p_nacionalidad varchar(100),
    in p_telefono     varchar(15)
)
begin
    if exists (select 1 from cliente where dpi = p_dpi) then
        signal sqlstate '45000'
            set message_text = 'Error: El DPI ya existe en la base de datos.';
    else
        insert into cliente (dpi, nombre, nacionalidad, telefono)
        values (p_dpi, p_nombre, p_nacionalidad, p_telefono);
    end if;
end //

-- Listar clientes
create procedure sp_listar_cliente ()
begin
    select * from cliente order by nombre;
end //

-- Actualizar cliente
create procedure sp_actualizar_cliente (
    in p_dpi          bigint,
    in p_nombre       varchar(100),
    in p_nacionalidad varchar(100),
    in p_telefono     varchar(15)
)
begin
    if not exists (select 1 from cliente where dpi = p_dpi) then
        signal sqlstate '45000'
            set message_text = 'Error: Cliente no encontrado.';
    else
        update cliente
        set nombre       = p_nombre,
            nacionalidad = p_nacionalidad,
            telefono     = p_telefono
        where dpi = p_dpi;
    end if;
end //

-- Eliminar cliente (verifica que no tenga reservas)
create procedure sp_eliminar_cliente (
    in p_dpi bigint
)
begin
    if not exists (select 1 from cliente where dpi = p_dpi) then
        signal sqlstate '45000'
            set message_text = 'Error: Cliente no encontrado.';
    elseif EXISTS (select 1 from reserva where dpi = p_dpi) then
        signal sqlstate '45000'
            set message_text = 'Error: No se puede eliminar, el cliente tiene reservas activas.';
    else
        delete from cliente where dpi = p_dpi;
    end if;
end //

create procedure sp_insertar_empleado (
    in p_id_empleado varchar(50),
    in p_cargo       varchar(50),
    in p_nombre      varchar(100)
)
begin
    if exists (select 1 from empleado where id_empleado = p_id_empleado) then
        signal sqlstate '45000'
            set message_text = 'Error: ID de empleado ya existe.';
    else
        insert into empleado (id_empleado, cargo, nombre)
        values (p_id_empleado, p_cargo, p_nombre);
    end if;
end //

create procedure sp_listar_empleado ()
begin
    select * from empleado order by nombre;
end //

create procedure sp_actualizar_empleado (
    in p_id_empleado varchar(50),
    in p_cargo       varchar(50),
    in p_nombre      varchar(100)
)
begin
    if not exists (select 1 from empleado where id_empleado = p_id_empleado) then
        signal sqlstate '45000'
            set message_text = 'Error: Empleado no encontrado.';
    else
        update empleado
        set cargo  = p_cargo,
            nombre = p_nombre
        where id_empleado = p_id_empleado;
    end if;
end //

create procedure sp_eliminar_empleado (
    in p_id_empleado varchar(50)
)
begin
    if not exists (select 1 from empleado where id_empleado = p_id_empleado) then
        signal sqlstate '45000'
            set message_text = 'Error: Empleado no encontrado.';
    elseif EXISTS (select 1 from reserva where id_empleado = p_id_empleado) then
        signal sqlstate '45000'
            set message_text = 'Error: No se puede eliminar, el empleado tiene reservas asignadas.';
    else
        delete from empleado where id_empleado = p_id_empleado;
    end if;
end //

create procedure sp_insertar_habitacion (
    in p_num_habitacion     varchar(8),
    in p_id_tipo_habitacion int,
    in p_piso               int,
    in p_precio_noche       decimal(10,2)
)
begin
    if not exists (select 1 from detalle_habitacion where id_tipo_habitacion = p_id_tipo_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: El tipo de habitacion no existe.';
    elseif EXISTS (select 1 from habitacion where num_habitacion = p_num_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: El numero de habitacion ya existe.';
    else
        insert into habitacion (num_habitacion, id_tipo_habitacion, piso, precio_noche)
        values (p_num_habitacion, p_id_tipo_habitacion, p_piso, p_precio_noche);
    end if;
end //

create procedure sp_listar_habitacion ()
begin
    select h.num_habitacion, dh.descripcion as tipo, h.piso, h.precio_noche
    from habitacion h
    inner join detalle_habitacion dh on h.id_tipo_habitacion = dh.id_tipo_habitacion
    order by h.piso, h.num_habitacion;
end //

create procedure sp_actualizar_habitacion (
    in p_num_habitacion     varchar(8),
    in p_id_tipo_habitacion int,
    in p_piso               int,
    in p_precio_noche       decimal(10,2)
)
begin
    if not exists (select 1 from habitacion where num_habitacion = p_num_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: Habitacion no encontrada.';
    elseif NOT EXISTS (select 1 from detalle_habitacion where id_tipo_habitacion = p_id_tipo_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: El tipo de habitacion no existe.';
    else
        update habitacion
        set id_tipo_habitacion = p_id_tipo_habitacion,
            piso               = p_piso,
            precio_noche       = p_precio_noche
        where num_habitacion = p_num_habitacion;
    end if;
end //

create procedure sp_eliminar_habitacion (
    in p_num_habitacion varchar(8)
)
begin
    if not exists (select 1 from habitacion where num_habitacion = p_num_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: Habitacion no encontrada.';
    elseif EXISTS (select 1 from reserva where num_habitacion = p_num_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: No se puede eliminar, la habitacion tiene reservas asociadas.';
    else
        delete from habitacion where num_habitacion = p_num_habitacion;
    end if;
end //

create procedure sp_insertar_reserva (
    in p_fecha_inicio   datetime,
    in p_fecha_fin      datetime,
    in p_dpi            bigint,
    in p_num_habitacion varchar(8),
    in p_id_empleado    varchar(50),
    in p_id_estado      int
)
begin
    if not exists (select 1 from cliente where dpi = p_dpi) then
        signal sqlstate '45000'
            set message_text = 'Error: El cliente (DPI) no existe.';
    elseif NOT EXISTS (select 1 from habitacion where num_habitacion = p_num_habitacion) then
        signal sqlstate '45000'
            set message_text = 'Error: La habitacion no existe.';
    elseif NOT EXISTS (select 1 from empleado where id_empleado = p_id_empleado) then
        signal sqlstate '45000'
            set message_text = 'Error: El empleado no existe.';
    elseif NOT EXISTS (select 1 from estado_reserva where id_estado = p_id_estado) then
        signal sqlstate '45000'
            set message_text = 'Error: El estado de reserva no existe.';
    else
        insert into reserva (fecha_inicio, fecha_fin, dpi, num_habitacion, id_empleado, id_estado)
        values (p_fecha_inicio, p_fecha_fin, p_dpi, p_num_habitacion, p_id_empleado, p_id_estado);
    end if;
end //

create procedure sp_listar_reserva ()
begin
    select
        r.id_reserva,
        r.fecha_inicio,
        r.fecha_fin,
        c.nombre       as cliente,
        h.num_habitacion,
        dh.descripcion as tipo_habitacion,
        e.nombre       as empleado,
        er.descripcion as estado
    from reserva r
    inner join cliente           c  on r.dpi            = c.dpi
    inner join habitacion        h  on r.num_habitacion = h.num_habitacion
    inner join detalle_habitacion dh on h.id_tipo_habitacion = dh.id_tipo_habitacion
    inner join empleado          e  on r.id_empleado    = e.id_empleado
    inner join estado_reserva    er on r.id_estado      = er.id_estado
    order by r.fecha_inicio DESC;
end //

create procedure sp_actualizar_reserva (
    in p_id_reserva     int,
    in p_fecha_inicio   datetime,
    in p_fecha_fin      datetime,
    in p_num_habitacion varchar(8),
    in p_id_empleado    varchar(50),
    in p_id_estado      int
)
begin
    if not exists (select 1 from reserva where id_reserva = p_id_reserva) then
        signal sqlstate '45000'
            set message_text = 'Error: Reserva no encontrada.';
    else
        update reserva
        set fecha_inicio   = p_fecha_inicio,
            fecha_fin      = p_fecha_fin,
            num_habitacion = p_num_habitacion,
            id_empleado    = p_id_empleado,
            id_estado      = p_id_estado
        where id_reserva = p_id_reserva;
    end if;
end //

create procedure sp_eliminar_reserva (
    in p_id_reserva int
)
begin
    if not exists (select 1 from reserva where id_reserva = p_id_reserva) then
        signal sqlstate '45000'
            set message_text = 'Error: Reserva no encontrada.';
    else
        delete from reserva where id_reserva = p_id_reserva;
    end if;
end //

delimiter ;

-- Vista 1: Reservas activas con detalle completo
create or replace view v_reservas_activas as
select
    r.id_reserva,
    c.dpi,
    c.nombre         as nombre_cliente,
    c.telefono,
    r.fecha_inicio,
    r.fecha_fin,
    h.num_habitacion,
    dh.descripcion   as tipo_habitacion,
    h.precio_noche,
    e.nombre         as nombre_empleado,
    er.descripcion   as estado
from reserva r
inner join cliente            c  on r.dpi            = c.dpi
inner join habitacion         h  on r.num_habitacion = h.num_habitacion
inner join detalle_habitacion dh on h.id_tipo_habitacion = dh.id_tipo_habitacion
inner join empleado           e  on r.id_empleado    = e.id_empleado
inner join estado_reserva     er on r.id_estado      = er.id_estado
where er.descripcion in ('confirmada', 'en curso');

create or replace view v_habitaciones_disponibles as
select
    h.num_habitacion,
    dh.descripcion as tipo,
    h.piso,
    h.precio_noche
from habitacion h
inner join detalle_habitacion dh on h.id_tipo_habitacion = dh.id_tipo_habitacion
where h.num_habitacion not in (
    select num_habitacion from reserva
    where id_estado in (
        select id_estado from estado_reserva where descripcion in ('confirmada', 'en curso')
    )
);

create or replace view v_historial_por_cliente as
select
    c.dpi,
    c.nombre as cliente,
    count(r.id_reserva) as total_reservas
from cliente c
left join reserva r on c.dpi = r.dpi
group by c.dpi, c.nombre;

create or replace view v_ingresos_por_tipo as
select
    dh.descripcion as tipo_habitacion,
    count(r.id_reserva) as total_reservas
from detalle_habitacion dh
left join habitacion h on dh.id_tipo_habitacion = h.id_tipo_habitacion
left join reserva r on h.num_habitacion = r.num_habitacion
group by dh.id_tipo_habitacion, dh.descripcion;


insert into detalle_habitacion (descripcion) values
('sencilla'),
('doble'),
('suite'),
('deluxe'),
('presidencial'),
('familiar'),
('junior suite'),
('penthouse'),
('accesible'),
('vista al mar'),
('vista a la montaña'),
('estudio'),
('loft'),
('bungalow'),
('cabaña'),
('villa'),
('económica'),
('superior'),
('ejecutiva'),
('romántica');

insert into estado_reserva (descripcion) values
('confirmada'),
('pendiente'),
('cancelada'),
('en curso'),
('finalizada'),
('no show'),
('en espera'),
('modificada'),
('prepagada'),
('cortesía'),
('bloqueada'),
('mantenimiento'),
('group hold'),
('checkin parcial'),
('checkout tardío'),
('reembolsada'),
('transferida'),
('upgrade aplicado'),
('early checkin'),
('late checkout');

insert into cliente (dpi, nombre, nacionalidad, telefono) values
(3001496780101, 'Carlos Manuel Rodas',    'guatemalteca',    '5544-3322'),
(2987554320101, 'Ana Sofía López',        'guatemalteca',    '4433-2211'),
(1234567890101, 'John Smith',             'estadounidense',  '5566-7788'),
(4567890120101, 'María Jiménez',          'mexicana',        '3322-1100'),
(9876543210101, 'Roberto Gómez',          'salvadoreña',     '9988-7766'),
(1122334455101, 'Luisa Fernanda Torres',  'colombiana',      '6677-8899'),
(2233445566101, 'Pierre Dupont',          'francesa',        '7788-9900'),
(3344556677101, 'Yuki Tanaka',            'japonesa',        '8899-0011'),
(4455667788101, 'Fatima Al-Hassan',       'emiratí',         '9900-1122'),
(5566778899101, 'Diego Armando Paz',      'guatemalteca',    '1011-2233'),
(6677889900101, 'Valentina Ríos',         'venezolana',      '2122-3344'),
(7788990011101, 'Kevin O\'Brien',         'irlandesa',       '3233-4455'),
(8899001122101, 'Chen Wei',               'china',           '4344-5566'),
(9900112233101, 'Ingrid Svensson',        'sueca',           '5455-6677'),
(1011223344101, 'Amara Diallo',           'senegalesa',      '6566-7788'),
(1121334455101, 'Marco Rossi',            'italiana',        '7677-8899'),
(2232445566101, 'Sofia Petrova',          'rusa',            '8788-9900'),
(3343556677101, 'Alejandro Morales',      'hondureña',       '9899-0011'),
(4454667788101, 'Isabella Martins',       'brasileña',       '0910-1122'),
(5565778899101, 'Emeka Obi',              'nigeriana',       '1021-2233');

insert into empleado (id_empleado, cargo, nombre) values
('emp01', 'recepcionista',  'Marta Quiñonez'),
('emp02', 'gerente',        'Pedro Alcántara'),
('emp03', 'recepcionista',  'Lucía Méndez'),
('emp04', 'limpieza',       'Juan Pérez'),
('emp05', 'mantenimiento',  'José Cano'),
('emp06', 'conserje',       'Elena Barrios'),
('emp07', 'chef',           'Rodrigo Salazar'),
('emp08', 'seguridad',      'Mario Fuentes'),
('emp09', 'recepcionista',  'Patricia Lima'),
('emp10', 'administrador',  'Fernando Vidal'),
('emp11', 'limpieza',       'Rosa Ajú'),
('emp12', 'mantenimiento',  'Óscar Ramírez'),
('emp13', 'botones',        'Andrés Solís'),
('emp14', 'sommelier',      'Camila Ortega'),
('emp15', 'spa terapeuta',  'Nadia Cruz'),
('emp16', 'recepcionista',  'Hugo Monterroso'),
('emp17', 'seguridad',      'Beatriz Ajanel'),
('emp18', 'chef asistente', 'Samuel Chacón'),
('emp19', 'gerente turno',  'Lorena Ixcot'),
('emp20', 'conserje',       'Daniel Toj');

insert into habitacion (num_habitacion, id_tipo_habitacion, piso, precio_noche) values
('101',  1,  1,  150.00),
('102',  2,  1,  250.00),
('103',  6,  1,  320.00),
('201',  1,  2,  150.00),
('202',  2,  2,  250.00),
('203',  3,  2,  500.00),
('204',  7,  2,  420.00),
('301',  4,  3,  750.00),
('302',  9,  3,  200.00),
('303',  12, 3,  300.00),
('401',  5,  4, 1200.00),
('402',  8,  4, 1800.00),
('403',  20, 4,  600.00),
('501',  5,  5, 1200.00),
('502',  8,  5, 2000.00),
('503',  16, 5, 3500.00),
('601',  13, 6,  450.00),
('602',  14, 6,  550.00),
('603',  11, 6,  480.00),
('604',  19, 6,  700.00);

insert into reserva (fecha_inicio, fecha_fin, dpi, num_habitacion, id_empleado, id_estado) values
('2025-01-05 14:00:00', '2025-01-08 12:00:00', 3001496780101, '101', 'emp01', 5),
('2025-01-10 14:00:00', '2025-01-13 12:00:00', 2987554320101, '202', 'emp03', 5),
('2025-01-15 14:00:00', '2025-01-17 12:00:00', 1234567890101, '203', 'emp01', 5),  
('2025-02-01 14:00:00', '2025-02-05 12:00:00', 4567890120101, '301', 'emp09', 5),
('2025-02-10 14:00:00', '2025-02-14 12:00:00', 9876543210101, '401', 'emp02', 5),
('2025-03-01 14:00:00', '2025-03-03 12:00:00', 1122334455101, '102', 'emp16', 1),
('2025-03-05 14:00:00', '2025-03-10 12:00:00', 2233445566101, '403', 'emp01', 1),
('2025-03-12 14:00:00', '2025-03-15 12:00:00', 3344556677101, '204', 'emp09', 4),
('2025-03-18 14:00:00', '2025-03-20 12:00:00', 4455667788101, '502', 'emp02', 2),
('2025-04-01 14:00:00', '2025-04-07 12:00:00', 5566778899101, '604', 'emp19', 1),
('2025-04-08 14:00:00', '2025-04-10 12:00:00', 6677889900101, '303', 'emp03', 1),
('2025-04-15 14:00:00', '2025-04-18 12:00:00', 7788990011101, '601', 'emp13', 5),
('2025-04-20 14:00:00', '2025-04-22 12:00:00', 8899001122101, '201', 'emp16', 5),
('2025-04-25 14:00:00', '2025-04-28 12:00:00', 9900112233101, '402', 'emp02', 3),
('2025-05-01 14:00:00', '2025-05-04 12:00:00', 1011223344101, '602', 'emp01', 1),
('2025-05-05 14:00:00', '2025-05-08 12:00:00', 1121334455101, '103', 'emp03', 4),
('2025-05-09 14:00:00', '2025-05-12 12:00:00', 2232445566101, '302', 'emp09', 1),
('2025-05-13 14:00:00', '2025-05-15 12:00:00', 3343556677101, '501', 'emp19', 2),
('2025-05-14 14:00:00', '2025-05-16 12:00:00', 4454667788101, '603', 'emp16', 4),
('2025-05-15 14:00:00', '2025-05-18 12:00:00', 5565778899101, '202', 'emp01', 1);


call sp_insertar_cliente(1001001010101, 'Héctor Juárez',    'guatemalteca',  '5001-0001');
call sp_insertar_cliente(1002002020101, 'Natalia Vásquez',  'costarricense', '5002-0002');
call sp_insertar_cliente(1003003030101, 'Tomás Herrera',    'panameña',      '5003-0003');
call sp_insertar_cliente(1004004040101, 'Rebeca Sandoval',  'nicaragüense',  '5004-0004');
call sp_insertar_cliente(1005005050101, 'Gabriel Estrada',  'guatemalteca',  '5005-0005');

call sp_insertar_empleado('emp21', 'recepcionista', 'Gloria Cux');
call sp_insertar_empleado('emp22', 'limpieza',      'Byron Tzoc');
call sp_insertar_empleado('emp23', 'seguridad',     'Mynor Batz');
call sp_insertar_empleado('emp24', 'botones',       'Heidy Choc');
call sp_insertar_empleado('emp25', 'chef',          'Ramiro Xol');

call sp_insertar_habitacion('701',  1, 7,  160.00);
call sp_insertar_habitacion('702',  2, 7,  260.00);
call sp_insertar_habitacion('703',  3, 7,  520.00);
call sp_insertar_habitacion('704', 17, 7,  100.00);
call sp_insertar_habitacion('705', 18, 7,  380.00);

call sp_insertar_reserva('2025-06-01 14:00:00', '2025-06-05 12:00:00', 1001001010101, '701', 'emp21', 1);
call sp_insertar_reserva('2025-06-06 14:00:00', '2025-06-08 12:00:00', 1002002020101, '702', 'emp01', 2);
call sp_insertar_reserva('2025-06-10 14:00:00', '2025-06-12 12:00:00', 1003003030101, '703', 'emp22', 1);
call sp_insertar_reserva('2025-06-15 14:00:00', '2025-06-17 12:00:00', 1004004040101, '704', 'emp21', 4);
call sp_insertar_reserva('2025-06-20 14:00:00', '2025-06-25 12:00:00', 1005005050101, '705', 'emp02', 1);

select * from v_reservas_activas;
select * from v_habitaciones_disponibles;
select * from v_historial_por_cliente order by total_reservas desc;
select * from v_ingresos_por_tipo order by total_reservas desc;
