-- Recipe for menu item 0443cc51-37c6-47d3-bcc6-f66506926e11
-- Tagliatelles au vindaye de poisson
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Coriandre / Thym had no description on the sheet.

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
  ('Filet de poisson dorade', 'g', 150, 'Sans peau ni arêtes, coupé en morceaux'),
  ('Tagliatelles', 'g', 100, 'Pâtes fraîches ou sèches'),
  ('Tomates cerises', 'g', 50, 'Coupées en deux'),
  ('Oignon rouge', 'g', 30, 'Émincé finement'),
  ('Ail frais', 'g', 15, 'Émincé ou écrasé'),
  ('Gingembre frais', 'g', 15, 'Râpé ou en julienne fine'),
  ('Graines de moutarde', 'g', 10, 'Entières'),
  ('Piment vert', 'g', 5, 'Émincé selon le goût'),
  ('Curcuma en poudre', 'g', 3, 'Épice principale du vindaye'),
  ('Vinaigre blanc', 'ml', 30, 'Pour déglacer et aciduler le vindaye'),
  ('Huile végétale', 'ml', 30, 'Pour saisir le poisson et les épices'),
  ('Coriandre / Thym', 'g', 5, '');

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
select '0443cc51-37c6-47d3-bcc6-f66506926e11', i.id, r.quantity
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
where id = '0443cc51-37c6-47d3-bcc6-f66506926e11';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '0443cc51-37c6-47d3-bcc6-f66506926e11'
order by i.name;
