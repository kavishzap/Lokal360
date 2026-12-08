-- Recipe for menu item 280c9a09-3ff8-45d6-9629-16ebd1af447f
-- Nuggets de poulet croustillants
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- The sheet listed a gross weight and a net weight. The net weight is stored.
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
  ('Chicken breast (boneless, skinless)', 'g', 100, 'Trimmed, 5 uniform 20g pieces'),
  ('All-purpose flour (for dredging)', 'g', 15, 'Seasoned lightly with fine salt'),
  ('Whole egg (beaten, for breading)', 'g', 25, '~1/2 large egg beaten with 5 ml water'),
  ('Panko / fine breadcrumbs', 'g', 30, 'Golden crispy coating'),
  ('Potatoes (for homemade fries)', 'g', 110, 'Peeled, 9mm sticks, blanched'),
  ('Frying oil (net absorption)', 'ml', 20, 'Neutral vegetable oil at 180°C'),
  ('Mild ketchup / house dip (side)', 'g', 20, 'Served in small ramekin');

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
select '280c9a09-3ff8-45d6-9629-16ebd1af447f', i.id, r.quantity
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
where id = '280c9a09-3ff8-45d6-9629-16ebd1af447f';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '280c9a09-3ff8-45d6-9629-16ebd1af447f'
order by i.name;
