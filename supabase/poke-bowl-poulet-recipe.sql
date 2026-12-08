-- Recipe for menu item 1cca70f4-2c34-4f81-918f-705e01369f07
-- Poke Bowl Poulet
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Wonton had no description on the sheet.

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
  ('Filet de poulet', 'g', 130, 'Mariné, grillé/laqué et tranché'),
  ('Concombre', 'g', 40, 'Taillé en dés ou demi-rondelles'),
  ('Carottes', 'g', 40, 'Râpées ou en julienne'),
  ('Chou rouge', 'g', 40, 'Émincé finement'),
  ('Mangetout', 'g', 15, 'Blanchis et émincés'),
  ('Graines de sésame', 'g', 3, 'Pour la finition'),
  ('Sauce soja', 'ml', 15, 'Pour le laquage du poulet'),
  ('Mirin', 'ml', 8, 'Pour le laquage teriyaki'),
  ('Sucre brun', 'g', 5, 'Pour caraméliser la sauce'),
  ('Ail et gingembre frais', 'g', 2, 'Hachés finement pour la marinade'),
  ('Avocat', 'g', 40, 'Taillé en lamelles'),
  ('Ananas', 'g', 40, 'Taillé en dés'),
  ('Tomates cerises', 'g', 30, 'Coupées en deux'),
  ('Gingembre confit', 'g', 5, 'Pour le service'),
  ('Wonton', 'g', 5, '');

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
select '1cca70f4-2c34-4f81-918f-705e01369f07', i.id, r.quantity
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
where id = '1cca70f4-2c34-4f81-918f-705e01369f07';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '1cca70f4-2c34-4f81-918f-705e01369f07'
order by i.name;
