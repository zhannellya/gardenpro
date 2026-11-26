/*
    GardenProDB — толық дерекқор скрипті
    Visual Studio / SSMS: (localdb)\MSSQLLocalDB немесе .\SQLEXPRESS серверіне қосылып орындаңыз.
*/
SET NOCOUNT ON;
GO

IF DB_ID(N'GardenProDB') IS NOT NULL
BEGIN
    ALTER DATABASE GardenProDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GardenProDB;
END
GO

CREATE DATABASE GardenProDB;
GO

USE GardenProDB;
GO

/* -------------------- Кестелер -------------------- */

CREATE TABLE dbo.Categories (
    CategoryId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
    Name         NVARCHAR(100) NOT NULL,
    Description  NVARCHAR(400) NULL,
    ImageUrl     NVARCHAR(260) NULL,
    IsActive     BIT NOT NULL CONSTRAINT DF_Categories_IsActive DEFAULT (1)
);

CREATE TABLE dbo.Products (
    ProductId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Products PRIMARY KEY,
    Name         NVARCHAR(150) NOT NULL,
    Category     NVARCHAR(100) NOT NULL,
    Price        DECIMAL(12,2) NOT NULL,
    Stock        INT NOT NULL,
    Description  NVARCHAR(1000) NOT NULL,
    ImageUrl     NVARCHAR(260) NULL,
    Status       NVARCHAR(30) NOT NULL CONSTRAINT DF_Products_Status DEFAULT (N'Белсенді'),
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock CHECK (Stock >= 0)
);

CREATE TABLE dbo.Customers (
    CustomerId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Customers PRIMARY KEY,
    FullName     NVARCHAR(150) NOT NULL,
    IIN          NVARCHAR(12) NULL,
    Phone        NVARCHAR(30) NOT NULL,
    Email        NVARCHAR(150) NOT NULL,
    CreatedAt    DATETIME NOT NULL CONSTRAINT DF_Customers_CreatedAt DEFAULT (GETDATE())
);

CREATE TABLE dbo.Orders (
    OrderId           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Orders PRIMARY KEY,
    CustomerId        INT NOT NULL,
    ProductCategory   NVARCHAR(100) NOT NULL,
    Quantity          INT NOT NULL,
    DeliveryMethod    NVARCHAR(50) NOT NULL,
    GiftWrapping      BIT NOT NULL CONSTRAINT DF_Orders_Gift DEFAULT (0),
    ExpressDelivery   BIT NOT NULL CONSTRAINT DF_Orders_Express DEFAULT (0),
    SMSNotification   BIT NOT NULL CONSTRAINT DF_Orders_Sms DEFAULT (0),
    OrderDate         DATE NOT NULL,
    TotalPrice        DECIMAL(12,2) NOT NULL,
    Status            NVARCHAR(30) NOT NULL CONSTRAINT DF_Orders_Status DEFAULT (N'Жаңа'),
    CreatedAt         DATETIME NOT NULL CONSTRAINT DF_Orders_CreatedAt DEFAULT (GETDATE()),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.Customers (CustomerId),
    CONSTRAINT CK_Orders_Quantity CHECK (Quantity BETWEEN 1 AND 20)
);

CREATE TABLE dbo.Services (
    ServiceId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Services PRIMARY KEY,
    ServiceCode   NVARCHAR(5) NOT NULL,
    ServiceName   NVARCHAR(150) NOT NULL,
    IsActive      BIT NOT NULL CONSTRAINT DF_Services_IsActive DEFAULT (1),
    CONSTRAINT UQ_Services_Code UNIQUE (ServiceCode)
);

CREATE TABLE dbo.ServiceWindows (
    WindowId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ServiceWindows PRIMARY KEY,
    WindowNumber  INT NOT NULL,
    ServiceId     INT NOT NULL,
    IsActive      BIT NOT NULL CONSTRAINT DF_ServiceWindows_IsActive DEFAULT (1),
    CONSTRAINT FK_ServiceWindows_Services FOREIGN KEY (ServiceId) REFERENCES dbo.Services (ServiceId),
    CONSTRAINT UQ_ServiceWindows_Number UNIQUE (WindowNumber)
);

CREATE TABLE dbo.Operators (
    OperatorId    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Operators PRIMARY KEY,
    FullName      NVARCHAR(150) NOT NULL,
    Login         NVARCHAR(50) NOT NULL,
    PasswordHash  NVARCHAR(200) NOT NULL,
    ServiceId     INT NULL,
    Role          NVARCHAR(20) NOT NULL CONSTRAINT DF_Operators_Role DEFAULT (N'Operator'),
    WindowId      INT NULL,
    IsActive      BIT NOT NULL CONSTRAINT DF_Operators_IsActive DEFAULT (1),
    CONSTRAINT UQ_Operators_Login UNIQUE (Login),
    CONSTRAINT FK_Operators_Services FOREIGN KEY (ServiceId) REFERENCES dbo.Services (ServiceId),
    CONSTRAINT FK_Operators_Windows FOREIGN KEY (WindowId) REFERENCES dbo.ServiceWindows (WindowId)
);

