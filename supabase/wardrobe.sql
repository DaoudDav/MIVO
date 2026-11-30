-- أعمدة الخزانة (الأفاتار والسكن والتيشيرت والخلفية وسكن الميكروفون)
alter table profiles add column if not exists avatar int default 0;
alter table profiles add column if not exists skin int default 0;
alter table profiles add column if not exists tee int default 5;
alter table profiles add column if not exists bg int default 0;
alter table profiles add column if not exists mic_skin int default 0;
