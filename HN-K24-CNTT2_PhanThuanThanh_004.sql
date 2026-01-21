drop database if exists library_management;
create database library_management;
use library_management;

-- 1. thiet ke csdl va chen du lieu
-- tao bang readers
create table readers (
    reader_id int primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone_number varchar(20),
    created_at date default (curdate())
);

-- tao bang membership_details
create table membership_details (
    card_number varchar(20) primary key,
    reader_id int not null unique,
    `rank` enum('standard', 'vip') not null,
    expiry_date date not null,
    citizen_id varchar(20) not null unique,
    constraint fk_member_reader
        foreign key (reader_id)
        references readers(reader_id)
);

-- tao bang categories
create table categories (
    category_id int primary key,
    category_name varchar(50) not null,
    description varchar(255)
);

-- tao bang books
create table books (
    book_id int primary key,
    title varchar(150) not null,
    author varchar(100),
    category_id int not null,
    price int not null check (price > 0),
    stock_quantity int not null check (stock_quantity >= 0),
    constraint fk_book_category
        foreign key (category_id)
        references categories(category_id)
);

-- tao bang loan_records
create table loan_records (
    loan_id int primary key,
    reader_id int not null,
    book_id int not null,
    borrow_date date not null,
    due_date date not null,
    return_date date,
    constraint fk_loan_reader
        foreign key (reader_id)
        references readers(reader_id),
    constraint fk_loan_book
        foreign key (book_id)
        references books(book_id),
    constraint chk_due_after_borrow
        check (due_date > borrow_date)
);

-- chen du lieu bang readers
insert into readers values
(1, 'nguyen van a', 'anv@gmail.com', '901234567', '2022-01-15'),
(2, 'tran thi b', 'btt@gmail.com', '912345678', '2022-05-20'),
(3, 'le van c', 'clc@yahoo.com', '923344455', '2023-10-02'),
(4, 'pham minh d', 'phamd@hotmail.com', '933445566', '2023-01-15'),
(5, 'hoang anh e', 'hoang@gmail.com', '944556677', '2024-01-12');

-- chen du lieu bang membership_details
insert into membership_details values
('card-001', 1, 'standard', '2025-01-15', '123456789'),
('card-002', 2, 'vip', '2025-05-20', '234567890'),
('card-003', 3, 'standard', '2024-10-02', '345678901'),
('card-004', 4, 'vip', '2025-01-15', '456789012'),
('card-005', 5, 'standard', '2026-01-12', '567890123');

-- chen du lieu bang categories
insert into categories values
(1, 'it', 'sach ve cong nghe thong tin va lap trinh'),
(2, 'kinh te', 'sach kinh doanh, tai chinh'),
(3, 'van hoc', 'tieu thuyet, truyen ngan, tho'),
(4, 'ngoai ngu', 'sach hoc tieng anh, nhat, han'),
(5, 'lich su', 'sach nghien cuu lich su');

-- chen du lieu bang books
insert into books values
(1, 'clean code', 'robert c. martin', 1, 450000, 10),
(2, 'dac nhan tam', 'dale carnegie', 2, 150000, 50),
(3, 'harry potter', 'j.k. rowling', 3, 250000, 5),
(4, 'ielts reading', 'cambridge', 4, 180000, 0),
(5, 'dai viet su ky', 'le van huu', 5, 300000, 20);

-- chen du lieu bang loan_records
insert into loan_records values
(101, 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(102, 2, 2, '2023-12-01', '2023-12-08', '2023-12-05'),
(103, 1, 3, '2024-01-10', '2024-01-17', null),
(104, 3, 4, '2023-05-20', '2023-05-27', null),
(105, 4, 1, '2023-11-18', '2023-11-25', null);

-- cap nhat due_date +7 ngay cho sach van hoc chua tra
update loan_records lr
join books b on lr.book_id = b.book_id
join categories c on b.category_id = c.category_id
set lr.due_date = date_add(lr.due_date, interval 7 day)
where c.category_name = 'van hoc'
and lr.return_date is null;

-- xoa phieu muon da tra truoc thang 10/2023
delete from loan_records
where return_date is not null
and borrow_date < '2023-10-01';

-- 2. truy van du lieu co ban 
-- cau 1: sach thuoc danh muc it va gia > 200000
select book_id, title, price
from books b
join categories c on b.category_id = c.category_id
where c.category_name = 'it'
and price > 200000;

-- cau 2: doc gia tao tai khoan nam 2022 va co dia chi email thuoc ten mien '@gmail.com'
select reader_id, full_name, email
from readers
where year(created_at) = 2022
and email like '%@gmail.com';

-- cau 3: lay 5 sach gia cao nhat, sap xep theo thu tu giam dan va bo qua 2 sach dat nhat
select book_id, title, price
from books
order by price desc
limit 5 offset 2;

-- 3. truy van du lieu nang cao 
-- cau 1: danh sach phieu muon chua tra
select lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.return_date
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null;

-- cau 2: tong ton kho tung danh muc > 10
select c.category_name, sum(b.stock_quantity) as total_stock
from categories c
join books b on c.category_id = b.category_id
group by c.category_name
having total_stock > 10;

-- cau 3: doc gia vip chua tung muon sach > 300000
select r.full_name
from readers r
join membership_details m on r.reader_id = m.reader_id
where m.rank = 'vip'
and not exists (
    select 1
    from loan_records lr
    join books b on lr.book_id = b.book_id
    where lr.reader_id = r.reader_id
    and b.price > 300000
 );

-- 4. index va view 
-- cau 1: tao composite index ten la idx_loan_dates tren bang loan_records bao gom borrow_date va return_date
create index idx_loan_dates
on loan_records (borrow_date, return_date);

-- cau 2: tao view ten la vw_overdue_loans chua cac phieu muon qua han chua tra
create view vw_overdue_loans as
select lr.loan_id, r.full_name, b.title, lr.borrow_date, lr.due_date
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null
and curdate() > lr.due_date;

-- 5. trigger
-- cau 1: trigger giam ton kho khi them phieu muon
delimiter $$
create trigger trg_after_loan_insert
after insert on loan_records
for each row
begin
    update books
    set stock_quantity = stock_quantity - 1
    where book_id = new.book_id;
end$$
delimiter ;

-- 6. stored procedure 
-- cau 1: procedure kiem tra tinh trang ton kho
delimiter $$
create procedure sp_check_availability (
    in p_book_id int,
    out p_message varchar(50)
)
begin
    declare v_stock int;

    select stock_quantity
    into v_stock
    from books
    where book_id = p_book_id;

    if v_stock = 0 then
        set p_message = 'het hang';
    elseif v_stock <= 5 then
        set p_message = 'sap het';
    else
        set p_message = 'con hang';
    end if;
end$$
delimiter ;

-- cau 2: procedure tra sach an toan bang transaction
delimiter $$
create procedure sp_return_book_transaction (
    in p_loan_id int
)
begin
    declare v_book_id int;
    declare v_return_date date;

    start transaction;

    select book_id, return_date
    into v_book_id, v_return_date
    from loan_records
    where loan_id = p_loan_id
    for update;

    if v_return_date is not null then
        rollback;
        signal sqlstate '45000'
        set message_text = 'sach da tra roi';
    end if;

    update loan_records
    set return_date = curdate()
    where loan_id = p_loan_id;

    update books
    set stock_quantity = stock_quantity + 1
    where book_id = v_book_id;

    commit;
end$$
delimiter ;