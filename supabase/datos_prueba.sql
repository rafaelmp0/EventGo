BEGIN;

INSERT INTO public.eventos
(nombre, descripcion, categoria, fecha, ubicacion, aforo_maximo, precio)
VALUES
('Foro Creativo 2026', 'Encuentro de diseño y creatividad',
'Diseño', '2026-10-24 10:00:00+02', 'Madrid', 200, 25.00),
('Concierto en la Azotea', 'Concierto de música en directo',
'Música', '2026-10-28 20:30:00+01', 'Madrid', 150, 35.00),
('Taller de Fotografía', 'Curso práctico de fotografía',
'Taller', '2026-11-05 11:00:00+01', 'Valencia', 25, 20.00),
('Encuentro de Diseño', 'Conferencias sobre diseño de interfaces',
'Diseño', '2026-11-12 18:00:00+01', 'Sevilla', 100, 15.00),
('Taller de Programación', 'Introducción a la programación',
'Taller', '2026-11-20 10:00:00+01', 'Málaga', 3, 10.00);

INSERT INTO public.asistentes (nombre, apellidos, email)
VALUES
('Olga', 'Moreno', 'olga@ejemplo.test'),
('Fermín', 'García', 'fermin@ejemplo.test'),
('Rafael', 'Monge', 'rafael@ejemplo.test'),
('Juan', 'López', 'juan@ejemplo.test'),
('María', 'Sánchez', 'maria@ejemplo.test');

INSERT INTO public.entradas
(evento_id, asistente_id, fecha_compra, precio_base, descuento)
SELECT e.id, a.id, v.fecha_compra::TIMESTAMPTZ, e.precio, v.descuento
FROM (VALUES
    ('Foro Creativo 2026', 'olga@ejemplo.test', '2026-10-01 10:00:00+02', 10),
    ('Foro Creativo 2026', 'fermin@ejemplo.test', '2026-10-02 10:00:00+02', 0),
    ('Foro Creativo 2026', 'rafael@ejemplo.test', '2026-10-03 10:00:00+02', 15),
    ('Concierto en la Azotea', 'juan@ejemplo.test', '2026-10-04 10:00:00+02', 0),
    ('Concierto en la Azotea', 'maria@ejemplo.test', '2026-10-05 10:00:00+02', 20),
    ('Taller de Fotografía', 'olga@ejemplo.test', '2026-10-06 10:00:00+02', 0),
    ('Taller de Fotografía', 'fermin@ejemplo.test', '2026-10-07 10:00:00+02', 10),
    ('Encuentro de Diseño', 'rafael@ejemplo.test', '2026-10-08 10:00:00+02', 5),
    ('Taller de Programación', 'juan@ejemplo.test', '2026-10-09 10:00:00+02', 0),
    ('Taller de Programación', 'maria@ejemplo.test', '2026-10-10 10:00:00+02', 10)
) AS v(evento, email, fecha_compra, descuento)
JOIN public.eventos e ON e.nombre = v.evento
JOIN public.asistentes a ON a.email = v.email;

COMMIT;
