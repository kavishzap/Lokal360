-- Recipe for menu item c393027f-a050-4c01-8a1e-427254b6099c
-- Salade B42
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Jus de citron vert had no description on the sheet.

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
  ('Mesclun', 'g', 50, 'Lavé et essoré'),
  ('Roquette', 'g', 15, 'Lavée et essorée'),
  ('Marlin fumé', 'g', 60, 'En fines tranches'),
  ('Cœur de palmiste', 'g', 45, 'Taillé en rondelles ou tronçons'),
  ('Mangue fraîche', 'g', 75, 'Épluchée et taillée en dés ou lamelles'),
  ('Tomates cerises', 'g', 40, 'Coupées en deux'),
  ('Avocat', 'g', 60, 'Taillé en lamelles'),
  ('Pickles d''oignons rouges', 'g', 15, 'Égouttés'),
  ('Noix de cajou', 'g', 15, 'Torréfiées'),
  ('Huile d''olive', 'g', 15, 'Pour la vinaigrette passion'),
  ('Fruit de la passion', 'g', 10, 'Pulpe fraîche pour la vinaigrette'),
  ('Jus de citron vert', 'ml', 5, '');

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
select 'c393027f-a050-4c01-8a1e-427254b6099c', i.id, r.quantity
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
where id = 'c393027f-a050-4c01-8a1e-427254b6099c';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'c393027f-a050-4c01-8a1e-427254b6099c'
order by i.name;
