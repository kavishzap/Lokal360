-- Recipe for menu item 22c88684-fd19-4597-9f9d-eb47c69022c3
-- Pâtes à la sauce de votre choix
--
-- Creates unit g when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- The sheet listed a gross weight and a net weight. The net weight is stored.
-- Option B was 0 ml, so it is not included. Quantity must be greater than zero.
-- The subtotal and waste-buffer rows are not ingredients.

begin;

insert into public.measurement_units (name, abbreviation)
select v.name, v.abbreviation
from (
  values
    ('Gram', 'g')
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
  ('Pasta of choice (penne, fusilli, spaghetti)', 'g', 65, 'Dry weight (~145g cooked al dente)'),
  ('Grated Parmesan cheese (garnish/finish)', 'g', 12, 'Finely grated'),
  ('Option A: Homemade tomato sauce (default)', 'g', 90, 'Plum tomato, mild onion, garlic, olive oil, basil');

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
select '22c88684-fd19-4597-9f9d-eb47c69022c3', i.id, r.quantity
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
where id = '22c88684-fd19-4597-9f9d-eb47c69022c3';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '22c88684-fd19-4597-9f9d-eb47c69022c3'
order by i.name;
