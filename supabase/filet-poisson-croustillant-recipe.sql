-- Recipe for menu item fd81eb85-22b6-438c-9f74-40edbd1adaf6
-- Filet de poisson croustillant
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- The sheet listed a gross weight and a net weight. The net weight is stored.
-- Option B was 0 g, so it is not included. Quantity must be greater than zero.
-- The subtotal row is not an ingredient.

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
  ('White fish fillet (catch of the day, boneless)', 'g', 100, 'Pin-boned, 1–2 child-sized goujons/fillet'),
  ('All-purpose flour (for dredging)', 'g', 15, 'Lightly seasoned'),
  ('Whole egg (beaten)', 'g', 25, '~1/2 large egg'),
  ('Panko / fine breadcrumbs', 'g', 30, 'Crispy breading'),
  ('Frying oil (net absorption)', 'ml', 15, 'Neutral vegetable oil at 180°C'),
  ('Lemon wedge (garnish)', 'g', 10, 'Seedless wedge on the side'),
  ('Option A: Homemade fries (default side)', 'g', 110, '9mm sticks, double-cooked crisp');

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
select 'fd81eb85-22b6-438c-9f74-40edbd1adaf6', i.id, r.quantity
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
where id = 'fd81eb85-22b6-438c-9f74-40edbd1adaf6';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'fd81eb85-22b6-438c-9f74-40edbd1adaf6'
order by i.name;