CREATE TABLE dbo.QueueTickets (
    TicketId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_QueueTickets PRIMARY KEY,
    TicketNumber  NVARCHAR(20) NOT NULL,
    CustomerId    INT NOT NULL,
    ServiceId     INT NOT NULL,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_QueueTickets_CreatedAt DEFAULT (GETDATE()),
    CalledAt      DATETIME NULL,
    CompletedAt   DATETIME NULL,
    Status        NVARCHAR(40) NOT NULL CONSTRAINT DF_QueueTickets_Status DEFAULT (N'Күтуде'),
    WindowId      INT NULL,
    ProductInfo   NVARCHAR(300) NULL,
    Comment       NVARCHAR(500) NULL,
    TicketDate    AS (CONVERT(DATE, CreatedAt)) PERSISTED,
    CONSTRAINT FK_QueueTickets_Customers FOREIGN KEY (CustomerId) REFERENCES dbo.Customers (CustomerId),
    CONSTRAINT FK_QueueTickets_Services FOREIGN KEY (ServiceId) REFERENCES dbo.Services (ServiceId),
    CONSTRAINT FK_QueueTickets_Windows FOREIGN KEY (WindowId) REFERENCES dbo.ServiceWindows (WindowId)
);

CREATE UNIQUE INDEX UX_QueueTickets_Day_Service_Number
    ON dbo.QueueTickets (ServiceId, TicketDate, TicketNumber);

CREATE TABLE dbo.ContactMessages (
    MessageId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ContactMessages PRIMARY KEY,
    FullName      NVARCHAR(150) NOT NULL,
    Email         NVARCHAR(150) NOT NULL,
    Phone         NVARCHAR(30) NULL,
    Subject       NVARCHAR(150) NULL,
    Body          NVARCHAR(2000) NOT NULL,
    CreatedAt     DATETIME NOT NULL CONSTRAINT DF_ContactMessages_CreatedAt DEFAULT (GETDATE())
);

CREATE TABLE dbo.Reviews (
    ReviewId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Reviews PRIMARY KEY,
    AuthorName    NVARCHAR(100) NOT NULL,
    City          NVARCHAR(80) NULL,
    Rating        INT NOT NULL,
    Comment       NVARCHAR(500) NOT NULL,
    IsVisible     BIT NOT NULL CONSTRAINT DF_Reviews_IsVisible DEFAULT (1)
);

/* -------------------- Үлгі деректер -------------------- */

INSERT INTO dbo.Categories (Name, Description, ImageUrl, IsActive) VALUES
(N'Гүлдер', N'Үй және бақша гүлдері', N'~/Images/cat-flowers.jpg', 1),
(N'Көшеттер', N'Жеміс ағаштары мен жидек көшеттері', N'~/Images/cat-seedlings.jpg', 1),
(N'Бақша құралдары', N'Күрек, қайшы, суарғыш және басқа құралдар', N'~/Images/cat-tools.jpg', 1),
(N'Топырақ және тыңайтқыштар', N'Құнарлы топырақ, тыңайтқыштар мен тұқымдар', N'~/Images/cat-soil.jpg', 1);

INSERT INTO dbo.Products (Name, Category, Price, Stock, Description, ImageUrl, Status) VALUES
(N'Қызғалдақ көшеті', N'Гүлдер', 2500, 45,
 N'Қызыл және қызғылт қызғалдақ көшеті. Көктемгі бақшаны әдемі етеді, күн көзі мол жерді ұнатады.',
 N'~/Images/products/tulip.jpg', N'Белсенді'),
(N'Раушан гүлі', N'Гүлдер', 8500, 30,
 N'Хош иісті қызыл раушан. Кесілген гүл ретінде және бақшада өсіруге жарамды.',
 N'~/Images/products/rose.jpg', N'Белсенді'),
(N'Орхидея', N'Гүлдер', 12000, 18,
 N'Элегантті күлгін орхидея. Үй ішінде өсіруге ыңғайлы, ұзақ гүлдейді.',
 N'~/Images/products/orchid.jpg', N'Белсенді'),
(N'Алма ағашының көшеті', N'Көшеттер', 6500, 22,
 N'Қазақстан климатына бейімделген алма көшеті. 2–3 жылдан кейін жеміс береді.',
 N'~/Images/products/apple-tree.jpg', N'Белсенді'),
(N'Құлпынай көшеті', N'Көшеттер', 1800, 80,
 N'Тәтті құлпынай көшеті. Ашық топырақта және жылыжайда өсіруге болады.',
 N'~/Images/products/strawberry.jpg', N'Белсенді'),
