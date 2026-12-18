-- Crear y confirmar previamente el usuario admin@eventgo.test en Supabase Auth.
BEGIN;

ALTER TABLE public.eventos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.asistentes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.entradas ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.eventos, public.asistentes, public.entradas FROM anon;

GRANT SELECT, INSERT, UPDATE, DELETE
ON public.eventos, public.asistentes, public.entradas
TO authenticated;

GRANT USAGE, SELECT
ON SEQUENCE public.eventos_id_seq, public.asistentes_id_seq, public.entradas_id_seq
TO authenticated;

DO $$
DECLARE
    administrador UUID;
    tabla TEXT;
BEGIN
    SELECT id INTO administrador
    FROM auth.users
    WHERE email = 'admin@eventgo.test';

    IF administrador IS NULL THEN
        RAISE EXCEPTION 'No existe el usuario administrador';
    END IF;

    FOREACH tabla IN ARRAY ARRAY['eventos', 'asistentes', 'entradas']
    LOOP
        EXECUTE FORMAT(
            'CREATE POLICY acceso_administrador
             ON public.%I FOR ALL TO authenticated
             USING (auth.uid() = %L::uuid)
             WITH CHECK (auth.uid() = %L::uuid)',
            tabla, administrador, administrador
        );
    END LOOP;
END $$;

REVOKE UPDATE ON public.entradas FROM authenticated;

REVOKE EXECUTE ON FUNCTION public.vender_entradas(BIGINT, BIGINT, INTEGER, NUMERIC)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.vender_entradas(BIGINT, BIGINT, INTEGER, NUMERIC)
TO authenticated;

COMMIT;
