-- Recipe for menu item 242e3645-d885-4867-886d-e556fe62c74d
-- Penne au poulet grillé & parmesan
--
-- Creates units g, ml and PM when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Sel / Poivre was "PM" (pour mémoire). Quantity must be a number, so it is stored as 1.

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
  ('Blanc de poulet', 'g', 160, 'Assaisonné et grillé, puis émincé'),
  ('Penne', 'g', 100, 'Pâtes sèches'),
  ('Crème liquide cuisson', 'ml', 80, 'Pour la sauce crémeuse'),
  ('Parmesan râpé', 'g', 30, 'Pour la sauce et le dressage'),
  ('Tomates confites', 'g', 30, 'Émincées'),
  ('Roquette fraîche', 'g', 15, 'Lavée et essorée'),
  ('Huile d''olive', 'ml', 10, 'Pour la cuisson'),
  ('Pois mangetout', 'g', 15, 'Émincés et blanchis'),
  ('Ail', 'g', 5, 'Haché finement'),
  ('Sel / Poivre', 'PM', 1, 'Pour mémoire');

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
select '242e3645-d885-4867-886d-e556fe62c74d', i.id, r.quantity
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
where id = '242e3645-d885-4867-886d-e556fe62c74d';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '242e3645-d885-4867-886d-e556fe62c74d'
order by i.name;
