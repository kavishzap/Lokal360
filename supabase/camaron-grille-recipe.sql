-- Recipe for menu item adf1c718-111a-4627-adde-69b2178caa36
-- Camaron grillé, riz créole
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Huile végétale had no description on the sheet.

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
  ('Gros camarons', 'g', 220, 'Fendus sur le dos et déveinés'),
  ('Riz Basmati', 'g', 80, 'Lavé et égoutté'),
  ('Légumes croquants de saison', 'g', 80, 'Taillés et sautés'),
  ('Beurre doux', 'g', 25, 'Pour la sauce et finition'),
  ('Oignon', 'g', 15, 'Finement ciselé'),
  ('Tomate', 'g', 15, 'Concassée en petits dés'),
  ('Persil', 'g', 5, 'Frais, haché'),
  ('Ciboulette', 'g', 5, 'Fraîche, ciselée'),
  ('Thym', 'g', 5, 'Frais, effeuillé'),
  ('Ail', 'g', 5, 'Haché finement'),
  ('Gingembre', 'g', 5, 'Haché finement'),
  ('Crème liquide', 'ml', 40, 'Pour la sauce crémeuse'),
  ('Jus de citron', 'ml', 5, 'Frais pressé'),
  ('Huile végétale', 'ml', 10, '');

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
select 'adf1c718-111a-4627-adde-69b2178caa36', i.id, r.quantity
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
where id = 'adf1c718-111a-4627-adde-69b2178caa36';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'adf1c718-111a-4627-adde-69b2178caa36'
order by i.name;
