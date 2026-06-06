create database final;
use final;

drop database final;

create table shippers (
    driverid int primary key auto_increment,
    fullname varchar(100) not null,
    phonenumber varchar(15) unique,
    licensetype varchar(5),
    rating decimal(2,1)
);

-- lưu thông tin lô hàng
create table shipments (
    shipmentid int primary key auto_increment,
    productname varchar(100) not null,
    actualweight decimal(10,2) check (actualweight > 0),
    shipmentvalue decimal(15,2),
    shipmentstatus varchar(100) check (shipmentstatus in ('in transit', 'delivered', 'returned'))
);

-- lưu thông tin phương tiện
create table vehicle_details (
    vehicleid int primary key auto_increment,
    driverid int,
    licenseplate varchar(30) unique,
    vehicletype varchar(20) check (vehicletype in ('truck', 'motorbike', 'container')),
    maxpayload int check (maxpayload > 0),
    foreign key (driverid) references shippers (driverid)
);

-- lưu thông tin điều phối
create table delivery_orders (
    orderid int primary key auto_increment,
    shipmentid int,
    driverid int,
    vehicleid int,
    assignedtime datetime default current_timestamp,
    shippingfee decimal(15,2),
    orderstatus varchar(100) check (orderstatus in ('pending', 'processing', 'finished', 'cancelled')),
    foreign key (shipmentid) references shipments (shipmentid),
    foreign key (driverid) references shippers (driverid),
    foreign key (vehicleid) references vehicle_details (vehicleid)
);

-- lưu lịch sử giao hàng
create table delivery_log (
    logid int primary key auto_increment,
    orderid int,
    currentlocation varchar(100),
    logtime datetime,
    note varchar(100),
    foreign key (orderid) references delivery_orders (orderid)
);

insert into shippers values 
(1, 'nguyen van an', '0901234567', 'c', 4.8),
(2, 'tran thi binh', '0912345678', 'a2', 5.0),
(3, 'le hoang nam', '0983456789', 'fc', 4.2),
(4, 'pham minh duc', '0354567890', 'b2', 4.9),
(5, 'hoang quoc viet', '0775678901', 'c', 4.7);

insert into vehicle_details values 
(101, 1, '29c-123.45', 'truck', 3500),
(102, 2, '59a-888.88', 'motorbike', 500),
(103, 3, '15r-999.99', 'container', 32000),
(104, 4, '30f-111.22', 'truck', 1500),
(105, 5, '43c-444.55', 'truck', 5000);

insert into shipments values 
(5001, 'smart tv samsung 55 inch', 25.5, 15000000, 'in transit'),
(5002, 'laptop dell xps', 2.0, 35000000, 'delivered'),
(5003, 'máy nén khí công nghiệp', 450.0, 120000000, 'in transit'),
(5004, 'thùng trái cây nhập khẩu', 115.0, 2500000, 'returned'),
(5005, 'máy giặt lg inverter', 70.0, 9500000, 'in transit');

insert into delivery_orders values 
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'processing'),
(9004, 5004, 5, 105, '2024-05-21 07:00:00', 1500000, 'finished'),
(9005, 5005, 4, 104, '2024-05-21 08:45:00', 2500000, 'pending');

-- Câu 1 (5đ): 
-- Liệt kê:
-- Biển số xe.
-- Loại xe.
-- Tải trọng tối đa.
--      	của các phương tiện:
-- có trọng tải lớn hơn 5000kg.
-- hoặc thuộc loại 'Container'.


select  licenseplate, vehicletype, maxpayload
from Vehicle_Details
where maxpayload > 5000 or vehicletype ='Container';


-- Câu 2 (5đ): 
-- Lấy:
-- 	Họ và tên đầy đủ.
-- Số điện thoại.
-- của các tài xế:
-- có Rating từ 4.5 đến 5.0.
-- và số điện thoại bắt đầu bằng '090'.

select fullname, phonenumber 
from shippers 
where rating between 4.5 and 5.0 and phonenumber like '090%';


-- Câu 3 (5đ): 
-- Hiển thị danh sách vận đơn ở trang thứ 2.
-- Điều kiện:
-- mỗi trang có 2 bản ghi
-- sắp xếp giảm dần theo Shipment Value

select shipmentid, productname, shipmentvalue 
from shipments 
order by shipmentvalue 
desc limit 2 offset 2;


-- Câu 1 (6đ): 
-- Hiển thị:
-- Họ tên tài xế
-- Mã vận đơn
-- Tên hàng hóa
-- Phí vận chuyển
-- Ngày điều phối

select s.fullname, d.orderid, sh.productname, d.shippingfee, d.assignedtime
from delivery_orders d
join shippers s on d.driverid = s.driverid
join shipments sh on d.shipmentid = sh.shipmentid;


