-- Recipe for menu item 82757aa9-be8c-4b39-b103-6304ee86a24a
-- Linguine aux crevettes curry rouge & lait de coco
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Sauce poisson (nuoc-mâm) had no description on the sheet.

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
  ('Crevettes', 'g', 150, 'Décortiquées et déveinées'),
  ('Linguine', 'g', 100, 'Pâtes longues'),
  ('Lait de coco', 'ml', 80, 'Base de la sauce'),
  ('Pâte de curry rouge', 'g', 15, 'Selon l''intensité souhaitée'),
  ('Gingembre frais', 'g', 10, 'Râpé ou ciselé'),
  ('Ail frais', 'g', 5, 'Haché finement'),
  ('Basilic', 'g', 5, 'Frais, ciselé'),
  ('Huile végétale', 'ml', 10, 'Pour faire revenir les aromates'),
  ('Sauce poisson (nuoc-mâm)', 'ml', 5, '');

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
select '82757aa9-be8c-4b39-b103-6304ee86a24a', i.id, r.quantity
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
where id = '82757aa9-be8c-4b39-b103-6304ee86a24a';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '82757aa9-be8c-4b39-b103-6304ee86a24a'
order by i.name;
