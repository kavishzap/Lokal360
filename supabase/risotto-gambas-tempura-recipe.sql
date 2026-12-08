-- Recipe for menu item a2a1da36-b853-48e7-98e1-f7a961c0793b
-- Risotto crémeux aux gambas tempura
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Huile au citron vert had no description on the sheet.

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
  ('Gambas', 'g', 140, 'Décortiquées en laissant la queue, incisées'),
  ('Riz à risotto (Arborio/Carnaroli)', 'g', 80, 'Non lavé'),
  ('Légumes de saison', 'g', 60, 'Taillés en brunoise ou petits morceaux'),
  ('Farine tempura', 'g', 30, 'Pour la pâte à frire'),
  ('Parmesan râpé', 'g', 25, 'Pour lier le risotto (mantecatura)'),
  ('Oignon', 'g', 20, 'Finement ciselé'),
  ('Beurre doux', 'g', 15, 'Froid, coupé en dés pour le montage'),
  ('Eau gazeuse glacée', 'ml', 45, 'Pour préparer la pâte tempura'),
  ('Vin blanc', 'ml', 30, 'Sec, pour déglacer le riz'),
  ('Huile au citron vert', 'ml', 10, '');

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
select 'a2a1da36-b853-48e7-98e1-f7a961c0793b', i.id, r.quantity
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
where id = 'a2a1da36-b853-48e7-98e1-f7a961c0793b';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'a2a1da36-b853-48e7-98e1-f7a961c0793b'
order by i.name;
