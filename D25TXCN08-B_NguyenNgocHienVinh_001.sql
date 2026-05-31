create database if not exists livestream_db;
use livestream_db;

-- phần 1: tạo csdl và các bảng (15 điểm)

-- 1. tạo bảng creator
create table Creator (
    creator_id varchar(5) primary key,
    creator_name varchar(100),
    creator_email varchar(100) unique not null,
    creator_phone varchar(15) unique not null,
    creator_platform varchar(50)
);

-- 2. tạo bảng studio
create table Studio (
    studio_id varchar(5) primary key,
    studio_name varchar(100),
    studio_location varchar(100),
    hourly_price decimal(10,2),
    studio_status varchar(20)
);

-- 3. tạo bảng livesession
create table LiveSession (
    session_id int auto_increment primary key,
    creator_id varchar(5) not null,
    studio_id varchar(5) not null,
    session_date date,
    duration_hours int,
    foreign key (creator_id) references Creator(creator_id),
    foreign key (studio_id) references Studio(studio_id)
);

-- 4. tạo bảng payment
create table Payment (
    payment_id int auto_increment primary key,
    session_id int not null,
    payment_method varchar(50),
    payment_amount decimal(10,2),
    payment_date date,
    foreign key (session_id) references LiveSession(session_id)
);

-- 2. chèn dữ liệu vào các bảng (10 điểm)

-- chèn dữ liệu vào bảng creator
insert into Creator (creator_id, creator_name, creator_email, creator_phone, creator_platform) values
('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok'),
('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube'),
('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook'),
('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok'),
('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live');

-- chèn dữ liệu vào bảng studio
insert into Studio (studio_id, studio_name, studio_location, hourly_price, studio_status) values
('ST01', 'Studio A', 'Ha Noi', 20.00, 'Available'),
('ST02', 'Studio B', 'HCM', 25.00, 'Available'),
('ST03', 'Studio C', 'Danang', 30.00, 'Booked'),
('ST04', 'Studio D', 'Ha Noi', 22.00, 'Available'),
('ST05', 'Studio E', 'Can Tho', 18.00, 'Maintenance');

-- chèn dữ liệu vào bảng livesession
insert into LiveSession (session_id, creator_id, studio_id, session_date, duration_hours) values
(1, 'CR01', 'ST01', '2025-05-01', 3),
(2, 'CR02', 'ST02', '2025-05-02', 4),
(3, 'CR03', 'ST03', '2025-05-03', 2),
(4, 'CR01', 'ST04', '2025-05-04', 5),
(5, 'CR05', 'ST02', '2025-05-05', 1);

-- chèn dữ liệu vào bảng payment
insert into Payment (payment_id, session_id, payment_method, payment_amount, payment_date) values
(1, 1, 'Cash', 60.00, '2025-05-01'),
(2, 2, 'Credit Card', 100.00, '2025-05-02'),
(3, 3, 'Bank Transfer', 60.00, '2025-05-03'),
(4, 4, 'Credit Card', 110.00, '2025-05-04'),
(5, 5, 'Cash', 25.00, '2025-05-05');

-- các câu lệnh cập nhật & xóa (phần 1 - câu 3, 4, 5)

-- câu 3: cập nhật creator_platform của creator cr03 thành "youtube" (5 điểm)
update Creator 
set creator_platform = 'YouTube' 
where creator_id = 'CR03';

-- câu 4: cập nhật studio_status = 'available' và giảm hourly_price 10% cho st05 (5 điểm)
update Studio 
set studio_status = 'Available', 
    hourly_price = hourly_price * 0.90 
where studio_id = 'ST05';

-- câu 5: xóa các payment có payment_method = 'cash' và trước ngày 2025-05-03 (5 điểm)
delete from Payment 
where payment_method = 'Cash' 
  and payment_date < '2025-05-03';

-- phần 2: truy vấn dữ liệu cơ bản

-- câu 6: liệt kê studio có studio_status = 'available' và hourly_price > 20 (5 điểm)
select * from Studio 
where studio_status = 'Available' 
  and hourly_price > 20;

-- câu 7: lấy thông tin creator (creator_name, creator_phone) có nền tảng là tiktok (5 điểm)
select creator_name, creator_phone 
from Creator 
where creator_platform = 'Tiktok';

-- câu 8: hiển thị danh sách studio sắp xếp theo giá thuê giảm dần (5 điểm)
select studio_id, studio_name, hourly_price 
from Studio 
order by hourly_price desc;

-- câu 9: lấy 3 payment đầu tiên có payment_method = 'credit card' (5 điểm)
select * from Payment 
where payment_method = 'Credit Card' 
limit 3;

-- câu 10: hiển thị danh sách creator bỏ qua 2 bản ghi đầu và lấy 2 bản ghi tiếp theo (5 điểm)
select creator_id, creator_name 
from Creator 
limit 2 offset 2;

-- phần 3: truy vấn dữ liệu nâng cao

-- câu 1: hiển thị danh sách livestream: session_id, creator_name, studio_name, duration_hours, payment_amount (5 điểm)
select ls.session_id, c.creator_name, s.studio_name, ls.duration_hours, p.payment_amount
from LiveSession ls
join Creator c on ls.creator_id = c.creator_id
join Studio s on ls.studio_id = s.studio_id
left join Payment p on ls.session_id = p.session_id;

-- câu 2: liệt kê tất cả studio và số lần được sử dụng (kể cả studio chưa từng được thuê) (5 điểm)
select s.studio_id, s.studio_name, count(ls.session_id) as used_count
from Studio s
left join LiveSession ls on s.studio_id = ls.studio_id
group by s.studio_id, s.studio_name;

-- câu 3: tính tổng doanh thu theo từng payment_method (5 điểm)
select payment_method, sum(payment_amount) as total_revenue
from Payment
group by payment_method;

-- câu 4: thống kê số session của mỗi creator, chỉ hiển thị người có từ 2 session trở lên (5 điểm)
select c.creator_id, c.creator_name, count(ls.session_id) as total_sessions
from Creator c
join LiveSession ls on c.creator_id = ls.creator_id
group by c.creator_id, c.creator_name
having count(ls.session_id) >= 2;

-- câu 5: lấy studio có hourly_price cao hơn mức trung bình của tất cả studio (5 điểm)
select * from Studio 
where hourly_price > (select avg(hourly_price) from Studio);

-- câu 6: hiển thị creator_name, creator_email của những creator đã từng livestream tại studio b (5 điểm)
select distinct c.creator_name, c.creator_email
from Creator c
join LiveSession ls on c.creator_id = ls.creator_id
join Studio s on ls.studio_id = s.studio_id
where s.studio_name = 'Studio B';

-- câu 7: hiển thị báo cáo tổng hợp: session_id, creator_name, studio_name, payment_method, payment_amount (5 điểm)
select ls.session_id, c.creator_name, s.studio_name, p.payment_method, p.payment_amount
from LiveSession ls
join Creator c on ls.creator_id = c.creator_id
join Studio s on ls.studio_id = s.studio_id
left join Payment p on ls.session_id = p.session_id;