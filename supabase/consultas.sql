-- 1. Buscar eventos por nombre
SELECT * FROM public.eventos
WHERE nombre ILIKE '%Taller%';

-- 2. Filtrar por categoría
SELECT * FROM public.eventos
WHERE categoria = 'Diseño';

-- 3. Ordenar por precio de mayor a menor
SELECT * FROM public.eventos
ORDER BY precio DESC;

-- 4. Consultar entradas relacionadas con eventos y asistentes
SELECT en.id, e.nombre AS evento,
       a.nombre || ' ' || a.apellidos AS asistente,
       en.fecha_compra, en.importe_final
FROM public.entradas en
JOIN public.eventos e ON e.id = en.evento_id
JOIN public.asistentes a ON a.id = en.asistente_id
ORDER BY en.id;

-- 5. Combinar búsqueda, filtro y ordenación
SELECT * FROM public.eventos
WHERE nombre ILIKE '%Taller%' AND categoria = 'Taller'
ORDER BY precio ASC;

-- Estadísticas: entradas, ingresos y ocupación global
SELECT COUNT(*) AS entradas_vendidas,
       COALESCE(SUM(importe_final), 0) AS ingresos,
       COALESCE(ROUND(COUNT(*) * 100.0 /
            NULLIF((SELECT SUM(aforo_maximo) FROM public.eventos), 0), 2), 0)
            AS ocupacion_porcentaje
FROM public.entradas;

-- Aforo disponible e ingresos por evento
SELECT e.id, e.nombre, e.aforo_maximo,
       COUNT(en.id) AS vendidas,
       e.aforo_maximo - COUNT(en.id) AS disponibles,
       COALESCE(SUM(en.importe_final), 0) AS ingresos
FROM public.eventos e
LEFT JOIN public.entradas en ON en.evento_id = e.id
GROUP BY e.id, e.nombre, e.aforo_maximo
ORDER BY vendidas DESC;