(N'Бақша күрегі', N'Бақша құралдары', 4500, 35,
 N'Ағаш сапты берік бақша күрегі. Топырақ қазуға және көшет отырғызуға арналған.',
 N'~/Images/products/shovel.jpg', N'Белсенді'),
(N'Су құятын ыдыс', N'Бақша құралдары', 3200, 40,
 N'8 литрлік металл суарғыш. Гүлдер мен көшеттерді біркелкі суаруға ыңғайлы.',
 N'~/Images/products/watering-can.jpg', N'Белсенді'),
(N'Бақша қайшысы', N'Бақша құралдары', 2800, 50,
 N'Кәсіби кескіш қайшы. Бұтақтар мен гүл сабақтарын ұқыпты кесуге арналған.',
 N'~/Images/products/shears.jpg', N'Белсенді'),
(N'Құнарлы топырақ', N'Топырақ және тыңайтқыштар', 1500, 100,
 N'20 кг құнарлы бақша топырағы. Көшет отырғызуға және гүл құмыраларына жарамды.',
 N'~/Images/products/soil.jpg', N'Белсенді'),
(N'Органикалық тыңайтқыш', N'Топырақ және тыңайтқыштар', 2200, 75,
 N'Табиғи құрамды тыңайтқыш. Өсімдіктің өсуін күшейтеді және топырақты жақсартады.',
 N'~/Images/products/fertilizer.jpg', N'Белсенді'),
(N'Гүл тұқымдары', N'Топырақ және тыңайтқыштар', 900, 120,
 N'Аралас гүл тұқымдарының жиынтығы. Балкон мен бақшаға түрлі-түсті гүлзар жасауға болады.',
 N'~/Images/products/seeds.jpg', N'Белсенді'),
(N'Тамшылатып суару жинағы', N'Бақша құралдары', 15500, 15,
 N'Толық тамшылатып суару жинағы: түтіктер, тамшылатқыштар және қосқыштар.',
 N'~/Images/products/drip-irrigation.jpg', N'Белсенді'),
(N'Лаванда көшеті', N'Гүлдер', 3900, 28,
 N'Хош иісті лаванда көшеті. Құрғақшылыққа төзімді, бақша жолын әдемі етеді.',
 N'~/Images/products/lavender.jpg', N'Белсенді'),
(N'Бақша қолғабы', N'Бақша құралдары', 1600, 60,
 N'Ыңғайлы жасыл бақша қолғабы. Қолды топырақ пен тікенектен қорғайды.',
 N'~/Images/products/gloves.jpg', N'Белсенді'),
(N'Раушан көшеті', N'Көшеттер', 7500, 26,
 N'Бақшаға арналған раушан көшеті. Есептеуіштегі негізгі өнім, бір түптің бағасы 7 500 ₸.',
 N'~/Images/products/rose-seedling.jpg', N'Белсенді'),
(N'Күнбағыс көшеті', N'Көшеттер', 1200, 55,
 N'Ашық сары күнбағыс көшеті. Балабақша мен саяжайға қолайлы, тез өседі.',
 N'~/Images/products/sunflower.jpg', N'Белсенді');

INSERT INTO dbo.Services (ServiceCode, ServiceName, IsActive) VALUES
(N'A', N'Кеңес беру', 1),
(N'B', N'Тапсырысты алу', 1),
(N'C', N'Өнімді қайтару', 1),
(N'D', N'Жеткізу мәселесі', 1);

INSERT INTO dbo.ServiceWindows (WindowNumber, ServiceId, IsActive) VALUES
(1, 1, 1),
(2, 2, 1),
(3, 3, 1),
(4, 4, 1);

/*
    Құпиясөздер (SHA256 PBKDF2, 10000 итерация, формат salt:hash):
    admin      / GardenPro2026!
    operatorA  / Operator123!
    operatorB  / Operator123!
    operatorC  / Operator123!
    operatorD  / Operator123!
*/
INSERT INTO dbo.Operators (FullName, Login, PasswordHash, ServiceId, Role, WindowId, IsActive) VALUES
(N'Бас әкімші', N'admin',
 N'obLD1OX2BxgpOktcbX6PkA==:aim8CQez6gnt1JtxhPdUPuth+vQgzbNxNxVMg7Vfui0=',
 NULL, N'Admin', NULL, 1),
(N'Айгүл Нұрланова', N'operatorA',
 N'EREREREREREREREREREREQ==:rK6SCZkMNEZ0PK+ZSHKSBdKFWq9bb9q7sBUvhGrL4Ug=',
 1, N'Operator', 1, 1),
(N'Ерлан Сейітов', N'operatorB',
 N'IiIiIiIiIiIiIiIiIiIiIg==:VOMYo/uq+vEfFzAYNWKoD70bCol969up94EvoYAJV40=',
 2, N'Operator', 2, 1),
