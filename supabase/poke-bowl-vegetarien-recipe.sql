-- Recipe for menu item 44746ce5-2abc-45c0-9e5e-1f642677ff21
-- Poke Bowl Végétarien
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
  ('Riz à sushi', 'g', 70, 'Rincé, cuit et assaisonné'),
  ('Tofu', 'g', 100, 'Coupé en dés réguliers'),
  ('Sauce soja', 'ml', 10, 'Pour mariner le tofu et assaisonner'),
  ('Huile', 'ml', 5, 'Pour poêler le tofu'),
  ('Concombre', 'g', 45, 'Coupé en demi-rondelles ou dés'),
  ('Carottes', 'g', 45, 'Râpées ou en julienne'),
  ('Chou rouge', 'g', 40, 'Finement émincé'),
  ('Pois mangetout', 'g', 15, 'Blanchis et émincés'),
  ('Graines de sésame', 'g', 3, 'Torréfiées pour le dressage'),
  ('Jus de citron vert', 'ml', 8, 'Pour la vinaigrette'),
  ('Huile de sésame', 'ml', 3, 'Pour la vinaigrette'),
  ('Ananas', 'g', 40, 'Frais, coupé en dés'),
  ('Avocat', 'g', 40, 'Tranché en lamelles'),
  ('Tomates cerises', 'g', 30, 'Coupées en deux'),
  ('Feuille de wonton', 'g', 5, 'Frite en chips croustillantes'),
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
select '44746ce5-2abc-45c0-9e5e-1f642677ff21', i.id, r.quantity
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
where id = '44746ce5-2abc-45c0-9e5e-1f642677ff21';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '44746ce5-2abc-45c0-9e5e-1f642677ff21'
order by i.name;
