-- ============================================================
-- Vista pública de CARGA OPERATIVA del equipo (solo lectura)
-- RPC security-definer: no expone tablas ni ánimo personal/laboral.
-- Devuelve el mes ABIERTO (o el más reciente) con recursos y designación.
-- ============================================================
create or replace function kb_carga_publica()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  with m as (
    select * from kb_months order by cerrado asc, id desc limit 1
  )
  select jsonb_build_object(
    'mes',              (select nombre from m),
    'fecha',            (select fecha from m),
    'cuentas_real',     (select cuentas_real from m),
    'cuentas_obj',      (select cuentas_obj from m),
    'ratio_total_real', (select ratio_total_real from m),
    'ratio_total_obj',  (select ratio_total_obj from m),
    'recursos', coalesce((
      select jsonb_agg(jsonb_build_object(
        'nombre',       r.nombre,
        'cuentas_real', r.cuentas_real,
        'cuentas_obj',  r.cuentas_obj,
        'clientes',     r.clientes,
        'orden',        r.orden
      ) order by r.orden)
      from kb_resources r, m where r.month_id = m.id
    ), '[]'::jsonb)
  );
$$;

-- Acceso anónimo (link público, sin login)
grant execute on function kb_carga_publica() to anon;
grant execute on function kb_carga_publica() to authenticated;
