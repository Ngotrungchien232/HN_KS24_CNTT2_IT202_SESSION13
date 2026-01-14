use ex01;

-- 1) tao bang likes
create table likes (
like_id int primary key auto_increment,
user_id int,
post_id int,
liked_at datetime default now(),
foreign key (user_id) references users(user_id) on delete cascade,
foreign key (post_id) references posts(post_id) on delete cascade
);

-- 2) them du lieu mau vao likes
insert into likes (user_id, post_id, liked_at) values
(2, 1, '2025-01-10 11:00:00'),
(3, 1, '2025-01-10 13:00:00'),
(1, 3, '2025-01-11 10:00:00'),
(3, 4, '2025-01-12 16:00:00');

delimiter $$

-- 3) tao trigger cap nhat like_count
-- trigger sau khi them luot thich (tang like_count)
create trigger tg_update_like_count_insert
after insert on likes
for each row
begin
update posts 
set like_count = like_count + 1 
where post_id = new.post_id;
end $$

-- trigger sau khi xoa luot thich (giam like_count)
create trigger tg_update_like_count_delete
after delete on likes
for each row
begin
update posts 
set like_count = like_count - 1 
where post_id = old.post_id;
end $$

delimiter ;

-- cap nhat lai du lieu like_count cu cho dung (vi insert likes o buoc 2 xay ra truoc khi co trigger)
update posts p
set like_count = (select count(*) from likes l where l.post_id = p.post_id);

-- 4) tao view user_statistics
create view user_statistics as
select 
u.user_id, 
u.username, 
u.post_count, 
ifnull(sum(p.like_count), 0) as total_likes
from users u
left join posts p on u.user_id = p.user_id
group by u.user_id, u.username, u.post_count;

-- 5) thuc hien them mot luot thich va kiem chung
insert into likes (user_id, post_id, liked_at) values (2, 4, now());

-- kiem tra bai viet so 4 (ky vong like_count tang len)
select * from posts where post_id = 4;

-- kiem tra view (ky vong total_likes thay doi)
select * from user_statistics;

-- 6) xoa mot luot thich va kiem chung lai view
delete from likes where user_id = 2 and post_id = 4;

-- kiem tra lai view
select * from user_statistics;