BEGIN TRANSACTION;
CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);
INSERT INTO "categories" VALUES(4,'Детская обувь');
INSERT INTO "categories" VALUES(5,'Женская обувь');
INSERT INTO "categories" VALUES(6,'Мужская обувь');
CREATE TABLE manufacturers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);
INSERT INTO "manufacturers" VALUES(17,'Малыш-Спорт');
INSERT INTO "manufacturers" VALUES(18,'Топ-Топ');
INSERT INTO "manufacturers" VALUES(19,'Лапушка');
INSERT INTO "manufacturers" VALUES(20,'Тёплые ножки');
INSERT INTO "manufacturers" VALUES(21,'Северята');
INSERT INTO "manufacturers" VALUES(22,'Весна');
INSERT INTO "manufacturers" VALUES(23,'Здоровый шаг');
INSERT INTO "manufacturers" VALUES(24,'Карапуз');
INSERT INTO "manufacturers" VALUES(25,'Маленький франт');
INSERT INTO "manufacturers" VALUES(26,'Барбари');
INSERT INTO "manufacturers" VALUES(27,'Твой комфорт');
INSERT INTO "manufacturers" VALUES(28,'Стиль и комфорт');
INSERT INTO "manufacturers" VALUES(29,'Кожевенные традиции');
INSERT INTO "manufacturers" VALUES(30,'Модный силуэт');
INSERT INTO "manufacturers" VALUES(31,'Азимут');
INSERT INTO "manufacturers" VALUES(32,'Берестов');
CREATE TABLE order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    size_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK(quantity > 0),
    unit_price REAL NOT NULL CHECK(unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    FOREIGN KEY (size_id) REFERENCES sizes(id)
);
INSERT INTO "order_items" VALUES(27,1,32,38,1,2190.0);
INSERT INTO "order_items" VALUES(28,1,38,40,1,2790.0);
INSERT INTO "order_items" VALUES(29,2,41,54,1,25000.0);
INSERT INTO "order_items" VALUES(30,2,44,58,1,7500.0);
INSERT INTO "order_items" VALUES(31,3,43,56,1,17000.0);
INSERT INTO "order_items" VALUES(32,3,51,56,1,8565.0);
INSERT INTO "order_items" VALUES(33,3,53,53,1,7795.0);
INSERT INTO "order_items" VALUES(34,4,48,58,1,7757.0);
INSERT INTO "order_items" VALUES(35,4,47,58,1,12340.0);
INSERT INTO "order_items" VALUES(36,4,46,60,1,7130.0);
INSERT INTO "order_items" VALUES(37,4,52,54,1,8765.0);
INSERT INTO "order_items" VALUES(38,4,42,60,1,15000.0);
INSERT INTO "order_items" VALUES(39,5,56,64,1,9567.0);
INSERT INTO "order_items" VALUES(40,5,60,64,1,21500.0);
INSERT INTO "order_items" VALUES(41,5,55,60,1,7890.0);
INSERT INTO "order_items" VALUES(42,6,57,62,1,24569.0);
INSERT INTO "order_items" VALUES(43,6,61,66,1,14567.0);
INSERT INTO "order_items" VALUES(44,6,62,64,1,15670.0);
INSERT INTO "order_items" VALUES(45,7,37,36,1,4290.0);
INSERT INTO "order_items" VALUES(46,7,32,39,2,2190.0);
INSERT INTO "order_items" VALUES(47,7,39,46,1,1690.0);
INSERT INTO "order_items" VALUES(48,8,59,69,1,25625.0);
INSERT INTO "order_items" VALUES(49,8,55,62,3,7890.0);
INSERT INTO "order_items" VALUES(50,8,54,68,2,6550.0);
INSERT INTO "order_items" VALUES(51,9,33,51,1,2490.0);
INSERT INTO "order_items" VALUES(52,9,36,40,2,3190.0);
INSERT INTO "order_items" VALUES(53,10,49,53,1,7550.0);
INSERT INTO "order_items" VALUES(54,10,46,56,1,7130.0);
INSERT INTO "order_items" VALUES(55,10,47,54,1,12340.0);
INSERT INTO "order_items" VALUES(56,10,52,53,2,8765.0);
CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_date DATE NOT NULL,
    client_last_name TEXT NOT NULL,
    client_first_name TEXT NOT NULL,
    client_middle_name TEXT,
    total_sum REAL
);
INSERT INTO "orders" VALUES(1,'2026-04-02','Сидорова','Анна','Дмитриевна',4980.0);
INSERT INTO "orders" VALUES(2,'2026-04-05','Павлова','Елена','Петровна',32500.0);
INSERT INTO "orders" VALUES(3,'2026-04-08','Васильева','Ольга','Игоревна',33360.0);
INSERT INTO "orders" VALUES(4,'2026-04-12','Лебедева','Ирина','Владимировна',50992.0);
INSERT INTO "orders" VALUES(5,'2026-04-18','Морозов','Сергей','Павлович',38957.0);
INSERT INTO "orders" VALUES(6,'2026-04-22','Михайлова','Татьяна','Юрьевна',54806.0);
INSERT INTO "orders" VALUES(7,'2026-04-25','Алексеев','Артём','Евгеньевич',10360.0);
INSERT INTO "orders" VALUES(8,'2026-04-28','Николаев','Владимир','Иванович',62395.0);
INSERT INTO "orders" VALUES(9,'2026-05-05','Смирнов','Дмитрий','Владимирович',8870.0);
INSERT INTO "orders" VALUES(10,'2026-05-08','Павлова','Елена','Петровна',44550.0);
CREATE TABLE product_sizes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL,
    size_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0 CHECK(quantity >= 0),
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (size_id) REFERENCES sizes(id),
    UNIQUE(product_id, size_id)
);
INSERT INTO "product_sizes" VALUES(80,32,38,20);
INSERT INTO "product_sizes" VALUES(81,32,39,20);
INSERT INTO "product_sizes" VALUES(82,32,40,20);
INSERT INTO "product_sizes" VALUES(83,32,41,20);
INSERT INTO "product_sizes" VALUES(84,32,42,20);
INSERT INTO "product_sizes" VALUES(85,32,43,20);
INSERT INTO "product_sizes" VALUES(86,33,51,2);
INSERT INTO "product_sizes" VALUES(87,33,52,2);
INSERT INTO "product_sizes" VALUES(88,34,37,30);
INSERT INTO "product_sizes" VALUES(89,34,38,30);
INSERT INTO "product_sizes" VALUES(90,35,37,15);
INSERT INTO "product_sizes" VALUES(91,35,38,15);
INSERT INTO "product_sizes" VALUES(92,36,39,5);
INSERT INTO "product_sizes" VALUES(93,36,40,5);
INSERT INTO "product_sizes" VALUES(94,36,41,5);
INSERT INTO "product_sizes" VALUES(95,37,36,4);
INSERT INTO "product_sizes" VALUES(96,37,37,4);
INSERT INTO "product_sizes" VALUES(97,37,38,4);
INSERT INTO "product_sizes" VALUES(98,38,39,4);
INSERT INTO "product_sizes" VALUES(99,38,40,4);
INSERT INTO "product_sizes" VALUES(100,38,41,4);
INSERT INTO "product_sizes" VALUES(101,38,42,4);
INSERT INTO "product_sizes" VALUES(102,39,45,7);
INSERT INTO "product_sizes" VALUES(103,39,46,7);
INSERT INTO "product_sizes" VALUES(104,39,47,7);
INSERT INTO "product_sizes" VALUES(105,39,48,7);
INSERT INTO "product_sizes" VALUES(106,40,36,7);
INSERT INTO "product_sizes" VALUES(107,40,37,7);
INSERT INTO "product_sizes" VALUES(108,40,38,7);
INSERT INTO "product_sizes" VALUES(109,41,54,12);
INSERT INTO "product_sizes" VALUES(110,41,56,12);
INSERT INTO "product_sizes" VALUES(111,42,60,2);
INSERT INTO "product_sizes" VALUES(112,42,62,2);
INSERT INTO "product_sizes" VALUES(113,43,56,5);
INSERT INTO "product_sizes" VALUES(114,43,60,5);
INSERT INTO "product_sizes" VALUES(115,43,62,5);
INSERT INTO "product_sizes" VALUES(116,44,54,10);
INSERT INTO "product_sizes" VALUES(117,44,56,10);
INSERT INTO "product_sizes" VALUES(118,44,58,10);
INSERT INTO "product_sizes" VALUES(119,44,60,10);
INSERT INTO "product_sizes" VALUES(120,44,62,10);
INSERT INTO "product_sizes" VALUES(121,45,53,3);
INSERT INTO "product_sizes" VALUES(122,46,56,23);
INSERT INTO "product_sizes" VALUES(123,46,60,23);
INSERT INTO "product_sizes" VALUES(124,46,62,23);
INSERT INTO "product_sizes" VALUES(125,47,54,25);
INSERT INTO "product_sizes" VALUES(126,47,56,25);
INSERT INTO "product_sizes" VALUES(127,47,58,25);
INSERT INTO "product_sizes" VALUES(128,48,54,4);
INSERT INTO "product_sizes" VALUES(129,48,58,4);
INSERT INTO "product_sizes" VALUES(130,48,60,4);
INSERT INTO "product_sizes" VALUES(131,48,62,4);
INSERT INTO "product_sizes" VALUES(132,49,53,9);
INSERT INTO "product_sizes" VALUES(133,49,58,9);
INSERT INTO "product_sizes" VALUES(134,50,53,2);
INSERT INTO "product_sizes" VALUES(135,50,54,2);
INSERT INTO "product_sizes" VALUES(136,51,56,5);
INSERT INTO "product_sizes" VALUES(137,51,57,5);
INSERT INTO "product_sizes" VALUES(138,51,58,5);
INSERT INTO "product_sizes" VALUES(139,51,59,5);
INSERT INTO "product_sizes" VALUES(140,52,53,16);
INSERT INTO "product_sizes" VALUES(141,52,54,16);
INSERT INTO "product_sizes" VALUES(142,52,58,16);
INSERT INTO "product_sizes" VALUES(143,52,60,16);
INSERT INTO "product_sizes" VALUES(144,53,53,3);
INSERT INTO "product_sizes" VALUES(145,53,58,3);
INSERT INTO "product_sizes" VALUES(146,54,65,18);
INSERT INTO "product_sizes" VALUES(147,54,66,18);
INSERT INTO "product_sizes" VALUES(148,54,67,18);
INSERT INTO "product_sizes" VALUES(149,54,68,18);
INSERT INTO "product_sizes" VALUES(150,55,58,50);
INSERT INTO "product_sizes" VALUES(151,55,59,50);
INSERT INTO "product_sizes" VALUES(152,55,60,50);
INSERT INTO "product_sizes" VALUES(153,55,61,50);
INSERT INTO "product_sizes" VALUES(154,55,62,50);
INSERT INTO "product_sizes" VALUES(155,55,64,50);
INSERT INTO "product_sizes" VALUES(156,56,64,3);
INSERT INTO "product_sizes" VALUES(157,56,66,3);
INSERT INTO "product_sizes" VALUES(158,56,69,3);
INSERT INTO "product_sizes" VALUES(159,57,62,23);
INSERT INTO "product_sizes" VALUES(160,57,64,23);
INSERT INTO "product_sizes" VALUES(161,57,68,23);
INSERT INTO "product_sizes" VALUES(162,58,66,15);
INSERT INTO "product_sizes" VALUES(163,58,68,15);
INSERT INTO "product_sizes" VALUES(164,58,69,15);
INSERT INTO "product_sizes" VALUES(165,59,69,3);
INSERT INTO "product_sizes" VALUES(166,60,64,1);
INSERT INTO "product_sizes" VALUES(167,60,66,1);
INSERT INTO "product_sizes" VALUES(168,61,66,20);
INSERT INTO "product_sizes" VALUES(169,61,68,20);
INSERT INTO "product_sizes" VALUES(170,62,64,30);
INSERT INTO "product_sizes" VALUES(171,62,66,30);
CREATE TABLE products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id INTEGER NOT NULL,
    subcategory_id INTEGER NOT NULL,
    manufacturer_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    composition TEXT,
    price REAL NOT NULL CHECK(price >= 0),
    image_path TEXT,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (subcategory_id) REFERENCES subcategories(id),
    FOREIGN KEY (manufacturer_id) REFERENCES manufacturers(id)
);
INSERT INTO "products" VALUES(32,4,12,17,'Кроссовки детские «Звёздочка» экокожа','Кроссовки детские «Звёздочка» экокожа. Производитель: ООО «Малыш-Спорт», г. Смоленск','Верх — экокожа (полиуретан на хлопковой основе), подкладка — хлопок 100%, подошва — ПВХ',2190.0,'images/IMG_KS_195217.png');
INSERT INTO "products" VALUES(33,4,12,18,'Кроссовки детские «Гонщик» экокожа','Кроссовки детские «Гонщик» экокожа. Производитель: Фабрика «Топ-Топ», г. Киров','Верх — экокожа (микрофибра), подкладка — текстиль сетчатый (полиэстер), подошва — термопластичная резина (ТЭП)',2490.0,'images/IMG_KS_195213.png');
INSERT INTO "products" VALUES(34,4,12,19,'Кроссовки детские «Радуга» экокожа перфорированная','Кроссовки детские «Радуга» экокожа перфорированная. Производитель: ИП Смирнова Л.В. (бренд «Лапушка»), г. Вологда','Верх — экокожа перфорированная, вставки — нейлон, стелька — ортопедическая с латексной подушкой, подошва — ЭВА',1990.0,'images/IMG_KS_195222.png');
INSERT INTO "products" VALUES(35,4,13,20,'Сапожки детские «Снежинка» зимние на меху','Сапожки детские «Снежинка» зимние на меху. Производитель: ООО «Тёплые ножки», г. Новосибирск','Верх — экокожа морозостойкая, утеплитель — искусственный мех (акрил 70%, полиэстер 30%), подкладка — флис, подошва — термоэластопласт (ТЭП)',3490.0,'images/IMG_KB_185501.png');
INSERT INTO "products" VALUES(36,4,13,21,'Сапожки детские «Медвежонок» демисезонные непромокаемые','Сапожки детские «Медвежонок» демисезонные непромокаемые. Производитель: Компания «Северята», г. Архангельск','Верх — плащёвая ткань с водоотталкивающей пропиткой (полиэстер 100%), отделка — экокожа, подкладка — микрофибра, мембрана — AirTex, подошва — резина',3190.0,'images/IMG_KB_164816.png');
INSERT INTO "products" VALUES(37,4,13,22,'Сапожки детские «Принцесса» кожаные','Сапожки детские «Принцесса» кожаные. Производитель: Мастерская «Весна», г. Тула','Верх — натуральная кожа (КРС), подкладка — шерсть натуральная (70%), байка (30%), стелька — войлочная, подошва — полиуретан',4290.0,'images/IMG_KB_164811.png');
INSERT INTO "products" VALUES(38,4,14,23,'Сандалии детские «Пчёлка» ортопедические летние','Сандалии детские «Пчёлка» ортопедические летние. Производитель: ООО «Здоровый шаг», г. Воронеж','Верх — нубук натуральный, подкладка — кожа растительного дубления, стелька — анатомическая с супинатором (латекс + пробка), подошва — каучук',2790.0,'images/IMG_KSd_195207.png');
INSERT INTO "products" VALUES(39,4,14,24,'Сандалии детские «Морячок» текстильные с фиксатором','Сандалии детские «Морячок» текстильные с фиксатором. Производитель: ИП Кузнецов А.Д. (бренд «Карапуз»), г. Краснодар','Верх — джинсовая ткань (хлопок 100%), окантовка — искусственная кожа, подкладка — хлопок, подошва — ЭВА лёгкая',1690.0,'images/IMG_KSd_185508.png');
INSERT INTO "products" VALUES(40,4,15,25,'Туфли детские «Бантик» лаковые праздничные','Туфли детские «Бантик» лаковые праздничные. Производитель: Дом обуви «Маленький франт», г. Москва','Верх — искусственная лаковая кожа (ПВХ), носок усиленный — термопластичный полиуретан, подкладка — кожа искусственная дышащая, стелька — анатомическая с амортизацией, подошва — полиуретан',2390.0,'images/IMG_KSho_185512.png');
INSERT INTO "products" VALUES(41,5,16,26,'Сапоги зимние натуральная кожа','Сапоги женские зимние, нескользящая, устойчивая подошва, натуральный мех. Производитель: Дом обуви «Барбари», г. Новороссийск','Верх — натуральная кожа, подкладка — евромех, натуральный мех, текстильный утеплитель, подошва — резина',25000.0,'images/IMG_WB_170905.png');
INSERT INTO "products" VALUES(42,5,16,26,'Сапоги осенние натуральная кожа','Сапоги женские демисезонные из высококачественной натуральной кожи. Производитель: Дом обуви «Барбари», г. Новороссийск','Верх — натуральная кожа, подкладка — текстильный утеплитель, стелька — текстиль, подошва — ТПР',15000.0,'images/IMG_WB_170859.png');
INSERT INTO "products" VALUES(43,5,16,27,'Сапоги трубы демисезонные замшевые','Сапоги женские демисезонные замшевые. Производитель: ОАО «Твой комфорт», г. Ярославль','Верх — натуральная замша, утепленные, тракторная подошва, стелька — байка, подошва — резина',17000.0,'images/IMG_WB_170906.png');
INSERT INTO "products" VALUES(44,5,17,28,'Босоножки «Песчаный берег» коричневые','Коричневая кожаная модель с открытым носком, боковой пряжкой и закрытым каблуком. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург','Верх — 100% козья кожа, подкладка — 100% кожа; подошва: 100% кожа',7500.0,'images/IMG_WSd_174332.png');
INSERT INTO "products" VALUES(45,5,17,29,'Женские босоножки «Черный кофе» со скульптурным каблуком','Открытый носок и ремешок со сборной пряжкой, низкий каблук и резиновая подошва гарантируют комфорт. Производитель: ЗАО «Кожевенные традиции», г. Вятка','Верх — кожа собственного производств, подкладка — кожа; подошва: резина',5600.0,'images/IMG_WSd_185156.png');
INSERT INTO "products" VALUES(46,5,17,30,'Босоножки женские «Летний бриз»','Босоножки женские кожаные белые, регулируемый ремешок, закрытый каблук и кожаная подошва. Производитель: ООО «Модный силуэт», г. Кострома','Верх — натуральная кожа, подкладка — натуральная кожа, подошва — кожа',7130.0,'images/IMG_WSd_185551.png');
INSERT INTO "products" VALUES(47,5,18,30,'Демисезонные туфли натуральная кожа','Комфортные лаконичные лодочки, классический дизайна с современными акцентами. Производитель: ООО «Модный силуэт», г. Кострома','Верх — натуральная овечья кожа, подкладка и стелька — натуральная овечья кожа, подошва — резина',12340.0,'images/IMG_WSho_174409.png');
INSERT INTO "products" VALUES(48,5,18,29,'Туфли женские натуральная кожа с металлическими вставками','Стильные туфли для весеннего и летнего сезона. Производитель: ЗАО «Кожевенные традиции», г. Вятка','Верх — натуральная телячьей кожа, металлическая пряжка, подкладка и стелька— натуральная овечья кожа, подошва — резина',7757.0,'images/IMG_WSho_185202.png');
INSERT INTO "products" VALUES(49,5,18,28,'Туфли классические лодочки натуральная кожа','Модель из натуральной кожи, классический острый носок и изящная шпилька. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург','Верх — натуральная кожа, подкладка и стелька — натуральная кожа, подошва — тунит',7550.0,'images/IMG_WSho_185545.png');
INSERT INTO "products" VALUES(50,5,19,18,'Кроссовки белые с оранжевым и красным','Многослойный верх из кожи и текстиля. Производитель: Фабрика «Топ-Топ», г. Киров','Верх — 70% кожа, 30% текстиль, подкладка — текстиль, подошва — резина',9450.0,'images/IMG_WS_174110.png');
INSERT INTO "products" VALUES(51,5,19,18,'Кроссовки летние кожаные','Уверенность на каждом шагу. Материал обеспечивает долговечность и комфорт при носке. Производитель: Фабрика «Топ-Топ», г. Киров','Верх — 87% кожа, 11% текстиль, 2% синтетика; подкладка: 100% текстиль; подошва: резина, пластик',8565.0,'images/IMG_WS_185528.png');
INSERT INTO "products" VALUES(52,5,19,28,'Кроссовки кожаные','Кроссовки женские из натуральной кожи. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург','Верх — натуральная кожа, подкладка — кожа, подошва — полиуретан',8765.0,'images/IMG_WS_185535.png');
INSERT INTO "products" VALUES(53,5,19,28,'Кроссовки «Стиль и комфорт»','Кроссовки женские из натуральной кожи и синтетических материалов, сетчатые вставки. Производитель: ИП «Стиль и комфорт», г. Санкт-Петербург','Верх — 70% кожа, 20% полиамид, 10% полиуретан; подкладка — текстиль, подошва — ТПУ',7795.0,'images/IMG_WS_185538.png');
INSERT INTO "products" VALUES(54,6,20,31,'Кроссовки для бега «Драйв»','Сочетание стиля, комфорта и современных технологий. Производитель: Фабрика «Азимут», г. Санкт-Петербург','Верх — сетка, подкладка — текстиль, подошва — резина',6550.0,'images/IMG_MS_185531.png');
INSERT INTO "products" VALUES(55,6,20,31,'Кроссовки «Азимут Бег»','Универсальный выбор для повседневного использования. Производитель: Фабрика «Азимут», г. Санкт-Петербург','Верх — 6% кожа, 29% текстиль, 15% полимерные материалы; подкладка — 100% текстиль; подошва — полимерные материалы, резина',7890.0,'images/IMG_MS_185532.png');
INSERT INTO "products" VALUES(56,6,20,18,'Кроссовки','Кроссовки для мужчин, идеальное сочетание стиля и комфорта. Производитель: Фабрика «Топ-Топ», г. Киров','Верх — 56% кожа, 29% текстиль, 15% полимерные материалы; подкладка — 100% текстиль; подошва — полимерные материалы, резина',9567.0,'images/IMG_MS_185533.png');
INSERT INTO "products" VALUES(57,6,21,26,'Черные туфли в классическом стиле — база для деловых образов','Модель выполнена из натуральной кожи, на резиновой подошве. Производитель: Дом обуви «Барбари», г. Новороссийск','Верх — натуральная кожа, подкладка — текстиль, стелька — натуральная кожа, подошва — резина',24569.0,'images/IMG_MSho_190514.png');
INSERT INTO "products" VALUES(58,6,21,32,'Туфли мужские светлые классика демисезонные','Туфли на низком каблуке кожаные','Верх — натуральная кожа, подкладка — текстиль, стелька — натуральная кожа, подошва — ТЭП',10155.0,'images/IMG_MSho_190518.png');
INSERT INTO "products" VALUES(59,6,21,32,'Туфли из натуральной кожи','Модель выполнена из натуральной кожи, на резиновой подошве, поддеживает классический и деловой стиль образов. Производитель: Дом обуви «Берестов», г. Москва','Верх — натуральная кожа, подкладка — натуральная кожа, стелька — натуральная кожа, подошва — резина',25625.0,'images/IMG_MSho_191612.png');
INSERT INTO "products" VALUES(60,6,22,26,'Ботинки мужские демисезонные','Ботинки из натуральной кожи темно-коричневого и черного цвета на шнурках. Производитель: Дом обуви «Берестов», г. Москва','Верх — натуральная кожа, подкладка — текстиль, подошва — искусственный материал',21500.0,'images/IMG_MB_174349.png');
INSERT INTO "products" VALUES(61,6,22,29,'Ботинки черные из натуральной кожи','Ботинки представляют баланс традиций и современности. Выполнены из натуральной кожи насыщенного черного цвета. Производитель: ЗАО «Кожевенные традиции», г. Вятка','Верх — натуральная кожа, подкладка — ворсин, стелька — ворсин, подошва — тунит',14567.0,'images/IMG_MB_191200.png');
INSERT INTO "products" VALUES(62,6,22,26,'Ботинки зимние классические','Выбор на каждый день — натуральная кожа, натуральный мех. Производитель: Дом обуви «Барбари», г. Новороссийск','Верх — натуральная кожа, подкладка — натуральный мех, стелька — натуральный мех, подошва — ТЭП',15670.0,'images/IMG_MB_191205.png');
CREATE TABLE roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);
INSERT INTO "roles" VALUES(1,'Администратор');
INSERT INTO "roles" VALUES(2,'Менеджер');
INSERT INTO "roles" VALUES(3,'Авторизованный пользователь');
INSERT INTO "roles" VALUES(4,'Неавторизованный пользователь');
CREATE TABLE sizes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    size_value TEXT NOT NULL UNIQUE
);
INSERT INTO "sizes" VALUES(36,'18');
INSERT INTO "sizes" VALUES(37,'19');
INSERT INTO "sizes" VALUES(38,'20');
INSERT INTO "sizes" VALUES(39,'21');
INSERT INTO "sizes" VALUES(40,'22');
INSERT INTO "sizes" VALUES(41,'23');
INSERT INTO "sizes" VALUES(42,'24');
INSERT INTO "sizes" VALUES(43,'25');
INSERT INTO "sizes" VALUES(44,'26');
INSERT INTO "sizes" VALUES(45,'27');
INSERT INTO "sizes" VALUES(46,'28');
INSERT INTO "sizes" VALUES(47,'29');
INSERT INTO "sizes" VALUES(48,'30');
INSERT INTO "sizes" VALUES(49,'31');
INSERT INTO "sizes" VALUES(50,'32');
INSERT INTO "sizes" VALUES(51,'33');
INSERT INTO "sizes" VALUES(52,'34');
INSERT INTO "sizes" VALUES(53,'35');
INSERT INTO "sizes" VALUES(54,'36');
INSERT INTO "sizes" VALUES(55,'36.5');
INSERT INTO "sizes" VALUES(56,'37');
INSERT INTO "sizes" VALUES(57,'37.5');
INSERT INTO "sizes" VALUES(58,'38');
INSERT INTO "sizes" VALUES(59,'38.5');
INSERT INTO "sizes" VALUES(60,'39');
INSERT INTO "sizes" VALUES(61,'39.5');
INSERT INTO "sizes" VALUES(62,'40');
INSERT INTO "sizes" VALUES(63,'40.5');
INSERT INTO "sizes" VALUES(64,'41');
INSERT INTO "sizes" VALUES(65,'41.5');
INSERT INTO "sizes" VALUES(66,'42');
INSERT INTO "sizes" VALUES(67,'42.5');
INSERT INTO "sizes" VALUES(68,'43');
INSERT INTO "sizes" VALUES(69,'44');
INSERT INTO "sizes" VALUES(70,'45');
CREATE TABLE subcategories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    UNIQUE(category_id, name)
);
INSERT INTO "subcategories" VALUES(12,4,'Кроссовки');
INSERT INTO "subcategories" VALUES(13,4,'Сапоги');
INSERT INTO "subcategories" VALUES(14,4,'Босоножки');
INSERT INTO "subcategories" VALUES(15,4,'Туфли');
INSERT INTO "subcategories" VALUES(16,5,'Сапоги');
INSERT INTO "subcategories" VALUES(17,5,'Босоножки');
INSERT INTO "subcategories" VALUES(18,5,'Туфли');
INSERT INTO "subcategories" VALUES(19,5,'Кроссовки');
INSERT INTO "subcategories" VALUES(20,6,'Кроссовки');
INSERT INTO "subcategories" VALUES(21,6,'Туфли');
INSERT INTO "subcategories" VALUES(22,6,'Ботинки');
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    middle_name TEXT,
    login TEXT NOT NULL UNIQUE,
    role_id INTEGER NOT NULL,
    FOREIGN KEY (role_id) REFERENCES roles(id)
);
INSERT INTO "users" VALUES(1,'Иванов','Иван','Сергеевич','isivanov',1);
INSERT INTO "users" VALUES(2,'Петров','Пётр','Алексеевич','papetrov',2);
INSERT INTO "users" VALUES(3,'Сидорова','Анна','Дмитриевна','asidorova',3);
INSERT INTO "users" VALUES(4,'Кузнецова','Екатерина','Андреевна','ekuznetsova',2);
INSERT INTO "users" VALUES(5,'Смирнов','Дмитрий','Владимирович','dsmirnov',3);
INSERT INTO "users" VALUES(6,'Попов','Алексей','Николаевич','apopov',1);
INSERT INTO "users" VALUES(7,'Васильева','Ольга','Игоревна','ovasileva',3);
INSERT INTO "users" VALUES(8,'Соколов','Павел','Викторович','psokolov',2);
INSERT INTO "users" VALUES(9,'Михайлова','Татьяна','Юрьевна','tmikhailova',3);
INSERT INTO "users" VALUES(10,'Новикова','Наталья','Сергеевна','nnovikova',2);
INSERT INTO "users" VALUES(11,'Фёдоров','Андрей','Максимович','afedorov',1);
INSERT INTO "users" VALUES(12,'Морозов','Сергей','Павлович','smorozov',3);
INSERT INTO "users" VALUES(13,'Волкова','Юлия','Александровна','jvolkova',2);
INSERT INTO "users" VALUES(14,'Алексеев','Артём','Евгеньевич','aalekseev',3);
INSERT INTO "users" VALUES(15,'Лебедева','Ирина','Владимировна','ilebedeva',3);
INSERT INTO "users" VALUES(16,'Егоров','Никита','Денисович','negorov',2);
INSERT INTO "users" VALUES(17,'Павлова','Елена','Петровна','epavlova',3);
INSERT INTO "users" VALUES(18,'Козлов','Роман','Олегович','rkozlov',1);
INSERT INTO "users" VALUES(19,'Степанова','Виктория','Романовна','vstepanova',2);
INSERT INTO "users" VALUES(20,'Николаев','Владимир','Иванович','vnikolaev',3);
DELETE FROM "sqlite_sequence";
INSERT INTO "sqlite_sequence" VALUES('roles',4);
INSERT INTO "sqlite_sequence" VALUES('users',20);
INSERT INTO "sqlite_sequence" VALUES('categories',6);
INSERT INTO "sqlite_sequence" VALUES('subcategories',22);
INSERT INTO "sqlite_sequence" VALUES('manufacturers',32);
INSERT INTO "sqlite_sequence" VALUES('products',62);
INSERT INTO "sqlite_sequence" VALUES('sizes',70);
INSERT INTO "sqlite_sequence" VALUES('product_sizes',171);
INSERT INTO "sqlite_sequence" VALUES('orders',10);
INSERT INTO "sqlite_sequence" VALUES('order_items',56);
COMMIT;
