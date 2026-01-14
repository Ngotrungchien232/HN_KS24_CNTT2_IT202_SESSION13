use ex01;

-- 1) tao bang post_history
create table post_history (
history_id int primary key auto_increment,
post_id int,
old_content text,
new_content text,
changed_at datetime,
changed_by_user_id int,
foreign key (post_id) references posts(post_id) on delete cascade
);

delimiter $$

-- 2) tao trigger before update tren posts
-- luu lich su khi noi dung thay doi
drop trigger if exists tg_log_post_history;
create trigger tg_log_post_history
before update on posts
for each row
begin
-- chi ghi log neu noi dung thuc su thay doi
if old.content <> new.content then
insert into post_history (post_id, old_content, new_content, changed_at, changed_by_user_id)
values (old.post_id, old.content, new.content, now(), old.user_id);
end if;
end $$

delimiter ;

-- 3) thuc hien update noi dung de test
-- sua noi dung bai viet so 1
update posts 
set content = ' da chinh sua' 
where post_id = 1;

-- sua noi dung bai viet so 3
update posts 
set content = ' cap nhat noi dung moi' 
where post_id = 3;

-- 4) xem ket qua trong bang lich su
select * from post_history;

-- 5) kiem tra trigger like_count (bai truoc) co bi anh huong khong
-- thu them mot like moi vao bai vua sua (bai 1)
insert into likes (user_id, post_id, liked_at) values (3, 1, now());

-- kiem tra xem like_count cua bai 1 co tang len khong
select * from posts where post_id = 1;