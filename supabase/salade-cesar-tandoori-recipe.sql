-- Recipe for menu item 2db7d110-2648-4972-ac0b-45e88a8f6bfe
-- Salade façon César au poulet tandoori
--
-- Creates units g and ml when that abbreviation is not already there.
-- Creates each ingredient by name when it is not already there.
-- Attaches the ingredient and quantity to this menu item.
-- Ail frais had no description on the sheet.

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
  ('Laitue romaine', 'g', 50, 'Lavée, essorée et taillée en lanières'),
  ('Filet de poulet', 'g', 120, 'Mariné au tandoori puis grillé et émincé'),
  ('Yaourt nature', 'g', 15, 'Pour la marinade tandoori'),
  ('Épices tandoori', 'g', 3, 'Pour la marinade du poulet'),
  ('Œuf', 'g', 55, '1 pièce (œuf mollet ou dur)'),
  ('Copeaux de parmesan', 'g', 15, 'Taillés à l''économe'),
  ('Croûtons', 'g', 20, 'Pain doré à l''ail et à l''huile'),
  ('Mayonnaise', 'g', 10, 'Base pour la sauce César'),
  ('Jus de citron frais', 'ml', 4, 'Pour la sauce César'),
  ('Ail frais', 'g', 3, '');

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
select '2db7d110-2648-4972-ac0b-45e88a8f6bfe', i.id, r.quantity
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
where id = '2db7d110-2648-4972-ac0b-45e88a8f6bfe';

commit;

select
  i.name,
  u.abbreviation as unit,
  mii.quantity,
  i.description
from public.menu_item_ingredients mii
join public.ingredients i on i.id = mii.ingredient_id
join public.measurement_units u on u.id = i.unit_id
where mii.menu_item_id = '2db7d110-2648-4972-ac0b-45e88a8f6bfe'
order by i.name;
