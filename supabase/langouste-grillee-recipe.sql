-- Recipe for menu item fe818bbb-8531-4b3a-8bb1-f0b31cd20743
-- Langouste grillée aux saveurs mauriciennes
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Crème cuisson had no description on the sheet.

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
  ('Langouste', 'g', 600, 'Fendue en deux dans la longueur, nettoyée'),
  ('Riz Basmati', 'g', 80, 'Lavé et égoutté'),
  ('Légumes de saison', 'g', 70, 'Taillés et blanchis/sautés'),
  ('Beurre doux', 'g', 30, 'Pour le beurre aromatisé et montage'),
  ('Mangue mûre', 'g', 30, 'Coupée en brunoise (vierge/sauce)'),
  ('Tomate fraîche', 'g', 40, 'Épépinnée et coupée en dés'),
  ('Oignon', 'g', 25, 'Finement ciselé'),
  ('Huile végétale', 'ml', 25, 'Pour la cuisson grill et aromates'),
  ('Jus de citron jaune', 'ml', 20, 'Frais pressé'),
  ('Persil, coriandre, thym', 'g', 10, 'Frais, hachés finement'),
  ('Ail frais', 'g', 3, 'Haché finement'),
  ('Crème cuisson', 'ml', 40, '');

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
select 'fe818bbb-8531-4b3a-8bb1-f0b31cd20743', i.id, r.quantity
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
where id = 'fe818bbb-8531-4b3a-8bb1-f0b31cd20743';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'fe818bbb-8531-4b3a-8bb1-f0b31cd20743'
order by i.name;
