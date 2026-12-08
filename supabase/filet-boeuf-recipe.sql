-- Recipe for menu item 956b7a90-619e-4346-a54a-2099d192a35b
-- Filet de bœuf grillé, sauce au choix
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Poivre vert had no description on the sheet.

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
  ('Filet de boeuf', 'g', 200, 'Paré et ficelé (tournedos)'),
  ('Patate douce', 'g', 150, 'En purée ou rôtie'),
  ('Légumes de saison', 'g', 80, 'Sautés au beurre'),
  ('Beurre doux', 'g', 20, 'Pour arroser la viande et la garniture'),
  ('Crème liquide', 'ml', 40, 'Base sauce poivre vert'),
  ('Huile d''olive', 'ml', 25, 'Pour la cuisson grill et chimichurri'),
  ('Persil / Coriandre', 'g', 10, 'Hachés (base sauce chimichurri)'),
  ('Vinaigre de vin rouge', 'ml', 10, 'Pour la sauce chimichurri'),
  ('Ail, piment, origan', 'g', 8, 'Aromates pour chimichurri'),
  ('Poivre vert', 'g', 8, '');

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
select '956b7a90-619e-4346-a54a-2099d192a35b', i.id, r.quantity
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
where id = '956b7a90-619e-4346-a54a-2099d192a35b';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '956b7a90-619e-4346-a54a-2099d192a35b'
order by i.name;
