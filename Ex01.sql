
create database ex01;
use ex01;

-- 1. tao bang users
create table users (
user_id int primary key auto_increment,
username varchar(50) unique not null,
email varchar(100) unique not null,
created_at date,
follower_count int default 0,
post_count int default 0
);

-- tao bang posts
create table posts (
post_id int primary key auto_increment,
user_id int,
content text,
created_at datetime,
like_count int default 0,
foreign key (user_id) references users(user_id) on delete cascade
);

-- 2. them du lieu mau cho users
insert into users (username, email, created_at) values
('alice', 'alice@example.com', '2025-01-01'),
('bob', 'bob@example.com', '2025-01-02'),
('charlie', 'charlie@example.com', '2025-01-03');

delimiter $$

-- 3. tao trigger

-- trigger 1: tang post_count sau khi them bai viet
create trigger tg_update_post_count_insert
after insert on posts
for each row
begin
-- update bang users tang bien dem len 1
update users 
set post_count = post_count + 1 
where user_id = new.user_id;
end $$

-- trigger 2: giam post_count sau khi xoa bai viet
create trigger tg_update_post_count_delete
after delete on posts
for each row
begin
-- luu y: dung old.user_id vi dong nay da bi xoa
update users 
set post_count = post_count - 1 
where user_id = old.user_id;
end $$

delimiter ;

-- 4. thuc hien insert post de kiem chung trigger 1
insert into posts (user_id, content, created_at) values
(1, 'hello world from alice!', '2025-01-10 10:00:00'),
(1, 'second post by alice', '2025-01-10 12:00:00'),
(2, 'bob first post', '2025-01-11 09:00:00'),
(3, 'charlie sharing thoughts', '2025-01-12 15:00:00');

-- xem ket qua sau khi them (alice phai la 2, bob 1, charlie 1)
select * from users;

-- 5. thuc hien xoa post de kiem chung trigger 2
-- xoa bai viet co id = 2 (bai thu 2 cua alice)
delete from posts where post_id = 2;

-- xem lai ket qua (alice phai giam ve 1)
select * from users;