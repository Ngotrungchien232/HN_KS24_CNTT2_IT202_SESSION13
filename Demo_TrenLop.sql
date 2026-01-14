create database banking;
use banking;

create table account (
	 id int primary key auto_increment,
     full_name varchar(30) not null,
     blance decimal(10,2)
);

create table notifications (
	 id int primary key auto_increment,
     message varchar(255)
);

-- khi có 1 tài khoản được tạo thì thêm 1 bản ghi vào bảng thông báo đã tạo thành công 
delimiter $$
create trigger trigger_after_insert_account
after insert on account
for each row
begin
	insert into notifications(message) value ('tạo thành công tài khoản có ');
end
$$

-- kiểm tra nếu số dư mà nhỏ hơn 0 thì 0 cho phép thêm mới || tự động chuyển thành số 0 
drop trigger if exists trigger_check_blance;
delimiter $$
create trigger trigger_check_blance
before insert on account
for each row
begin
	-- if new.blance < 0 then 
--     signal sqlstate '45000' set message_text = 'số dư không thể âm';
--     end if;

     if new.blance < 0 then 
	set new.blance = 0;
    end if;
end
$$

-- test du lieu
insert into users (username, password, full_name, email, birthdate) values ('', '123', 'test user', 'test@gmail.com', '2020-01-01');
insert into users (username, password, full_name, email, birthdate) values ('user_chuan', 'password123', 'user chuan', 'userchuan@gmail.com', '2000-01-01');
insert into posts (user_id, content) values (1, 'test trigger ko format');
select * from notifications;

