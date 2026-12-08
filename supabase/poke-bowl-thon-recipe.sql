-- Recipe for menu item b4e46969-d2eb-428a-91e8-50f8d5926895
-- Poke Bowl Thon
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Gingembre confit had no description on the sheet.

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
  ('Riz à sushi', 'g', 70, 'Cuit et assaisonné'),
  ('Filet de thon frais', 'g', 120, 'Qualité sashimi, taillé en cubes'),
  ('Sauce soja', 'ml', 10, 'Pour mariner le thon'),
  ('Gingembre frais', 'g', 3, 'Râpé pour la marinade'),
  ('Concombre', 'g', 40, 'Taillé en dés ou demi-rondelles'),
  ('Carottes', 'g', 40, 'Râpées ou en julienne'),
  ('Chou rouge', 'g', 40, 'Émincé finement'),
  ('Graines de sésame', 'g', 3, 'Torréfiées pour la finition'),
  ('Jus de citron vert', 'ml', 8, 'Pour l''assaisonnement'),
  ('Huile de sésame', 'ml', 3, 'Pour la marinade du thon'),
  ('Ananas', 'g', 40, 'Taillé en dés'),
  ('Avocat', 'g', 40, 'Taillé en lamelles'),
  ('Wonton', 'g', 5, 'Frit en lamelles croustillantes'),
  ('Tomates cerises', 'g', 30, 'Coupées en deux'),
  ('Mangetout', 'g', 15, 'Blanchis et émincés'),
  ('Gingembre confit', 'g', 5, '');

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
select 'b4e46969-d2eb-428a-91e8-50f8d5926895', i.id, r.quantity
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
where id = 'b4e46969-d2eb-428a-91e8-50f8d5926895';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'b4e46969-d2eb-428a-91e8-50f8d5926895'
order by i.name;
