create table customer(
	customer_id serial primary key,
	full_name varchar(100),
	region varchar(50)
);
INSERT INTO customer (full_name, region) VALUES
('Nguyễn Văn An', 'Hà Nội'),
('Trần Thị Bình', 'TP.HCM'),
('Lê Văn Cường', 'Đà Nẵng'),
('Phạm Thị Dung', 'Hải Phòng'),
('Hoàng Văn Em', 'Cần Thơ'),
('Vũ Thị Hoa', 'Hà Nội'),
('Đặng Văn Khánh', 'Huế'),
('Bùi Thị Lan', 'TP.HCM'),
('Đỗ Văn Minh', 'Nghệ An'),
('Ngô Thị Nga', 'Bắc Ninh');
create table orders(
	order_id serial primary key,
	customer_id int references customer(customer_id),
	total_amount decimal(10, 2),
	order_date date, 
	status varchar(20) 
);	
INSERT INTO orders (customer_id, total_amount, order_date, status) VALUES
(1, 15300000, '2025-03-01', 'Completed'),
(2, 20000000, '2025-03-02', 'Pending'),
(3, 300000, '2025-03-03', 'Completed'),
(4, 1700000, '2025-03-04', 'Shipped'),
(5, 2500000, '2025-03-05', 'Completed'),
(6, 700000, '2025-03-06', 'Cancelled'),
(7, 800000, '2025-03-07', 'Completed'),
(8, 400000, '2025-03-08', 'Pending'),
(9, 1000000, '2025-03-09', 'Completed'),
(10, 22000000, '2025-03-10', 'Shipped');
create table product (
	product_id serial primary key,
	name varchar(100), 
	price decimal(10, 2),
	category varchar(50)
);
INSERT INTO product (name, price, category) VALUES
('Laptop Dell', 15000000, 'Electronics'),
('iPhone 13', 20000000, 'Electronics'),
('Chuột Logitech', 300000, 'Accessories'),
('Bàn phím cơ', 1200000, 'Accessories'),
('Tai nghe Sony', 2500000, 'Electronics'),
('Áo thun nam', 200000, 'Clothing'),
('Quần jean', 500000, 'Clothing'),
('Giày thể thao', 800000, 'Footwear'),
('Balo laptop', 400000, 'Accessories'),
('Đồng hồ Casio', 1000000, 'Accessories');
create table order_detail(
	order_id int references orders (order_id),
	product_id int references product(product_id),
	quantity int
);

-- 1. Tạo view tổng hợp doanh thu theo khu vực
create view v_revenue_by_region as
select c.region , sum(o.total_amount) as total_revenue
from orders o join customer c on o.customer_id = c.customer_id
group by c.region;
-- Truy vấn xem top 3 khu vực có doanh thu cao nhất
select * from v_revenue_by_region
	order by total_revenue desc	
	limit 3;

-- 2. Tạo view chi tiết đơn hàng có thể cập nhật được
create materialized view mv_monthly_sales as
select 
	date_trunc('month', order_date) as month,
	sum(total_amount) as monthly_revenue,
from orders
group by date_trunc('month', order_date);

create view v_order_status as
select order_id, order_date, status, total_amount
from orders
where status = 'Pending' -- Điều kiện để kiểm tra Check Option
with check option;

update v_order_status
set status = 'Pending' -- Giữ nguyên hoặc cập nhật thông tin hợp lệ
where order_id = 1;

-- Lệnh này sẽ báo LỖI (Error)
update v_order_status
set status = 'Shipped' 
where order_id = 1;