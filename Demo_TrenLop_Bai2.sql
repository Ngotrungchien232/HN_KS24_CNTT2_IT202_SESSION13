-- bài tập áp dụng 
-- tạo các trigger sau:
-- 1. tạo một trigger kiểm tra các thông tin về user trước khi thêm vào bảng 
-- 1.1 user_name không được để trống // trim()
-- 1.2 password có ít nhất 6 kí tự 
-- 1.3 ngày sinh birthdate phải là ngày trong quá khứ 
-- nếu không hợp lệ thì thông báo lỗi tương ứng và dừng thao tác chèn bảng ghi 

-- 2. tạo trigger sau khi thêm mới một bài đăng thành công thì tự động tạo thêm một bản ghi vào bảng thông báo với các nội dung sau 
-- 2.1 user_id: mã tài khoản đăng bài 
-- 2.2 type : post
-- 2.3 content: user_id + 'vừa đăng  1 bài viết mới ' ( nối chuỗi )
-- is_read: 0(false)
-- created_at: thời gian hiện tại 

-- BÀI TẬP SỐ 1 
use social_network_pro;

delimiter $$

-- trigger 1: kiem tra hop le du lieu truoc khi them user
create trigger check_user_before_insert
before insert on users
for each row
begin
-- kiem tra username khong duoc de trong hoac chi chua khoang trang
if char_length(trim(new.username)) = 0 then
signal sqlstate '45000' set message_text = 'loi: username khong duoc de trong';
end if;
-- kiem tra do dai mat khau phai tu 6 ky tu tro len
if char_length(new.password) < 6 then
signal sqlstate '45000' set message_text = 'loi: password phai co it nhat 6 ky tu';
end if;
-- kiem tra ngay sinh phai nho hon ngay hien tai
if new.birthdate >= curdate() then
signal sqlstate '45000' set message_text = 'loi: ngay sinh phai la ngay trong qua khu';
end if;
end $$

-- bai tap so 2
-- trigger 2: tu dong tao thong bao sau khi dang bai thanh cong
create trigger notify_after_post_insert
after insert on posts
for each row
begin
-- them ban ghi moi vao bang notifications voi noi dung noi chuoi
insert into notifications (user_id, type, content, is_read, created_at)
values (new.user_id, 'post', concat(new.user_id, ' vua dang 1 bai viet moi'), 0, now());
end $$

delimiter ;