-- Câu 2 (7đ): 
-- Tính tổng phí vận chuyển của mỗi tài xế.
-- Chỉ hiển thị:
-- các tài xế có tổng phí vận chuyển > 3.000.000 VNĐ
select s.fullname, sum(d.shippingfee) as total_fee
from shippers s
join delivery_orders d on s.driverid = d.driverid
group by s.driverid, s.fullname
having total_fee > 3000000;


-- Câu 3 (7đ): Tìm thông tin tài xế có điểm đánh giá cao nhất. 
select driverid, fullname, rating 
from shippers 
order by rating 
desc limit 1;






-- Câu 2 (5đ): Tạo một View tên:  vw_driver_performance 
--  Hiển thị: 
-- Họ tên tài xế
-- Tổng số đơn đã nhận
-- Tổng doanh thu phí vận chuyển
create view vw_driver_performance as
select s.fullname, count(d.orderid) as total_orders, sum(d.shippingfee) as total_revenue
from shippers s
left join delivery_orders d on s.driverid = d.driverid and d.orderstatus <> 'cancelled'
group by s.driverid, s.fullname;



-- Câu 1 (5đ): Tạo một Composite Index tên: idx_shipment_status_value 
-- trên bảng Shipments gồm:
-- Shipment Status
-- Shipment Value
create index idx_shipment_status_value on shipments(shipmentstatus, shipmentvalue);







-- Câu 1 (10đ): Tạo Trigger: trg_after_delivery_finish 
-- Khi Order Status  được cập nhật thành Finished, Hệ thống tự động thêm 1 bản ghi vào Delivery_Log với: 
-- Current Location = 'Destination Point'
-- Log Time = thời gian hiện tại
-- Note = 'Delivery Completed Successfully'

delimiter $$
create trigger trg_after_delivery_finish
after update on delivery_orders
for each row
begin
    if new.orderstatus = 'finished' and old.orderstatus <> 'finished' then
        insert into delivery_log (orderid, currentlocation, logtime, note)
        values (new.orderid, 'destination point', current_timestamp, 'delivery completed successfully');
    end if;
end $$
delimiter ;


-- Câu 2 (5đ): Tạo Trigger: trg_update_driver_rating 
-- Khi một đơn hàng được cập nhật trạng thái: Finished
-- Tự động:
-- cộng thêm 0.1 điểm rating cho tài xế
-- điểm tối đa không vượt quá 5.0

delimiter $$
create procedure trg_update_driver_rating(in p_order_id int, out p_status varchar(20))
begin
    declare v_weight decimal(10,2);
    declare v_max int;
    select s.actualweight, v.maxpayload into v_weight, v_max
    from delivery_orders d
    join shipments s on d.shipmentid = s.shipmentid
    join vehicle_details v on d.vehicleid = v.vehicleid
    where d.orderid = p_order_id;
    
    if v_weight > v_max then set p_status = 'overloaded';
    elseif v_weight = v_max then set p_status = 'fully loaded';
    else set p_status = 'safe';
    end if;
end $$
delimiter ;



-- Câu 2 (5đ):  Tạo Procedure: sp_reassign_driver 
-- Chức năng:
--  đổi tài xế giao hàng cho một đơn hàng.
-- Yêu cầu:
-- sử dụng Transaction
-- COMMIT nếu thành công
-- ROLLBACK nếu lỗi

delimiter $$
create procedure sp_reassign_driver(in p_order_id int, in p_new_driver_id int)
begin
   
    start transaction;
        update delivery_orders
        set driverid = p_new_driver_id 
        where orderid = p_order_id;
    commit;
end $$
delimiter ;

-- Câu 1 (15đ): Tạo Procedure: sp_check_payload_status 
-- Nhận vào Order ID
-- Kiểm tra:
-- trọng lượng thực tế của hàng
-- và trọng tải tối đa của phương tiện
-- 	Trả về OUT parameter:
-- 'Overloaded'
-- 'Fully Loaded'
-- 'Safe'

delimiter $$
create procedure sp_check_payload_status(in p_order_id int, out p_status varchar(20))
begin
    declare v_weight decimal(10,2);
    declare v_max int;
    select s.actualweight, v.maxpayload into v_weight, v_max
    from delivery_orders d
    join shipments s on d.shipmentid = s.shipmentid
    join vehicle_details v on d.vehicleid = v.vehicleid
    where d.orderid = p_order_id;
    
    if v_weight > v_max then set p_status = 'overloaded';
    elseif v_weight = v_max then set p_status = 'fully loaded';
    else set p_status = 'safe';
    end if;
end $$
delimiter ;





