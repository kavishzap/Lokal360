-- Recipe for menu item 7c27dd33-f4ee-47fc-ae0b-08760a49311a
-- Burrata tropicale B42
--
-- Creates unit g when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Huile d'olive was listed with unit ml and no quantity, so it is not included.

begin;

insert into public.measurement_units (name, abbreviation)
select v.name, v.abbreviation
from (
  values
    ('Gram', 'g')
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
  ('Burrata fraîche', 'g', 125, 'Égouttée, à température ambiante'),
  ('Tomates cerises', 'g', 70, 'Lavées et coupées en deux'),
  ('Roquette fraîche', 'g', 15, 'Lavée et essorée'),
  ('Basilic', 'g', 20, 'Feuilles fraîches (pistou ou ciselé)'),
  ('Noix de cajou', 'g', 12, 'Torréfiées et concassées'),
  ('Pain de campagne', 'g', 35, 'Tranché et toasté');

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
select '7c27dd33-f4ee-47fc-ae0b-08760a49311a', i.id, r.quantity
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
where id = '7c27dd33-f4ee-47fc-ae0b-08760a49311a';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '7c27dd33-f4ee-47fc-ae0b-08760a49311a'
order by i.name;
