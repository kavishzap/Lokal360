-- Recipe for menu item 37b66adf-e99e-4eef-b40f-084ac83dd8b6
-- Curry poulet & crevettes
--
-- Creates units g, ml, PM and pièce when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Sel et poivre was "PM" (pour mémoire). Quantity must be a number, so it is stored as 1.
-- Lentilles noires had no description on the sheet.

begin;

insert into public.measurement_units (name, abbreviation)
select v.name, v.abbreviation
from (
  values
    ('Gram', 'g'),
    ('Millilitre', 'ml'),
    ('Pour mémoire', 'PM'),
    ('Pièce', 'pièce')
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
  ('Cuisse de poulet', 'g', 120, 'Désossée et coupée en morceaux'),
  ('Crevettes', 'g', 80, 'Décortiquées et déveinées'),
  ('Lait de coco', 'ml', 120, 'Pour lier et adoucir le curry'),
  ('Poudre de curry', 'g', 10, 'Mélange curry mauricien'),
  ('Oignons', 'g', 40, 'Émincés'),
  ('Ail et gingembre', 'g', 10, 'Mixés en pâte'),
  ('Tomate fraîche', 'g', 50, 'Concassée'),
  ('Huile végétale', 'ml', 15, 'Pour la cuisson'),
  ('Feuilles de curry fraîches (caripoulé)', 'g', 3, 'Entières'),
  ('Achard de légumes', 'g', 40, 'Condiment d''accompagnement'),
  ('Riz Basmati', 'g', 80, 'Lavé et égoutté'),
  ('Farata', 'pièce', 1, 'Réchauffé au moment du service'),
  ('Sel et poivre', 'PM', 1, 'Assaisonnement selon besoin'),
  ('Curcuma', 'g', 10, 'Pour colorer et parfumer'),
  ('Lentilles noires', 'g', 40, '');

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
select '37b66adf-e99e-4eef-b40f-084ac83dd8b6', i.id, r.quantity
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
where id = '37b66adf-e99e-4eef-b40f-084ac83dd8b6';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '37b66adf-e99e-4eef-b40f-084ac83dd8b6'
order by i.name;