(N'Дана Қасымова', N'operatorC',
 N'MzMzMzMzMzMzMzMzMzMzMw==:Tq5m3C74th2/zxm7KmviN26gSZXGqhyj9RQWfh0PoSI=',
 3, N'Operator', 3, 1),
(N'Нұрбол Әлімов', N'operatorD',
 N'RERERERERERERERERERERA==:WX5Qzff9HO1Q3c5nY6clRSVPdMkZeazSy/cM4kjblUk=',
 4, N'Operator', 4, 1);

INSERT INTO dbo.Customers (FullName, IIN, Phone, Email) VALUES
(N'Аружан Берікқызы', N'010101350123', N'+7 701 111 22 33', N'aruzhan@example.kz'),
(N'Мұрат Қасымов', N'850505300077', N'+7 702 222 33 44', N'murat@example.kz'),
(N'Салтанат Ермек', N'920202400088', N'+7 705 333 44 55', N'saltanat@example.kz'),
(N'Нұрлан Жұмабек', N'880808300099', N'+7 707 444 55 66', N'nurlan@example.kz'),
(N'Әлия Сәрсен', N'950505450111', N'+7 747 555 66 77', N'aliya@example.kz');

INSERT INTO dbo.Orders (CustomerId, ProductCategory, Quantity, DeliveryMethod, GiftWrapping, ExpressDelivery, SMSNotification, OrderDate, TotalPrice, Status)
VALUES
(1, N'Гүлдер', 2, N'Курьер', 1, 0, 1, CAST(GETDATE() AS DATE), 21200, N'Аяқталды'),
(2, N'Көшеттер', 1, N'Өзі алып кету', 0, 0, 0, CAST(GETDATE() AS DATE), 10000, N'Жаңа'),
(3, N'Бақша құралдары', 3, N'Пошта', 0, 1, 1, DATEADD(DAY, 1, CAST(GETDATE() AS DATE)), 32700, N'Орындалуда'),
(4, N'Топырақ және тыңайтқыштар', 2, N'Курьер', 1, 1, 0, CAST(GETDATE() AS DATE), 23500, N'Жаңа');

INSERT INTO dbo.QueueTickets (TicketNumber, CustomerId, ServiceId, CreatedAt, CalledAt, CompletedAt, Status, WindowId, ProductInfo, Comment)
VALUES
(N'A-001', 1, 1, DATEADD(MINUTE, -50, GETDATE()), DATEADD(MINUTE, -20, GETDATE()), DATEADD(MINUTE, -5, GETDATE()),
 N'Аяқталды', 1, N'Орхидея', N'Күтім бойынша кеңес'),
(N'A-002', 2, 1, DATEADD(MINUTE, -25, GETDATE()), DATEADD(MINUTE, -3, GETDATE()), NULL,
 N'Шақырылды', 1, N'Раушан көшеті', N''),
(N'A-003', 3, 1, DATEADD(MINUTE, -12, GETDATE()), NULL, NULL,
 N'Күтуде', NULL, N'Қызғалдақ', N''),
(N'B-001', 4, 2, DATEADD(MINUTE, -18, GETDATE()), NULL, NULL,
 N'Күтуде', NULL, N'Тапсырыс №2', N'Өзі алып кету'),
(N'C-001', 5, 3, DATEADD(MINUTE, -8, GETDATE()), NULL, NULL,
 N'Күтуде', NULL, N'Бақша қайшысы', N'Ауыстыру'),
(N'D-001', 1, 4, DATEADD(MINUTE, -6, GETDATE()), NULL, NULL,
 N'Күтуде', NULL, N'Тапсырыс №1', N'Жеткізу уақыты');

INSERT INTO dbo.Reviews (AuthorName, City, Rating, Comment, IsVisible) VALUES
(N'Аружан Б.', N'Алматы', 5, N'Көшеттер сапалы, жеткізу тез болды. Раушандарым әдемі гүлдеді!', 1),
(N'Мұрат Қ.', N'Астана', 5, N'Бақша құралдары берік, бағасы қолжетімді. GardenPro-ға рақмет.', 1),
(N'Салтанат Е.', N'Шымкент', 4, N'Орхидеяны сатып алдым, қаптамасы ұқыпты. Кеңес те пайдалы болды.', 1),
(N'Нұрлан Ж.', N'Қарағанды', 5, N'Электронды кезек ыңғайлы, күту аз. Құралдарды тез алып кеттім.', 1);

INSERT INTO dbo.ContactMessages (FullName, Email, Phone, Subject, Body)
VALUES
(N'Айдар Кенже', N'aidar@example.kz', N'+7 701 999 88 77', N'Жеткізу', N'Алматыға жеткізу қанша уақыт алады?');
GO

PRINT N'GardenProDB сәтті құрылды.';
GO
