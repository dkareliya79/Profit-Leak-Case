CREATE DATABASE profit_leak_case;
USE profit_leak_case;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(30),
    production_cost DECIMAL(10,2)
);

INSERT INTO products VALUES
(1,'Smart Plug','IoT',500),
(2,'Smart Bulb','IoT',300),
(3,'Smart Camera','Security',2500),
(4,'Smart Lock','Security',4000),
(5,'Smart Speaker','Audio',3500);


CREATE TABLE production_batches (
    batch_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    production_date DATE,
    total_cost DECIMAL(12,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO production_batches VALUES
(1,1,5000,'2024-01-01',2500000),
(2,2,6000,'2024-01-05',1800000),
(3,3,2000,'2024-01-10',5000000),
(4,4,1500,'2024-01-15',6000000),
(5,5,1000,'2024-01-20',3500000);


CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    product_id INT,
    quantity INT,
    selling_price DECIMAL(10,2),
    order_date DATE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO orders VALUES
(1,1,800,1200,'2024-02-01'),
(2,1,700,1100,'2024-02-02'),
(3,2,900,800,'2024-02-03'),
(4,2,850,750,'2024-02-04'),
(5,3,300,6000,'2024-02-05'),
(6,3,280,5800,'2024-02-06'),
(7,4,200,9000,'2024-02-07'),
(8,4,180,8800,'2024-02-08'),
(9,5,150,7500,'2024-02-09'),
(10,5,140,7200,'2024-02-10');


CREATE TABLE selling_expenses (
    expense_id INT PRIMARY KEY,
    expense_type VARCHAR(40),
    amount DECIMAL(10,2),
    expense_date DATE
);

INSERT INTO selling_expenses VALUES
(1,'Google Ads',2000000,'2024-02-01'),
(2,'Facebook Ads',1500000,'2024-02-03'),
(3,'Influencer Campaign',2500000,'2024-02-05'),
(4,'Seasonal Discounts',2000000,'2024-02-10'),
(5,'Sales Commission',500000,'2024-02-12');


CREATE TABLE logistics_costs (
    logistics_id INT PRIMARY KEY,
    order_id INT,
    delivery_cost DECIMAL(10,2),
    failed_delivery BOOLEAN,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO logistics_costs VALUES
(1,1,500,0),(2,2,450,1),(3,3,400,0),(4,4,420,0),
(5,5,800,0),(6,6,850,1),(7,7,1200,0),(8,8,1150,0),
(9,9,900,1),(10,10,950,0);


CREATE TABLE taxes (
    tax_id INT PRIMARY KEY,
    order_id INT,
    gst_collected DECIMAL(10,2),
    gst_claimed DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);


INSERT INTO taxes VALUES
(1,1,144000,120000),
(2,2,132000,100000),
(3,3,129600,100000),
(4,4,114750,90000),
(5,5,540000,450000),
(6,6,487200,380000),
(7,7,324000,250000),
(8,8,285120,220000),
(9,9,202500,150000),
(10,10,181440,140000);


-- gross profit
select p.Product_Name, 
sum(o.quantity) as Units_Sold, 
sum(o.quantity * o.selling_price) as Total_Revenue, 
sum(o.quantity * p.production_cost) as Total_Production_Cost,
sum(o.quantity * (o.selling_price - p.production_cost)) as Gross_Profit
from products p 
join orders o on p.product_id = o.product_id
group by p.product_name;

-- marketing expense
select expense_type, 
sum(amount) as Total_spent 
from selling_expenses
group by expense_type
order by Total_spent desc;

-- logistics inefficiency
select failed_delivery, 
count(order_id) as No_of_orders, 
sum(delivery_cost) as shipping_drain 
from logistics_costs 
where failed_delivery != 0
group by failed_delivery;

-- tax burden
select sum(gst_collected) as total_tax_liability, 
sum(gst_claimed) as total_gst_credit, 
sum(gst_collected) - sum(gst_claimed) as net_tax_outflow
from taxes;



