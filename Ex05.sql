use ex01;

delimiter $$

-- 1. tao trigger validate du lieu truoc khi insert
drop trigger if exists tg_validate_user_before_insert;
create trigger tg_validate_user_before_insert
before insert on users
for each row
begin
-- a. kiem tra email: phai co ky tu @ va dau cham .
if new.email not like '%@%' or new.email not like '%.%' then
signal sqlstate '45000' 
set message_text = 'loi: email khong hop le (thieu @ hoac .)';
end if;

-- b. kiem tra username:
-- dieu kien 1: do dai phai tu 3 ky tu tro len
if char_length(new.username) < 3 then
signal sqlstate '45000' 
set message_text = 'loi: username phai dai it nhat 3 ky tu';
end if;

-- dieu kien 2: khong duoc chua dau cach (khoang trang)
-- % % nghia la tim xem co dau cach o bat ky dau khong
if new.username like '% %' then
signal sqlstate '45000' 
set message_text = 'loi: username khong duoc chua khoang trang';
end if;
end $$

-- 2. tao stored procedure them user
drop procedure if exists add_user;
create procedure add_user(
in p_username varchar(50),
in p_email varchar(100),
in p_created_at date
)
begin
insert into users (username, email, created_at)
values (p_username, p_email, p_created_at);
end $$

delimiter ;

-- 3. test ket qua

-- case 1: loi email (thieu @)
-- call add_user('david_test', 'davidexample.com', now());

-- case 2: loi username (co dau cach)
-- call add_user('david pro', 'david@example.com', now());

-- case 3: loi username (qua ngan)
-- call add_user('da', 'david@example.com', now());

-- case 4: them hop le
call add_user('david_vip', 'david.vip@example.com', now());

-- xem ket qua
select * from users;