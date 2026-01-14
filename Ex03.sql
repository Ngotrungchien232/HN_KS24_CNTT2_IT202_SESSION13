use ex01;

delimiter $$

-- xoa cac trigger cu neu co de tranh xung dot
drop trigger if exists tg_check_self_like;
drop trigger if exists tg_update_like_count_insert;
drop trigger if exists tg_update_like_count_delete;
drop trigger if exists tg_update_like_count_update;

-- 1. trigger before insert: chan tu like bai minh
create trigger tg_check_self_like
before insert on likes
for each row
begin
declare v_post_author_id int;
-- lay id tac gia bai viet
select user_id into v_post_author_id 
from posts 
where post_id = new.post_id;

-- kiem tra neu nguoi like trung voi tac gia
if new.user_id = v_post_author_id then
signal sqlstate '45000' 
set message_text = 'loi: khong duoc phep like bai viet cua chinh minh';
end if;
end $$

-- 2. trigger after insert: tang like_count
create trigger tg_update_like_count_insert
after insert on likes
for each row
begin
update posts 
set like_count = like_count + 1 
where post_id = new.post_id;
end $$

-- 3. trigger after delete: giam like_count
create trigger tg_update_like_count_delete
after delete on likes
for each row
begin
update posts 
set like_count = like_count - 1 
where post_id = old.post_id;
end $$

-- 4. trigger after update: xu ly khi doi post_id
create trigger tg_update_like_count_update
after update on likes
for each row
begin
-- chi xu ly khi post_id thay doi
if old.post_id <> new.post_id then
-- giam like o bai cu
update posts 
set like_count = like_count - 1 
where post_id = old.post_id;

-- tang like o bai moi
update posts 
set like_count = like_count + 1 
where post_id = new.post_id;
end if;
end $$

delimiter ;

-- 1. thu like bai cua chinh minh (ky vong: bao loi)
-- gia su alice (id=1) like bai cua alice (post_id=1, 2)
insert into likes (user_id, post_id, liked_at) values (1, 1, now());

-- 2. them like hop le
-- bob (id=2) like bai cua alice (post_id=2)
insert into likes (user_id, post_id, liked_at) values (2, 2, now());
-- kiem tra like_count cua post 2 (phai tang len)
select * from posts where post_id = 2;

-- 3. update like sang post khac
-- chuyen like cua bob tu post 2 sang post 4
-- lay like_id vua tao (gia su la like cuoi cung)
set @last_like_id = (select like_id from likes where user_id = 2 and post_id = 2 limit 1);
update likes set post_id = 4 where like_id = @last_like_id;

-- kiem tra: post 2 giam like, post 4 tang like
select * from posts where post_id in (2, 4);

-- 4. xoa like va kiem tra
delete from likes where like_id = @last_like_id;
select * from posts where post_id = 4;

-- 5. kiem tra tong quan qua view
select * from user_statistics;