-- Recipe for menu item d4b6bf16-10a3-4d6c-95d9-e2fae59198a0
-- Carpaccio de saumon aux agrumes & pickles d’oignons rouges
--
-- Creates units g, ml and PM when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Fleur de sel was "PM" (pour mémoire). Quantity must be a number, so it is stored as 1.

begin;

insert into public.measurement_units (name, abbreviation)
select v.name, v.abbreviation
from (
  values
    ('Gram', 'g'),
    ('Millilitre', 'ml'),
    ('Pour mémoire', 'PM')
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
  ('Filet de saumon', 'g', 90, 'Sans peau ni arêtes, tranché très finement'),
  ('Agrumes (citron vert et orange)', 'ml', 15, 'Jus frais (et zestes) pour la marinade'),
  ('Oignons rouges', 'g', 20, 'Préparés en pickles'),
  ('Huile d''olive', 'ml', 15, 'Pour la marinade / finition'),
  ('Baies roses', 'g', 2, 'Légèrement concassées'),
  ('Coriandre fraîche', 'g', 4, 'Effeuillée'),
  ('Fleur de sel', 'PM', 1, 'Pour mémoire');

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
select 'd4b6bf16-10a3-4d6c-95d9-e2fae59198a0', i.id, r.quantity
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
where id = 'd4b6bf16-10a3-4d6c-95d9-e2fae59198a0';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'd4b6bf16-10a3-4d6c-95d9-e2fae59198a0'
order by i.name;
