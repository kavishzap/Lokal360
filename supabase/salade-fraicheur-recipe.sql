-- Recipe for menu item 2a7dbd46-0c0b-470d-9883-0c6221cc38d5
-- Salade fraîcheur
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Moutarde de Dijon had no description on the sheet.

begin;

insert into public.measurement_units (name, abbreviation)
select v.name, v.abbreviation
from (
  values
    ('Gram', 'g'),
    ('Millilitre', 'ml')
) as v(name, abbreviation)
where not exists (
  select 1
  from public.measurement_units u
  where lower(btrim(u.abbreviation)) = lower(v.abbreviation)
)
and not exists (
  select 1
  from public.measurement_units u
  where lower(btrim(u.name)) = lower(v.name)
);

create temporary table recipe_lines (
  name text not null,
  unit_abbr text not null,
  quantity numeric(14,3) not null,
  description text not null
) on commit drop;

insert into recipe_lines (name, unit_abbr, quantity, description)
values
  ('Mesclun', 'g', 65, 'Lavé et essoré'),
  ('Jambon fumé', 'g', 50, 'En fines tranches ou chiffonnade'),
  ('Pastèque', 'g', 90, 'Épépinée et taillée en cubes ou billes'),
  ('Concombre', 'g', 45, 'Lavé et taillé en demi-rondelles ou rubans'),
  ('Tomates cerises', 'g', 40, 'Coupées en deux'),
  ('Avocat', 'g', 60, 'Épluché et taillé en lamelles ou cubes'),
  ('Noix de cajou torréfiées', 'g', 15, 'Concassées'),
  ('Huile d''olive', 'ml', 15, 'Pour la vinaigrette'),
  ('Vinaigre de cidre', 'ml', 7, 'Pour la vinaigrette'),
  ('Miel', 'g', 5, 'Pour la vinaigrette'),
  ('Moutarde de Dijon', 'g', 3, '');

insert into public.ingredients (name, description, unit_id)
select r.name, r.description, u.id
from recipe_lines r
join lateral (
  select id
  from public.measurement_units u
  where lower(btrim(u.abbreviation)) = lower(r.unit_abbr)
  order by u.created_at
  limit 1
) u on true
where not exists (
  select 1
  from public.ingredients i
  where lower(btrim(i.name)) = lower(btrim(r.name))
);

insert into public.menu_item_ingredients (menu_item_id, ingredient_id, quantity)
select '2a7dbd46-0c0b-470d-9883-0c6221cc38d5', i.id, r.quantity
from recipe_lines r
join lateral (
  select id
  from public.ingredients i
  where lower(btrim(i.name)) = lower(btrim(r.name))
  order by i.created_at
  limit 1
) i on true
on conflict (menu_item_id, ingredient_id) do update
set quantity = excluded.quantity;

update public.menu_items
set updated_at = now()
where id = '2a7dbd46-0c0b-470d-9883-0c6221cc38d5';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '2a7dbd46-0c0b-470d-9883-0c6221cc38d5'
order by i.name;
