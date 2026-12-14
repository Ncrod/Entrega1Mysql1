/* TALLER EJERCICIO 2. BIBLIOTECA CAMPUS
   Nicolás Rodríguez Acevedo */


/*PARTE 1. DDL */

/* 1.1 Crear la base de datos y seleccionarla*/
drop database if exists biblioteca_campus;
create database biblioteca_campus;
use biblioteca_campus;

-- 1.2 Tablas autor y libro (autor primero, porque libro depende de ella)
create table autor(
    id_autor int auto_increment primary key not null,
    nombre varchar(100) not null,
    nacionalidad varchar(100) not null
);

create table libro(
    id_libro int primary key auto_increment not null,
    titulo varchar(255) not null,
    genero varchar(100) not null,
    anio year not null,
    id_autor int not null,
    foreign key (id_autor) references autor(id_autor)
        on update cascade
        on delete restrict
);

-- 1.3 Tabla socio SIN llave primaria y luego se agrega con ALTER TABLE
create table socio(
    id_socio int not null,
    nombre varchar(100) not null,
    programa varchar(100) not null,
    telefono varchar(10) not null
);

alter table socio add primary key (id_socio);

-- 1.4 Ampliar telefono a VARCHAR(15) para admitir el indicativo +57
alter table socio modify telefono varchar(15) not null;

-- 1.5 Agregar la columna ejemplares a libro (por defecto 1)
alter table libro add column ejemplares int default 1;

-- 1.6 Tabla prestamo (fecha_devolucion admite NULL y tiene dos FOREIGN KEY)
create table prestamo(
    id_prestamo int auto_increment primary key not null,
    id_libro int not null,
    id_socio int not null,
    fecha_prestamo date not null,
    fecha_devolucion date,
    foreign key (id_libro) references libro(id_libro),
    foreign key (id_socio) references socio(id_socio)
);

-- Verificación de la Parte 1
show tables;
describe autor;
describe libro;
describe socio;
describe prestamo;


/*PARTE 2. DML*/

-- 2.1 INSERT (orden: autor -> libro -> socio -> prestamo, por las FK)
insert into autor (id_autor, nombre, nacionalidad) values
    (1, 'Gabriel García Márquez', 'Colombiana'),
    (2, 'Julio Cortázar', 'Argentina'),
    (3, 'Isabel Allende', 'Chilena'),
    (4, 'Robert C. Martin', 'Estadounidense'),
    (5, 'Andrew Tanenbaum', 'Neerlandesa');

insert into libro (id_libro, titulo, genero, anio, id_autor, ejemplares) values
    (101, 'La mala hora', 'Novela', 1962, 1, 1),
    (102, 'Rayuela', 'Novela', 1963, 2, 2),
    (103, 'Cien años de soledad', 'Novela', 1967, 1, 3),
    (104, 'La casa de los espíritus', 'Novela', 1982, 3, 1),
    (105, 'El amor en los tiempos del cólera', 'Novela', 1985, 1, 3),
    (106, 'Crónica de una muerte anunciada', 'Novela', 1981, 1, 1),
    (107, 'Eva Luna', 'Novela', 1987, 3, 2),
    (108, 'Clean Code', 'Tecnología', 2008, 4, 4),
    (109, 'Sistemas operativos modernos', 'Tecnología', 1992, 5, 2);

insert into socio (id_socio, nombre, programa, telefono) values
    (1, 'Laura', 'Ingeniería de Sistemas', '3001112233'),
    (2, 'Carlos', 'Literatura', '3012223344'),
    (3, 'Marcela', 'Diseño Gráfico', '3023334455'),
    (4, 'Jorge', 'Ingeniería de Sistemas', '3104445566'),
    (5, 'Sofía', 'Psicología', '3115556677'),
    (6, 'Andrés', 'Administración', '3126667788');

-- NULL en fecha_devolucion = préstamo aún sin devolver
insert into prestamo (id_prestamo, id_libro, id_socio, fecha_prestamo, fecha_devolucion) values
    (1, 101, 1, '2026-09-01', '2026-09-10'),
    (2, 103, 3, '2026-09-05', '2026-09-20'),
    (3, 105, 1, '2026-10-02', NULL),
    (4, 108, 4, '2026-10-05', '2026-10-19'),
    (5, 102, 2, '2026-10-20', NULL),
    (6, 104, 5, '2026-10-22', '2026-11-02'),
    (7, 109, 6, '2026-10-25', '2026-11-05'),
    (8, 106, 3, '2026-11-03', NULL),
    (9, 108, 4, '2026-11-10', NULL),
    (10, 107, 2, '2026-11-01', '2026-11-12'),
    (11, 103, 5, '2026-11-18', NULL),
    (12, 101, 6, '2026-11-08', '2026-11-15');

-- Verificación del 2.1 (esperado: 5, 9, 6, 12)
select count(*) as autores from autor;
select count(*) as libros from libro;
select count(*) as socios from socio;
select count(*) as prestamos from prestamo;

-- 2.2 Carlos devolvió "Rayuela" el 2026-11-16 (préstamo 5)
update prestamo
set fecha_devolucion = '2026-11-16'
where id_prestamo = 5;

select * from prestamo where id_prestamo = 5;

-- 2.3 Jorge registró su teléfono +573186665544
update socio
set telefono = '+573186665544'
where id_socio = 4;

select * from socio where id_socio = 4;

/* 2.4 Un ejemplar más de cada libro de Tecnología, con una sola sentencia.
   Se desactiva el safe update mode solo para esta sentencia, porque
   el WHERE usa genero, que no es una columna llave. */
set sql_safe_updates = 0;

update libro
set ejemplares = ejemplares + 1
where genero = 'Tecnología';

set sql_safe_updates = 1;

select id_libro, titulo, ejemplares from libro where genero = 'Tecnología';

/* 2.5 Andrés (socio 6) se retira: primero sus préstamos y luego el socio.

   En este caso importa el ordenn, ya que 
   La tabla prestamo tiene una FOREIGN KEY hacia socio(id_socio).
   Si se borrara primero el socio, quedarían préstamos apuntando a un socio
   que ya no existe, y MySQL lo impide con el error 1451 para proteger la
   integridad referencial. Por eso primero se borran las filas hijas
   (prestamo) y después la fila padre (socio). */
delete from prestamo where id_socio = 6;
delete from socio where id_socio = 6;

select * from prestamo where id_socio = 6;  
select * from socio where id_socio = 6;     



/*PARTE 3. DQL*/

-- Q1 Libros publicados antes de 1980, del más antiguo al más reciente
select * from libro
where anio < 1980
order by anio asc;

-- Q2 Novelas publicadas en 1980 o después
select * from libro
where genero = 'Novela' and anio >= 1980;

-- Q3 Libros que no son novelas o que tienen 3 ejemplares o más
select * from libro
where not genero = 'Novela' or ejemplares >= 3;

-- Q4 Préstamos pendientes por devolver
select * from prestamo
where fecha_devolucion is null;

