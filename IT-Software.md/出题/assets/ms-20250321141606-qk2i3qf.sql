-- 创建数据库
USE master
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'DLRGSalesSystem')
BEGIN
    ALTER DATABASE DLRGSalesSystem SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DLRGSalesSystem;
END
GO

CREATE DATABASE DLRGSalesSystem
COLLATE Latin1_General_100_BIN2_UTF8
GO

USE DLRGSalesSystem
GO

-- 用户表
CREATE TABLE Users (
    UserID INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(50) NOT NULL,
    Password NVARCHAR(100) NOT NULL,
    PhoneNumber NVARCHAR(20) NOT NULL UNIQUE,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NULL,
    Role NVARCHAR(50) NOT NULL,
    LastLoginTime DATETIME NULL,
    LoginFailCount INT DEFAULT 0,
    IsLocked BIT DEFAULT 0,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    LastModifiedDate DATETIME NOT NULL DEFAULT GETDATE()
)
GO

-- 产品类别表
CREATE TABLE ProductCategories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL,
    ParentCategoryID INT NULL,
    Description NVARCHAR(500) NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (ParentCategoryID) REFERENCES ProductCategories(CategoryID)
)
GO

-- 产品表
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    ProductName NVARCHAR(200) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NULL,
    SKU NVARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    CostPrice DECIMAL(10, 2) NOT NULL,
    InventoryQty INT NOT NULL DEFAULT 0,
    ReorderLevel INT NOT NULL DEFAULT 10,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    LastModifiedDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (CategoryID) REFERENCES ProductCategories(CategoryID)
)
GO

-- 区域表
CREATE TABLE Regions (
    RegionID INT PRIMARY KEY IDENTITY(1,1),
    RegionName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500) NULL
)
GO

-- 国家表
CREATE TABLE Countries (
    CountryID INT PRIMARY KEY IDENTITY(1,1),
    CountryName NVARCHAR(100) NOT NULL,
    RegionID INT NOT NULL,
    CountryCode NVARCHAR(10) NOT NULL,
    FOREIGN KEY (RegionID) REFERENCES Regions(RegionID)
)
GO

-- 城市表
CREATE TABLE Cities (
    CityID INT PRIMARY KEY IDENTITY(1,1),
    CityName NVARCHAR(100) NOT NULL,
    CountryID INT NOT NULL,
    FOREIGN KEY (CountryID) REFERENCES Countries(CountryID)
)
GO

-- 门店表
CREATE TABLE Stores (
    StoreID INT PRIMARY KEY IDENTITY(1,1),
    StoreName NVARCHAR(100) NOT NULL,
    StoreCode NVARCHAR(20) NOT NULL,
    CityID INT NOT NULL,
    Address NVARCHAR(200) NOT NULL,
    Phone NVARCHAR(20) NULL,
    OpenDate DATE NOT NULL,
    Size DECIMAL(10, 2) NOT NULL, -- 门店面积（平方米）
    ManagerID INT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (CityID) REFERENCES Cities(CityID)
)
GO

-- 会员等级表
CREATE TABLE MembershipLevels (
    LevelID INT PRIMARY KEY IDENTITY(1,1),
    LevelName NVARCHAR(50) NOT NULL,
    PointsThreshold INT NOT NULL,
    DiscountRate DECIMAL(5, 2) NOT NULL,
    Description NVARCHAR(500) NULL
)
GO

-- 会员表
CREATE TABLE Members (
    MemberID INT PRIMARY KEY IDENTITY(1,1),
    MemberNumber NVARCHAR(20) NOT NULL UNIQUE,
    FullName NVARCHAR(100) NOT NULL,
    PhoneNumber NVARCHAR(20) NOT NULL,
    Email NVARCHAR(100) NULL,
    Gender NVARCHAR(10) NULL,
    BirthDate DATE NULL,
    RegisterDate DATE NOT NULL,
    LevelID INT NOT NULL,
    Points INT NOT NULL DEFAULT 0,
    LastPurchaseDate DATETIME NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (LevelID) REFERENCES MembershipLevels(LevelID)
)
GO

-- 促销活动表
CREATE TABLE Promotions (
    PromotionID INT PRIMARY KEY IDENTITY(1,1),
    PromotionName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500) NULL,
    StartDate DATETIME NOT NULL,
    EndDate DATETIME NOT NULL,
    DiscountRate DECIMAL(5, 2) NULL,
    DiscountAmount DECIMAL(10, 2) NULL,
    MinPurchaseAmount DECIMAL(10, 2) NULL,
    PromotionType NVARCHAR(50) NOT NULL, -- 折扣类型：固定金额、折扣率等
    CategoryID INT NULL, -- 适用类别ID，NULL表示全场
    ProductID INT NULL, -- 适用产品ID，NULL表示全场或类别
    IsActive BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (CategoryID) REFERENCES ProductCategories(CategoryID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
)
GO

-- 订单表
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    OrderNumber NVARCHAR(20) NOT NULL UNIQUE,
    OrderDate DATETIME NOT NULL,
    StoreID INT NOT NULL,
    MemberID INT NULL, -- NULL表示非会员购买
    EmployeeID INT NULL,
    TotalAmount DECIMAL(10, 2) NOT NULL,
    DiscountAmount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    PaymentAmount DECIMAL(10, 2) NOT NULL,
    PaymentMethod NVARCHAR(50) NOT NULL,
    OrderStatus NVARCHAR(20) NOT NULL,
    OrderChannel NVARCHAR(20) NOT NULL, -- 线上/线下
    PromotionID INT NULL,
    Remarks NVARCHAR(500) NULL,
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID),
    FOREIGN KEY (MemberID) REFERENCES Members(MemberID),
    FOREIGN KEY (PromotionID) REFERENCES Promotions(PromotionID)
)
GO

-- 订单明细表
CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10, 2) NOT NULL,
    Discount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    LineTotal DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
)
GO

-- 销售目标表
CREATE TABLE SalesTargets (
    TargetID INT PRIMARY KEY IDENTITY(1,1),
    Year INT NOT NULL,
    Month INT NULL, -- NULL表示年度目标
    Quarter INT NULL, -- NULL表示非季度目标
    StoreID INT NULL, -- NULL表示全公司目标
    CategoryID INT NULL, -- NULL表示全部类别
    TargetAmount DECIMAL(15, 2) NOT NULL,
    FOREIGN KEY (StoreID) REFERENCES Stores(StoreID),
    FOREIGN KEY (CategoryID) REFERENCES ProductCategories(CategoryID)
)
GO

