-- MIVO canonical robot/avatar catalog
-- Seeds only catalog definitions (not users, friends, rooms, messages, or ownership).
-- Idempotent by the unique asset_key; safe to re-apply.

-- Ether's robot is a layered avatar. Keep every layer canonical in Supabase so
-- equipment can represent one selected item per layer without local mock state.
alter table public.avatar_items drop constraint if exists avatar_items_category_check;
alter table public.avatar_equipment drop constraint if exists avatar_equipment_category_check;
alter table public.avatar_items
  add constraint avatar_items_category_check check (category = any (array[
    'character'::text, 'hat'::text, 'headphones'::text, 'glasses'::text,
    'expression'::text, 'background'::text, 'frame'::text,
    'body'::text, 'skin'::text, 'face'::text, 'head'::text, 'glass'::text,
    'outfit'::text, 'ant'::text, 'fx'::text, 'bg'::text
  ]));
alter table public.avatar_equipment
  add constraint avatar_equipment_category_check check (category = any (array[
    'character'::text, 'hat'::text, 'headphones'::text, 'glasses'::text,
    'expression'::text, 'background'::text, 'frame'::text,
    'body'::text, 'skin'::text, 'face'::text, 'head'::text, 'glass'::text,
    'outfit'::text, 'ant'::text, 'fx'::text, 'bg'::text
  ]));

insert into public.avatar_items (name, category, asset_key, price, active, is_plus_only)
values
  ('نعناع', 'body', 'robot/body/mint', 0, true, false),
  ('مرجان', 'body', 'robot/body/coral', 150, true, false),
  ('عسلي', 'body', 'robot/body/honey', 150, true, false),
  ('أزرق', 'body', 'robot/body/blue', 200, true, false),
  ('ليلكي', 'body', 'robot/body/lilac', 200, true, false),
  ('وردي', 'body', 'robot/body/pink', 200, true, false),
  ('ليموني', 'body', 'robot/body/lime', 250, true, false),
  ('لؤلؤي', 'body', 'robot/body/white', 300, true, false),
  ('جرافيت', 'body', 'robot/body/graph', 300, true, false),
  ('ذهبي', 'body', 'robot/body/gold', 900, true, false),
  ('سادة', 'skin', 'robot/skin/none', 0, true, false),
  ('مخطط', 'skin', 'robot/skin/stripes', 120, true, false),
  ('منقط', 'skin', 'robot/skin/dots', 120, true, false),
  ('شطرنج', 'skin', 'robot/skin/checker', 150, true, false),
  ('متعرج', 'skin', 'robot/skin/zigzag', 150, true, false),
  ('نجوم', 'skin', 'robot/skin/stars', 200, true, false),
  ('قلوب', 'skin', 'robot/skin/hearts', 200, true, false),
  ('تمويه', 'skin', 'robot/skin/camo', 350, true, false),
  ('دوائر', 'skin', 'robot/skin/circuit', 450, true, false),
  ('لهب', 'skin', 'robot/skin/flames', 600, true, false),
  ('مجرة', 'skin', 'robot/skin/galaxy', 750, true, false),
  ('مبتسم', 'face', 'robot/face/happy', 0, true, false),
  ('غمزة', 'face', 'robot/face/wink', 100, true, false),
  ('مندهش', 'face', 'robot/face/wow', 100, true, false),
  ('نعسان', 'face', 'robot/face/sleepy', 100, true, false),
  ('حب', 'face', 'robot/face/love', 150, true, false),
  ('كول', 'face', 'robot/face/cool', 200, true, false),
  ('غاضب', 'face', 'robot/face/angry', 150, true, false),
  ('عيون نجوم', 'face', 'robot/face/starry', 300, true, false),
  ('بدون', 'head', 'robot/head/none', 0, true, false),
  ('كاب', 'head', 'robot/head/cap', 250, true, false),
  ('طاقية', 'head', 'robot/head/beanie', 300, true, false),
  ('قرون', 'head', 'robot/head/horns', 400, true, false),
  ('أرنب', 'head', 'robot/head/bunny', 350, true, false),
  ('شيف', 'head', 'robot/head/chef', 350, true, false),
  ('هالة', 'head', 'robot/head/halo', 500, true, false),
  ('ساحر', 'head', 'robot/head/wizard', 700, true, false),
  ('تاج', 'head', 'robot/head/crown', 800, true, false),
  ('بدون', 'glass', 'robot/glass/none', 0, true, false),
  ('دائرية', 'glass', 'robot/glass/round', 150, true, false),
  ('شمسية', 'glass', 'robot/glass/sun', 200, true, false),
  ('قلوب', 'glass', 'robot/glass/heart', 250, true, false),
  ('ثلاثية', 'glass', 'robot/glass/3d', 250, true, false),
  ('سايبر', 'glass', 'robot/glass/cyber', 400, true, false),
  ('بدون', 'outfit', 'robot/outfit/none', 0, true, false),
  ('فيونكة', 'outfit', 'robot/outfit/bow', 150, true, false),
  ('وشاح', 'outfit', 'robot/outfit/scarf', 200, true, false),
  ('كرافتة', 'outfit', 'robot/outfit/tie', 200, true, false),
  ('تيشيرت', 'outfit', 'robot/outfit/jersey', 300, true, false),
  ('عباءة بطل', 'outfit', 'robot/outfit/cape', 500, true, false),
  ('درع', 'outfit', 'robot/outfit/armor', 650, true, false),
  ('كرة', 'ant', 'robot/ant/ball', 0, true, false),
  ('بدون', 'ant', 'robot/ant/none', 0, true, false),
  ('نجمة', 'ant', 'robot/ant/star', 150, true, false),
  ('قلب', 'ant', 'robot/ant/heart', 150, true, false),
  ('برعم', 'ant', 'robot/ant/leaf', 200, true, false),
  ('برق', 'ant', 'robot/ant/bolt', 200, true, false),
  ('إشارة', 'ant', 'robot/ant/signal', 250, true, false),
  ('بدون', 'fx', 'robot/fx/none', 0, true, false),
  ('لمعان', 'fx', 'robot/fx/sparkle', 300, true, false),
  ('قلوب', 'fx', 'robot/fx/hearts', 300, true, false),
  ('نغمات', 'fx', 'robot/fx/notes', 350, true, false),
  ('فقاعات', 'fx', 'robot/fx/bubbles', 350, true, false),
  ('هالة نور', 'fx', 'robot/fx/aura', 600, true, false),
  ('داكنة', 'bg', 'robot/bg/dark', 0, true, false),
  ('نعناع', 'bg', 'robot/bg/mint', 100, true, false),
  ('ليلكي', 'bg', 'robot/bg/lilac', 120, true, false),
  ('خوخي', 'bg', 'robot/bg/peach', 120, true, false),
  ('شروق', 'bg', 'robot/bg/sun', 150, true, false),
  ('وردية', 'bg', 'robot/bg/pinkb', 150, true, false),
  ('سماوية', 'bg', 'robot/bg/sky', 150, true, false),
  ('ليل', 'bg', 'robot/bg/night', 220, true, false)
on conflict (asset_key) do update set
  name = excluded.name,
  category = excluded.category,
  price = excluded.price,
  active = excluded.active,
  is_plus_only = excluded.is_plus_only;

comment on table public.avatar_items is
  'Canonical MIVO robot catalog. Layered assets are referenced by asset_key; ownership and equipment remain user-scoped.';
