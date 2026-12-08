-- Recipe for menu item cb307883-2a90-4ca8-9178-b0298157776a
-- Souris d’agneau confite
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Thym / Romarin had no description on the sheet.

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
  ('Souris d''agneau', 'g', 380, 'Parée'),
  ('Pommes de terre', 'g', 150, 'Pour purée ou garniture fondante'),
  ('Légumes de saison', 'g', 80, 'Garniture d''accompagnement'),
  ('Oignon, carotte, céleri', 'g', 40, 'Garniture aromatique (mirepoix)'),
  ('Beurre doux', 'g', 25, 'Pour la purée et montage du jus'),
  ('Concentré de tomate', 'g', 15, 'Pour pincer les sucs'),
  ('Ail frais', 'g', 10, 'En chemise ou écrasé'),
  ('Vin rouge', 'ml', 50, 'Pour déglacer'),
  ('Lait liquide', 'ml', 30, 'Pour détendre la purée de pommes de terre'),
  ('Huile de cuisson', 'ml', 15, 'Pour colorer la viande'),
  ('Thym / Romarin', 'g', 5, '');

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
select 'cb307883-2a90-4ca8-9178-b0298157776a', i.id, r.quantity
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
where id = 'cb307883-2a90-4ca8-9178-b0298157776a';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = 'cb307883-2a90-4ca8-9178-b0298157776a'
order by i.name;
