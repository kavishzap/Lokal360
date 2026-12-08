-- Recipe for menu item 5d0a56f5-f850-4436-abd5-f889381e4767
-- Salmi de cerf
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Sel et poivre noir had no description on the sheet.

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
  ('Viande de cerf', 'g', 180, 'Coupée en cubes réguliers'),
  ('Vin rouge', 'ml', 80, 'Pour la marinade'),
  ('Oignon', 'g', 50, 'Émincé'),
  ('Pâte d''ail et gingembre', 'g', 12, 'Mixée finement'),
  ('Tomates fraîches', 'g', 60, 'Concassées'),
  ('Épices entières (clou de girofle, cannelle, poivre noir)', 'g', 6, 'Pour la marinade et cuisson'),
  ('Thym frais', 'g', 6, 'Effeuillé ou en branche'),
  ('Huile végétale', 'ml', 15, 'Pour saisir la viande'),
  ('Riz Basmati', 'g', 80, 'Lavé et égoutté'),
  ('Lentilles noires', 'g', 40, 'Triées et rincées'),
  ('Tomates, oignons, piment', 'g', 10, 'Ciselés pour la garniture/satini'),
  ('Concentré de tomate', 'g', 10, 'Pour lier la sauce/lentilles'),
  ('Achard de légumes', 'g', 40, 'Condiment d''accompagnement'),
  ('Sel et poivre noir', 'g', 3, '');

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
select '5d0a56f5-f850-4436-abd5-f889381e4767', i.id, r.quantity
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
where id = '5d0a56f5-f850-4436-abd5-f889381e4767';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '5d0a56f5-f850-4436-abd5-f889381e4767'
order by i.name;