-- 创建索引
CREATE INDEX IX_Products_CategoryID ON Products(CategoryID);
CREATE INDEX IX_Orders_OrderDate ON Orders(OrderDate);
CREATE INDEX IX_Orders_MemberID ON Orders(MemberID);
CREATE INDEX IX_Orders_StoreID ON Orders(StoreID);
CREATE INDEX IX_OrderDetails_OrderID ON OrderDetails(OrderID);
CREATE INDEX IX_OrderDetails_ProductID ON OrderDetails(ProductID);
GO

-- 插入数据

-- 用户数据
INSERT INTO Users (Username, Password, PhoneNumber, FullName, Email, Role)
VALUES 
('admin', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', '13800000001', '系统管理员', 'admin@dlrg.com', 'Administrator'),
('manager', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', '13800000002', '销售经理', 'manager@dlrg.com', 'Manager'),
('analyst', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', '13800000003', '数据分析师', 'analyst@dlrg.com', 'Analyst'),
('store1', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', '13800000004', '门店经理1', 'store1@dlrg.com', 'StoreManager'),
('store2', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', '13800000005', '门店经理2', 'store2@dlrg.com', 'StoreManager');
GO

-- 区域数据
INSERT INTO Regions (RegionName, Description)
VALUES 
('East Asia', 'Including China, Japan, Korea, etc.'),
('Southeast Asia', 'Including Thailand, Singapore, Malaysia, etc.'),
('Europe', 'Including UK, France, Germany, etc.'),
('North America', 'Including USA, Canada'),
('Oceania', 'Including Australia, New Zealand');
GO

-- 国家数据
INSERT INTO Countries (CountryName, RegionID, CountryCode)
VALUES 
('China', 1, 'CN'),
('Japan', 1, 'JP'),
('South Korea', 1, 'KR'),
('Thailand', 2, 'TH'),
('Singapore', 2, 'SG'),
('Malaysia', 2, 'MY'),
('United Kingdom', 3, 'UK'),
('France', 3, 'FR'),
('Germany', 3, 'DE'),
('United States', 4, 'US'),
('Canada', 4, 'CA'),
('Australia', 5, 'AU'),
('New Zealand', 5, 'NZ');
GO

-- 城市数据
INSERT INTO Cities (CityName, CountryID)
VALUES 
-- 中国城市
('Beijing', 1),
('Shanghai', 1),
('Guangzhou', 1),
('Shenzhen', 1),
('Chengdu', 1),
-- 日本城市
('Tokyo', 2),
('Osaka', 2),
-- 韩国城市
('Seoul', 3),
('Busan', 3),
-- 泰国城市
('Bangkok', 4),
-- 新加坡城市
('Singapore', 5),
-- 马来西亚城市
('Kuala Lumpur', 6),
-- 英国城市
('London', 7),
('Manchester', 7),
-- 法国城市
('Paris', 8),
-- 德国城市
('Berlin', 9),
('Munich', 9),
-- 美国城市
('New York', 10),
('Los Angeles', 10),
('Chicago', 10),
-- 加拿大城市
('Toronto', 11),
('Vancouver', 11),
-- 澳大利亚城市
('Sydney', 12),
('Melbourne', 12),
-- 新西兰城市
('Auckland', 13);
GO

-- 门店数据
INSERT INTO Stores (StoreName, StoreCode, CityID, Address, Phone, OpenDate, Size)
VALUES 
-- 中国门店
('Beijing Flagship Store', 'BJ001', 1, 'Chaoyang District, Jianguo Road 88', '+86-10-12345678', '2015-01-15', 1200),
('Beijing Xidan Store', 'BJ002', 1, 'Xicheng District, Xidan North Street 120', '+86-10-12345679', '2016-05-20', 800),
('Shanghai Nanjing Road Store', 'SH001', 2, 'Huangpu District, East Nanjing Road 829', '+86-21-12345678', '2014-11-08', 1500),
('Shanghai Xujiahui Store', 'SH002', 2, 'Xuhui District, Hongqiao Road 1', '+86-21-12345679', '2017-03-12', 1000),
('Guangzhou Tee Mall Store', 'GZ001', 3, 'Tianhe District, Tianhe Road 208', '+86-20-12345678', '2016-09-25', 1100),
('Shenzhen Huaqiang North Store', 'SZ001', 4, 'Futian District, Huaqiang North Road, SEG Plaza', '+86-755-12345678', '2018-01-30', 900),
('Chengdu Chunxi Road Store', 'CD001', 5, 'Jinjiang District, Chunxi Road 299', '+86-28-12345678', '2019-05-18', 850),

-- 日本门店
('Tokyo Ginza Store', 'TK001', 6, 'Chuo District, Ginza 4-6-16', '+81-3-12345678', '2017-12-10', 950),
('Osaka Shinsaibashi Store', 'OS001', 7, 'Chuo District, Shinsaibashi 2-2-22', '+81-6-12345678', '2018-11-05', 800),

-- 韩国门店
('Seoul Myeongdong Store', 'SL001', 8, 'Jung District, Myeongdong 2-ga 63-1', '+82-2-12345678', '2016-07-15', 750),
('Busan Haeundae Store', 'BS001', 9, 'Haeundae District, Jung-dong 1411-4', '+82-51-12345678', '2019-04-20', 700),

-- 其他亚洲门店
('Bangkok Siam Square Store', 'BK001', 10, 'Siam Square 991', '+66-2-12345678', '2018-08-12', 850),
('Singapore Orchard Road Store', 'SG001', 11, 'Orchard Road 238', '+65-12345678', '2017-10-01', 900),
('Kuala Lumpur Twin Towers Store', 'KL001', 12, 'Twin Towers Shopping Center 241', '+60-3-12345678', '2019-01-15', 950),

-- 欧洲门店
('London Oxford Street Store', 'LD001', 13, 'Oxford Street 123', '+44-20-12345678', '2016-04-22', 1000),
('London Covent Garden Store', 'LD002', 13, 'Covent Garden Market 45', '+44-20-12345679', '2018-06-10', 850),
('Paris Champs-Élysées Store', 'PR001', 15, 'Champs-Élysées Avenue 100', '+33-1-12345678', '2017-09-05', 1100),
('Berlin Kurfürstendamm Store', 'BL001', 16, 'Kurfürstendamm 231', '+49-30-12345678', '2018-05-15', 950),
('Munich Marienplatz Store', 'MU001', 17, 'Marienplatz 8', '+49-89-12345678', '2019-03-20', 800),

-- 北美门店
('New York Fifth Avenue Store', 'NY001', 18, '650 Fifth Avenue', '+1-212-12345678', '2015-11-28', 1300),
('New York Times Square Store', 'NY002', 18, '1 Times Square', '+1-212-12345679', '2017-08-15', 1100),
('Los Angeles Beverly Hills Store', 'LA001', 19, '9500 Beverly Boulevard', '+1-310-12345678', '2016-10-05', 1050),
('Chicago Michigan Avenue Store', 'CH001', 20, '540 North Michigan Avenue', '+1-312-12345678', '2018-07-12', 950),
('Toronto Eaton Centre Store', 'TR001', 21, '220 Yonge Street, Eaton Centre', '+1-416-12345678', '2017-05-20', 900),
('Vancouver Robson Street Store', 'VC001', 22, '1000 Robson Street', '+1-604-12345678', '2019-02-10', 850),

-- 大洋洲门店
('Sydney George Street Store', 'SD001', 23, '388 George Street', '+61-2-12345678', '2016-03-25', 980),
('Melbourne Collins Street Store', 'MB001', 24, '250 Collins Street', '+61-3-12345678', '2018-09-18', 920),
('Auckland Queen Street Store', 'AK001', 25, '65 Queen Street', '+64-9-12345678', '2019-06-30', 800);
GO

-- 产品类别数据
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
-- 主类别
('Electronics', NULL, 'Including phones, computers, cameras and other electronic devices'),
('Home & Living', NULL, 'Including furniture, kitchen appliances, bedding, etc.'),
('Clothing', NULL, 'Including men''s, women''s, and children''s clothing'),
('Food & Beverage', NULL, 'Including snacks, drinks, condiments, etc.'),
('Daily Necessities', NULL, 'Including cosmetics, personal care, cleaning supplies, etc.');

-- 电子产品子类别
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
('Smartphones', 1, 'Various brands of smartphones'),
('Laptops', 1, 'Various brands of notebook computers'),
('Tablets', 1, 'Various brands of tablet computers'),
('Cameras', 1, 'Digital cameras, SLR cameras, etc.'),
('Audio Equipment', 1, 'Headphones, speakers, etc.');

-- 家居用品子类别
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
('Furniture', 2, 'Sofas, tables, chairs, beds, etc.'),
('Kitchen Appliances', 2, 'Cookware, tableware, small kitchen appliances, etc.'),
('Bedding', 2, 'Bed sheets, quilts, pillows, etc.'),
('Home Decor', 2, 'Decorative paintings, vases, ornaments, etc.'),
('Lighting', 2, 'Table lamps, chandeliers, floor lamps, etc.');

-- 服装子类别
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
('Men''s Clothing', 3, 'Men''s apparel'),
('Women''s Clothing', 3, 'Women''s apparel'),
('Children''s Clothing', 3, 'Children''s apparel'),
('Sportswear', 3, 'Sports tops, pants, sets, etc.'),
('Accessories', 3, 'Hats, scarves, gloves, etc.');

-- 食品子类别
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
('Snacks', 4, 'Cookies, candy, chips, etc.'),
('Beverages', 4, 'Water, tea, coffee, juice, etc.'),
('Condiments', 4, 'Soy sauce, vinegar, spices, etc.'),
('Dairy Products', 4, 'Milk, cheese, yogurt, etc.'),
('Staple Foods', 4, 'Rice, noodles, oil, etc.');

-- 日用百货子类别
INSERT INTO ProductCategories (CategoryName, ParentCategoryID, Description)
VALUES 
('Cosmetics', 5, 'Facial care, makeup, etc.'),
('Personal Care', 5, 'Shampoo, shower gel, toothpaste, etc.'),
('Cleaning Supplies', 5, 'Laundry detergent, dish soap, mops, etc.'),
('Paper Products', 5, 'Tissues, toilet paper, etc.'),
('Stationery', 5, 'Pens, notebooks, folders, etc.');
GO

-- 会员等级数据
INSERT INTO MembershipLevels (LevelName, PointsThreshold, DiscountRate, Description)
VALUES 
('Regular Member', 0, 0.98, 'Basic membership level, enjoy 2% discount'),
('Silver Member', 1000, 0.95, 'Intermediate membership level, enjoy 5% discount'),
('Gold Member', 5000, 0.90, 'Advanced membership level, enjoy 10% discount'),
('Diamond Member', 20000, 0.85, 'Highest membership level, enjoy 15% discount');
GO

-- 产品数据 (部分示例)
-- 插入智能手机产品
INSERT INTO Products (ProductName, CategoryID, SKU, UnitPrice, CostPrice, InventoryQty, ReorderLevel)
VALUES
('iPhone 14 Pro 256GB Space Black', 6, 'PH-APP-001', 8999.00, 6500.00, 120, 20),
('Samsung Galaxy S23 Ultra 512GB Phantom Black', 6, 'PH-SAM-001', 9299.00, 6700.00, 85, 15),
('Xiaomi 13 Pro 256GB Ceramic White', 6, 'PH-XM-001', 4999.00, 3500.00, 150, 25),
('Huawei P60 Pro 256GB Snow White', 6, 'PH-HW-001', 6988.00, 4800.00, 110, 20),
('OPPO Find X6 Pro 512GB Starry Black', 6, 'PH-OPPO-001', 5999.00, 4200.00, 90, 18);

-- 插入笔记本电脑产品
INSERT INTO Products (ProductName, CategoryID, SKU, UnitPrice, CostPrice, InventoryQty, ReorderLevel)
VALUES
('MacBook Pro 14-inch M2 Pro', 7, 'LT-APP-001', 14999.00, 11000.00, 60, 10),
('Lenovo ThinkPad X1 Carbon', 7, 'LT-LEN-001', 12999.00, 9000.00, 45, 8),
('Dell XPS 15', 7, 'LT-DELL-001', 13499.00, 9500.00, 40, 8),
('ASUS ROG Gaming Laptop', 7, 'LT-ASUS-001', 11999.00, 8500.00, 35, 7),
('HP Spectre x360 Convertible Laptop', 7, 'LT-HP-001', 10999.00, 7800.00, 30, 6);

-- 插入平板电脑产品
INSERT INTO Products (ProductName, CategoryID, SKU, UnitPrice, CostPrice, InventoryQty, ReorderLevel)
VALUES
('iPad Pro 12.9-inch', 8, 'TB-APP-001', 8299.00, 5800.00, 80, 15),
('Samsung Galaxy Tab S9 Ultra', 8, 'TB-SAM-001', 7699.00, 5400.00, 65, 12),
('Huawei MatePad Pro 12.6-inch', 8, 'TB-HW-001', 5299.00, 3700.00, 70, 14),
('Xiaomi Pad 6 Pro', 8, 'TB-XM-001', 3299.00, 2200.00, 95, 18),
('Lenovo Xiaoxin Pad Pro 2023', 8, 'TB-LEN-001', 2499.00, 1700.00, 100, 20);

-- 家具产品
INSERT INTO Products (ProductName, CategoryID, SKU, UnitPrice, CostPrice, InventoryQty, ReorderLevel)
VALUES
('Nordic Style Three-Seater Sofa', 11, 'FN-001', 5999.00, 3500.00, 15, 3),
('Simple Solid Wood Dining Table Set', 11, 'FN-002', 4599.00, 2800.00, 12, 2),
('Modern Simple Bookcase', 11, 'FN-003', 1999.00, 1200.00, 20, 4),
('Soft Storage Bed 1.8m', 11, 'FN-004', 3999.00, 2400.00, 10, 2),
('Solid Wood Side Table', 11, 'FN-005', 899.00, 500.00, 25, 5);

-- 厨房用具产品
INSERT INTO Products (ProductName, CategoryID, SKU, UnitPrice, CostPrice, InventoryQty, ReorderLevel)
VALUES
('Stainless Steel Cookware Set (4 pieces)', 12, 'KW-001', 1299.00, 700.00, 30, 6),
('German Imported Knife Set', 12, 'KW-002', 1599.00, 900.00, 25, 5),
('Home Automatic Coffee Machine', 12, 'KW-003', 2999.00, 1800.00, 20, 4),
('Multi-function Food Processor', 12, 'KW-004', 899.00, 500.00, 35, 7),
('High-end Bone China Dinnerware Set', 12, 'KW-005', 1199.00, 650.00, 40, 8);
GO

-- 更多商品数据...

-- 插入会员数据
INSERT INTO Members (MemberNumber, FullName, PhoneNumber, Email, Gender, BirthDate, RegisterDate, LevelID, Points, LastPurchaseDate)
VALUES
('M202001001', 'Zhang Wei', '13900000001', 'zhangwei@example.com', 'Male', '1985-05-12', '2020-01-15', 3, 8500, '2023-08-15'),
('M202001002', 'Wang Fang', '13900000002', 'wangfang@example.com', 'Female', '1990-09-23', '2020-01-20', 4, 25000, '2023-09-01'),
('M202002001', 'Li Na', '13900000003', 'lina@example.com', 'Female', '1988-03-08', '2020-02-05', 3, 9800, '2023-08-28'),
('M202002002', 'Liu Qiang', '13900000004', 'liuqiang@example.com', 'Male', '1982-11-17', '2020-02-10', 2, 3500, '2023-07-20'),
('M202003001', 'Chen Ming', '13900000005', 'chenming@example.com', 'Male', '1979-07-30', '2020-03-01', 4, 21000, '2023-09-05'),
('M202003002', 'Zhao Xia', '13900000006', 'zhaoxia@example.com', 'Female', '1992-04-15', '2020-03-15', 1, 800, '2023-06-10'),
('M202004001', 'Yang Yang', '13900000007', 'yangyang@example.com', 'Male', '1995-12-03', '2020-04-02', 2, 2500, '2023-08-05'),
('M202004002', 'Zhou Ting', '13900000008', 'zhouting@example.com', 'Female', '1987-01-25', '2020-04-10', 3, 7200, '2023-09-02'),
('M202005001', 'Wu Lei', '13900000009', 'wulei@example.com', 'Male', '1980-08-18', '2020-05-05', 2, 4100, '2023-08-20'),
('M202005002', 'Zheng Hong', '13900000010', 'zhenghong@example.com', 'Female', '1993-06-07', '2020-05-12', 1, 950, '2023-09-03'),
('M202006001', 'Sun Ming', '13900000011', 'sunming@example.com', 'Male', '1984-02-14', '2020-06-01', 2, 3200, '2023-08-10'),
('M202006002', 'Lin Fang', '13900000012', 'linfang@example.com', 'Female', '1991-10-20', '2020-06-15', 3, 6800, '2023-09-01'),
('M202007001', 'Zhu Hua', '13900000013', 'zhuhua@example.com', 'Male', '1978-12-05', '2020-07-03', 4, 22000, '2023-08-25'),
('M202007002', 'He Li', '13900000014', 'heli@example.com', 'Female', '1989-07-16', '2020-07-20', 2, 3900, '2023-07-15'),
('M202008001', 'Ma Chao', '13900000015', 'machao@example.com', 'Male', '1994-04-30', '2020-08-05', 1, 750, '2023-06-20');
GO

-- 插入促销活动数据
INSERT INTO Promotions (PromotionName, Description, StartDate, EndDate, DiscountRate, DiscountAmount, MinPurchaseAmount, PromotionType, CategoryID, ProductID)
VALUES
('New Year Special', 'New Year period all products 15% off', '2023-01-15', '2023-02-15', 0.85, NULL, 500.00, 'DiscountRate', NULL, NULL),
('Electronics Special', 'Electronics category: 300 off for every 3000', '2023-03-01', '2023-03-15', NULL, 300.00, 3000.00, 'Threshold', 1, NULL),
('Clothing Clearance', 'Clothing category up to 50% off', '2023-04-10', '2023-04-30', 0.50, NULL, NULL, 'DiscountRate', 3, NULL),
('iPhone New Release', 'iPhone new product special 200 off', '2023-05-15', '2023-05-30', NULL, 200.00, NULL, 'DirectDiscount', NULL, 1),
('618 Shopping Festival', 'Site-wide: 100 off for every 1000', '2023-06-01', '2023-06-20', NULL, 100.00, 1000.00, 'Threshold', NULL, NULL),
('Summer Laptop Special', 'Selected laptops: 800 off for every 8000', '2023-07-01', '2023-07-31', NULL, 800.00, 8000.00, 'Threshold', 7, NULL),
('Mid-Autumn Gift Promotion', 'Mid-Autumn Festival gift category 10% off', '2023-09-20', '2023-10-05', 0.90, NULL, NULL, 'DiscountRate', 4, NULL),
('Double 11 Pre-heat', 'Site-wide: 400 off for every 3000', '2023-11-01', '2023-11-10', NULL, 400.00, 3000.00, 'Threshold', NULL, NULL),
('Double 11 Carnival', 'Site-wide lowest 30% off', '2023-11-11', '2023-11-12', 0.70, NULL, NULL, 'DiscountRate', NULL, NULL),
('Year-End Big Sale', 'Lowest price of the year', '2023-12-15', '2023-12-31', 0.75, NULL, NULL, 'DiscountRate', NULL, NULL);
GO

-- 生成订单和订单明细数据
-- 创建临时订单数据生成存储过程
GO
CREATE PROCEDURE GenerateOrdersData
AS
BEGIN
    DECLARE @OrderID INT
    DECLARE @OrderCounter INT = 1
    DECLARE @TotalOrders INT = 1000  -- 生成1000个订单
    DECLARE @StartDate DATETIME = '2023-01-01'
    DECLARE @EndDate DATETIME = '2023-09-10'
    DECLARE @DateRange INT = DATEDIFF(DAY, @StartDate, @EndDate)
    
    WHILE @OrderCounter <= @TotalOrders
    BEGIN
        -- 生成订单基本信息
        DECLARE @OrderDate DATETIME = DATEADD(DAY, RAND() * @DateRange, @StartDate)
        DECLARE @StoreID INT = (SELECT TOP 1 StoreID FROM Stores ORDER BY NEWID())
        DECLARE @MemberID INT = CASE WHEN RAND() > 0.3 THEN (SELECT TOP 1 MemberID FROM Members ORDER BY NEWID()) ELSE NULL END
        DECLARE @PromotionID INT = CASE WHEN RAND() > 0.7 THEN (SELECT TOP 1 PromotionID FROM Promotions WHERE @OrderDate BETWEEN StartDate AND EndDate ORDER BY NEWID()) ELSE NULL END
        DECLARE @OrderNumber NVARCHAR(20) = 'ORD' + FORMAT(@OrderDate, 'yyyyMMdd') + RIGHT('000' + CAST(@OrderCounter AS NVARCHAR(3)), 3)
        DECLARE @PaymentMethod NVARCHAR(50) = CASE 
            WHEN RAND() < 0.4 THEN 'WeChat'
            WHEN RAND() < 0.7 THEN 'AliPay'
            WHEN RAND() < 0.9 THEN 'Credit Card'
            ELSE 'Cash'
        END
        DECLARE @OrderChannel NVARCHAR(20) = CASE WHEN RAND() < 0.7 THEN 'Offline' ELSE 'Online' END
        
        -- 插入订单头
        INSERT INTO Orders (OrderNumber, OrderDate, StoreID, MemberID, TotalAmount, DiscountAmount, PaymentAmount, PaymentMethod, OrderStatus, OrderChannel, PromotionID)
        VALUES (@OrderNumber, @OrderDate, @StoreID, @MemberID, 0, 0, 0, @PaymentMethod, 'Finished', @OrderChannel, @PromotionID)
        
        SET @OrderID = SCOPE_IDENTITY()
        
        -- 为每个订单生成1-5个明细
        DECLARE @DetailCount INT = FLOOR(RAND() * 5) + 1
        DECLARE @DetailCounter INT = 1
        DECLARE @TotalAmount DECIMAL(10, 2) = 0
        DECLARE @TotalDiscount DECIMAL(10, 2) = 0
        
        WHILE @DetailCounter <= @DetailCount
        BEGIN
            DECLARE @ProductID INT = (SELECT TOP 1 ProductID FROM Products ORDER BY NEWID())
            DECLARE @Quantity INT = FLOOR(RAND() * 3) + 1
            DECLARE @UnitPrice DECIMAL(10, 2) = (SELECT UnitPrice FROM Products WHERE ProductID = @ProductID)
            DECLARE @Discount DECIMAL(10, 2) = CASE 
                WHEN @PromotionID IS NOT NULL THEN @UnitPrice * (1 - (SELECT ISNULL(DiscountRate, 0) FROM Promotions WHERE PromotionID = @PromotionID)) 
                WHEN @MemberID IS NOT NULL THEN @UnitPrice * (1 - (SELECT DiscountRate FROM MembershipLevels ml JOIN Members m ON ml.LevelID = m.LevelID WHERE m.MemberID = @MemberID))
                ELSE 0
            END
            DECLARE @LineTotal DECIMAL(10, 2) = (@UnitPrice - @Discount) * @Quantity
            
            -- 插入订单明细
            INSERT INTO OrderDetails (OrderID, ProductID, Quantity, UnitPrice, Discount, LineTotal)
            VALUES (@OrderID, @ProductID, @Quantity, @UnitPrice, @Discount * @Quantity, @LineTotal)
            
            SET @TotalAmount = @TotalAmount + (@UnitPrice * @Quantity)
            SET @TotalDiscount = @TotalDiscount + (@Discount * @Quantity)
            SET @DetailCounter = @DetailCounter + 1
        END
        
        -- 更新订单头的金额
        UPDATE Orders
        SET TotalAmount = @TotalAmount,
            DiscountAmount = @TotalDiscount,
            PaymentAmount = @TotalAmount - @TotalDiscount
        WHERE OrderID = @OrderID
        
        SET @OrderCounter = @OrderCounter + 1
    END
END
GO

-- 执行存储过程生成订单数据
EXEC GenerateOrdersData
GO

-- 删除临时存储过程
DROP PROCEDURE GenerateOrdersData
GO

-- 生成销售目标数据
INSERT INTO SalesTargets (Year, Month, Quarter, StoreID, CategoryID, TargetAmount)
VALUES
-- 公司整体年度目标
(2023, NULL, NULL, NULL, NULL, 50000000),

-- 公司整体季度目标
(2023, NULL, 1, NULL, NULL, 12000000),
(2023, NULL, 2, NULL, NULL, 13000000),
(2023, NULL, 3, NULL, NULL, 15000000),
(2023, NULL, 4, NULL, NULL, 20000000),

-- 公司整体月度目标
(2023, 1, NULL, NULL, NULL, 3500000),
(2023, 2, NULL, NULL, NULL, 4000000),
(2023, 3, NULL, NULL, NULL, 4500000),
(2023, 4, NULL, NULL, NULL, 4200000),
(2023, 5, NULL, NULL, NULL, 4300000),
(2023, 6, NULL, NULL, NULL, 4500000),
(2023, 7, NULL, NULL, NULL, 5000000),
(2023, 8, NULL, NULL, NULL, 5000000),
(2023, 9, NULL, NULL, NULL, 5000000),
(2023, 10, NULL, NULL, NULL, 6000000),
(2023, 11, NULL, NULL, NULL, 7000000),
(2023, 12, NULL, NULL, NULL, 7000000),

-- 各区域和类别的目标（示例）
-- 电子产品类别年度目标
(2023, NULL, NULL, NULL, 1, 15000000),
-- 家居用品类别年度目标
(2023, NULL, NULL, NULL, 2, 10000000),
-- 服装类别年度目标
(2023, NULL, NULL, NULL, 3, 12000000),
-- 食品类别年度目标
(2023, NULL, NULL, NULL, 4, 8000000),
-- 日用百货类别年度目标
(2023, NULL, NULL, NULL, 5, 5000000),

-- 主要门店的月度目标（示例）
-- 北京旗舰店7-9月目标
(2023, 7, NULL, 1, NULL, 400000),
(2023, 8, NULL, 1, NULL, 450000),
(2023, 9, NULL, 1, NULL, 480000),
-- 上海南京路店7-9月目标
(2023, 7, NULL, 3, NULL, 380000),
(2023, 8, NULL, 3, NULL, 420000),
(2023, 9, NULL, 3, NULL, 450000),
-- 纽约第五大道店7-9月目标
(2023, 7, NULL, 21, NULL, 500000),
(2023, 8, NULL, 21, NULL, 550000),
(2023, 9, NULL, 21, NULL, 600000),
-- 伦敦牛津街店7-9月目标
(2023, 7, NULL, 15, NULL, 420000),
(2023, 8, NULL, 15, NULL, 450000),
(2023, 9, NULL, 15, NULL, 480000);
GO

-- 创建视图简化查询
-- 创建销售概览视图
CREATE VIEW vw_SalesOverview AS
SELECT 
    o.OrderID, 
    o.OrderNumber, 
    o.OrderDate, 
    o.TotalAmount, 
    o.DiscountAmount, 
    o.PaymentAmount,
    o.PaymentMethod, 
    o.OrderStatus, 
    o.OrderChannel,
    s.StoreID, 
    s.StoreName,
    c.CityID, 
    c.CityName,
    co.CountryID, 
    co.CountryName,
    r.RegionID, 
    r.RegionName,
    m.MemberID, 
    m.MemberNumber, 
    m.FullName AS MemberName,
    ml.LevelID, 
    ml.LevelName AS MemberLevel,
    p.PromotionID, 
    p.PromotionName
FROM Orders o
LEFT JOIN Stores s ON o.StoreID = s.StoreID
LEFT JOIN Cities c ON s.CityID = c.CityID
LEFT JOIN Countries co ON c.CountryID = co.CountryID
LEFT JOIN Regions r ON co.RegionID = r.RegionID
LEFT JOIN Members m ON o.MemberID = m.MemberID
LEFT JOIN MembershipLevels ml ON m.LevelID = ml.LevelID
LEFT JOIN Promotions p ON o.PromotionID = p.PromotionID;
GO

-- 创建销售明细视图
CREATE VIEW vw_SalesDetails AS
SELECT 
    o.OrderID, 
    o.OrderNumber, 
    o.OrderDate, 
    od.OrderDetailID,
    od.ProductID, 
    p.ProductName, 
    p.SKU,
    od.Quantity, 
    od.UnitPrice, 
    od.Discount, 
    od.LineTotal,
    pc1.CategoryID, 
    pc1.CategoryName,
    pc2.CategoryID AS ParentCategoryID, 
    pc2.CategoryName AS ParentCategoryName,
    o.StoreID, 
    s.StoreName,
    o.MemberID, 
    m.MemberNumber,
    o.OrderChannel,
    o.PromotionID, 
    pr.PromotionName
FROM OrderDetails od
JOIN Orders o ON od.OrderID = o.OrderID
JOIN Products p ON od.ProductID = p.ProductID
JOIN ProductCategories pc1 ON p.CategoryID = pc1.CategoryID
LEFT JOIN ProductCategories pc2 ON pc1.ParentCategoryID = pc2.CategoryID
JOIN Stores s ON o.StoreID = s.StoreID
LEFT JOIN Members m ON o.MemberID = m.MemberID
LEFT JOIN Promotions pr ON o.PromotionID = pr.PromotionID;
GO

-- 创建会员分析视图
CREATE VIEW vw_MemberAnalysis AS
SELECT 
    m.MemberID, 
    m.MemberNumber, 
    m.FullName, 
    m.Gender, 
    m.BirthDate,
    m.RegisterDate, 
    DATEDIFF(YEAR, m.RegisterDate, GETDATE()) AS MembershipYears,
    m.Points, 
    ml.LevelID, 
    ml.LevelName, 
    ml.DiscountRate,
    m.LastPurchaseDate,
    DATEDIFF(DAY, m.LastPurchaseDate, GETDATE()) AS DaysSinceLastPurchase,
    COUNT(DISTINCT o.OrderID) AS OrderCount,
    SUM(o.PaymentAmount) AS TotalSpent,
    AVG(o.PaymentAmount) AS AvgOrderAmount,
    MAX(o.OrderDate) AS LastOrderDate
FROM Members m
JOIN MembershipLevels ml ON m.LevelID = ml.LevelID
LEFT JOIN Orders o ON m.MemberID = o.MemberID
GROUP BY 
    m.MemberID, m.MemberNumber, m.FullName, m.Gender, m.BirthDate,
    m.RegisterDate, m.Points, ml.LevelID, ml.LevelName, ml.DiscountRate,
    m.LastPurchaseDate;
GO

-- 创建产品销售分析视图
CREATE VIEW vw_ProductSalesAnalysis AS
SELECT 
    p.ProductID, 
    p.ProductName, 
    p.SKU, 
    p.UnitPrice AS CurrentPrice,
    pc1.CategoryID, 
    pc1.CategoryName,
    pc2.CategoryID AS ParentCategoryID, 
    pc2.CategoryName AS ParentCategoryName,
    COUNT(DISTINCT od.OrderID) AS OrderCount,
    SUM(od.Quantity) AS TotalQuantity,
    SUM(od.LineTotal) AS TotalRevenue,
    AVG(od.UnitPrice) AS AverageSellingPrice,
    SUM(od.Discount) AS TotalDiscount,
    MAX(o.OrderDate) AS LastSoldDate
FROM Products p
JOIN ProductCategories pc1 ON p.CategoryID = pc1.CategoryID
LEFT JOIN ProductCategories pc2 ON pc1.ParentCategoryID = pc2.CategoryID
LEFT JOIN OrderDetails od ON p.ProductID = od.ProductID
LEFT JOIN Orders o ON od.OrderID = o.OrderID
GROUP BY 
    p.ProductID, p.ProductName, p.SKU, p.UnitPrice,
    pc1.CategoryID, pc1.CategoryName, pc2.CategoryID, pc2.CategoryName;
GO

-- 创建门店销售分析视图
CREATE VIEW vw_StoreSalesAnalysis AS
SELECT 
    s.StoreID, 
    s.StoreName, 
    s.StoreCode, 
    s.Size AS StoreSize,
    c.CityID, 
    c.CityName,
    co.CountryID, 
    co.CountryName,
    r.RegionID, 
    r.RegionName,
    COUNT(DISTINCT o.OrderID) AS OrderCount,
    SUM(o.PaymentAmount) AS TotalSales,
    AVG(o.PaymentAmount) AS AverageOrderValue,
    SUM(o.DiscountAmount) AS TotalDiscount,
    SUM(o.PaymentAmount) / s.Size AS SalesPerSquareMeter,
    MAX(o.OrderDate) AS LatestOrderDate
FROM Stores s
JOIN Cities c ON s.CityID = c.CityID
JOIN Countries co ON c.CountryID = co.CountryID
JOIN Regions r ON co.RegionID = r.RegionID
LEFT JOIN Orders o ON s.StoreID = o.StoreID
GROUP BY 
    s.StoreID, s.StoreName, s.StoreCode, s.Size,
    c.CityID, c.CityName, co.CountryID, co.CountryName, r.RegionID, r.RegionName;
GO

-- 创建促销效果分析视图
CREATE VIEW vw_PromotionEffectiveness AS
SELECT 
    p.PromotionID, 
    p.PromotionName, 
    p.PromotionType, 
    p.StartDate, 
    p.EndDate,
    DATEDIFF(DAY, p.StartDate, p.EndDate) + 1 AS PromotionDuration,
    p.DiscountRate, 
    p.DiscountAmount, 
    p.MinPurchaseAmount,
    pc.CategoryID, 
    pc.CategoryName,
    pr.ProductID, 
    pr.ProductName,
    COUNT(DISTINCT o.OrderID) AS OrderCount,
    SUM(o.PaymentAmount) AS TotalSales,
    SUM(o.DiscountAmount) AS TotalDiscount,
    AVG(o.DiscountAmount / o.TotalAmount) AS AverageDiscountRate,
    SUM(o.DiscountAmount) / COUNT(DISTINCT o.OrderID) AS AverageDiscountPerOrder
FROM Promotions p
LEFT JOIN ProductCategories pc ON p.CategoryID = pc.CategoryID
LEFT JOIN Products pr ON p.ProductID = pr.ProductID
LEFT JOIN Orders o ON p.PromotionID = o.PromotionID
GROUP BY 
    p.PromotionID, p.PromotionName, p.PromotionType, p.StartDate, p.EndDate,
    p.DiscountRate, p.DiscountAmount, p.MinPurchaseAmount,
    pc.CategoryID, pc.CategoryName, pr.ProductID, pr.ProductName;
GO

-- 创建存储过程：获取指定时间范围的销售趋势
CREATE PROCEDURE sp_GetSalesTrend
    @StartDate DATE,
    @EndDate DATE,
    @Interval VARCHAR(10) = 'day',  -- 'day', 'week', 'month'
    @StoreID INT = NULL,
    @CategoryID INT = NULL
AS
BEGIN
    IF @Interval = 'day'
    BEGIN
        SELECT 
            CAST(o.OrderDate AS DATE) AS DatePoint,
            COUNT(DISTINCT o.OrderID) AS OrderCount,
            SUM(o.PaymentAmount) AS TotalSales,
            AVG(o.PaymentAmount) AS AvgOrderValue
        FROM Orders o
        LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
        LEFT JOIN Products p ON od.ProductID = p.ProductID
        WHERE o.OrderDate BETWEEN @StartDate AND @EndDate
            AND (@StoreID IS NULL OR o.StoreID = @StoreID)
            AND (@CategoryID IS NULL OR p.CategoryID = @CategoryID OR 
                EXISTS (SELECT 1 FROM ProductCategories pc WHERE p.CategoryID = pc.CategoryID AND pc.ParentCategoryID = @CategoryID))
        GROUP BY CAST(o.OrderDate AS DATE)
        ORDER BY DatePoint;
    END
    ELSE IF @Interval = 'week'
    BEGIN
        SELECT 
            DATEADD(DAY, 1-DATEPART(WEEKDAY, o.OrderDate), CAST(o.OrderDate AS DATE)) AS WeekStart,
            COUNT(DISTINCT o.OrderID) AS OrderCount,
            SUM(o.PaymentAmount) AS TotalSales,
            AVG(o.PaymentAmount) AS AvgOrderValue
        FROM Orders o
        LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
        LEFT JOIN Products p ON od.ProductID = p.ProductID
        WHERE o.OrderDate BETWEEN @StartDate AND @EndDate
            AND (@StoreID IS NULL OR o.StoreID = @StoreID)
            AND (@CategoryID IS NULL OR p.CategoryID = @CategoryID OR 
                EXISTS (SELECT 1 FROM ProductCategories pc WHERE p.CategoryID = pc.CategoryID AND pc.ParentCategoryID = @CategoryID))
        GROUP BY DATEADD(DAY, 1-DATEPART(WEEKDAY, o.OrderDate), CAST(o.OrderDate AS DATE))
        ORDER BY WeekStart;
    END
    ELSE IF @Interval = 'month'
    BEGIN
        SELECT 
            DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS MonthStart,
            COUNT(DISTINCT o.OrderID) AS OrderCount,
            SUM(o.PaymentAmount) AS TotalSales,
            AVG(o.PaymentAmount) AS AvgOrderValue
        FROM Orders o
        LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
        LEFT JOIN Products p ON od.ProductID = p.ProductID
        WHERE o.OrderDate BETWEEN @StartDate AND @EndDate
            AND (@StoreID IS NULL OR o.StoreID = @StoreID)
            AND (@CategoryID IS NULL OR p.CategoryID = @CategoryID OR 
                EXISTS (SELECT 1 FROM ProductCategories pc WHERE p.CategoryID = pc.CategoryID AND pc.ParentCategoryID = @CategoryID))
        GROUP BY DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1)
        ORDER BY MonthStart;
    END
END
GO

-- 创建存储过程：获取指定时间范围的销售目标完成情况
CREATE PROCEDURE sp_GetSalesTargetAchievement
    @Year INT,
    @Month INT = NULL,
    @Quarter INT = NULL,
    @StoreID INT = NULL,
    @CategoryID INT = NULL
AS
BEGIN
    WITH SalesData AS (
        SELECT 
            YEAR(o.OrderDate) AS SalesYear,
            MONTH(o.OrderDate) AS SalesMonth,
            CASE 
                WHEN MONTH(o.OrderDate) <= 3 THEN 1
                WHEN MONTH(o.OrderDate) <= 6 THEN 2
                WHEN MONTH(o.OrderDate) <= 9 THEN 3
                ELSE 4
            END AS SalesQuarter,
            o.StoreID,
            p.CategoryID,
            pc.ParentCategoryID,
            SUM(od.LineTotal) AS ActualSales
        FROM Orders o
        JOIN OrderDetails od ON o.OrderID = od.OrderID
        JOIN Products p ON od.ProductID = p.ProductID
        JOIN ProductCategories pc ON p.CategoryID = pc.CategoryID
        WHERE YEAR(o.OrderDate) = @Year
            AND (@Month IS NULL OR MONTH(o.OrderDate) = @Month)
            AND (@Quarter IS NULL OR 
                (MONTH(o.OrderDate) BETWEEN (@Quarter-1)*3+1 AND @Quarter*3))
        GROUP BY 
            YEAR(o.OrderDate),
            MONTH(o.OrderDate),
            CASE 
                WHEN MONTH(o.OrderDate) <= 3 THEN 1
                WHEN MONTH(o.OrderDate) <= 6 THEN 2
                WHEN MONTH(o.OrderDate) <= 9 THEN 3
                ELSE 4
            END,
            o.StoreID,
            p.CategoryID,
            pc.ParentCategoryID
    )
    
    SELECT 
        t.Year,
        t.Month,
        t.Quarter,
        t.StoreID,
        s.StoreName,
        t.CategoryID,
        pc.CategoryName,
        t.TargetAmount,
        COALESCE(SUM(sd.ActualSales), 0) AS ActualSales,
        CASE WHEN t.TargetAmount > 0 
             THEN COALESCE(SUM(sd.ActualSales), 0) / t.TargetAmount * 100 
             ELSE 0 
        END AS AchievementPercentage
    FROM SalesTargets t
    LEFT JOIN Stores s ON t.StoreID = s.StoreID
    LEFT JOIN ProductCategories pc ON t.CategoryID = pc.CategoryID
    LEFT JOIN SalesData sd ON 
        t.Year = sd.SalesYear
        AND (t.Month IS NULL OR t.Month = sd.SalesMonth)
        AND (t.Quarter IS NULL OR t.Quarter = sd.SalesQuarter)
        AND (t.StoreID IS NULL OR t.StoreID = sd.StoreID)
        AND (t.CategoryID IS NULL OR t.CategoryID = sd.CategoryID OR t.CategoryID = sd.ParentCategoryID)
    WHERE t.Year = @Year
        AND (@Month IS NULL OR t.Month = @Month)
        AND (@Quarter IS NULL OR t.Quarter = @Quarter)
        AND (@StoreID IS NULL OR t.StoreID = @StoreID)
        AND (@CategoryID IS NULL OR t.CategoryID = @CategoryID)
    GROUP BY
        t.Year,
        t.Month,
        t.Quarter,
        t.StoreID,
        s.StoreName,
        t.CategoryID,
        pc.CategoryName,
        t.TargetAmount
    ORDER BY
        t.Year, t.Quarter, t.Month, t.StoreID, t.CategoryID;
END
GO

-- 创建存储过程：获取商品畅销排行榜
CREATE PROCEDURE sp_GetTopSellingProducts
    @StartDate DATE,
    @EndDate DATE,
    @CategoryID INT = NULL,
    @StoreID INT = NULL,
    @TopN INT = 10
AS
BEGIN
    SELECT TOP (@TopN)
        p.ProductID,
        p.ProductName,
        p.SKU,
        pc.CategoryID,
        pc.CategoryName,
        SUM(od.Quantity) AS TotalQuantity,
        SUM(od.LineTotal) AS TotalRevenue,
        COUNT(DISTINCT o.OrderID) AS OrderCount
    FROM Products p
    JOIN ProductCategories pc ON p.CategoryID = pc.CategoryID
    JOIN OrderDetails od ON p.ProductID = od.ProductID
    JOIN Orders o ON od.OrderID = o.OrderID
    WHERE o.OrderDate BETWEEN @StartDate AND @EndDate
        AND (@CategoryID IS NULL OR p.CategoryID = @CategoryID OR pc.ParentCategoryID = @CategoryID)
        AND (@StoreID IS NULL OR o.StoreID = @StoreID)
    GROUP BY p.ProductID, p.ProductName, p.SKU, pc.CategoryID, pc.CategoryName
    ORDER BY TotalRevenue DESC;
END
GO