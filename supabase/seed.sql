-- =============================================================================
-- MotoKm - Datos iniciales opcionales para catálogo (Talleres y Repuestos)
-- Ejecutar después de schema.sql en el SQL Editor de Supabase.
-- =============================================================================

insert into public.workshops (name, city, category, address, phone, rating, has_parts, open_now, status)
values
  ('MotoCenter HP', 'Ciudad de México', 'Mecánica general', 'Av. Insurgentes Sur 1420', '+52 55 1234 5678', 4.8, true, true, 'Verificado'),
  ('Taller Especializado Yamaha', 'Ciudad de México', 'Concesionario y taller', 'Calle Durango 88', '+52 55 9876 5432', 4.9, true, true, 'Verificado'),
  ('Refacciones & Frenos El Pistón', 'Ciudad de México', 'Solo refaccionaría', 'Calzada de Tlalpan 504', '+52 55 4567 8901', 4.6, true, false, 'Verificado');

with inserted_parts as (
  insert into public.spare_parts (name, category, compatibility, stock)
  values
    ('Pastillas de freno sinterizadas', 'Frenos', 'Yamaha R6 (2017-2023)', 'En stock'),
    ('Aceite 10W-40 4T Sintético 1L', 'Motor', 'Universal multimarca', 'En stock'),
    ('Bujía NGK Laser Iridium CR9EIA-9', 'Motor', 'Yamaha R6 / R1 / MT-09', 'En stock'),
    ('Cadena DID 525VX3 Gold 120L', 'Transmisión', 'Motos deportivas 600cc+', 'Bajo pedido')
  returning id, name
)
insert into public.store_offers (part_id, store_name, price, distance, in_stock, rating)
select id, 'MotoStore Insurgentes', 650, '1.2 km', true, 4.9 from inserted_parts where name = 'Pastillas de freno sinterizadas'
union all
select id, 'Refacciones Express', 690, '2.5 km', true, 4.7 from inserted_parts where name = 'Pastillas de freno sinterizadas'
union all
select id, 'Lubricentro Central', 280, '0.8 km', true, 4.8 from inserted_parts where name = 'Aceite 10W-40 4T Sintético 1L'
union all
select id, 'MotoCenter HP', 295, '1.2 km', true, 4.9 from inserted_parts where name = 'Aceite 10W-40 4T Sintético 1L'
union all
select id, 'Refaccionaria El Pistón', 240, '3.1 km', true, 4.6 from inserted_parts where name = 'Bujía NGK Laser Iridium CR9EIA-9'
union all
select id, 'Racing Parts MX', 1850, '5.2 km', true, 4.9 from inserted_parts where name = 'Cadena DID 525VX3 Gold 120L';
