create table public.all_investment
-- Jadval: barcha investitsiya loyihalari bo'yicha umumiy (yig'ma) yozuvlar.
-- Mazmuni: investitsiya loyihalari haqida qisqa matnli ma'lumot. funding_sources, implementation_projects va projects jadvallari all_investment_id orqali shu jadvalga bog'lanadi.
-- Kalit so'zlar: investitsiya, investitsiyalar, investitsiya loyihalari, sarmoya, umumiy investitsiya dasturi.
-- Namunaviy savollar: Investitsiya loyihalari bo'yicha umumiy ma'lumot qanday?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    text             varchar(255) -- investitsiya loyihasi haqida ma'lumot
);

create table public.argus
-- Jadval: Argus tizimidan olingan eksport narxlari.
-- Mazmuni: chetga eksport qilinadigan mahsulotlar narxlari AQSh dollarida, sanalar bo'yicha; tavsiflar o'zbekcha va ruscha.
-- Kalit so'zlar: Argus, eksport narxi, mahsulot narxi, dollar narxi, narxlar dinamikasi, karbamid narxi, ammiak narxi.
-- Namunaviy savollar: Argus bo'yicha karbamid narxi qancha?; Oxirgi oyda eksport narxlari qanday o'zgargan?
(
    id                   bigint       not null -- ID raqam (primary key)
        primary key,
    create_by            bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created     timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated     timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    date                 date, -- narx sanasi
    description          varchar(255), -- mahsulot tavsifi
    value                double precision, -- mahsulot narxi (AQSh dollarida, $)
    short_description    varchar(255) default NULL::character varying, -- qisqa tavsif
    ru_description       varchar(255) default NULL::character varying, -- ruscha tavsif
    ru_short_description varchar(255) default NULL::character varying -- ruscha qisqa tavsif
);

create table public.contract
-- Jadval: lotlar bo'yicha tuzilgan shartnomalar.
-- Mazmuni: shartnoma raqami, nomi va holati, sotuvchi tashkilot, ombor va uning INN raqami, viloyat, lot nomi va miqdori, o'lchov birligi.
-- Qoidalar: tashkilotga inn = organization.inn, lotga number = lot.contract_number orqali bog'lanadi. O'chirilgan shartnomalar is_deleted = true bilan belgilanadi. Asosiy sana — datetime_created.
-- Kalit so'zlar: shartnoma, kontrakt, shartnoma raqami, shartnoma holati, sotuvchi, ombor, lot, viloyat.
-- Namunaviy savollar: Navoiyazotning nechta shartnomasi bor?; Shartnoma raqami bo'yicha holati qanday?
(
    id               bigint       not null -- shartnoma ID raqami (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    enter_date       varchar(255), -- shartnoma kiritilgan sana (matn ko'rinishida)
    inn              varchar(255) -- shartnoma qilgan tashkilot inn raqami (organization jadvalidagi inn ustuni bilan bog'langan)
        constraint ggheitnsnbiekjwi2dk
            references public.organization(inn),
    lot              varchar(255), -- lot miqdori
    lot_name         varchar(255), -- lot nomi
    measure_unit     varchar(255), -- o'lchov birligi
    name             text, -- shartnoma nomi
    number           varchar(255), -- shartnoma raqami
        constraint askrudghoawekufaweioufa
            references public.lot(contract_number),
    region           varchar(255), -- shartnoma bo'lgan viloyat nomi
    seller_name      varchar(255), -- sotuvchi tashkilot nomi
    sklad_name       text, -- shartnomadagi ombor nomi
    status           varchar(255), -- shartnoma holati
    inn_sklad        varchar(255), -- shartnomadagi omborning inn raqami
    spets            varchar(255), -- shartnoma spetsifikatsiyasi
    create_by        bigint, -- yaratuvchi (foydalanuvchi) id raqami
    is_deleted       boolean default false -- shartnoma o'chirilgan yoki yo'qligi (true/false)
);

create table public.contract_documents
-- Jadval: 1C tizimidan olingan shartnoma hujjatlari.
-- Mazmuni: hujjat raqami va sanasi, shartnoma turi va tavsifi, kontragent, yetkazib beruvchi, hujjat summasi, amal qilish muddati, to'lov foizi, xarajat moddasi va kodi, tashkilot.
-- Qoidalar: tashkilotga organization_id = organization.id orqali bog'lanadi; xarajat moddalari contract_document_articles orqali article jadvalida.
-- Kalit so'zlar: shartnoma hujjati, shartnoma, kontragent, yetkazib beruvchi, hujjat summasi, to'lov foizi, amal qilish muddati, xarajat moddasi, 1C.
-- Namunaviy savollar: Qaysi shartnomalarning muddati shu oyda tugaydi?; Kontragent bilan shartnomalar summasi qancha?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    article          varchar(255), -- xarajat moddasi nomi
    bases            varchar(255), -- shartnoma asoslari
    contr_agent      varchar(255), -- shartnoma bo'yicha kontragent
    contract_type    varchar(255), -- shartnoma turi
    description      text, -- shartnoma tavsifi
    document_amount  double precision, -- shartnoma hujjati summasi
    document_date    timestamp(6), -- hujjat sanasi
    document_number  varchar(255), -- hujjat raqami
    expiry_date      timestamp(6), -- hujjat amal qilish muddati
    payment_percent  double precision, -- to'lov foizi
    supplier         varchar(255), -- yetkazib beruvchi
    c1id             varchar(255) -- shartnoma hujjatining 1C tizimidagi ID raqami
        constraint ukehlnfny039rdtadet7kha0usj
            unique,
    organization_id  bigint, -- tashkilot ID raqami (organization jadvalidagi id ustuni bilan bog'langan)
    article1cid      varchar(255), -- xarajat moddasining 1C tizimidagi ID raqami
    article_code     varchar(255) -- xarajat moddasi kodi
);

create table public.country_code
-- Jadval: mamlakatlar ma'lumotnomasi (kodlar va nomlar).
-- Mazmuni: mamlakat kodi, 2 va 3 harfli kodlari, to'liq va qisqa nomi. gov_goods.ekim_country shu jadvalning code ustuniga bog'lanadi.
-- Qoidalar: mamlakat nomi uchun short_name ishlatiladi; davlat alpha2 kodi bilan aniqlanadi (masalan, Qozog'iston — 'KZ').
-- Kalit so'zlar: mamlakat, davlat, chet el, eksport davlati, import davlati, mamlakat kodi, alpha2, alpha3.
-- Namunaviy savollar: KZ qaysi davlat?; Qaysi mamlakatlarga eksport qilinadi?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    alpha2           varchar(255), -- mamlakatning 2 harfli kodi (masalan, KZ, RU)
    alpha3           varchar(255), -- mamlakatning 3 harfli kodi
    code             varchar(255), -- mamlakat kodi
    long_name        varchar(255), -- mamlakatning to'liq nomi
    short_name       varchar(255), -- mamlakatning qisqa nomi (mamlakat nomi uchun asosiy ustun)
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.crop
-- Jadval: fermer xo'jaliklarining ekinlari va ekin maydonlari (crop.agro.uz tizimidan).
-- Mazmuni: fermer xo'jaligi nomi, kadastr va soliq raqami, ekin (hosil) turi, navi va yili, ekin maydoni, yer bonitet balli, suvlilik darajasi, viloyat va tuman. O'g'itlarga bo'lgan talab shu jadval asosida hisoblanadi.
-- Qoidalar: o'g'itga talab = SUM(bonitet koeffitsiyenti × ekin bo'yicha baza normasi × ekin maydoni). Bonitet koeffitsiyenti outline_bonitet izohida, baza normalari harvest_name izohida. O'g'it turi aytilmasa, hamma o'g'itlar (azotli + fosforli + kaliyli) qo'shib hisoblanadi. Ekin maydoni javobda 1000 ga bo'linib, 2 xonagacha yaxlitlanadi.
-- Kalit so'zlar: fermer, fermer xo'jaligi, dehqonchilik, ekin, hosil, paxta, bug'doy, kartoshka, ekin maydoni, bonitet, yer unumdorligi, o'g'itga talab, azotli o'g'it, fosforli o'g'it, kaliyli o'g'it.
-- Namunaviy savollar: Samarqand viloyatida paxta ekin maydoni qancha?; Fermerlarning fosforli o'g'itga talabi qancha?; Qaysi tumanda bug'doy ko'p ekilgan?
(
    id                             bigint       not null -- id raqam (primary key)
        primary key,
    datetime_created               timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated               timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    area                           varchar(255), -- ekin maydoni (matn ko'rinishidagi son); javobda ROUND(SUM(CAST(area AS double precision)) / 1000.0, 2)
    crop_id                        bigint, -- ekin ID raqami
    cropagro_link                  varchar(255), -- https://crop2.agro.uz tizimidagi havola
    farmer_cad_number              varchar(255), -- fermer xo'jaligi kadastr raqami
    farmer_tax_number              bigint, -- fermer xo'jaligi soliq raqami (STIR)
    harvest_code                   bigint, -- hosil kodi
    harvest_generation_code        integer, -- hosil avlodi kodi
    harvest_generation_name        varchar(255), -- hosil avlodi nomi
    harvest_name                   varchar(255), -- hosil (ekin) nomi; o'zbekcha, inglizcha yoki ruscha bo'lishi mumkin: paxta / cotton / хлопок, bug'doy (bugdoy) / wheat / пшеница, kartoshka / potato / картошка. Ekin bo'yicha baza normasi: paxta 230, bug'doy 240, kartoshka 180, boshqa ekinlar 230. Fosforli o'g'it talabi uchun: paxta 289, bug'doy 200, kartoshka 250, boshqalar 289. Kaliyli o'g'it talabi uchun: paxta 150, bug'doy 300, kartoshka 300, boshqalar 150
    harvest_sort_code              integer, -- hosil navi kodi
    harvest_sort_name              varchar(255), -- hosil navi nomi
    harvest_type_code              varchar(255), -- hosil turi kodi
    harvest_type_name              varchar(255), -- hosil turi nomi
    harvest_year                   integer, -- hosil yili
    outline_bonitet                integer, -- yerning bonitet balli (yer unumdorligi bahosi). Bonitet koeffitsiyenti: ball 80 va undan yuqori — 0.8, 60–79 — 1.0, 40–59 — 1.15, 40 dan past — 1.25, aks holda 1.0
    outline_bonitet_contour_number integer, -- kontur bonitet raqami
    place_category_code            varchar(255), -- yerdan foydalanish toifasining kodi
    place_category_name            varchar(255), -- yerdan foydalanish toifasining nomi
    place_code                     integer, -- foydalaniladigan yer kodi
    place_name                     varchar(255), -- foydalaniladigan yer nomi
    region_code                    integer -- viloyatning tizimdagi kodi (region jadvalining faktura_region_code ustuni bilan bog'langan)
        constraint iopekjwqnbuwnkqj2k4n23q
            references public.region(faktura_region_code),
    region_name                    varchar(255), -- viloyat nomi (region jadvalining name_uz ustuni bilan bog'liq)
    watering                       integer, -- yerning suvlilik darajasi (%)
    district_code                  integer -- tumanning tizimdagi kodi (district jadvalining soato ustuni bilan bog'langan)
        constraint cndiwickw983nn29vn21ljk
            references public.district(soato),
    district_name                  varchar(255), -- tuman nomi
    farmer_name                    varchar(255), -- fermer xo'jaligi nomi
    create_by                      bigint -- yaratuvchi (foydalanuvchi) id raqami
);

create table public.debtor_creditor1c
-- Jadval: 1C tizimidan olingan debitorlik va kreditorlik qarzdorliklari.
-- Mazmuni: tashkilot va zavodlarning debitorlik va kreditorlik qarzlari: summa (so'm), valyuta, kontragent nomi va INN raqami, shartnoma, qarzdorlik sanasi, oxirgi operatsiya sanasi. Debitorlik riski va muddati o'tgan qarzdorlik ham shu jadvaldan olinadi.
-- Qoidalar: tashkilot yoki zavod bo'yicha so'ralganda organization jadvaliga organization_id = organization.id orqali JOIN qilinadi va nomi organization.name bo'yicha ILIKE bilan qidiriladi. Turi type ustunida: 'debitor' yoki 'kreditor'. Qarzdorlik sanasi — date_created; "bugun" so'ralsa faqat bugungi sana olinadi. Muddati o'tgan qarzdorlik last_operation_date bo'yicha: 60 kunlik (standart) yoki 90 kunlik.
-- Kalit so'zlar: debitor, kreditor, debitorlik qarzi, kreditorlik qarzi, qarzdorlik, qarz, muddati o'tgan qarz, 60 kunlik, 90 kunlik, debitorlik riski, kontragent, 1C.
-- Namunaviy savollar: Navoiyazotning debitorlik qarzi qancha?; Maxam-Chirchiqning muddati o'tgan kreditorlik qarzi qancha?; Bugungi debitorlik riski qanday?
(
    id                     bigint       not null -- ID raqam (primary key)
        primary key,
    date_created           date         not null, -- qarzdorlik sanasi — debitorlik va kreditorlik qarzlari uchun asosiy sana; "bugun" so'ralsa faqat bugungi sana olinadi, bugungacha bo'lgan barcha sanalar emas
    datetime_created       timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated       timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    amount                 double precision, -- qarzdorlik summasi (so'm)
    contract               varchar(255), -- shartnoma
    contract_id            uuid, -- shartnoma ID raqami (bu ustunga "contract_id is not null" filtri qo'yilmaydi)
    currency_amount        double precision, -- valyutadagi summa
    currency_code          varchar(255), -- valuta kodi
    inn                    varchar(255), -- kontragent (ikkinchi taraf) tashkilotning INN raqami; qarz egasi bo'lgan tashkilot organization_id bo'yicha aniqlanadi
    last_operation_date    date, -- oxirgi operatsiya sanasi; muddati o'tgan qarzdorlik shu bo'yicha aniqlanadi: 60 kunlik — last_operation_date < (now()::date - INTERVAL '60 days'), 90 kunlik — last_operation_date < (now()::date - INTERVAL '90 days'). Necha kunligi aytilmasa, 60 kunlik olinadi
    name                   varchar(255), -- kontragent nomi (savoldagi nom bo'yicha ILIKE bilan qidiriladi, oldingi misollardagi nomlar bilan emas)
    organization_id        bigint, -- qarzdorlik egasi bo'lgan tashkilot yoki zavod ID raqami (organization.id). Masalan, Navoiyazot debitorlik qarzi: SELECT SUM(amount) FROM public.debtor_creditor1c dc JOIN organization o ON dc.organization_id = o.id WHERE o.name ILIKE '%Navoiyazot%' AND dc.type = 'debitor'
    type                   varchar(255), -- qarzdorlik turi: 'debitor' — debitorlik qarzi, 'kreditor' — kreditorlik qarzi
    create_by              bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    documents_created_date date -- hujjatlar yaratilgan sana; debitorlik riski so'ralganda sana aytilmasa bugungi sana olinadi
);

create table public.department_types
-- Jadval: bo'lim turlari ma'lumotnomasi.
-- Mazmuni: bo'lim turi nomi va ta'rifi; department.department_type_id shu jadvalga bog'lanadi.
-- Kalit so'zlar: bo'lim turi, bo'linma turi, departament turi.
(
    id              bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    created_at      timestamp(6), -- yaratilgan sana va vaqt
    description     varchar(255), -- ta'rif
    organization_id bigint, -- tashkilot ID raqami
    type_name       varchar(255) not null -- bo'lim turi nomi
);

create table public.drivers_info
-- Jadval: haydovchilar va ularning transport vositalari.
-- Mazmuni: haydovchi ismi, telefoni, PINFL raqami, transport modeli va davlat raqami, yashash viloyati va tumani.
-- Kalit so'zlar: haydovchi, shofyor, transport, mashina, avtomobil, davlat raqami, yuk tashish.
-- Namunaviy savollar: Ma'lum raqamli mashina haydovchisi kim?; Nechta haydovchi ro'yxatda bor?
(
    id               bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    created_at       timestamp(6), -- yaratilgan sana va vaqt
    driver_name      varchar(255), -- haydovchi ismi
    phone_number     varchar(255), -- haydovchi telefon raqami
    pinfl            varchar(255) not null -- haydovchining PINFL raqami
    transport_model  varchar(255), -- transport modeli
    transport_number varchar(255) not null -- transportning davlat raqami
        constraint uk9d8061s1io52egsleur8yqmne
            unique,
    updated_at       timestamp(6), -- yangilangan sana va vaqt
    district_id      bigint, -- haydovchi yashaydigan tuman ID raqami
    region_id        bigint -- haydovchi yashaydigan viloyat ID raqami
);

create table public.electric_meters
-- Jadval: elektr hisoblagichlari ko'rsatkichlari.
-- Mazmuni: hisoblagich raqami, hisob raqami, egasi, SOATO kodi, ko'rsatkich olingan sana, p0300–p0640 ko'rsatkichlari va ko'paytirish koeffitsiyenti. Tashkilotga organization_meters orqali meter_no bo'yicha bog'lanadi.
-- Kalit so'zlar: elektr energiya, elektr hisoblagich, svet, elektr sarfi, hisoblagich ko'rsatkichi, kilovatt.
-- Namunaviy savollar: Navoiyazot hisoblagichining oxirgi ko'rsatkichi qancha?
(
    id          bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    account_id  varchar(255) not null, -- hisob raqam
    created_at  timestamp(6), -- ma'lumot yozilgan sana
    freeze_date date, -- hisoblagichdan ko'rsatkich olingan sana
    full_name   varchar(255), -- hisoblagich egasining to'liq ismi
    meter_no    varchar(255) -- hisoblagich raqami (organization_meters.meter_no bilan bog'langan)
        constraint soqckeibns8ski2301kdkdk
            references public.organization_meters(meter_no),
    p0300       double precision, -- p0300-sonli ko'rsatkich
    p0310       double precision, -- p0310-sonli ko'rsatkich
    p0320       double precision, -- p0320-sonli ko'rsatkich
    p0330       double precision, -- p0330-sonli ko'rsatkich
    p0340       double precision, -- p0340-sonli ko'rsatkich
    p0400       double precision, -- p0400-sonli ko'rsatkich
    p0410       double precision, -- p0410-sonli ko'rsatkich
    p0420       double precision, -- p0420-sonli ko'rsatkich
    p0430       double precision, -- p0430-sonli ko'rsatkich
    p0440       double precision, -- p0440-sonli ko'rsatkich
    p0500       double precision, -- p0500-sonli ko'rsatkich
    p0510       double precision, -- p0510-sonli ko'rsatkich
    p0520       double precision, -- p0520-sonli ko'rsatkich
    p0530       double precision, -- p0530-sonli ko'rsatkich
    p0540       double precision, -- p0540-sonli ko'rsatkich
    p0600       double precision, -- p0600-sonli ko'rsatkich
    p0610       double precision, -- p0610-sonli ko'rsatkich
    p0620       double precision, -- p0620-sonli ko'rsatkich
    p0630       double precision, -- p0630-sonli ko'rsatkich
    p0640       double precision, -- p0640-sonli ko'rsatkich
    rate        integer, -- tarif stavkasi yoki hisoblagichning ko'paytirish koeffitsiyenti
    soato       varchar(255) not null -- SOATO kodi
    updated_at  timestamp(6), -- ma'lumot yangilangan sanasi
    constraint uk_meter_no_freeze_date
        unique (meter_no, freeze_date),
    constraint unique_meter_date
        unique (meter_no, freeze_date)
);

create table public.employee_type
-- Jadval: ishchi turlari ma'lumotnomasi (investitsiya loyihalaridagi ishchilar uchun).
-- Mazmuni: ishchi turi nomi; employee jadvali type_id orqali bog'lanadi.
-- Kalit so'zlar: ishchi turi, ishchi toifasi.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name             varchar(255) -- ishchi turi nomi
);

create table public.enakladnoy_shipment_status
-- Jadval: e-nakladnoy temir yo'l jo'natmalari holatlari ma'lumotnomasi.
-- Mazmuni: holat kodi va nomi; enaklodnoy_shipment.status_code shu jadvaldagi code ga bog'lanadi.
-- Qoidalar: holat nomlari rus tilida, javobda tarjima qilinadi.
-- Kalit so'zlar: jo'natma holati, yuk holati, temir yo'l, e-nakladnoy.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    code             integer, -- holat kodi
    status           text -- jo'natma holati nomi (rus tilida, javobda tarjima qilinadi)
);

create table public.enaklodnoy_shipment
-- Jadval: e-nakladnoy tizimidagi temir yo'l jo'natmalari.
-- Mazmuni: jo'natma raqami, jo'natuvchi va qabul qiluvchi, jo'natish va qabul qilish stansiyalari, yaratilgan, yuklangan va yetkazilgan sanalar, vagonlar soni, og'irlik, umumiy narx, holat kodi. Vagon raqamlari va yuklar wagon_numbers jadvalida.
-- Kalit so'zlar: jo'natma, yuk, temir yo'l, vagon, stansiya, nakladnoy, e-nakladnoy, yuk tashish, og'irlik, yetkazib berish, jo'natuvchi, qabul qiluvchi.
-- Namunaviy savollar: Bu oyda nechta vagon jo'natilgan?; Stansiyadan qancha tonna yuk jo'natilgan?; Yo'ldagi jo'natmalar qaysilar?
(
    id                   bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created     timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated     timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    create_date          timestamp(6), -- jo'natma yaratilgan sana va vaqt
    delivery_date        timestamp(6), -- jo'natma yetkazib berilgan sana va vaqt
    gu29id               bigint, -- GU-29 hujjati bo'yicha ID raqami
    is_load              boolean, -- jo'natma yuklangan yoki yo'qligi (true/false)
    loaded_date          timestamp(6), -- jo'natma yuklangan sana va vaqt
    otpravka_number      varchar(255), -- jo'natma raqami
    receive_station_code varchar(255), -- qabul qiluvchi stansiya kodi
    receive_station_name varchar(255), -- qabul qiluvchi stansiya nomi
    receiver_code        integer, -- qabul qiluvchi kodi
    receiver_name        varchar(255), -- qabul qiluvchi nomi
    send_station_code    varchar(255), -- jo'natuvchi stansiya kodi
    send_station_name    varchar(255), -- jo'natuvchi stansiya nomi
    sender_code          integer, -- jo'natuvchi kodi
    sender_name          varchar(255), -- jo'natuvchi nomi
    status_code          integer -- jo'natma holati kodi (enakladnoy_shipment_status jadvalidagi code ustuni bilan bog'langan)
        constraint kw8ckn84nahhh32kd99w
            references public.enakladnoy_shipment_status(code),
    tin                  varchar(255), -- jo'natma bo'yicha tashkilot STIR (TIN) raqami
    total_price          double precision, -- jo'natma umumiy narxi
    wagons_count         integer, -- jo'natma vagonlari soni
    weight               double precision, -- jo'natma og'irligi
    create_by            bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.enaklodnoy_wagon
-- Jadval: e-nakladnoy tizimidagi vagon buyurtmalari (GU-12 yuk tashish arizalari).
-- Mazmuni: yuk nomenklaturasi, jo'natish stansiyasi, qabul qilish stansiyalari, rejalashtirilgan sana, vagonlar soni, bo'sh vagonlar soni, og'irlik, holat kodi, vagon turi.
-- Kalit so'zlar: vagon, vagon buyurtmasi, GU-12, yuk tashish arizasi, temir yo'l, stansiya, bo'sh vagon, reja.
-- Namunaviy savollar: Shu oyga nechta vagon buyurtma qilingan?
(
    id                  bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created    timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated    timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    description         varchar(255), -- vagon tavsifi
    gu12id              bigint, -- GU-12 (yuk tashish arizasi) bo'yicha ID raqami
    nomenclature_code   integer, -- nomenklatura kodi
    nomenclature_name   varchar(255), -- yuk nomenklaturasi nomi
    plan_date           timestamp(6), -- rejalashtirilgan sana
    receive_stations    varchar(255), -- qabul qilish stansiyalari
    send_station_code   varchar(255), -- jo'natuvchi stansiya kodi
    send_station_name   varchar(255), -- jo'natuvchi stansiya nomi
    status_code         integer, -- holat kodi
    tin                 varchar(255), -- tashkilot STIR (TIN) raqami
    type                integer, -- vagon turi
    unladen_wagon_count integer, -- bo'sh vagonlar soni
    unladen_weight      double precision, -- bo'sh vagon og'irligi
    wagon_count         integer, -- vagonlar soni
    weight              double precision, -- vagon og'irligi
    create_by           bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.faktura_uz_document
-- Jadval: faktura.uz platformasidagi elektron hujjatlar (hisob-fakturalar, ishonchnomalar va boshqalar).
-- Mazmuni: hujjat sarlavhasi, turi, holati, umumiy narxi, yaratilgan va yangilangan sana, hujjat bergan va hujjatga egalik qiluvchi tashkilotlar (nomi, INN, filiali), soliq.uz dagi holati, fayl nomi.
-- Qoidalar: holat nomlari faktura_uz_documnet_status jadvalida (status = status_id).
-- Kalit so'zlar: faktura, hisob-faktura, schyot-faktura, elektron hujjat, faktura.uz, ishonchnoma, soliq.uz, roaming.
-- Namunaviy savollar: Bu oyda nechta hisob-faktura kelib tushgan?; Soliq.uz da qaysi hujjatlar tasdiqlanmagan?
(
    id                             bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created               timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated               timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    contract                       text, -- shartnoma haqidagi ma'lumot
    contractor_branch_code         varchar(255), -- hujjat berilgan tashkilot filiali kodi
    contractor_branch_name         varchar(255), -- hujjat berilgan tashkilot filiali nomi
    contractor_inn                 varchar(255), -- hujjat berilgan tashkilot inn raqami
    contractor_member_branch_code  varchar(255), -- hujjat yaratuvchi tashkilot a'zosi filiali kodi
    contractor_member_branch_name  varchar(255), -- hujjat yaratuvchi tashkilot a'zosi filiali nomi
    contractor_member_inn          varchar(255), -- hujjat yaratuvchi tashkilot a'zosi inn raqami
    contractor_member_name         varchar(255), -- hujjat yaratuvchi tashkilot a'zosi nomi
    contractor_name                varchar(255), -- hujjat berilgan tashkilot nomi
    created_date_time              bigint, -- hujjat yaratilgan vaqt (son ko'rinishida; sana-vaqt ko'rinishi created_date_time_as_date_time ustunida)
    file_name                      varchar(255), -- hujjat fayli nomi
    is_agreement_approved          boolean, -- kelishuv tasdiqlanganligi (true/false)
    is_inbox                       boolean, -- hujjat platformaga kelib tushganligi (true/false)
    is_new                         boolean, -- hujjat yangimi (true/false)
    organization_id                bigint, -- tashkilot ID raqami
    organization_inn               varchar(255), -- tashkilot inn raqami
    owner_member_branch_code       varchar(255), -- hujjatga egalik qiluvchi tashkilot a'zosi filiali kodi
    owner_member_branch_name       varchar(255), -- hujjatga egalik qiluvchi tashkilot a'zosi filiali nomi
    owner_member_inn               varchar(255), -- hujjatga egalik qiluvchi tashkilot a'zosi inn raqami
    owner_member_name              varchar(255), -- hujjatga egalik qiluvchi tashkilot a'zosi nomi
    registry_file_name             varchar(255), -- ro'yxatdan o'tkazilgan hujjat fayli nomi
    registry_id                    varchar(255), -- ro'yxatga olish ID raqami
    registry_unique_id             varchar(255), -- takrorlanmas ro'yxatga olish ID raqami
    roaming_uid                    varchar(255), -- roaming UID raqami
    status                         integer -- hujjat holati (faktura_uz_documnet_status jadvalidagi status_id ustuniga bog'langan)
        constraint dngueuxnq7uc872ng8s
            references public.faktura_uz_documnet_status(status_id),
    title                          varchar(255), -- hujjat sarlavhasi
    total_price                    varchar(255), -- hujjat umumiy narxi (matn ko'rinishida)
    type                           integer, -- hujjat turi
    unique_id                      varchar(255), -- hujjatning takrorlanmas ID raqami
    updated_date_time              bigint, -- hujjat yangilangan vaqt (son ko'rinishida; sana-vaqt ko'rinishi updated_date_time_as_date_time ustunida)
    created_date_time_as_date_time timestamp(6), -- hujjat yaratilgan sana va vaqt
    updated_date_time_as_date_time timestamp(6), -- hujjat yangilangan sana va vaqt
    create_by                      bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    soliq_status                   varchar(255) -- hujjatning soliq.uz platformasidagi holati
);

create table public.faktura_uz_document_content
-- Jadval: faktura.uz hujjatlarining rekvizitlari (hujjat mazmuni).
-- Mazmuni: hujjat raqami, sanasi va amal qilish muddati, shartnoma raqami va sanasi; pudratchi va egalik qiluvchi tashkilotlarning rekvizitlari (INN, bank, MFO, hisob raqam, manzil, direktor, buxgalter, QQS kodi, OKED, OKONX, telefon); yetkazib beruvchi ma'lumotlari.
-- Kalit so'zlar: faktura rekvizitlari, pudratchi, yetkazib beruvchi, bank rekvizitlari, MFO, hisob raqam, direktor, buxgalter, QQS, OKED.
(
    id                               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created                 timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated                 timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    accountant                       varchar(255), -- buxgalter
    contract_date                    varchar(255), -- shartnoma sanasi
    contract_number                  text, -- shartnoma raqami
    contractor_account               varchar(255), -- pudratchi hisob raqami
    contractor_accountant            varchar(255), -- pudratchi buxgalteri
    contractor_address               text, -- pudratchi manzili
    contractor_bank                  varchar(255), -- pudratchi banki
    contractor_branch_code           varchar(255), -- pudratchi filiali kodi
    contractor_branch_name           varchar(255), -- pudratchi filiali nomi
    contractor_director              varchar(255), -- pudratchi tashkilot direktori
    contractor_email                 varchar(255), -- pudratchi elektron pochta manzili
    contractor_inn                   varchar(255), -- pudratchi inn raqami
    contractor_mfo                   varchar(255), -- pudratchi mfo raqami
    contractor_name                  varchar(255), -- pudratchi nomi
    contractor_nds_code              varchar(255), -- pudratchi nds(Qo'shimcha Qiymat Solig'i) kodi
    contractor_oked                  varchar(255), -- pudratchi oked(Iqtisodiy faoliyat turlari klassifikatori) kodi
    contractor_okonx                 varchar(255), -- pudratchi okonx(Xalq xo‘jaligi tarmoqlari klassifikatori) kodi
    contractor_phone                 varchar(255), -- pudratchi telefon raqami
    contractor_unit_id               varchar(255), -- pudratchi bo'lim ID raqami
    date_of_issue                    varchar(255), -- chiqarilgan sana
    deliverer                        varchar(255), -- yetkazib beruvchi
    deliverer_inn                    varchar(255), -- yetkazib beruvchi inn raqami
    deliverer_passport_serial_char   varchar(255), -- yetkazib beruvchi pasport seriya raqami
    deliverer_passport_serial_number varchar(255), -- yetkazib beruvchi pasport raqami
    deliverer_roaming_id             varchar(255), -- yetkazib beruvchi roaming ID
    director                         varchar(255), -- tashkilot direktori
    document_date                    varchar(255), -- hujjat sanasi
    document_number                  varchar(255), -- hujjat raqami
    document_valid_date              varchar(255), -- hujjat amal qilish muddati
    document_values_for              varchar(255), -- hujjat qiymatlari
    external_id                      varchar(255), -- tashqi ID raqami
    file                             varchar(255), -- hujjat fayli
    is_new_identity                  boolean, -- yangi identifikator (true/false)
    issued_by                        varchar(255), -- hujjat berilgan joy
    owner_account                    varchar(255), -- egalik qiluvchi hisob raqami
    owner_address                    varchar(255), -- egalik qiluvchi manzil
    owner_bank                       varchar(255), -- egalik qiluvchi banki
    owner_branch_code                varchar(255), -- egalik qiluvchi filial kodi
    owner_branch_name                varchar(255), -- egalik qiluvchi filial nomi
    owner_email                      varchar(255), -- egalik qiluvchi elektron pochta
    owner_inn                        varchar(255), -- egalik qiluvchi inn raqami
    owner_mfo                        varchar(255), -- egalik qiluvchi mfo raqami
    owner_name                       varchar(255), -- egalik qiluvchi nomi
    owner_nds_code                   varchar(255), -- egalik qiluvchi nds(Qo'shimcha Qiymat Solig'i) kodi
    owner_oked                       varchar(255), -- egalik qiluvchi oked(Iqtisodiy faoliyat turlari klassifikatori) kodi
    owner_okonx                      varchar(255), -- egalik qiluvchi okonx(Xalq xo‘jaligi tarmoqlari klassifikatori) kodi
    owner_phone                      varchar(255), -- egalik qiluvchi telefon raqami
    owner_unit_id                    varchar(255), -- egalik qiluvchi bo'lim ID raqami
    position                         varchar(255), -- lavozim
    releaser                         varchar(255), -- chiqaruvchi
    roaming_id                       varchar(255), -- roaming ID
    services_roaming_id              varchar(255), -- xizmatlar roaming ID
    oaming_uid                       varchar(255), -- oaming UID
    unique_id                        varchar(255), -- noyob ID
    roaming_uid                      varchar(255), -- roaming UID
    create_by                        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.faktura_uz_document_content_product
-- Jadval: faktura.uz hujjatlaridagi mahsulot qatorlari.
-- Mazmuni: mahsulot MXIK kodi va nomi, miqdori, o'lchov birligi, narxi, QQS stavkasi va summasi, yetkazib berish narxi, hisob-faktura raqami va sanasi, shartnoma raqami va sanasi, tashkilot, pudratchi va egalik qiluvchi tashkilot.
-- Kalit so'zlar: faktura mahsulotlari, hisob-faktura, MXIK, mahsulot narxi, QQS, mahsulot miqdori, sotilgan mahsulot, sotib olingan mahsulot.
-- Namunaviy savollar: Hisob-fakturalar bo'yicha qancha karbamid rasmiylashtirilgan?
(
    id                           bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created             timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated             timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    date                         date, -- hujjat sanasi
    organization_id              bigint, -- tashkilot ID raqami
    organization_inn             varchar(255), -- tashkilot INN raqami
    organization_name            varchar(255), -- tashkilot nomi
    price                        double precision, -- mahsulot narxi
    product_mxik_code            varchar(255), -- mahsulot MXIK kodi
    product_mxik_name            text, -- mahsulot MXIK nomi
    quantity                     double precision, -- mahsulot miqdori
    unique_id                    varchar(255), -- noyob ID
    contractor_inn               varchar(255), -- pudratchi INN raqami
    contractor_name              varchar(255), -- pudratchi nomi
    owner_inn                    varchar(255), -- egalik qiluvchi INN raqami
    owner_name                   varchar(255), -- egalik qiluvchi nomi
    delivery_cost                double precision, -- yetkazib berish narxi
    delivery_tax_rate_with_taxes double precision, -- yetkazib berish bo'yicha soliq stavkasi (soliqlar bilan)
    vat_amount                   double precision, -- QQS miqdori
    vat_rate                     integer, -- QQS stavkasi
    invoice_contract_date        date, -- hisob-fakturadagi shartnoma sanasi
    invoice_contract_number      varchar(255), -- hisob-fakturadagi shartnoma raqami
    invoice_date                 date, -- hisob-faktura sanasi
    invoice_number               varchar(255), -- hisob-faktura raqami
    measurement                  varchar(255), -- o'lchov birligi
    create_by                    bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.faktura_uz_documnet_status
-- Jadval: faktura.uz hujjat holatlari ma'lumotnomasi.
-- Mazmuni: holat ID raqami, kodi va tavsifi; faktura_uz_document.status shu jadvaldagi status_id ga bog'lanadi.
-- Kalit so'zlar: hujjat holati, faktura holati, status.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    code             varchar(255), -- holat kodi
    description      varchar(255), -- holat tavsifi
    status_id        integer -- hujjat holati ID raqami (faktura_uz_document jadvalidagi status ustuni bilan bog'langan)
        constraint ckw8n48vcn238hjbui2hj8j
            references public.faktura_uz_document(status),
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.faktura_uz_params
-- Jadval: faktura.uz platformasiga ulanish sozlamalari (tashkilotlar bo'yicha).
-- Mazmuni: tashkilot nomi va INN raqami, login va parol.
-- Kalit so'zlar: faktura.uz ulanishi, integratsiya sozlamalari, login.
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    inn               varchar(255), -- tashkilot INN raqami
    login             varchar(255), -- foydalanuvchi login
    organization_id   bigint, -- tashkilot ID raqami
    organization_name varchar(255), -- tashkilot nomi
    password          varchar(255), -- foydalanuvchi paroli
    create_by         bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.funding_sources
-- Jadval: investitsiyalarni moliyalashtirish manbalari (joriy va kelgusi yil).
-- Mazmuni: manba nomi, joriy yil va kelgusi yil bo'yicha moliyalashtirish hajmi, o'sish foizi. all_investment jadvaliga all_investment_id orqali bog'lanadi.
-- Kalit so'zlar: moliyalashtirish manbasi, investitsiya manbalari, mablag' manbasi, joriy yil, kelgusi yil, o'sish foizi.
-- Namunaviy savollar: Kelgusi yil uchun investitsiyalar qaysi manbalardan moliyalashtiriladi?
(
    id                    bigint       not null -- ID raqam (primary key)
        primary key,
    create_by             bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    source_current_year   double precision, -- manba bo'yicha joriy yildagi moliyalashtirish hajmi
    source_growth_percent double precision, -- manba bo'yicha o'sish foizi (joriy yildan kelgusi yilga)
    source_name           varchar(255), -- manba nomi
    source_next_year      double precision, -- manba bo'yicha kelgusi yildagi moliyalashtirish hajmi
    all_investment_id     bigint -- investitsiya ID raqami (all_investment jadvalidagi id ustuni bilan bog'langan)
        constraint fkk3xtniwf4w0jasrrx5sxwxk4g
            references public.all_investment
);

create table public.gov_goods
-- Jadval: tovarlar eksporti va importi (bojxona ma'lumotlari).
-- Mazmuni: eksport va import qilingan tovarlar: TIFTN kodi, tovar nomi (ruscha), mamlakat, sof og'irlik, qiymat, chet el va mahalliy tashkilot, bojxona rejimi.
-- Qoidalar: rejim mode ustunida: 'ЭК10' — eksport, 'ИМ40' — import. Mahsulot bo'yicha eksport va import code_tiftn orqali aniqlanadi. Hajm — net_mass (kilogramm, tonna uchun 1000 ga bo'linadi), summa — value (1000 ga ko'paytirilib AQSh dollarida beriladi). Tizim tashkilotlari bo'yicha organization_tin = organization.inn orqali, mamlakat bo'yicha ekim_country = country_code.code orqali bog'lanadi.
-- Kalit so'zlar: eksport, import, tashqi savdo, bojxona, TIFTN, tovar, mamlakat, sof og'irlik, tonna, dollar, ammiakli selitra, karbamid, kaliy xlorid, ammofos, ammiak, PVX, sulfat kaliy.
-- Namunaviy savollar: 2025 yilda Qozog'istonga qancha karbamid eksport qilingan?; Navoiyazotning importi necha dollar?; Eng ko'p qaysi mamlakatga eksport qilinadi?
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    additional_unit   varchar(255), -- qo'shimcha birlik
    code_tiftn        varchar(255) -- mahsulot TIFTN kodi (product_tiftn_code jadvalidagi code ustuni bilan bog'langan)
        constraint ekdgbeusjwgsbq3jhnjh2e
            references public.product_tiftn_code(code),
    date              varchar(255), -- sana (matn ko'rinishida)
    ekim_country      varchar(255) -- eksport yoki import qilingan mamlakat kodi (country_code.code). Davlat bo'yicha country_code jadvaliga JOIN qilinib alpha2 kodi bilan tekshiriladi, masalan Qozog'iston: c.alpha2 = 'KZ'
        constraint qorlsijnbuen2323884k3sks
            references public.country_code(code),
    mode              varchar(255), -- bojxona rejimi: 'ИМ40' — import, 'ЭК10' — eksport
    name_goods        text, -- tovar nomi (rus tilida). Asosiy tovarlar: Аммиачная селитра, ПВХ, Хлопковая целлюлоза, Аммиак водный, Аммиак сжиженый, Сульфат калия, Стрейч-плёнка, Кислород жидкий, NPK, НАНП, Аргон жидкий, Ацетилен, Гипохлорит натрия, Сульфат аммония, Карбамид, АФУ, Каустическая сода, Хлористый калий, КМЦ, Ad Blue, Автомобильные шины, Мешкотара, Цианистый натрий, Уксусная кислота, Хлорат калия, Жидкие комплексные удобрения, Аммоний хлористый, Аммофос, Суперфосфат, УАС, Бикарбонат натрия, Хлор жидкий, Хлорат натрия, Унифлок, Азотная кислота, Сода кальцинированная, Соляная кислота, Нитрат натрия, Двуокись углерода, Полиакриламид, Метанол. O'zbekcha so'ralsa, tarjimasi mos ruscha nom ILIKE bilan qidiriladi
    net_mass          double precision, -- sof og'irlik — tovar hajmi (kilogrammda; tonnada berish uchun 1000 ga bo'linadi)
    organization1name varchar(255), -- chet el tashkiloti nomi
    organization2name varchar(255), -- mahalliy tashkilot nomi
    organization_tin  varchar(255) -- tashkilot STIR (INN) raqami (organization.inn); tizim tashkilotlarining eksporti yoki importi uchun organization jadvaliga JOIN qilinadi va mode bilan filtrlanadi
        constraint soldmwidk4bnidq
            references public.organization(inn),
    purpose           varchar(255), -- maqsad
    unit              varchar(255), -- birlik
    value             double precision, -- eksport yoki import qiymati (1000 ga ko'paytirilib AQSh dollarida beriladi, so'mda emas)
    create_by         bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    date_converted    date -- konvertatsiya qilingan sana
);

create table public.hudud_gaz_gas_meter_info
-- Jadval: Hududgaz gaz hisoblagichlari haqida ma'lumot.
-- Mazmuni: hisoblagich turi va holati, gaz sensori, o'qish sanasi va qiymati, gaz iste'moli. Mijozga org_customer_code orqali (hudud_gaz_org_customer) bog'lanadi.
-- Kalit so'zlar: gaz, tabiiy gaz, gaz hisoblagich, Hududgaz, gaz iste'moli, gaz sarfi, sensor.
(
    id                     bigint       not null -- ID raqam (primary key)
        primary key,
    create_by              bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created       timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated       timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    created_date           date, -- hisoblagich yaratilgan sana
    gas_consume            integer, -- gaz iste'moli
    meter_statuses_name    varchar(255), -- hisoblagich holatlari
    meter_types_name       varchar(255), -- hisoblagich turlari
    org_customer_code      varchar(255), -- mijoz kodi (hudud_gaz_org_customer jadvalidagi org_customer_code ustuni bilan bog'langan)
    org_gas_sensors        varchar(255), -- gaz sensori turi
    org_gas_sensors_id     varchar(255), -- gaz sensori ID raqami
    org_gas_sensors_name   varchar(255), -- gaz sensori nomi
    org_gas_sensors_status varchar(255), -- gaz sensori holati
    reading_date           date, -- ko'rsatkich o'qilgan sana
    reading_value          varchar(255) -- o'qilgan ko'rsatkich qiymati
);

create table public.hudud_gaz_gas_meter_readings
-- Jadval: Hududgaz gaz hisoblagichlari ko'rsatkichlari (o'qishlar).
-- Mazmuni: o'qish sanasi va qiymati, gaz iste'moli, hisoblagich turi va holati, gaz sensori. Mijozga org_customer_code orqali (hudud_gaz_org_customer) bog'lanadi.
-- Kalit so'zlar: gaz, gaz hisoblagich ko'rsatkichi, Hududgaz, gaz iste'moli, gaz sarfi, oylik gaz.
-- Namunaviy savollar: Tashkilotning bu oydagi gaz iste'moli qancha?
(
    id                     bigint       not null -- ID raqam (primary key)
        primary key,
    create_by              bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created       timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated       timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    created_date           varchar(255), -- hisoblagich yaratilgan sana
    gas_consume            double precision, -- gaz iste'moli
    meter_statuses_name    varchar(255), -- hisoblagich holatlari
    meter_types_name       varchar(255), -- hisoblagich turlari
    org_customer_code      varchar(255) -- mijoz kodi (hudud_gaz_org_customer.org_customer_code)
        constraint ckw8n48vcn2niwnsa8bnntu
            references public.hudud_gaz_org_customer(org_customer_code),
    org_gas_sensors        varchar(255), -- gaz sensori turi
    org_gas_sensors_id     bigint, -- gaz sensori ID raqami
    org_gas_sensors_name   varchar(255), -- gaz sensori nomi
    org_gas_sensors_status varchar(255), -- gaz sensori holati
    reading_date           date, -- ko'rsatkich o'qilgan sana
    reading_value          integer -- o'qilgan ko'rsatkich qiymati
);

create table public.hudud_gaz_org_customer
-- Jadval: Hududgaz mijozlari (gaz iste'molchi tashkilotlar).
-- Mazmuni: mijoz kodi, filial, shartnoma raqami, sanasi va holati, tashkilot INN raqami, faoliyati va toifasi. Tashkilotga inn = organization.inn orqali bog'lanadi; to'lovlar mip2hududgaz_payments jadvalida.
-- Kalit so'zlar: Hududgaz, gaz mijozi, gaz iste'molchisi, gaz shartnomasi, mijoz kodi.
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    branch_id         integer, -- filial ID raqami
    branch_name       varchar(255), -- filial nomi
    contract_date     varchar(255), -- shartnoma sanasi
    contract_number   varchar(255), -- shartnoma raqami
    contract_status   varchar(255), -- shartnoma holati
    inn               varchar(255) -- tashkilot inn raqami (organization jadvalining inn ustuni bilan bog'langan)
        constraint siqksicnwi398n219djjs
            references public.organization(inn),
    org_activitiyes   varchar(255), -- tashkilot faoliyatlari
    org_category      varchar(255), -- tashkilot kategoriyasi
    org_customer      varchar(255), -- tashkilot mijozlari
    org_customer_code varchar(255) -- tashkilot mijozlik kodi (mip2hududgaz_payments jadvalidagi org_customer_code ustuni bilan bog'langan)
        constraint ukq1e7r4m7y3f6j0p6t1gkq5n
            references public.mip2hududgaz_payments(org_customer_code),
    pinfl             varchar(255), -- pinfl kod
    create_by         bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.implementation_projects
-- Jadval: investitsiya dasturi bo'yicha amalga oshirilayotgan loyihalar ko'rsatkichlari (joriy va kelgusi yil).
-- Mazmuni: ko'rsatkich nomi, joriy yil va kelgusi yil qiymati, o'sish foizi. all_investment jadvaliga all_investment_id orqali bog'lanadi.
-- Kalit so'zlar: amalga oshirilayotgan loyihalar, loyihalar ijrosi, ko'rsatkich, joriy yil, kelgusi yil, o'sish foizi.
-- Namunaviy savollar: Amalga oshirilayotgan loyihalar bo'yicha joriy yil ko'rsatkichlari qanday?
(
    id                            bigint       not null -- ID raqam (primary key)
        primary key,
    create_by                     bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created              timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated              timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    implementation_current_year   double precision, -- ko'rsatkichning joriy yildagi qiymati
    implementation_growth_percent double precision, -- ko'rsatkichning o'sish foizi
    implementation_next_year      double precision, -- ko'rsatkichning kelgusi yildagi qiymati
    indicator                     varchar(255), -- ko'rsatkich nomi
    all_investment_id             bigint -- investitsiya ID raqami (all_investment jadvalidagi id ustuni bilan bog'langan)
        constraint fk1kwsxo6v2qob9pm2b1mpjhchf
            references public.all_investment
);

create table public.investment_project_finance_info
-- Jadval: investitsiya loyihalarining moliyalashtirish tuzilmasi va qoldiqlari.
-- Mazmuni: loyiha bo'yicha manbalar va ularning qoldiqlari: bank mablag'lari, bank investitsiyasi, rivojlantirish mablag'lari, xorijiy investitsiya, davlat krediti, o'z mablag'lari. investment_projects jadvaliga doc_id orqali bog'lanadi.
-- Kalit so'zlar: loyihani moliyalashtirish, bank krediti, bank mablag'lari, xorijiy investitsiya, davlat krediti, o'z mablag'lari, qoldiq, moliyaviy ma'lumot.
-- Namunaviy savollar: Loyihaning xorijiy investitsiya qoldig'i qancha?; Loyiha qancha davlat krediti hisobiga moliyalashtiriladi?
(
    doc_id           bigint not null -- investitsiya loyihasi ID raqami (investment_projects jadvalidagi doc_id ustuni bilan bog'langan)
        primary key,
    bank_funds       double precision, -- bank mablag'lari
    bank_remaind     double precision, -- bank mablag'lari qoldig'i
    bankf_invest     double precision, -- bank investitsiyasi
    bankf_remaind    double precision, -- bank investitsiya qoldig'i
    created_at       date, -- yaratilgan sana
    datetime_created timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6), -- ma'lumot yangilangan sana va vaqt
    dev_funds        double precision, -- rivojlantirish mablag'lari
    dev_remaind      double precision, -- rivojlantirish mablag'lari qoldig'i
    foreign_invest   double precision, -- xorijiy investitsiya
    foreign_remaind  double precision, -- xorijiy investitsiya qoldig'i
    gov_credit       double precision, -- davlat krediti
    gov_remaind      double precision, -- davlat krediti qoldig'i
    own_cost         double precision, -- o'z mablag'lari
    own_remaind      double precision, -- o'z mablag'lari qoldig'i
    project_name     varchar(255), -- loyiha nomi
    id               bigint generated by default as identity -- ID raqam (primary key)
);

create table public.investment_project_funding_source
-- Jadval: investitsiya loyihalarini moliyalashtirish manbalari: reja va haqiqatda o'zlashtirilgani.
-- Mazmuni: bank, bank investitsiyasi, rivojlantirish, xorijiy, davlat krediti va o'z mablag'lari bo'yicha rejadagi va haqiqatda o'zlashtirilgan summalar, prognoz oyi va o'zlashtirish oyi. investment_projects jadvaliga doc_id orqali bog'lanadi.
-- Kalit so'zlar: moliyalashtirish manbasi, reja, haqiqatda, o'zlashtirish, mablag'larni o'zlashtirish, prognoz, bank, xorijiy investitsiya, davlat krediti, o'z mablag'lari.
-- Namunaviy savollar: Loyiha bo'yicha xorijiy investitsiya qancha o'zlashtirilgan?; Reja va haqiqat o'rtasidagi farq qancha?
(
    id               bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    bank_funds       double precision, -- bank mablag'lari
    bank_reality     double precision, -- bank mablag'lari, haqiqatda o'zlashtirilgani
    bankf_invest     double precision, -- bank investitsiyasi
    bankf_reality    double precision, -- bank investitsiyasi, haqiqatda o'zlashtirilgani
    created_at       date, -- yaratilgan sana
    datetime_created timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6), -- ma'lumot yangilangan sana va vaqt
    dev_funds        double precision, -- rivojlantirish mablag'lari
    dev_reality      double precision, -- rivojlantirish mablag'lari, haqiqatda o'zlashtirilgani
    doc_id           bigint -- investitsiya loyihasi ID raqami (investment_projects jadvalidagi doc_id ustuni bilan bog'langan)
        constraint djwsnaqhdhedheu348238fnsksk
            references public.investment_projects(doc_id),
    forecast_month   varchar(255), -- prognoz oyi
    foreign_invest   double precision, -- xorijiy investitsiya
    foreign_reality  double precision, -- xorijiy investitsiya, haqiqatda o'zlashtirilgani
    gov_credit       double precision, -- davlat krediti
    gov_reality      double precision, -- davlat krediti, haqiqatda o'zlashtirilgani
    mastery_month    varchar(255), -- mablag'lar o'zlashtirilgan oy
    own_cost         double precision, -- o'z mablag'lari
    own_reality      double precision, -- o'z mablag'lari, haqiqatda o'zlashtirilgani
    project_name     varchar(255) -- loyiha nomi
);

create table public.investment_project_schedule_event
-- Jadval: investitsiya loyihalarining tadbirlar jadvali (reja-grafik).
-- Mazmuni: tadbir nomi va toifasi, pudratchi, boshlanish va tugash sanalari, davomiyligi, tadbir xarajati va uning oylar bo'yicha (yanvar–dekabr) taqsimoti. investment_projects jadvaliga doc_id orqali bog'lanadi.
-- Kalit so'zlar: tadbirlar jadvali, reja-grafik, tadbir, pudratchi, tadbir xarajati, oylik taqsimot, muddat.
-- Namunaviy savollar: Loyihaning qaysi tadbirlari shu oyda tugaydi?; Tadbirlar bo'yicha umumiy xarajat qancha?
(
    id               bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    april_cp         double precision, -- tadbirning aprel oyi bo'yicha qiymati
    august_cp        double precision, -- tadbirning avgust oyi bo'yicha qiymati
    contractor_name  varchar(255), -- pudratchi nomi
    created_at       date, -- yaratilgan sana
    datetime_created timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6), -- ma'lumot yangilangan sana va vaqt
    december_cp      double precision, -- tadbirning dekabr oyi bo'yicha qiymati
    doc_id           bigint -- investitsiya loyihasi ID raqami (investment_projects jadvalidagi doc_id ustuni bilan bog'langan)
        constraint skw8dnqlv0ooen58
            references public.investment_projects(doc_id),
    duration         integer, -- tadbir davomiyligi
    event_begin      date, -- tadbir boshlanish sanasi
    event_category   varchar(255), -- tadbir kategoriyasi
    event_cost       double precision, -- tadbir xarajatlari
    event_end        date, -- tadbir tugash sanasi
    event_name       varchar(255), -- tadbir nomi
    february_cp      double precision, -- tadbirning fevral oyi bo'yicha qiymati
    january_cp       double precision, -- tadbirning yanvar oyi bo'yicha qiymati
    july_cp          double precision, -- tadbirning iyul oyi bo'yicha qiymati
    june_cp          double precision, -- tadbirning iyun oyi bo'yicha qiymati
    march_cp         double precision, -- tadbirning mart oyi bo'yicha qiymati
    may_cp           double precision, -- tadbirning may oyi bo'yicha qiymati
    november_cp      double precision, -- tadbirning noyabr oyi bo'yicha qiymati
    october_cp       double precision, -- tadbirning oktabr oyi bo'yicha qiymati
    project_name     varchar(255), -- loyiha nomi
    september_cp     double precision -- tadbirning sentabr oyi bo'yicha qiymati
);

create table public.investment_project_statuses
-- Jadval: investitsiya loyihalari holati va bajarilgan ishlar.
-- Mazmuni: loyiha nomi, holat matni, bajarilgan ish, muddat va yangilangan sana. investment_projects jadvaliga doc_id orqali bog'lanadi.
-- Kalit so'zlar: loyiha holati, bajarilgan ishlar, ijro holati, muddat, deadline.
-- Namunaviy savollar: Loyiha bo'yicha qanday ishlar bajarilgan?; Qaysi loyihalarning muddati o'tgan?
(
    doc_id           bigint not null -- investitsiya loyihasi ID raqami (investment_projects jadvalidagi doc_id ustuni bilan bog'langan)
        constraint dkwun398fd92hnnvbskj
            references public.investment_projects(doc_id),
    created_at       date, -- yaratilgan sana
    datetime_created timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6), -- ma'lumot yangilangan sana va vaqt
    deadline         date, -- loyiha bajarilishi kerak bo'lgan muddat
    executed_job     varchar(255), -- bajarilgan ish
    project_name     varchar(255), -- loyiha nomi
    status           varchar(2000), -- loyiha holati (matn ko'rinishida)
    updated_date     date, -- yangilangan sana
    id               bigint generated by default as identity -- ID raqam (primary key)
);

create table public.investment_projects
-- Jadval: investitsiya loyihalari pasporti (asosiy ro'yxat).
-- Mazmuni: loyiha nomi, tashabbuskori, investori, mahalliy hamkori va uning STIR raqami, loyiha qiymati va valyutasi, mamlakat, viloyat va tuman, boshlanish va tugash sanalari, quvvati, mahsulot turi, ish o'rinlari, eksport, import va byudjet daromadi.
-- Qoidalar: kerakli ma'lumot bu jadvalda bo'lmasa, investment_project jadvalidan qidiriladi. Boshqa investitsiya jadvallari (investment_project_finance_info, investment_project_funding_source, investment_project_schedule_event, investment_project_statuses) doc_id orqali bog'lanadi.
-- Kalit so'zlar: investitsiya loyihasi, loyiha pasporti, loyiha qiymati, investor, tashabbuskor, mahalliy hamkor, ish o'rinlari, loyiha quvvati, eksport, import, byudjet daromadi.
-- Namunaviy savollar: Navoiy viloyatida nechta investitsiya loyihasi bor?; Loyiha qiymati eng katta loyihalar qaysilar?; Loyihalar qancha ish o'rni yaratadi?
(
    doc_id           bigint not null -- investitsiya loyihasi ID raqami (boshqa investitsiya jadvallari shu ustunga bog'lanadi)
        primary key,
    begin_date       date, -- loyiha boshlanish sanasi
    begin_end        date, -- loyiha tugash sanasi
    budg_revenue     double precision, -- byudjet daromadi
    datetime_created timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6), -- ma'lumot yangilangan sana va vaqt
    district_id      varchar(255), -- tuman ID raqami
    district_name    varchar(255), -- tuman nomi
    export           double precision, -- eksport
    import           double precision, -- import
    l_partner        varchar(255), -- mahalliy hamkor
    local_level      varchar(255), -- mahalliy daraja
    lp_stir          varchar(255), -- mahalliy hamkor STIR raqami
    p_cost           double precision, -- loyiha qiymati
    p_country        varchar(255), -- loyiha mamlakati
    p_currency       varchar(255), -- loyiha valyutasi
    p_initiator      varchar(255), -- loyiha tashabbuskori
    p_investor       varchar(255), -- loyiha investori
    p_name           varchar(255), -- loyiha nomi
    p_scope          varchar(255), -- loyiha doirasi
    product_type     varchar(255), -- mahsulot turi
    project_power    varchar(255), -- loyiha quvvati
    project_type     varchar(255), -- loyiha turi
    region_id        varchar(255), -- viloyat ID raqami
    region_name      varchar(255), -- viloyat nomi
    start_act        varchar(255), -- boshlanish harakati
    start_date       date, -- boshlanish sanasi
    unit             varchar(255), -- o'lchov birligi
    workplace        integer, -- loyiha bo'yicha ish o'rinlari soni
    id               bigint generated by default as identity -- ID raqam (primary key)
);

create table public.legal_entity_debt
-- Jadval: yuridik shaxslarning qarzdorligi: nedoimka (asosiy qarz), penya va ortiqcha to'lov.
-- Mazmuni: qarzdor tashkilot STIR raqami, viloyat va tuman, ob'ekt, sana, asosiy qarzdorlik, penya, ortiqcha to'lov.
-- Qoidalar: tashkilotga tin = organization.inn orqali bog'lanadi. Soliq qarzdorligi legal_company_account jadvalidan olinadi.
-- Kalit so'zlar: yuridik shaxs qarzi, nedoimka, asosiy qarz, penya, ortiqcha to'lov, pereplata, qarzdor tashkilot.
-- Namunaviy savollar: Qarzdor tashkilotning nedoimkasi qancha?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- yangilangan sana va vaqt
    date             varchar(255), -- sana
    nedoimka         double precision, -- nedoimka — asosiy qarzdorlik
    ns10code         integer, -- qarzdor tashkilot viloyati kodi (region jadvalining faktura_region_id ustuni bilan bog'langan)
    ns10name         varchar(255), -- qarzdor tashkilot viloyat nomi
    ns11code         integer, -- qarzdor tashkilot tuman kodi (region jadvalining faktura_region_id ustuni bilan bog'langan)
    ns11name         varchar(255), -- qarzdor tashkilot tuman nomi
    object_code      varchar(255), -- ob'ekt kodi
    object_name      varchar(255), -- ob'ekt nomi
    penya            double precision, -- penya — kechiktirilgan to'lov uchun jarima
    pereplata        double precision, -- ortiqcha to'lov (pereplata)
    tin              varchar(255) -- qarzdor tashkilot TIN raqami
        constraint xiwniinnskwialw209n
            references public.organization(inn),
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.lot
-- Jadval: birjada savdoga (sotuvga) chiqarilgan lotlar.
-- Mazmuni: lot sanasi, mahsulot nomi, turi va guruhi (ichki bozor yoki eksport), brendi, sotuvchi tashkilot va viloyati, sotuvga chiqarilgan hajm (tonna), sotilgan hajm va qiymat, 1 tonna narxi, savdo sessiyasi.
-- Qoidalar: tashkilot nomi faqat seller_name ustunidan olinadi, boshqa jadvalga JOIN qilinmaydi. Umumiy lotlar so'ralganda faqat asosiy tashkilotlar ILIKE bilan tanlanadi: Qizilqum fosforit kompleksi, Maxam-Chirchiq, Ammofos-Maxam, Navoiyazot, QONGIROT SODA ZAVODI, DEHQONOBOD KALIY ZAVODI, Fargonaazot, Indorama Kokand Fertilizers and Chemicals. Chiqarilgan lotlar qiymati = SUM(base_price × set_volume_tons).
-- Kalit so'zlar: lot, lotlar, birja, savdoga chiqarilgan, sotuvga qo'yilgan, lot hajmi, tonna, lot narxi, sotuvchi, ichki bozor, eksport, o'g'it.
-- Namunaviy savollar: Bu oyda Navoiyazot birjaga qancha tonna lot chiqargan?; Savdoga chiqarilgan lotlar qiymati qancha?
(
    id                    bigint       not null -- lot id raqami
        primary key,
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    base_price            varchar(255), -- 1 tonna uchun belgilangan narx (matn ko'rinishidagi son); chiqarilgan lotlar qiymati = SUM(CAST(base_price AS double precision) * CAST(set_volume_tons AS double precision))
    brand                 varchar(255), -- lot brendi nomi
    contract_number       varchar(255) -- lot shartnoma raqami
        constraint slltidkwlsij2kdjfedklsdj
            references public.contract(number),
    date                  timestamp(6), -- lot sotuvga chiqarilgan sana
    lot                   integer, -- lot miqdori
    measure_unit          varchar(255), -- o'lchov birligi
    product_group_name    varchar(255), -- mahsulot guruhi: 'внутренний' — ichki bozor uchun, 'экспортный' — eksport uchun
    product_name          varchar(255), -- mahsulot nomi
    product_type_name     varchar(255), -- mahsulot turi nomi (rus tilida)
    seller_name           varchar(255), -- sotuvchi tashkilot nomi (qisqa nom, ILIKE bilan qidiriladi). Umumiy lotlar uchun faqat: 'Qizilqum fosforit kompleksi', 'Maxam-Chirchiq', 'Ammofos-Maxam', 'Navoiyazot', 'QONGIROT SODA ZAVODI', 'DEHQONOBOD KALIY ZAVODI', 'Fargonaazot', 'Indorama Kokand Fertilizers and Chemicals'
    seller_region         varchar(255), -- sotuvchi tashkilot viloyati
    session               integer, -- savdo sessiyasi: 1 — kunduzgi, 2 — kechki
    set_volume_tons       varchar(255), -- tashkilot sotuvga chiqargan lot hajmi (tonna, matn ko'rinishida)
    sold_volume_tons      varchar(255), -- shu paytgacha sotilgan lot hajmi (tonna)
    sold_volume_uzs       varchar(255), -- sotilgan lotlar qiymati (so'm)
    create_by             bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    product_main_category varchar(255) -- mahsulot asosiy kategoriyasi
);





create table public.measurement_unit
-- Jadval: o'lchov birliklari ma'lumotnomasi.
-- Mazmuni: o'lchov birligi kodi, qisqa va to'liq nomi (tonna, kilogramm va boshqalar).
-- Kalit so'zlar: o'lchov birligi, birlik, tonna, kilogramm, dona.
(
    id                     bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created       timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated       timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    code                   varchar(255), -- o'lchov birligi kodi
    measurement_name_long  varchar(255), -- o'lchov birligi uzun nomi
    measurement_name_short varchar(255), -- o'lchov birligi qisqa nomi
    create_by              bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.mip2hududgaz_payments
-- Jadval: tashkilotlarning Hududgazga gaz uchun to'lovlari.
-- Mazmuni: to'lov summasi, sanasi va vaqti, operator, bank, MFO, hisob raqam, to'lov maqsadi, holati, mijoz kodi va tashkilot INN raqami.
-- Qoidalar: tashkilotga org_inn = organization.inn orqali bog'lanadi.
-- Kalit so'zlar: gaz uchun to'lov, Hududgaz to'lovi, to'lov, tranzaksiya, gaz to'lovi.
-- Namunaviy savollar: Navoiyazot bu oy gaz uchun qancha to'lagan?
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    amount            bigint, -- to'lov summasi
    created_date      varchar(255), -- to'lov sanasi (matn ko'rinishida)
    operator          varchar(255), -- operator
    org_bank          varchar(255), -- tashkilot banki
    org_customer_code varchar(255) -- tashkilot mijozlik kodi
        constraint qksjwoeijrwj2kj3kjd
            references public.hudud_gaz_org_customer(org_customer_code),
    org_inn           varchar(255) -- tashkilot inn raqami
        constraint eidkewjwo23kj43kj3a
            references public.organization(inn),
    org_mfo           varchar(255), -- tashkilot mfo raqami
    org_name          text, -- tashkilot nomi
    org_rs            varchar(255), -- tashkilot hisob raqami
    purpose           text, -- o'tkazma maqsadi
    status_name       varchar(255), -- holat nomi
    tid               varchar(255), -- tranzaksiya ID raqami
    transaction_time  varchar(255), -- tranzaksiya vaqti
    create_by         bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.organization_1c_balance
-- Jadval: 1C dagi tashkilot hisoblari bo'yicha balans (hisobot boshi va oxiri).
-- Mazmuni: hisob raqami, balans summasi, hisobot boshidagi, oxiridagi va keyingi hisobotdagi balans, sana.
-- Kalit so'zlar: balans, 1C balansi, hisobot boshidagi qoldiq, hisobot oxiridagi qoldiq, buxgalteriya.
(
    id                     bigint       not null -- ID raqam (primary key)
        primary key,
    create_by              bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created       timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated       timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    account_number         varchar(255), -- hisob raqam
    amount                 double precision, -- balans miqdori
    created_date           date, -- yaratilgan sana
    organization_id        bigint, -- tashkilot ID raqami
    end_of_report_amount   double precision, -- hisobot oxiridagi balans
    next_of_report_amount  double precision, -- keyingi hisobotdagi balans
    start_of_report_amount double precision -- hisobot boshlanishidagi balans
);

create table public.organization_bank_account_transactions
-- Jadval: tashkilotlarning bank hisoblari bo'yicha pul o'tkazmalari (bank aylanmalari).
-- Mazmuni: kirim va chiqim o'tkazmalari, soliq to'lovlari, birja tushumlari va kartoteka: summa, sana, to'lov maqsadi, jo'natuvchi va qabul qiluvchining hisob raqami, banki, MFO, INN va nomi.
-- Qoidalar: summa tiyinda (so'm uchun 100 ga bo'linadi). transaction_type: 'debit' — kirim, 'credit' — chiqim. Kirim yoki chiqim (kartotekasiz) — account_number ILIKE '2%'; kartoteka — account_number ILIKE '9632%', turlari purpose bo'yicha guruhlanadi. Birja tushumlari — (rcvr_account ILIKE '%00600257%' OR sndr_account ILIKE '%00600257%'), barcha aylanma turlari bilan. Soliq qarzi to'lovlari — rcvr_account 23402000300100001010, purpose ILIKE '%$TAX_ID$%', summa amount. Tashkilot nomi bo'yicha emas, organization_id bo'yicha tanlanadi.
-- Kalit so'zlar: bank aylanmasi, pul o'tkazmasi, to'lov, kirim, chiqim, tushum, birja tushumi, soliq to'lovi, kartoteka, hisob raqam, debit, kredit, pul oqimi.
-- Namunaviy savollar: Navoiyazotga bu oy qancha birja tushumi kelgan?; Kartotekada qancha summa bor?; Soliq qarzi uchun qancha to'langan?; O'tgan oy kirim va chiqim qancha bo'lgan?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    amount           bigint, -- o'tkazma summasi (tiyinda; so'm uchun 100 ga bo'linadi). Soliq qarzi to'lovlari ham shu ustundan
    currency_code    varchar(255), -- valyuta kodi
    date             varchar(255), -- o'tkazma sanasi (matn ko'rinishida)
    date_execute     varchar(255), -- o'tkazma bajarilgan sana
    doc_id           varchar(255), -- hujjat ID raqami
    lead_id          bigint, -- bog'liq yozuv ID raqami (lead_id)
    purpose          text, -- to'lov maqsadi; soliq qarzi to'lovlari — purpose ILIKE '%$TAX_ID$%'; kartoteka turlari shu ustun bo'yicha guruhlanadi
    rcvr_account     varchar(255), -- qabul qiluvchi hisob raqami; birja tushumlari — rcvr_account ILIKE '%00600257%' (sndr_account bilan OR); soliq qarzi to'lovlari — 23402000300100001010
    rcvr_bank        varchar(255), -- qabul qiluvchi bank
    rcvr_inn         varchar(255), -- qabul qiluvchi INN raqami
    rcvr_mfo         varchar(255), -- qabul qiluvchi MFO raqami
    rcvr_name        text, -- qabul qiluvchi nomi
    rcvr_pinfl       varchar(255), -- qabul qiluvchi PINFL raqami
    sndr_account     varchar(255), -- jo'natuvchi hisob raqami; birja tushumlari — sndr_account ILIKE '%00600257%' (rcvr_account bilan OR)
    sndr_bank        varchar(255), -- jo'natuvchi bank
    sndr_inn         varchar(255), -- jo'natuvchi INN raqami
    sndr_mfo         varchar(255), -- jo'natuvchi MFO raqami
    sndr_name        text, -- jo'natuvchi nomi
    sndr_pinfl       varchar(255), -- jo'natuvchi PINFL raqami
    state_id         integer, -- holat ID raqami
    transaction_type varchar(255), -- aylanma turi: 'debit' — tashkilotning kirimi, 'credit' — tashkilotning chiqimi. Birja tushumlarida barcha turlar olinadi
    account_number   varchar(255), -- tashkilot hisob raqami: 2 bilan boshlanadigan — oddiy hisoblar (kirim va chiqim uchun account_number ILIKE '2%'), 9632 bilan boshlanadigan — kartoteka (account_number ILIKE '9632%')
    organization_id  bigint, -- tashkilot ID raqami (organization.id); tashkilot nomi emas, shu ustun bo'yicha tanlanadi: 1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 5 — Qizilqum fosforit kompleksi, 6 — Qo'ng'irot soda zavodi
    date_as_date     date, -- o'tkazma sanasi (date turida)
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.organization_bank_accounts
-- Jadval: tashkilotlarning bank hisob raqamlari ro'yxati.
-- Mazmuni: hisob raqami va nomi, qoldiq hisobiga kiritilganligi, tashkilot.
-- Kalit so'zlar: bank hisobi, hisob raqam, bank rekvizitlari.
-- Namunaviy savollar: Navoiyazotning nechta bank hisobi bor?
(
    id                            bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created              timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated              timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    account_name                  varchar(255), -- hisob raqami nomi
    account_number                varchar(255), -- hisob raqami
    included_in_saldo_calculation boolean, -- hisob qoldiq (saldo) hisobiga kiritilganmi (true/false)
    organization_id               bigint -- tashkilot ID raqami
        constraint cisikeuucun83n384nff
            references public.organization(id),
    create_by                     bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.organization_meters
-- Jadval: tashkilotlarga tegishli hisoblagichlar (o'lchagichlar).
-- Mazmuni: hisoblagich raqami, brendi, joylashuvi, xizmat ko'rsatuvchi tashkilot, tashkilot. electric_meters jadvali meter_no orqali bog'lanadi.
-- Kalit so'zlar: hisoblagich, o'lchagich, elektr hisoblagich, hisoblagich raqami.
-- Namunaviy savollar: Navoiyazotda nechta hisoblagich bor?
(
    id                         bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    meter_no                   varchar(255) not null, -- hisoblagich raqami
    organization_id            bigint       not null, -- tashkilot ID raqami
    datetime_created           timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated           timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    meter_brand                varchar(255), -- hisoblagich brendi
    meter_location             varchar(255), -- hisoblagich joylashuvi
    meter_service_organization varchar(255), -- hisoblagichga xizmat ko'rsatuvchi tashkilot
    organization_name          varchar(255), -- tashkilot nomi
    which_organization         varchar(255), -- qaysi tashkilot
    constraint ukkmju2q2ppcm0ig0olnfspql14
        unique (organization_id, meter_no)
);

create table public.position
-- Jadval: lavozimlar ma'lumotnomasi (1C dan).
-- Mazmuni: lavozim nomi va 1C identifikatori.
-- Kalit so'zlar: lavozim, lavozimlar, kasb.
(
    id   bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    name varchar(255), -- lavozim nomi
    c1id varchar(255) -- lavozimning 1C dasturidagi identifikatori
        constraint uklnr6x4m1y0lwtj8c85arhqukw
            unique
);

create table public.product
-- Jadval: mahsulotlar ma'lumotnomasi (MXIK kodi bilan).
-- Mazmuni: MXIK kodi, ruscha va o'zbekcha nomi, turi, o'lchov birligi va kodi.
-- Qoidalar: asosiy ishlatiladigan mahsulotlar type = 'IN_USE'. Asosiy MXIK kodlari: 03102001002000000 — Ammoniy sulfat, 03104001001000000 — Kaliy xlorid, 03105001001000000 — Kompleks o'g'itlar (Suprefos), 03103001002000000 — Ammoniy fosfat (Ammofos), 03103001001000000 — Fosforli o'g'itlar, 03102999999000000 — Ammiakli selitra, 03102002001000000 — Karbamid, 02827001001000001 — Ammoniy xlorid.
-- Kalit so'zlar: mahsulot, mahsulotlar ro'yxati, MXIK, o'g'it, ammoniy sulfat, kaliy xlorid, suprefos, ammofos, fosforli o'g'it, ammiakli selitra, karbamid, ammoniy xlorid.
-- Namunaviy savollar: Karbamidning MXIK kodi qanday?; Qaysi mahsulotlar asosiy hisoblanadi?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    mxik_code        varchar(255) -- mahsulot MXIK kodi (asosiy kodlar jadval tavsifida)
        constraint bnsiwkeisksiwk3kk
            references public.product_code(mxik_code),
    mxik_name        varchar(255), -- mahsulot nomi (rus tilida)
    type             varchar(255), -- mahsulot turi (asosiy mahsulotlar — 'IN_USE')
    measure_code     varchar(255), -- o'lchov kodi
    measure_unit     varchar(255), -- o'lchov birligi
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    name_uz          varchar(255) -- mahsulotning o'zbekcha nomi
);

create table public.product_code
-- Jadval: MXIK klassifikatori — mahsulot kodlari ierarxiyasi.
-- Mazmuni: MXIK kodi va nomi, guruh, sinf, pozitsiya, subpozitsiya, brend, atribut, shtrix-kod, o'lchov birliklari, qadoq, imtiyoz.
-- Kalit so'zlar: MXIK, mahsulot kodi, klassifikator, mahsulot guruhi, mahsulot sinfi, shtrix-kod.
(
    mxik_code                       text -- mahsulot MXIK kodi (product jadvalining mxik_code ustuni bilan bog'langan)
        constraint djennbhhsjjjj2k
            references public.product(mxik_code),
    group_name                      text, -- mahsulot guruhi nomi
    class_name                      text, -- mahsulot sinfi nomi
    position_name                   text, -- mahsulot pozitsiyasi nomi
    sub_name                        text, -- mahsulot subpozitsiyasi nomi
    brand_name                      text, -- mahsulot brendi nomi
    attribute_name                  text, -- mahsulot atributi nomi
    mxik_name                       text, -- mahsulot MXIK nomi
    barcode                         text, -- mahsulot shtrix-kodi
    attached_measurement_group      text, -- mahsulotga biriktirilgan o'lchov guruhi
    attached_unit_of_measurement    text, -- mahsulotga biriktirilgan o'lchov birligi
    attached_pack                   text, -- mahsulotga biriktirilgan qadoq
    recommended_measurement_group   text, -- tavsiya etilgan o'lchov guruhi
    recommended_unit_of_measurement text, -- tavsiya etilgan o'lchov birligi
    privilege_id                    text, -- mahsulotga berilgan imtiyoz identifikatori
    x                               text, -- foydalanilmaydigan ustun
    y                               text -- foydalanilmaydigan ustun
);

create table public.product_mxik
-- Jadval: MXIK kodlari va nomlari ro'yxati.
-- Mazmuni: MXIK kodi va mahsulot nomi; product.mxik_code ga bog'langan.
-- Kalit so'zlar: MXIK, MXIK kodi, mahsulot nomi.
(
    id   text -- mahsulot MXIK kodi (product jadvalidagi mxik_code ustuni bilan bog'langan)
        constraint kcimnhnbgiuruyuyyr38fj
            references public.product(mxik_code),
    name text -- mahsulot MXIK nomi
);

create table public.product_tiftn_code
-- Jadval: TIFTN (tashqi iqtisodiy faoliyat tovar nomenklaturasi) kodlari ma'lumotnomasi.
-- Mazmuni: TIFTN kodi, nomi va holati; gov_goods.code_tiftn shu jadvaldagi code ga bog'lanadi.
-- Kalit so'zlar: TIFTN, TN VED, tovar kodi, bojxona kodi, eksport tovari kodi.
(
    id               bigint                     not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) default now() not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) default now() not null, -- ma'lumot yangilangan sana va vaqt
    code             varchar(255) -- TIFTN kodi (gov_goods.code_tiftn bilan bog'langan)
        constraint mduekdiwekwqj3ijji3k
            references public.gov_goods(code_tiftn),
    name             varchar(255), -- tovar nomi
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    status           text         default 'BOSHQALAR'::text -- kod holati (standart qiymat 'BOSHQALAR')
);

create table public.projects
-- Jadval: investitsiya dasturidagi loyihalar soni va hajmi (joriy va kelgusi yil).
-- Mazmuni: loyihalar soni, joriy yil va kelgusi yil qiymati, o'sish foizi. all_investment jadvaliga all_investment_id orqali bog'lanadi.
-- Kalit so'zlar: loyihalar soni, investitsiya loyihalari soni, joriy yil, kelgusi yil, o'sish foizi.
-- Namunaviy savollar: Investitsiya dasturida nechta loyiha bor?
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    create_by         bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    current_year      double precision, -- joriy yildagi qiymat
    growth_percent    double precision, -- o'sish foizi
    next_year         double precision, -- kelgusi yildagi qiymat
    projects_count    double precision, -- loyihalar soni
    all_investment_id bigint -- investitsiya ID raqami (all_investment jadvalidagi id ustuni bilan bog'langan)
        constraint fkpkhmxlwi6w8r8835fdhq980l
            references public.all_investment
);

create table public.region
-- Jadval: viloyatlar ma'lumotnomasi.
-- Mazmuni: viloyat nomi (kirill, o'zbekcha va ruscha), SOATO kodi va identifikatori.
-- Qoidalar: crop.region_code va trade_offers.region_code shu jadvaldagi faktura_region_code ga bog'lanadi. Asosiy sana — datetime_created.
-- Kalit so'zlar: viloyat, hudud, mintaqa, region, SOATO.
(
    id                  bigint       not null -- id raqam (primary key)
        primary key,
    datetime_created    timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated    timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name                varchar(255), -- viloyat nomi (kirill yozuvida)
    faktura_region_code bigint, -- viloyatning SOATO kodi (Ma'muriy-hududiy tuzilmalarni belgilash tizimi)
    faktura_region_id   bigint, -- Viloyat identifikatori kodi
    name_uz             varchar(255), -- viloyat nomi (o'zbekcha)
    faktura_region_name varchar(255), -- viloyat nomi (rus tilida)
    create_by           bigint -- ma'lumotni yaratgan foydalanuvchi identifikatori
);

create table public.district
-- Jadval: tumanlar ma'lumotnomasi.
-- Mazmuni: tuman nomi (kirill, o'zbekcha va ruscha), viloyati, SOATO kodi va identifikatori.
-- Qoidalar: viloyatga region_id = region.id orqali bog'lanadi; crop.district_code shu jadvaldagi soato ga bog'lanadi. Asosiy sana — datetime_created.
-- Kalit so'zlar: tuman, shahar, hudud, SOATO.
(
    id                    bigint       not null -- id raqam (primary key)
        primary key,
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name                  varchar(255), -- tuman nomi (kirill yozuvida)
    region_id             bigint -- tuman joylashgan viloyat ID raqami (region.id)
        constraint fkpjyu66maoe0h5uqfhle85e5vo
            references public.region,
    faktura_district_code bigint, -- Tumanning identifikator kodi
    name_uz               varchar(255), -- tuman nomi (o'zbekcha)
    faktura_district_name varchar(255), -- tuman nomi (rus tilida)
    create_by             bigint, -- ma'lumotni yaratgan foydalanuvchi identifikatori
    soato                 bigint -- tumanning SOATO kodi (Ma'muriy-hududiy tuzilmalarni belgilash tizimi)
);

create table public.organization
-- Jadval: tashkilotlar ma'lumotnomasi — davlat korxonalari, zavodlar va xususiy tashkilotlar.
-- Mazmuni: tashkilot nomi, INN (STIR) raqami, turi (STATE yoki PRIVATE), direktori, telefoni, manzili, tumani, faoliyat va sanoat turi, asosiy mahsuloti, tashkil etilgan sanasi. Ko'pchilik jadvallar organization_id = organization.id yoki inn orqali shu jadvalga bog'lanadi.
-- Qoidalar: asosiy davlat tashkilotlari (type = 'STATE'): 1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 5 — Qizilqum fosforit kompleksi, 6 — Qo'ng'irot soda zavodi, 7 — Farg'onaazot, 8 — Indorama Kokand Fertilizers and Chemicals, 9 — BIRINCHI REZINOTEXNIKA ZAVODI, 10 — O'zkimyosanoat. Shtatlar soni bo'yicha tashkilot inn orqali tekshiriladi. Asosiy sana — datetime_created.
-- Kalit so'zlar: tashkilot, korxona, zavod, kompaniya, INN, STIR, direktor, rahbar, manzil, telefon, davlat tashkiloti, xususiy tashkilot, vakolatli ombor egasi.
-- Namunaviy savollar: Navoiyazot direktori kim?; Navoiyazotning INN raqami qanday?; Nechta davlat korxonasi bor?
(
    id                       bigint       not null -- tashkilot ID raqami (primary key). Asosiy davlat tashkilotlari: 1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 5 — Qizilqum fosforit kompleksi, 6 — Qo'ng'irot soda zavodi, 7 — Farg'onaazot, 8 — Indorama Kokand Fertilizers and Chemicals, 9 — BIRINCHI REZINOTEXNIKA ZAVODI, 10 — O'zkimyosanoat
        primary key,
    datetime_created         timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated         timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    inn                      varchar(255) -- tashkilotning INN (STIR) raqami
        constraint winbeisxili1k43d
            references public.contract(inn),

    name                     varchar(255), -- tashkilot nomi
    name_in_lots             varchar(255), -- tashkilotning birja lotlaridagi nomi
    type                     varchar(255) -- tashkilot turi: 'STATE' — davlat yoki tizim tashkiloti (korxona, zavod), 'PRIVATE' — xususiy tashkilot (omborlarga egalik qiladi)
        constraint organization_type_check
            check ((type)::text = ANY
                   (ARRAY [('STATE'::character varying)::text, ('PRIVATE'::character varying)::text])),
    warehouse1c_id           varchar(255), -- omborning 1C dasturi identifikatori
    district_id              bigint -- tuman identifikatori (district jadvalining id ustuni bilan bog'langan)
        constraint fk6k9fv7s99m04x22vueveflp81
            references public.district,
    contracts                jsonb, -- tashkilot shartnomalari
    create_by                bigint, -- ma'lumotni yaratgan foydalanuvchi identifikatori
    gas_customer_code        varchar(255), -- tashkilotning gaz iste'molchisi kodi
    sub_type                 varchar(255), -- tashkilotning sub turi
    ifutcode                 varchar(255), -- iqtisodiy faoliyat identifikatsion kodi
    micro_macro_organization varchar(255), -- mikro yoki makro tashkilot
    activity_type            varchar(255), -- faoliyat turi
    foundation_date          date, -- tashkilot tashkil etilgan sana
    industry_type            varchar(255), -- sanoat turi
    main_product_type        varchar(255), -- asosiy mahsulot turi
    organization_director    varchar(255), -- tashkilot direktori (rahbari)
    phone_number             varchar(255), -- tashkilot telefon raqami
    org_address              varchar(255) -- tashkilot manzili
);

create table public.organization_komunal_values
-- Jadval: tashkilotlarning kommunal (energiya) resurslari sarfi: gaz, elektr va suv.
-- Mazmuni: energiya turi, sarflangan miqdor, o'lchov birligi (m3 yoki kVt), davr turi (yillik, oylik, kunlik) va sana.
-- Kalit so'zlar: kommunal xizmatlar, energiya sarfi, gaz sarfi, elektr sarfi, svet, suv sarfi, m3, kilovatt, energiya resurslari.
-- Namunaviy savollar: Navoiyazot o'tgan oy qancha gaz sarflagan?; Maxam-Chirchiqning yillik elektr sarfi qancha?
(
    id                bigint         not null -- ID raqam (primary key)
        primary key,
    create_by         bigint, -- yaratuvchi (foydalanuvchi) id raqami
    datetime_created  timestamp(6)   not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6)   not null, -- ma'lumot yangilangan sana va vaqt
    amount            numeric(38, 2) not null, -- sarflangan energiya miqdori
    date              date           not null, -- sarf davri sanasi (date_types bo'yicha)
    date_types        varchar(255)   not null -- sarf davri turi: 'YEARLY' — yillik, 'MONTHLY' — oylik, 'DAILY' — kunlik
        constraint organization_komunal_values_date_types_check
            check ((date_types)::text = ANY
                   (ARRAY [('YEARLY'::character varying)::text, ('MONTHLY'::character varying)::text, ('DAILY'::character varying)::text])),
    measurement_types varchar(255)   not null -- o'lchov birligi: 'm3' — metr kub, 'kwt' — kilovatt
        constraint organization_komunal_values_measurement_types_check
            check ((measurement_types)::text = ANY
                   (ARRAY [('m3'::character varying)::text, ('kwt'::character varying)::text])),
    organization_id   bigint         not null, -- tashkilot ID raqami (1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 32 — YAKKATUT KIMYO)
    type              varchar(255)   not null -- energiya turi: 'GAS' — gaz, 'SVET' — elektr, 'SUV' — suv
        constraint organization_komunal_values_type_check
            check ((type)::text = ANY
                   (ARRAY [('GAS'::character varying)::text, ('SVET'::character varying)::text, ('SUV'::character varying)::text]))
);

create table public.application
-- Jadval: debitorlik va kreditorlik qarzdorliklari bo'yicha sudga berilgan arizalar.
-- Mazmuni: ariza raqami, sanasi, turi (debitor yoki kreditor), summasi va valyutasi, sud nomi, kontragent, shartnoma raqami, hujjat havolasi. Sudga berilgan arizalar soni shu jadvaldan olinadi; sud ajrimlari application_divorce jadvalida.
-- Qoidalar: tashkilotga organization_id = organization.id orqali, qarzdorlikka debt_credit_1c_id = debtor_creditor1c.id orqali bog'lanadi.
-- Kalit so'zlar: sud, sudga ariza, da'vo arizasi, qarzdorlik arizasi, debitor, kreditor, kontragent, sud ishi.
-- Namunaviy savollar: Navoiyazot qarzdorlik bo'yicha nechta ariza sudga bergan?; Sudga berilgan arizalar summasi qancha?
(
    id                 bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created   timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated   timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    amount             double precision, -- ariza summasi
    app_date           date, -- ariza sanasi
    c_type             varchar(255), -- ariza turi: 'debitor' yoki 'kreditor'
    contract_number    varchar(255), -- shartnoma raqami
    court_name         varchar(255), -- sud nomi
    currency_code      varchar(255), -- valyuta kodi
    description        varchar(255), -- ariza tavsifi
    inn                varchar(255), -- kontragent INN raqami
    kontragent         varchar(255), -- kontragent (shartnoma bo'yicha ishtirokchi tashkilot yoki shaxs)
    debt_credit_1c_id  bigint -- qarzdorlik yoki kreditorlik 1C identifikatori
        constraint fkdeki5ioff7h6u9lqqqds69l1s
            references public.debtor_creditor1c,
    organization_id    bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkr7dxqnwu3rgug7du538brkedh
            references public.organization,
    application_number varchar(255), -- ariza raqami
    document_path      varchar(255), -- hujjatning platformadagi URL yo'li
    create_by          bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.application_divorce
-- Jadval: qarzdorlik bo'yicha sud arizalari yuzasidan chiqarilgan sud ajrimlari (qarorlari).
-- Mazmuni: ajrim sanasi, holati (qanoatlantirilgan, qisman qanoatlantirilgan, rad etilgan), summa, ajrim va to'lov hujjatlari. application jadvaliga application_id orqali bog'lanadi.
-- Qoidalar: qanoatlantirilgan qarzdorlik summasi uchun status IN ('SATISFIED', 'PARTIALLY_SATISFIED'). Sana uchun divorce_date ishlatiladi.
-- Kalit so'zlar: sud ajrimi, sud qarori, qanoatlantirilgan, rad etilgan, undirilgan qarz, sud natijasi.
-- Namunaviy savollar: Sud tomonidan qanoatlantirilgan qarzdorlik summasi qancha?; Nechta ariza rad etilgan?
(
    id                                bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created                  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated                  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    amount                            double precision, -- ajrim bo'yicha summa
    divorce_date                      date, -- sud ajrimi sanasi (asosiy sana ustuni)
    status                            varchar(255) -- ajrim holati: 'SATISFIED' — qanoatlantirilgan, 'PARTIALLY_SATISFIED' — qisman qanoatlantirilgan, 'REJECTED' — rad etilgan
        constraint application_divorce_status_check
            check ((status)::text = ANY
                   (ARRAY [('SATISFIED'::character varying)::text, ('PARTIALLY_SATISFIED'::character varying)::text, ('REJECTED'::character varying)::text])),
    application_id                    bigint -- ariza ID raqami (application jadvalining id ustuni bilan bog'langan)
        constraint fk1lwt6bod0v3f21gbb9x7vmjey
            references public.application,
    create_by                         bigint -- yaratuvchi (foydalanuvchi) ID raqami
    application_divorce_document_path varchar(255), -- ajrim arizasi hujjatining platformadagi URL yo'li
    application_payment_document_path varchar(255), -- ariza to'lovi hujjatining platformadagi URL yo'li
    application_payment_number        varchar(255) -- ariza to'lovi raqami
);

create table public.application_document_products
-- Jadval: eksport va import ariza hujjatlaridagi mahsulotlar.
-- Mazmuni: mahsulot nomi va MXIK kodi, tashkilot. application_documents.product_id shu jadvalga bog'lanadi.
-- Kalit so'zlar: ariza mahsuloti, eksport mahsuloti, import mahsuloti, MXIK.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    mxik_code        varchar(255), -- mahsulot MXIK kodi
    name             varchar(255) not null, -- mahsulot nomi
    organization_id  bigint       not null -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkk6hgtohqp1lgk6rt6j6j6f6wa
            references public.organization
);

create table public.application_documents
-- Jadval: eksport va import bo'yicha ariza hujjatlari (kelishish va tasdiqlash jarayoni).
-- Mazmuni: hujjat raqami va sanasi, turi (eksport yoki import), holati, bosqichi, tashabbuskor, tasdiqlovchi, qabul qiluvchi, mas'ul shaxs, mahsulot, miqdor, o'lchov birligi, valyuta, asos fayllari.
-- Qoidalar: tashkilotga organization_id = organization.id, mahsulotga product_id = application_document_products.id orqali bog'lanadi.
-- Kalit so'zlar: ariza, ariza hujjati, eksport arizasi, import arizasi, tasdiqlash, kelishish, hujjat holati, Kimyosanoat tasdig'i.
-- Namunaviy savollar: Nechta eksport arizasi to'liq tasdiqlangan?; Tashkilot tomonidan rad etilgan arizalar qaysilar?
(
    id                    bigint       not null -- ID raqam (primary key)
        primary key,
    create_by             bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    approver              varchar(255), -- tasdiqlovchi
    currency              varchar(255), -- valyuta
    date                  timestamp(6), -- sana
    document_number       varchar(255), -- hujjat raqami
    initiator             varchar(255), -- tashabbuskor
    number                varchar(255), -- raqam
    recipient             varchar(255), -- qabul qiluvchi
    responsible           varchar(255), -- javobgar
    status_code           integer, -- status kodi
    step                  varchar(255) not null, -- ariza bosqichi
    type                  varchar(255) not null -- hujjat turi: 'EXPORT' — eksport, 'IMPORT' — import
        constraint application_documents_type_check
            check ((type)::text = ANY
                   (ARRAY [('EXPORT'::character varying)::text, ('IMPORT'::character varying)::text])),
    organization_id       bigint       not null -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fk6hfhen1nbh17cjdwxyxj798um
            references public.organization,
    parent_application_id bigint -- yuqori ariza ID raqami
        constraint fk4fohbqfyilgodfa9cyah5lnw7
            references public.application_documents,
    document_status       varchar(255) -- hujjat holati: 'NEW' — yangi, 'APPROVED_BY_ORGANIZATION' — tashkilot tasdiqlagan, 'REJECTED_BY_ORGANIZATION' — tashkilot rad etgan, 'APPROVED_BY_KIMYOSANOAT' — Kimyosanoat tasdiqlagan, 'FULLY_APPROVED' — to'liq tasdiqlangan
        constraint application_documents_document_status_check
            check ((document_status)::text = ANY
                   (ARRAY [('NEW'::character varying)::text, ('APPROVED_BY_ORGANIZATION'::character varying)::text, ('REJECTED_BY_ORGANIZATION'::character varying)::text, ('APPROVED_BY_KIMYOSANOAT'::character varying)::text, ('FULLY_APPROVED'::character varying)::text])),
    basis_file_urls       jsonb, -- asos fayllarining URL manzillari (JSON formatida)
    unit_id               bigint -- o'lchov birligi ID raqami (measurement_unit jadvalining id ustuni bilan bog'langan)
        constraint fkddqrc1r4npf32a914uigh84hs
            references public.measurement_unit,
    amount                double precision, -- miqdor
    contractor_agreement  varchar(255), -- pudrat shartnomasi
    product_id            bigint -- ariza hujjatiga tegishli mahsulot ID raqami (application_document_products jadvalining id ustuni bilan bog'langan)
        constraint fk_product
            references public.application_document_products,
    basis                 varchar(255) -- asos
);

create table public.article
-- Jadval: tashkilotlarning xarajat moddalari (xarajatlar nomlari va ierarxiyasi, 1C dan).
-- Mazmuni: xarajat nomi, yuqori xarajat moddasi, 1C ID raqami, tashkilot. Shartnoma hujjatlariga contract_document_articles orqali bog'lanadi.
-- Kalit so'zlar: xarajat, harajat, xarajat moddasi, statya, xarajatlar.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name             varchar(255), -- xarajat moddasi nomi
    parent_id        bigint -- yuqori xarajat moddasi ID raqami
        constraint fkh9e499pibnsp4n37w25ebl8ne
            references public.article,
    c1id             varchar(255) -- xarajat moddasining 1C dasturidagi ID raqami
        constraint c1id
            unique,
    organization_id  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkcgg5kkexxy1usb9vrbkeh7ybd
            references public.organization
);

create table public.contract_document_articles
-- Jadval: shartnoma hujjatlari va xarajat moddalarini bog'lovchi jadval (many-to-many).
-- Mazmuni: contract_documents.id va article.id juftliklari.
-- Kalit so'zlar: shartnoma xarajatlari, xarajat moddasi, shartnoma hujjati.
(
    contract_document_id bigint not null -- shartnoma hujjati ID raqami (contract_documents jadvalining id ustuni bilan bog'langan)
        constraint fkfsx3ewhbdt3wgi1u0oh6gtau0
            references public.contract_documents,
    article_id           bigint not null -- harajat ID raqami (article jadvalining id ustuni bilan bog'langan)
        constraint fkrg557x8qnmqaqos4h5u8vvvmy
            references public.article
);

create table public.department
-- Jadval: tashkilotlarning bo'limlari (tashkiliy tuzilma).
-- Mazmuni: bo'lim nomi, yuqori bo'limi, bo'lim turi, tashkilot, 1C ID raqami.
-- Kalit so'zlar: bo'lim, bo'limlar, departament, bo'linma, tashkiliy tuzilma.
-- Namunaviy savollar: Navoiyazotda qanday bo'limlar bor?
(
    id                 bigint generated by default as identity -- bo'lim ID raqami (primary key)
        primary key,
    name               varchar(255), -- bo'lim nomi
    parent_id          bigint -- yuqori bo'lim ID raqami (bo'lim qaysi bo'limga bo'ysunadi)
        constraint fkmgsnnmudxrwqidn4f64q8rp4o
            references public.department,
    organization_id    bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkgt2jmae86v2aik1nklhdc2dnx
            references public.organization,
    department_type_id bigint -- bo'lim turi ID raqami (department_types jadvalining id ustuni bilan bog'langan)
        constraint fkjxv00xar9yakwaff0of7tci4y
            references public.department_types,
    c1id               varchar(255) -- bo'limning 1C dasturidagi id raqami
        constraint uksk6pr7ngt5r55va8kkom6l4q8
            unique,
    created_at         timestamp(6), -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    updated_at         timestamp(6) -- ma'lumot yangilangan sana va vaqt
);

create table public.investment_project
-- Jadval: tashkilotlarning investitsiya loyihalari (bajarilishi va moliyalashtirilishi).
-- Mazmuni: loyiha nomi, tashkilot, umumiy va to'langan summa, bajarilish foizi, boshlanish va tugash sanalari, hamkor va uning mamlakati, viloyat va tuman, ishchilar soni, loyiha mahsuloti, xorijiy investitsiya. Bosqichlari investment_step jadvalida, kameralari camera jadvalida.
-- Qoidalar: tashkilotga organization_id = organization.id orqali bog'lanadi.
-- Kalit so'zlar: investitsiya loyihasi, loyiha bajarilishi, bajarilgan foiz, to'langan summa, hamkor, xorijiy investitsiya, loyiha mahsuloti, ishchilar soni.
-- Namunaviy savollar: Navoiyazotning investitsiya loyihalari necha foiz bajarilgan?; Loyihalar bo'yicha qancha to'langan?
(
    id                           bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created             timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated             timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name                         text, -- investitsiya loyihasi nomi
    organization_id              bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkckwyadcrchw7yosli2dmtc0a7
            references public.organization,
    amount                       double precision, -- loyihaning umumiy summasi
    complete_percent             double precision, -- loyiha bajarilganlik foizi
    end_date                     date, -- tugash sanasi
    start_date                   date, -- boshlanish sanasi
    paid_amount                  double precision, -- loyiha bo'yicha to'langan summa
    district                     varchar(255), -- tuman
    partner                      varchar(255), -- hamkor
    partner_country              varchar(255), -- hamkor mamlakati
    partner_name                 varchar(255), -- hamkor nomi
    project_value                varchar(255), -- loyiha qiymati
    projection_amount            double precision, -- prognoz miqdori
    region                       varchar(255), -- viloyat
    staff                        integer, -- loyiha bo'yicha ishchilar soni
    tech_staff                   integer, -- loyiha bo'yicha texnik ishchilar soni
    create_by                    bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    expected_stock               double precision, -- kutilgan aksiya
    project_product              varchar(255), -- loyiha mahsuloti
    project_value_foreign_invest double precision, -- loyiha qiymati (xorijiy investitsiya)
    progress                     double precision, -- loyiha jarayoni (bajarilish darajasi)
    region_code                  integer -- viloyat kodi
);

create table public.investment_step
-- Jadval: investitsiya loyihalari bosqichlari.
-- Mazmuni: bosqich nomi va holati. investment_project jadvaliga investment_project_id orqali bog'lanadi; bosqich bo'yicha oylik investitsiyalar investment jadvalida.
-- Kalit so'zlar: investitsiya bosqichi, loyiha bosqichi, bosqich holati, yakunlangan, kutilmoqda.
-- Namunaviy savollar: Loyihaning qaysi bosqichlari yakunlangan?
(
    id                    bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name                  text, -- investitsiya bosqichi nomi
    investment_project_id bigint -- investitsiya loyihasi identifikatori (investment_project jadvalining id ustuni bilan bog'langan)
        constraint fkna72j8c3cyb5yyg3hbddh9ve5
            references public.investment_project,
    status                varchar(255) -- bosqich holati: 'PENDING' — kutilmoqda, 'COMPLETED' — yakunlangan, 'LATER' — keyinroq
        constraint investment_step_status_check
            check ((status)::text = ANY
                   (ARRAY [('PENDING'::character varying)::text, ('COMPLETED'::character varying)::text, ('LATER'::character varying)::text])),
    create_by             bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.investment
-- Jadval: investitsiyalar oylar bo'yicha (yanvar–dekabr).
-- Mazmuni: investitsiya nomi, loyiha nomi, provayder, yil, oylar bo'yicha summalar, umumiy summa, davomiyligi, boshlanish va tugash sanalari, holati, tuman. investment_step jadvaliga investment_step_id orqali bog'lanadi.
-- Kalit so'zlar: investitsiya, oylik investitsiya, investitsiya summasi, investitsiya holati, yil bo'yicha investitsiya.
-- Namunaviy savollar: 2025 yilning mart oyida qancha investitsiya kiritilgan?; Yakunlangan investitsiyalar summasi qancha?
(
    id                 bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created   timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated   timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    april              double precision, -- Aprel oyi uchun investitsiya miqdori
    august             double precision, -- Avgust oyi uchun investitsiya miqdori
    december           double precision, -- Dekabr oyi uchun investitsiya miqdori
    duration_days      bigint, -- Investitsiya davomiyligi (kunlarda)
    end_date           date, -- Investitsiya tugash sanasi
    february           double precision, -- Fevral oyi uchun investitsiya miqdori
    january            double precision, -- Yanvar oyi uchun investitsiya miqdori
    july               double precision, -- Iyul oyi uchun investitsiya miqdori
    june               double precision, -- Iyun oyi uchun investitsiya miqdori
    march              double precision, -- Mart oyi uchun investitsiya miqdori
    may                double precision, -- May oyi uchun investitsiya miqdori
    name               text, -- Investitsiya nomi
    november           double precision, -- Noyabr oyi uchun investitsiya miqdori
    october            double precision, -- Oktyabr oyi uchun investitsiya miqdori
    provider           text, -- Investitsiya provayderi nomi
    project_name       text, -- Investitsiya loyihasi nomi
    september          double precision, -- Sentyabr oyi uchun investitsiya miqdori
    start_date         date, -- Investitsiya boshlanish sanasi
    year               integer, -- Investitsiya yili
    district_id        bigint -- Tuman identifikatori (district jadvalining id ustuni bilan bog'langan)
        constraint fktoe4egfohav40wss20xv1n9th
            references public.district,
    investment_step_id bigint       not null -- Investitsiya bosqichi identifikatori (investment_step jadvalining id ustuni bilan bog'langan)
        constraint fkjbjlv29py6j26l6iwr2qe81q7
            references public.investment_step,
    amount             double precision, -- Umumiy investitsiya miqdori
    status             varchar(255) -- investitsiya holati: 'PENDING' — kutilmoqda, 'COMPLETED' — yakunlangan, 'LATER' — keyinroq
        constraint investment_status_check
            check ((status)::text = ANY
                   (ARRAY [('PENDING'::character varying)::text, ('COMPLETED'::character varying)::text, ('LATER'::character varying)::text])),
    create_by          bigint -- ma'lumotni yaratgan foydalanuvchi identifikatori
);

create table public.investment_comment
-- Jadval: investitsiyalarga yozilgan izohlar.
-- Mazmuni: izoh matni, sanasi va havolasi. investment jadvaliga investment_id orqali bog'lanadi.
-- Kalit so'zlar: izoh, investitsiya izohi, sharh.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    comment_date     date, -- izoh sanasi
    text             varchar(255), -- izoh matni
    url              text, -- izohga oid URL
    investment_id    bigint -- investitsiya identifikatori (investment jadvalining id ustuni bilan bog'langan)
        constraint fkjjm0o2krvc6hy2l60um5vag4k
            references public.investment,
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.legal_company_account
-- Jadval: tashkilotlarning soliq qarzdorliklari va soliq hisob-kitoblari (soliq turlari bo'yicha).
-- Mazmuni: soliq turi va kodi, hisoblangan soliq, to'langan soliq, qarzdorlik, penya, ortiqcha to'lov, oldindan to'lov, hisobot davri, yil, tashkilot nomi va STIR raqami, viloyat va tuman kodi.
-- Qoidalar: soliq qarzdorligi faqat shu jadvaldan olinadi. Tashkilot tin ustuni bo'yicha tanlanadi. SUM bilan jamlanadi: debt_tax, pay_tax, penya, prepayment_tax. MAX bilan olinadi: aktdeb_tax, back_tax, calculated_tax, decrease_tax, over_payment, period_from. Asosiy sana — period_from (matn, TO_DATE() bilan sanaga o'tkaziladi).
-- Kalit so'zlar: soliq, soliq qarzi, soliqdan qarzdorlik, to'langan soliq, hisoblangan soliq, penya, ortiqcha to'lov, oldindan to'lov, soliq turi.
-- Namunaviy savollar: Navoiyazotning soliqdan qarzi qancha?; 2025 yilda qancha soliq to'langan?; Penya summasi qancha?
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    create_by         bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    aktdeb_tax        double precision, -- aktivlar bo'yicha qarz solig'i (MAX bilan olinadi)
    back_tax          double precision, -- orqaga soliq (MAX bilan olinadi)
    calculated_tax    double precision, -- hisoblangan soliq (MAX bilan olinadi)
    debt_tax          double precision, -- soliq qarzdorligi (SUM bilan jamlanadi)
    decrease_tax      double precision, -- kamaytirilgan soliq (MAX bilan olinadi)
    district_code     integer, -- tuman kodi
    organization_name varchar(255), -- tashkilot nomi
    over_payment      double precision, -- ortiqcha to'lov (MAX bilan olinadi)
    pay_tax           double precision, -- to'langan soliq (SUM bilan jamlanadi)
    penya             double precision, -- penya — kechiktirilgan to'lov uchun jarima (SUM bilan jamlanadi)
    prepayment_tax    double precision, -- oldindan to'lov (SUM bilan jamlanadi)
    region_code       integer, -- viloyat kodi
    report_period     varchar(255), -- hisobot davri
    tax_code          integer, -- soliq kodi
    tax_name          varchar(255), -- soliq turi nomi
    tin               varchar(255), -- tashkilot STIR (TIN) raqami — tashkilot shu ustun bo'yicha tanlanadi
    year              integer, -- soliq yili
    organization_id   bigint       not null -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkcqgvxwqy5hkbpb548wgvrxpva
            references public.organization
    period_from       varchar(255) -- qarzdorlik davri yoki sanasi — asosiy sana ustuni; matn ko'rinishida, TO_DATE() bilan DATE turiga o'tkaziladi; MAX bilan olinadi
);

create table public.limit_report
-- Jadval: tashkilotlarning belgilangan limitlari va ularning bajarilishi (1C dan).
-- Mazmuni: limit summasi, xarajat, miqdor va ta'rif. Tashkilotga organization_id orqali bog'lanadi.
-- Kalit so'zlar: limit, xarajat limiti, limit bajarilishi, xarajat.
-- Namunaviy savollar: Tashkilot limitidan qancha sarflangan?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    description      varchar(255), -- hisobot ta'rifi
    expense          double precision, -- xarajat
    limit_amount     double precision, -- belgilangan limit
    quantity         double precision, -- miqdor
    organization_id  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkk3pxe2700hutf4djvll9fec99
            references public.organization,
    c1id             varchar(255) -- 1C dasturidagi identifikator
        constraint unique_c1id
            unique
);

create table public.organization_bank_account_saldos
-- Jadval: tashkilot va zavodlarning bank hisoblaridagi qoldiqlar (saldo).
-- Mazmuni: hisob raqami va nomi, sana, qoldiq summasi, tashkilot.
-- Qoidalar: hisob raqamlar bo'yicha qoldiqlar faqat shu jadvaldan olinadi. saldo_out tiyinda, SUM bilan jamlanadi va so'm uchun 100 ga bo'linadi. Umumiy qoldiqda kartoteka chiqarib tashlanadi (account_number NOT ILIKE '9632%'), kartoteka so'ralganda esa faqat u olinadi (account_number ILIKE '9632%').
-- Kalit so'zlar: qoldiq, saldo, bank qoldig'i, hisob raqamdagi pul, pul mablag'lari, kartoteka, hisob raqam.
-- Namunaviy savollar: Navoiyazotning bank hisoblaridagi qoldiq qancha?; Kartotekadagi qoldiq qancha?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    account_name     varchar(255), -- hisob nomi
    account_number   varchar(255), -- hisob raqami. Umumiy qoldiqda 9632 bilan boshlanadigan kartoteka hisoblari olinmaydi (account_number NOT ILIKE '9632%'); kartoteka so'ralganda — account_number ILIKE '9632%'
    date             date, -- sana
    organization_id  bigint -- tashkilot ID raqami (1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 5 — Qizilqum fosforit kompleksi, 6 — Qo'ng'irot soda zavodi)
        constraint fk_organization_bank_account_saldos_organization
            references public.organization
            on update cascade on delete cascade,
    saldo_out        bigint, -- qoldiq summasi (tiyinda; SUM bilan jamlanadi, so'm uchun 100 ga bo'linadi)
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);



create table public.organization_partner
-- Jadval: tashkilotlar va ularning hamkor tashkilotlarini bog'lovchi jadval.
-- Mazmuni: tashkilot ID raqami va hamkor tashkilot ID raqami (ikkalasi ham organization.id).
-- Kalit so'zlar: hamkor, hamkor tashkilot, sherik, partner.
-- Namunaviy savollar: Navoiyazotning hamkorlari kimlar?
(
    organization_id         bigint not null -- tashkilot ID raqami
        constraint fk78e0wcxxqixmw952kivlv7kn
            references public.organization,
    partner_organization_id bigint not null -- hamkor tashkilot ID raqami
        constraint fkcdrku3gtl522wjlcvbd2doknn
            references public.organization
);

create table public.personal
-- Jadval: xodimlarning (hodimlarning) shaxsiy kartochkasi — batafsil kadr ma'lumotlari.
-- Mazmuni: F.I.Sh., tug'ilgan sana va joy, pasport, PINFL, STIR, INPS, tashkilot, lavozim, bo'lim, ta'lim, mutaxassislik, ilmiy daraja va unvon, mukofotlar, chet tillari, harbiy xizmat, nogironlik, partiyaviylik, telefonlar, manzil, ishga olingan sana, mehnat shartnomasi muddati, ish holati.
-- Qoidalar: tashkilotlar bo'yicha xodimlar soni va boshqa xodim ma'lumotlari personal_check jadvalidan olinadi.
-- Kalit so'zlar: xodim, hodim, shaxsiy ma'lumot, kadrlar bo'limi, xodim kartochkasi, ta'lim, mutaxassislik, ishga olingan sana, mehnat shartnomasi.
-- Namunaviy savollar: Xodim qachon ishga olingan?; Xodimning mutaxassisligi qanday?
(
    id                      bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    academic_degree         varchar(255), -- ilmiy darajasi
    academic_title          varchar(255), -- ilmiy unvoni
    awards                  varchar(255), -- mukofotlari
    birth_date              varchar(255), -- tug'ilgan sanasi
    country                 varchar(255), -- tug'ilgan mamlakati
    deputy_status           varchar(255), -- deputatlik holati
    disability              varchar(255), -- nogironlik darajasi
    document                varchar(255), -- hujjati
    education               varchar(255), -- o'qish joyi
    employee_number         varchar(255), -- ishchi raqami
    expiry_date             varchar(255), -- mehnat shartnomasi muddati
    first_name              varchar(255), -- ismi
    foreign_languages       varchar(255), -- biladigan chet tillari
    gender                  varchar(255), -- jinsi
    home_phone              varchar(255), -- uy telefon raqami
    img                     varchar(255), -- rasmi
    inps                    varchar(255), -- INPS raqami
    internal_phone          varchar(255), -- ichki telefon raqami
    issue_date              varchar(255), -- ishga olingan sanasi
    issued_by               varchar(255), -- ishga olgan mas'ul shaxs
    job_grade               varchar(255), -- lavozim darajasi
    last_name               varchar(255), -- familiyasi
    middle_name             varchar(255), -- otasining ismi
    military_rank           varchar(255), -- harbiy unvoni
    military_service_status varchar(255), -- harbiy xizmat holati
    mobile_phone            varchar(255), -- mobil telefon raqami
    nationality             varchar(255), -- millati
    organization_name       varchar(255), -- tashkilot nomi
    organization_stir       varchar(255), -- tashkilot STIR(inn) raqami
    passport_series_number  varchar(255), -- pasport seriya raqami
    permanent_address       varchar(255), -- doimiy manzili
    pinfl                   varchar(255), -- PINFL raqami
    place_of_birth          varchar(255), -- tug'ilgan joyi
    political_affiliation   varchar(255), -- partiyaviyligi (yes/no)
    position                varchar(255), -- lavozimi
    position_count          integer, -- shu paytgacha ishlagan lavozimlari soni
    registration_date       varchar(255), -- ro'yxatga olingan sanasi
    specialization          varchar(255), -- mutaxassisligi
    stir                    varchar(255), -- STIR(inn) raqami
    work_phone              varchar(255), -- ish telefon raqami
    district_id             bigint -- tuman ID raqami (district jadvalining id ustuni bilan bog'langan)
        constraint fkcfqdvlv14qw2n5ui1q6gqki8j
            references public.district,
    region_id               bigint -- viloyat ID raqami (region jadvalining id ustuni bilan bog'langan)
        constraint fk52wxtckqgut7nx2o839p1swj2
            references public.region,
    education_level         varchar(255), -- ta'lim darajasi
    end_date                date, -- passport muddati tugaydigan sana
    start_date              date, -- passport berilgan sana
    created_at              timestamp(6), -- yaratilgan sanasi
    updated_at              timestamp(6), -- yangilangan sanasi
    military_ticket_number  varchar(255), -- harbiy bilet raqami
    position_id             bigint -- lavozim ID raqami (position jadvalining id ustuni bilan bog'langan)
        constraint dkwin48384n9fju28j
            references public.position(id),
    department_id           bigint -- bo'lim ID raqami (department jadvalining id ustuni bilan bog'langan)
        constraint fk33i80qi0r82hlhoaern2972c8
            references public.department,
    status                  varchar(255) -- ish holati: 'Bo`shatilgan', 'Ish faoliyatida', 'Noma'lum'
);

create table public.department_personal
-- Jadval: bo'limlar va xodimlarni bog'lovchi jadval (many-to-many).
-- Mazmuni: department.id va personal.id juftliklari.
-- Kalit so'zlar: bo'lim xodimlari, xodim bo'limi.
(
    department_id bigint not null -- bo'lim ID raqami (department jadvalining id ustuni bilan bog'langan)
        constraint fk11monipx5pv8dvij2rgsytrme
            references public.department,
    personal_id   bigint not null -- xodim ID raqami (personal.id)
        constraint fk3b09446451yk5drt2bydyi7cu
            references public.personal
);

create table public.document
-- Jadval: xodimlarni ishga olish va ishdan bo'shatish hujjatlari (buyruqlar).
-- Mazmuni: hujjat turi va sub-turi, matni, raqami, sanasi, fayl havolasi, xodim va imzolagan xodim, tizim yaratganligi.
-- Kalit so'zlar: buyruq, ishga olish, ishdan bo'shatish, kadr hujjati, xodim hujjati.
-- Namunaviy savollar: Bu oyda nechta xodim ishga olingan?
(
    id                 bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    sub_type           varchar(255), -- hujjat sub-turi
    text               varchar(255), -- hujjat matni
    type               varchar(255), -- hujjat turi
    personal_id        bigint -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkhju30vj93nx3gywhgb74b3ms4
            references public.personal,
    signed_personal_id bigint -- imzolagan hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkp03nxqpif2cvfb06yxasr8i43
            references public.personal,
    created_at         timestamp, -- ma'lumot yaratilgan sana va vaqt
    date               date, -- hujjat sanasi
    updated_at         timestamp, -- ma'lumot yangilangan sana va vaqt
    url                varchar(255), -- hujjatning platformadagi URL yo'li
    doc_number         varchar(255), -- hujjat raqami
    is_generated       boolean -- hujjat tizim tomonidan yaratilganligi (true/false)
);

create table public.income_outcome
-- Jadval: xodimlarning turniket orqali kirish va chiqishi (davomat).
-- Mazmuni: xodim, harakat sanasi va vaqti, turi (kirish yoki chiqish), turniket nomi.
-- Kalit so'zlar: davomat, kirish, chiqish, turniket, ishga kelish, ishdan ketish, kechikish.
-- Namunaviy savollar: Bugun ishga nechta xodim kelgan?; Xodim soat nechada ishga kelgan?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    date             date, -- harakat sanasi
    timestamp        timestamp(6), -- harakat sanasi va vaqti
    type             varchar(255) -- harakat turi: 'IN' — kirish, 'OUT' — chiqish
        constraint income_outcome_type_check
            check ((type)::text = ANY (ARRAY [('IN'::character varying)::text, ('OUT'::character varying)::text])),
    personal_id      bigint -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkuni4n48g4i3rgse2eqhlepy3
            references public.personal,
    turniket_name    varchar(255) -- turniket nomi
);

create table public.personal_awards
-- Jadval: xodimlarning mukofotlari.
-- Mazmuni: xodim va mukofot haqida ma'lumot.
-- Kalit so'zlar: mukofot, orden, medal, taqdirlash.
(
    personal_id bigint not null -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkicyssppgjmvqdu92m7g03a115
            references public.personal,
    awards      varchar(255) -- mukofot haqida ma'lumot
);

create table public.personal_document
-- Jadval: xodimlarning hujjatlari (fayllar).
-- Mazmuni: hujjat nomi, fayl havolasi va xodim.
-- Kalit so'zlar: xodim hujjati, fayl, hujjat.
(
    id          bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    file_url    varchar(255), -- hujjatning platformadagi URL yo'li
    name        varchar(255), -- hujjat nomi
    personal_id bigint -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkgsepyitkskvlxp4vfxi1jav0b
            references public.personal
);

create table public.personal_foreign_languages
-- Jadval: xodimlar biladigan chet tillari.
-- Mazmuni: xodim va chet tili nomi.
-- Kalit so'zlar: chet tili, til bilishi, ingliz tili, rus tili.
-- Namunaviy savollar: Nechta xodim ingliz tilini biladi?
(
    personal_id       bigint not null -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkspnue0kva8uusqrb1tltqmg9b
            references public.personal,
    foreign_languages varchar(255) -- chet tili nomi
);

create table personal_relative_releation
-- Jadval: xodimlar va ularning qarindoshlarini bog'lovchi jadval (many-to-many).
-- Mazmuni: xodim ID va PINFL raqami, qarindosh ID va PINFL raqami.
-- Qoidalar: qarindoshlar ma'lumoti uchun relatives jadvaliga relatives.jshshir = relative_pinfl orqali JOIN qilinadi va relatives.is_deleted = false olinadi.
-- Kalit so'zlar: qarindosh, qarindoshlar, oila a'zolari, xodim qarindoshi.
(
    id             bigserial -- id raqam
        primary key,
    relative_id    bigint, -- qarindosh ID raqami (relatives jadvalining id ustuni bilan bog'langan)
    relative_pinfl varchar(32), -- qarindoshning PINFL raqami
    personal_pinfl varchar(32) not null, -- hodimning PINFL raqami
    personal_id    varchar(64), -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
    created_at     timestamp(6) default now(), -- ma'lumot yaratilgan sana
    updated_at     timestamp(6) default now() -- ma'lumot yangilangan sana
);

create table public.personal_salary
-- Jadval: xodimlarning oylik ish haqi yozuvlari.
-- Mazmuni: xodim, PINFL, telefon, ish haqi oyi va yili, berilgan sana, izoh.
-- Kalit so'zlar: oylik, ish haqi, maosh, zarplata, ish haqi berilgan sana.
-- Namunaviy savollar: Xodimga oxirgi marta qachon oylik berilgan?
(
    id                bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    month_of_salary   integer, -- oylik ish haqi
    phone_number      varchar(255), -- hodimning telefon raqami
    pinfl             varchar(255) not null, -- hodimning PINFL raqami
    salary_given_date date, -- oylik ish haqi berilgan sana
    text              text, -- oylik ish haqi haqida izoh
    year_of_salary    integer, -- oylik ish haqi yili
    personal_id       bigint -- hodim ID raqami (personal jadvalining id ustuni bilan bog'langan)
        constraint fkltvwggr3g72pb7ea04m7gpkd8
            references public.personal
);

create table public.personal_check
-- Jadval: tashkilotlardagi xodimlar (hodimlar) asosiy ro'yxati — xodimlar soni, shtatlar soni va bo'limlar soni shu jadvaldan olinadi.
-- Mazmuni: xodimning F.I.Sh., tug'ilgan sanasi va joyi, jinsi, millati, pasport va PINFL, tashkiloti, bo'limi va yuqori bo'limi, lavozimi, ish holati, ilmiy darajasi, mukofotlari, chet tillari, harbiy xizmati, telefonlari, yashash viloyati va tumani. Ishdan bo'shatilgan xodimlar ham saqlanadi.
-- Qoidalar: faol xodimlar — status = 'WORKING'. Shtatlar soni — status <> 'FIRED' va lavozim bo'sh emas (position IS NOT NULL AND btrim(position) <> ''); shtatlar va xodimlar uchun alohida so'rov tuziladi. Bo'limlar soni — har bir tashkilot bo'yicha department_id ning takrorlanmagan, NULL va bo'sh bo'lmagan qiymatlari. Tashkilot organization_id = organization.id orqali.
-- Kalit so'zlar: xodim, xodimlar, hodim, hodimlar, ishchi, ishlovchilar, xodimlar soni, kadrlar, shtat, shtatlar soni, bo'lim, bo'limlar soni, lavozim, ishdan bo'shatilgan, dekret, ish holati.
-- Namunaviy savollar: Navoiyazotda nechta xodim ishlaydi?; Maxam-Chirchiqda nechta shtat bor?; Ammofos-Maxamda nechta bo'lim bor?; Dekretdagi xodimlar soni qancha?
(
    id                      bigint generated by default as identity -- xodim ID raqami (primary key)
        primary key,
    birth_date              varchar(255), -- hodimning tug'ilgan sanasi
    department_id           varchar(255), -- xodimning bo'limi ID raqami; bo'limlar soni — har bir tashkilot bo'yicha shu ustunning takrorlanmagan, NULL va bo'sh bo'lmagan qiymatlari soni
    department_name         varchar(255), -- hodimning bo'limi nomi
    end_date                date, -- hodimning passport muddati tugaydigan sana
    first_name              varchar(255), -- hodimning ismi
    gender                  varchar(255), -- hodimning jinsi
    last_name               varchar(255), -- hodimning familiyasi
    middle_name             varchar(255), -- hodimning otasining ismi
    nationality             varchar(255), -- hodimning millati
    one_cid                 varchar(255), -- hodimning 1C dasturidagi ID raqami
    organization_id         bigint, -- xodimning tashkiloti ID raqami (organization.id) — tashkilotlar bo'yicha barcha xodim ma'lumotlari shu ustun orqali: 1 — Navoiyazot, 2 — Maxam-Chirchiq, 3 — Ammofos-Maxam, 4 — Dehqonobod kaliy zavodi, 5 — Qizilqum fosforit kompleksi
    parent_department_id    varchar(255), -- hodimning yuqori bo'lim ID raqami
    parent_department_name  varchar(255), -- hodimning yuqori bo'lim nomi
    passport_series_number  varchar(255), -- hodimning passport seriya raqami
    pinfl                   varchar(255) -- xodimning PINFL raqami
        constraint ukgryk70kb92nfw0r8g3mgtbg4q
            unique,
    start_date              date, -- hodimga passport berilgan sana
    academic_degree         varchar(255), -- hodimning ilmiy darajasi
    awards                  varchar(255), -- hodimning mukofotlari
    country                 varchar(255), -- hodimning mamlakati
    datetime_created        timestamp(6), -- hodim ma'lumotlari yaratilgan sana
    datetime_updated        timestamp(6), -- hodim ma'lumotlari yangilangan sana
    deputy_status           varchar(255), -- hodimning deputatlik holati
    district                varchar(255), -- hodim yashaydigan tuman
    employee_number         varchar(255), -- hodimning ishchi raqami
    foreign_languages       varchar(255), -- hodimning biladigan chet tillari
    home_phone              varchar(255), -- hodimning uy telefoni
    military_service_status varchar(255), -- hodimning harbiy xizmat holati
    military_ticket_number  varchar(255), -- hodimning harbiy biljet raqami
    phone_number            varchar(255), -- hodimning telefon raqami
    place_of_birth          varchar(255), -- hodimning tug'ilgan joyi
    position                varchar(255), -- xodimning lavozimi; shtatlar soni uchun bo'sh bo'lmagan lavozimlar olinadi — position IS NOT NULL AND btrim(position) <> '' (bo'sh satrlar ham bor)
    region                  varchar(255), -- hodim yashaydigan viloyat
    status                  varchar(255) -- xodimning ish holati: 'WORKING' — ishlayapti (faol xodimlar), 'FIRED' — ishdan bo'shatilgan, 'DEKRET' — dekretda. Shtatlar soni uchun status <> 'FIRED'
);

create table public.relatives
-- Jadval: xodimlar qarindoshlarining shaxsiy ma'lumotlari.
-- Mazmuni: F.I.Sh., tug'ilgan sana, jinsi, qarindoshlik darajasi, hujjati va JSHSHIR raqami, pasport, yashash viloyati va tumani, xodim.
-- Qoidalar: personal_relative_releation jadvaliga jshshir = relative_pinfl orqali bog'lanadi; faqat is_deleted = false. Qarindoshlar soni DISTINCT siz hisoblanadi (takrorlanganlar ham sanaladi).
-- Kalit so'zlar: qarindosh, qarindoshlar, oila a'zolari, ota, ona, farzand, er, xotin, aka-uka, opa-singil, qaynota, qaynona.
-- Namunaviy savollar: Xodimning nechta qarindoshi bor?; Qarindoshi shu tashkilotda ishlaydigan xodimlar bormi?
(
    id              bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    birth_date      date, -- tug'ilgan sana
    document        varchar(255), -- hujjat turi
    expiration_date date, -- hujjat amal qilish muddati
    first_name      varchar(255), -- ism
    gender          varchar(255), -- jins
    issue_date      date, -- hujjat berilgan sana
    issued_by       varchar(255), -- hujjat kim tomonidan berilganligi
    jshshir         varchar(255), -- qarindoshning JSHSHIR (PINFL) raqami; personal_relative_releation.relative_pinfl bilan bog'lanadi
    kinship         varchar(255) -- qarindoshlik darajasi: 'OTA' — otasi, 'ONA' — onasi, 'OZI' — xodimning o'zi, 'ER' — eri, 'XOTIN' — xotini, 'FARZAND' — farzandi, 'AYOL' — ayoli, 'QAYNOTA' — qaynotasi, 'QAYNONA' — qaynonasi, 'QAYN_AKA_UKA' — qaynakasi yoki qaynukasi, 'AKA_UKA' — akasi yoki ukasi, 'QAYN_OPA_SINGIL' — qaynopasi yoki qaynsinglisi, 'OPA_SINGIL' — opasi yoki singlisi
        constraint relatives_kinship_check
            check ((kinship)::text = ANY
                   (ARRAY [('OTA'::character varying)::text, ('ONA'::character varying)::text, ('OZI'::character varying)::text, ('ER'::character varying)::text, ('XOTIN'::character varying)::text, ('FARZAND'::character varying)::text, ('AYOL'::character varying)::text, ('QAYNOTA'::character varying)::text, ('QAYNONA'::character varying)::text, ('QAYN_AKA_UKA'::character varying)::text, ('AKA_UKA'::character varying)::text, ('QAYN_OPA_SINGIL'::character varying)::text, ('OPA_SINGIL'::character varying)::text])),
    last_name       varchar(255), -- familiyasi
    middle_name     varchar(255), -- otasining ismi
    passport_number varchar(255), -- pasport raqami
    district_id     bigint -- yashash tumani (district jadvalining id ustuni bilan bog'langan)
        constraint fkq77vecmdvt9m03653hvyhqhl0
            references public.district,
    personal_id     bigint -- qarindoshi bo'lgan xodim ID raqami (personal.id)
        constraint fkoal3mub1hr66orx8bc1hv6q3l
            references public.personal,
    region_id       bigint -- yashash viloyati (region jadvalining id ustuni bilan bog'langan)
        constraint fk4h0dy43xby5d26kswm5po78dq
            references public.region,
    is_deleted      boolean default false -- yozuv o'chirilganmi (true/false); faqat is_deleted = false olinadi
);

create table risks_active_lists
-- Jadval: risklar reestri — barcha faol risklar ro'yxati.
-- Mazmuni: risk raqami va nomi, egasi (tashkilot, boshqarma, xizmat, departament yoki bo'lim), turi, ehtimoli, oqibati, darajasi va toifasi, boshqarish usuli, mas'ul shaxslar, oldini olish choralari va bajarilgan ishlar, bajarilish holati, hujjat holati.
-- Qoidalar: risklarga oid har qanday savolga shu jadvaldan javob beriladi; har doim is_deleted = false.
-- Kalit so'zlar: risk, risklar, xavf, risk darajasi, risk toifasi, moliyaviy risk, strategik risk, operatsion risk, ekologik risk, yuridik risk, risk egasi, choralar.
-- Namunaviy savollar: Nechta juda baland darajadagi risk bor?; Moliyaviy risklar qaysilar?; Qaysi risklar hali ochiq?
(
    risk_number         integer, -- risk raqami
    risk_name           text, -- risk nomi
    risk_owner          varchar(255), -- risk egasi — odatda tashkilot, boshqarma, xizmat, departament yoki bo'lim
    risk_type           varchar(255) -- risk turi: 'MOLIYAVIY', 'STRATEGIK', 'OPERATSION', 'TEXNOLOGIK', 'REPUTATSION', 'YURIDIK', 'EKOLOGIK'
        constraint risks_active_lists_risk_type_check
            check ((risk_type)::text = ANY
                   ((ARRAY ['MOLIYAVIY'::character varying, 'STRATEGIK'::character varying, 'OPERATSION'::character varying, 'TEXNOLOGIK'::character varying, 'REPUTATSION'::character varying, 'YURIDIK'::character varying, 'EKOLOGIK'::character varying])::text[])),
    probability         integer, -- risk ehtimoli
    consequence         integer, -- risk oqibati
    risk_level          integer, -- risk darajasi
    risk_category       varchar(255) -- risk toifasi: 'JUDA_BALAND' — juda baland, 'YUQORI' — yuqori, 'ORTA' — o'rta, 'PAST' — past
        constraint chk_risk_category
            check ((risk_category)::text = ANY
                   ((ARRAY ['JUDA_BALAND'::character varying, 'YUQORI'::character varying, 'ORTA'::character varying, 'PAST'::character varying])::text[])),
    risk_control        varchar(255) -- riskni boshqarish usuli: 'QABUL_QILISH' — qabul qilish, 'BARTARAF_ETISH' — bartaraf etish, 'TAQSIMLASH' — taqsimlash, 'KAMAYTIRISH' — kamaytirish
        constraint chk_risk_control
            check ((risk_control)::text = ANY
                   ((ARRAY ['QABUL_QILISH'::character varying, 'BARTARAF_ETISH'::character varying, 'TAQSIMLASH'::character varying, 'KAMAYTIRISH'::character varying])::text[])),
    responsible_persons varchar(255), -- mas'ul shaxslar
    prevention_measures text, -- riskni oldini olish bo'yicha ko'rilayotgan choralar
    implemented_actions text, -- riskni oldini olish bo'yicha amalga oshirilgan ishlar
    execution_status    varchar(255) -- bajarilish holati: 'JARAYONDA' — jarayonda, 'OCHIQ' — ochiq, 'YOPIQ' — yopiq
        constraint chk_execution_status
            check ((execution_status)::text = ANY
                   ((ARRAY ['JARAYONDA'::character varying, 'OCHIQ'::character varying, 'YOPIQ'::character varying])::text[])),
    document_status     varchar(255) -- hujjat holati: 'NEW' — yangi, 'APPROVED' — tasdiqlangan
        constraint risks_active_lists_document_status_check
            check ((document_status)::text = ANY
                   ((ARRAY ['NEW'::character varying, 'APPROVED'::character varying])::text[])),
    is_deleted          boolean, -- yozuv o'chirilganmi (true/false); har doim is_deleted = false
    department_id       bigint, -- bo'lim id raqami
    delete_reason       varchar(255) -- yozuv o'chirilgan sabab
);

create table public.roles
-- Jadval: foydalanuvchi rollari ma'lumotnomasi.
-- Mazmuni: rol ID raqami va nomi.
-- Kalit so'zlar: rol, huquq, foydalanuvchi roli.
(
    id   integer not null -- ID raqam (primary key)
        primary key,
    name varchar(50) -- rol nomi
);

create table public.shtat
-- Jadval: tashkilotlarning shtat jadvali — bo'lim va lavozimlar bo'yicha shtat birliklari.
-- Mazmuni: bo'lim va yuqori bo'lim, lavozim, shtat birliklari soni, tashkilot.
-- Qoidalar: tashkilotlardagi shtatlar soni personal_check jadvalidan status <> 'FIRED' bilan hisoblanadi. Asosiy sana — datetime_created.
-- Kalit so'zlar: shtat, shtat jadvali, shtat birligi, lavozim, bo'lim.
-- Namunaviy savollar: Bo'lim bo'yicha nechta shtat birligi bor?
(
    id                     bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    datetime_created       timestamp(6), -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated       timestamp(6), -- ma'lumot yangilangan sana va vaqt
    department_id          varchar(255), -- bo'lim ID raqami
    department_name        varchar(255), -- bo'lim nomi
    parent_department_id   varchar(255), -- yuqori bo'lim ID raqami
    parent_department_name varchar(255), -- yuqori bo'lim nomi
    position_id            varchar(255) -- lavozim ID raqami (position jadvalining id ustuni bilan bog'langan)
        constraint kwicm289fh294n290faa
            references public.position(id),
    position_name          varchar(255), -- lavozim nomi
    shtat_count            integer, -- shtat birliklari soni
    organization_id        bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
);

create table public.sold_lot
-- Jadval: birjada sotilgan lotlar — birja savdosi bitimlari.
-- Mazmuni: bitim sanasi, mahsulot va MXIK kodi, hajm, narx va umumiy summa, xaridor, sotuvchi zavod, savdo holati (sotilgan, to'langan, yetkazilgan, to'lovi kechiktirilgan), to'lov va yetkazib berish muddatlari.
-- Qoidalar: sana uchun transaction_date yoki transaction_date_as_date (datetime_created, datetime_updated, pay_date, delivery_date ishlatilmaydi). Holat bargain_status: sotilgan — 'Разблокирован', 'Оплата', 'Исполнено'; to'langan — 'Оплата'; yetkazilgan — 'Исполнено'; to'lovi kechiktirilgan — 'Просрочен(Опл)'. Summa — transaction_sum, hajm (tonna) — real_quantity_for_amount. Umumiy sotilgan, to'langan yoki yetkazilgan lotlar faqat asosiy zavodlar seller_inn bo'yicha olinadi; o'g'itlar so'ralganda barcha yozuvlar olinadi. O'g'itlar mxik_code bo'yicha (azotli '03102%', fosforli '03103%', kaliyli '03104%'), boshqa mahsulotlar product_name bo'yicha. Davr bo'yicha o'g'itlar hajmi yoki narxi tashkilotlar kesimida beriladi. Yillar yoki oylar farqi so'ralsa, har davr summasi va hajmi hisoblanib, farq summa, hajm va foizda beriladi.
-- Kalit so'zlar: birja savdosi, sotilgan lotlar, bitim, tranzaksiya, savdo summasi, xaridor, sotuvchi zavod, to'langan lotlar, yetkazilgan lotlar, kechiktirilgan to'lov, o'g'it, azotli o'g'it, fosforli o'g'it, kaliyli o'g'it, ammiakli selitra, karbamid, ammofos, tonna.
-- Namunaviy savollar: 2025 yilda birjada qancha karbamid sotilgan?; 2024 va 2025 yillar birja savdosi farqi qancha?; To'lovi kechiktirilgan lotlar qaysilar?; Bu oyda qancha azotli o'g'it yetkazilgan?
(
    id                         bigint       not null -- id raqami
        primary key,
    datetime_created           timestamp(6) not null, -- yozuv yaratilgan vaqt (texnik ustun; bitim sanasi uchun transaction_date yoki transaction_date_as_date ishlatiladi)
    datetime_updated           timestamp(6) not null, -- yozuv yangilangan vaqt (texnik ustun; bitim sanasi uchun transaction_date yoki transaction_date_as_date ishlatiladi)
    account                    varchar(255), -- hisob raqami
    bank_name                  varchar(255), -- bank nomi
    bargain_status             varchar(255), -- savdo holati: sotilgan lotlar — 'Разблокирован', 'Оплата', 'Исполнено'; to'langan — 'Оплата'; yetkazib berilgan — 'Исполнено'; to'lovi kechiktirilgan (kechikib to'langan) — 'Просрочен(Опл)'
    buyer_address              varchar(255), -- xaridor manzili
    buyer_inn                  varchar(255), -- xaridor INN raqami
    buyer_name                 varchar(255), -- xaridor nomi
    contract_name              varchar(255), -- shartnoma nomi
    contract_number            varchar(255), -- shartnoma raqami
    contract_type              integer, -- shartnoma turi
    currency                   varchar(255), -- valyuta
    delivery_date              date, -- yetkazib berish sanasi (to'langan yoki yetkazilgan lotlar sanasi uchun transaction_date ishlatiladi, bu ustun emas)
    delivery_date_deadline     integer, -- yetkazib berish muddati
    lot_id                     bigint -- lot id raqami
        constraint vndiwkzxuidnwj2vi48j
            references public.lot(id),
    measure_unit               varchar(255), -- o'lchov birligi: 'тонна' — tonna, 'килограмм' — kilogramm
    mfo                        varchar(255), -- bank mfo kodi
    pay_date                   date, -- to'lov sanasi (ishlatilmaydi; sana uchun transaction_date va transaction_date_as_date)
    payment_date_deadline      integer, -- to'lov muddati (kunlarda)
    price_per_contract         double precision, -- bitta shartnoma bo'yicha narx (umumiy summa emas; umumiy summa transaction_sum ustunida)
    product_group              varchar(255), -- mahsulot guruhi
    product_name               varchar(255), -- mahsulot nomi (rus tilida): ammiakli selitra — ILIKE '%Аммиачная селитра%', karbamid — ILIKE '%Карбамид%', ammofos — ILIKE '%Аммофос%'; qolgan mahsulotlar 'boshqalar' toifasiga kiradi
    quantity                   integer, -- sotib olingan lot hajmi (o'lchov birligi measure_unit ustunida)
    quantity_in_lot            integer, -- umumiy lot hajmi
    seller_address             varchar(255), -- sotuvchi zavod manzili
    seller_inn                 varchar(255), -- sotuvchi zavod INN raqami (organization.inn). Umumiy sotilgan, to'langan yoki yetkazilgan lotlar soni yoki narxi uchun albatta shu INN lar tanlanadi: 309341717, 200941518, 200599579, 200002933, 200949269, 206887857, 200202240, 204651678; o'g'itlar so'ralganda barcha yozuvlar olinadi
    seller_name                varchar(255), -- sotuvchi zavod nomi
    session                    integer, -- savdo sessiyasi: 0 — aniqlanmagan, 1 — soat 13:00 gacha, 2 — soat 13:00 dan keyin
    start_price                double precision, -- boshlang'ich narx
    transaction_date           timestamp(6), -- bitim (tranzaksiya) sanasi va vaqti — sotilgan, to'langan va yetkazilgan lotlar uchun asosiy sana
    transaction_number         varchar(255), -- tranzaksiya raqami
    transaction_sum            double precision, -- bitimning umumiy summasi — sotilgan lotlar narxi shu ustundan olinadi
    warehouse                  varchar(255), -- ombor
    product_group_name         varchar(255), -- mahsulot guruhi nomi
    transaction_date_as_date   date, -- bitim sanasi (date turida; asosiy sana ustuni)
    real_quantity              double precision, -- summa hisoblashda ishlatiladigan miqdor (quantity_in_lot / quantity)
    mxik_code                  varchar(255) -- mahsulot MXIK kodi (product.mxik_code). O'g'itlar shu ustun bo'yicha tanlanadi: azotli o'g'itlar — mxik_code ILIKE '03102%', fosforli — ILIKE '03103%', kaliyli — ILIKE '03104%'; boshqa mahsulotlar product_name bo'yicha
        constraint ckw8n48vcn238hjbui2hj8j
            references public.product(mxik_code),
    real_quantity_for_amount   double precision, -- lot hajmi tonnada — savdoga chiqarilgan, sotilgan, to'langan yoki yetkazilgan lotlar necha tonnaligi shu ustundan olinadi: measure_unit = 'тонна' bo'lsa quantity_in_lot, 'килограмм' bo'lsa quantity_in_lot / 1000
    converted_measure_unit     varchar(255), -- konvertatsiya qilingan o'lchov birligi (misol uchun kilogramm tonnaga konvertatsiya qilinadi)
    product_main_category      varchar(255), -- mahsulotning asosiy kategoriyasi
    create_by                  bigint, -- ma'lumotni yaratgan foydalanuvchi identifikatori
    mxik_name                  varchar(255), -- mahsulot MXIK nomi
    buyer_phone                varchar(255), -- xaridor telefon raqami
    seller_phone               varchar(255) -- sotuvchi telefon raqami
);

create table public.staff_and_technics
-- Jadval: investitsiya loyihalaridagi ishchilar va texnikalar hisobi (sana bo'yicha).
-- Mazmuni: loyiha va sana; shu yozuvga employee (ishchilar soni) va technic (texnika soni) jadvallari staff_technic_id orqali bog'lanadi.
-- Kalit so'zlar: loyihadagi ishchilar, loyihadagi texnika, ishchi kuchi, texnika soni.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    project_id       bigint -- investitsiya loyihasi ID raqami (investment_project.id)
        constraint fkdidyyy3sc2had2v350kw375gx
            references public.investment_project,
    date             date -- hisob sanasi
);

create table public.employee
-- Jadval: investitsiya loyihalaridagi ishchilar soni (ishchi turlari bo'yicha).
-- Mazmuni: ishchi turi va soni; staff_and_technics orqali investitsiya loyihasiga bog'lanadi.
-- Qoidalar: date ustuni bo'sh, sana uchun datetime_created ishlatiladi. Tashkilotlardagi xodimlar soni bu jadvaldan emas, personal_check jadvalidan olinadi.
-- Kalit so'zlar: loyihadagi ishchilar soni, ishchi turi, ishchi kuchi.
-- Namunaviy savollar: Investitsiya loyihasida nechta ishchi band?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    count            integer, -- ishchilar soni
    date             date, -- sana (bo'sh; sana uchun datetime_created ishlatiladi)
    type             varchar(255), -- ishchi turi
    staff_technic_id bigint -- staff_and_technics jadvalidagi yozuv ID raqami
        constraint fkj5th7wl8uux7i1fj667ch46u
            references public.staff_and_technics,
    type_id          bigint -- ishchi turi identifikatori (employee_type jadvalidagi id ustuni bilan bog'langan)
        constraint fkk3i11yuktiern5hr2lc2ssedq
            references public.employee_type
);

create table public.staff_position
-- Jadval: lavozimlar bo'yicha shtat limiti va xodimlar soni.
-- Mazmuni: tashkilot STIR raqami, bo'lim, lavozim nomi, shtat limiti, xodimlar soni.
-- Qoidalar: xodimlar haqidagi ma'lumotlar personal_check jadvalidan olinadi.
-- Kalit so'zlar: lavozim, shtat limiti, xodimlar soni, bo'sh o'rinlar.
(
    id                bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    organization_stir varchar(255), -- tashkilot STIR (INN) raqami (200599579, 206887857, 200941518, 200002933, 203621367, 309341717)
    personal_count    integer, -- lavozimdagi xodimlar soni
    position_name     varchar(255), -- lavozim nomi
    department_id     bigint -- bo'lim ID raqami
        constraint fk2rccfqg11kksq37ku44aforg5
            references public.department,
    personal_limit    integer, -- shtat bo'yicha limit
    position_id       bigint -- lavozim ID raqami
);

create table public.staff_position_personal
-- Jadval: lavozimlar va xodimlarni bog'lovchi jadval.
-- Mazmuni: staff_position.id va personal.id juftliklari.
-- Kalit so'zlar: xodim lavozimi, lavozimdagi xodimlar.
(
    staff_position_id bigint not null -- lavozim yozuvi ID raqami (staff_position.id)
        constraint fkenwbelkxri3j1jo9cxwwhr4ex
            references public.staff_position,
    personal_id       bigint not null -- xodim ID raqami (personal.id)
        constraint fk4g6cca23bg6rac107ys84xohl
            references public.personal,
    primary key (staff_position_id, personal_id)
);

create table public.technic_type
-- Jadval: texnika turlari ma'lumotnomasi.
-- Mazmuni: texnika turi nomi; technic jadvali type_id orqali bog'lanadi.
-- Kalit so'zlar: texnika turi, mashina turi, uskuna turi.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name             varchar(255) -- texnika nomi
);

create table public.technic
-- Jadval: investitsiya loyihalaridagi texnikalar soni (turlari bo'yicha).
-- Mazmuni: texnika turi va soni; staff_and_technics orqali investitsiya loyihasiga bog'lanadi.
-- Qoidalar: date ustuni bo'sh, sana uchun datetime_created ishlatiladi.
-- Kalit so'zlar: texnika, texnika soni, mashinalar, uskunalar, loyihadagi texnika.
-- Namunaviy savollar: Loyihada nechta texnika ishlayapti?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    count            integer, -- texnika soni
    date             date, -- sana (bo'sh; sana uchun datetime_created ishlatiladi)
    type             varchar(255), -- texnika turi
    staff_technic_id bigint -- staff_and_technics jadvalidagi yozuv ID raqami
        constraint fk533a8656ys7vo6ae0nyhm1hdc
            references public.staff_and_technics,
    type_id          bigint -- texnika turi identifikatori (technic_type jadvalidagi id ustuni bilan bog'langan)
        constraint fk1p17alcuk8x54t91yoap9ca3f
            references public.technic_type
);

create table public.technical_tasks
-- Jadval: ariza hujjatlariga biriktirilgan texnik topshiriqlar.
-- Mazmuni: texnik topshiriq nomi, fayli, imzosi va holati (tasdiqlangan yoki rad etilgan); application_documents ga bog'lanadi.
-- Kalit so'zlar: texnik topshiriq, texnik vazifa, TZ, texnik shartlar.
(
    id                      bigint       not null -- ID raqam (primary key)
        primary key,
    create_by               bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created        timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated        timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    document_sign           text, -- hujjat imzosi
    file_url                varchar(255), -- hujjatning platformadagi URL yo'li
    name                    varchar(255), -- texnik topshiriq nomi
    status                  varchar(255) -- texnik topshiriq holati: 'APPROVED' — tasdiqlangan, 'REJECTED' — rad etilgan
        constraint technical_tasks_status_check
            check ((status)::text = ANY
                   (ARRAY [('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])),
    application_document_id bigint       not null -- ariza hujjati ID raqami (application_documents.id)
        constraint fkr2ih7gt2tb4we25nk55hn50gr
            references public.application_documents
);

create table public.trade_offers
-- Jadval: birjadagi savdo takliflari (sotish va sotib olish).
-- Mazmuni: taklif yo'nalishi, narxi, lotlar soni, holati, valyuta va kursi, savdo sanasi va sessiyasi, sotuvchi STIR raqami, viloyat, bitim raqami.
-- Qoidalar: sotuvchi tashkilotga seller_tin = organization.inn orqali bog'lanadi.
-- Kalit so'zlar: savdo taklifi, birja taklifi, sotish, sotib olish, taklif narxi, bitim, lot soni.
-- Namunaviy savollar: Bugun birjada qancha sotish taklifi bor?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    contract_id      varchar(255), -- shartnoma identifikatori
    contract_lot     bigint, -- shartnoma loti
    currency         varchar(255), -- valyuta
    deal_lot_count   integer, -- bitim loti soni
    exchange_rate    double precision, -- valyuta kursi
    offer_direction  varchar(255), -- taklif yo'nalishi (Продажа: sotish, Покупка: sotib olish)
    offer_lot_count  integer, -- taklif loti soni
    offer_price      double precision, -- taklif narxi
    offer_status     varchar(255), -- taklif holati
    product_unit     varchar(255), -- mahsulot birligi
    region_code      varchar(255) -- viloyat kodi (region jadvalidagi faktura_region_code ustuni bilan bog'langan)
        constraint dkwickj3bn6jd4kjdkj
            references public.region(faktura_region_code),
    rn               bigint, -- tartib raqami (rn)
    seller_tin       varchar(255) -- sotuvchi STIR(inn) raqami (organization jadvalidagi inn ustuni bilan bog'langan)
        constraint mxikweunu4n39nd73nnss
            references public.organization(inn),
    session          varchar(255), -- sessiya
    short_name       varchar(255), -- qisqa nomi
    total_count      bigint, -- jami soni
    trade_date       date, -- savdo sanasi
    deal_number      varchar(255) -- bitim raqami
);

create table public.transgaz_organization
-- Jadval: Transgaz bilan gaz oldi-sotdisini qiladigan tashkilotlar.
-- Mazmuni: tashkilot nomi va uning hisoblagich (o'lchash nuqtasi) kodi; transgaz_point ga point_code orqali bog'lanadi.
-- Kalit so'zlar: Transgaz, gaz, gaz yetkazib berish, gaz oldi-sotdisi, tashkilot.
(
    id                bigint       not null -- ID raqam (primary key)
        primary key,
    create_by         bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created  timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated  timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    organization_name varchar(255), -- tashkilot nomi
    point_code        varchar(255) -- tashkilot hisoblagichi (o'lchash nuqtasi) kodi
        constraint dkwickj3kjd4kjdkj
            references public.transgaz_point(point_code)
);

create table public.transgaz_point
-- Jadval: Transgaz gaz o'lchash nuqtalari (hisoblagichlar).
-- Mazmuni: hisoblagich kodi va ID raqami, turi, qurilma modeli va seriya raqami, GRS (gaz taqsimlash stansiyasi) nomi, modem, tashkilot turi, maqsad. Ko'rsatkichlari transgaz_point_readings jadvalida.
-- Kalit so'zlar: Transgaz, gaz hisoblagich, o'lchash nuqtasi, GRS, gaz taqsimlash stansiyasi.
(
    id                   bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created     timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated     timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    device_model         varchar(255), -- qurilma modeli
    device_serial_number varchar(255), -- qurilma seriya raqami
    grs_name             varchar(255), -- GRS (gaz taqsimlash stansiyasi) nomi
    modem                varchar(255), -- modem
    org_type             varchar(255), -- tashkilot turi
    point_code           varchar(255) -- hisoblagich kodi
        constraint dkwickj3kjd4kjde3dd
            references public.transgaz_organization(point_code),
    point_id             varchar(255) -- hisoblagich ID raqami (transgaz_point_readings jadvalidagi point_id ustuni bilan bog'langan)
        constraint dkwickj3kjdbmriik23kjd
            references public.transgaz_point_readings(point_id),
    point_type           varchar(255), -- hisoblagich turi
    purpose              varchar, -- maqsad
    create_by            bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.transgaz_point_readings
-- Jadval: Transgaz hisoblagichlari ko'rsatkichlari (gaz hajmi va parametrlari).
-- Mazmuni: o'lchov vaqti, gaz hajmi, bosim, farq bosimi, harorat, zichlik, CO2 va N2 ko'rsatkichlari, hisoblash vaqti. transgaz_point ga point_id orqali bog'lanadi.
-- Kalit so'zlar: Transgaz, gaz hajmi, gaz sarfi, gaz yetkazib berish, bosim, harorat, zichlik.
-- Namunaviy savollar: Bu oyda Transgaz hisoblagichi bo'yicha qancha gaz o'tgan?
(
    id                    bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created      timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated      timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    co2                   double precision, -- CO2 ko'rsatkichi
    n2                    double precision, -- N2 ko'rsatkichi
    accounting_time       integer, -- hisoblash vaqti
    density               double precision, -- zichlik
    differential_pressure double precision, -- farq bosimi
    point_id              varchar(255) -- hisoblagich ID raqami (transgaz_point jadvalidagi point_id ustuni bilan bog'langan)
        constraint qkwickj3kjdbmriik23kjd
            references public.transgaz_point(point_id),
    pressure              double precision, -- bosim
    temperature           double precision, -- harorat
    timestamp             timestamp(6), -- ko'rsatkichlar sanasi va vaqti
    volume                double precision, -- gaz hajmi
    create_by             bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.ttn
-- Jadval: TTN — tovar-transport yuk xatlari (jo'natma xatlari).
-- Mazmuni: TTN nomi, holati va izohi, xabar, natija kodi, jo'natilganligi, faktura.uz dagi ID raqami (faktura_uz_document.unique_id), transfer ID raqami.
-- Kalit so'zlar: TTN, yuk xati, jo'natma xati, tovar-transport yuk xati, yetkazib berish hujjati.
-- Namunaviy savollar: Bu oyda nechta TTN jo'natilgan?
(
    id               bigint       not null -- ID raqami (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    message          varchar(255), -- jo'natma xatidagi xabar
    name             varchar(255), -- jo'natma xati(ttn) nomi
    result_code      integer      not null, -- natija kodi
    unique_id        varchar(255), -- fakturauz platformasidagi id raqami (faktura_uz_document jadvalidagi unique_id ustuni bilan bog'liq)
    transfer_id      bigint, -- transfer id raqami
    status           varchar(255), -- jo'natma xati(ttn) holati
    description      text, -- jo'natma xati(ttn) holati haqidagi izoh
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    is_sent          boolean -- TTN jo'natilganmi (true/false)
);

create table public.user_warehouse
-- Jadval: foydalanuvchilar va omborlarni bog'lovchi jadval.
-- Mazmuni: foydalanuvchi nomi va omborning 1C identifikatori.
-- Kalit so'zlar: foydalanuvchi ombori, ombor huquqi.
(
    username      varchar, -- foydalanuvchi nomi (users jadvalidagi username ustuni bilan bog'langan)
    warehouse1cid varchar -- ombor 1C identifikatori
);

create table public.user_warehouse1cid
-- Jadval: foydalanuvchilar va 1C omborlarini bog'lovchi jadval (many-to-many).
-- Mazmuni: foydalanuvchi nomi va 1C ombori identifikatori.
-- Kalit so'zlar: foydalanuvchi ombori, 1C ombori.
(
    id            integer, -- ID raqami (primary key)
    username      text, -- foydalanuvchi nomi (users jadvalidagi username ustuni bilan bog'langan)
    warehouse1cid text -- 1C ombori identifikatori
);

create table public.users
-- Jadval: platforma foydalanuvchilari.
-- Mazmuni: foydalanuvchi nomi (login), to'liq ismi, faolligi, o'chirilganligi, tashkiloti, ombori, pasport va PINFL raqami.
-- Kalit so'zlar: foydalanuvchi, login, akkaunt, platforma foydalanuvchisi.
(
    id               bigint       not null -- foydalanuvchi id raqami
        primary key,
    datetime_created timestamp(6) not null, -- foydalanuvchi yaratilgan vaqt
    datetime_updated timestamp(6) not null, -- foydalanuvchi ma'lumotlari yangilangan vaqt
    deleted          boolean default false, -- foydalanuvchi o'chirilgan yoki yo'qligini bildiradi (true/false)
    full_name        varchar(255), -- foydalanuvchining to'liq ismi
    is_enabled       boolean default true, -- foydalanuvchi faolligini bildiradi (true/false)
    password         varchar(255), -- foydalanuvchining paroli
    picture          varchar(255), -- foydalanuvchining rasmi
    username         varchar(255) not null -- foydalanuvchining foydalanuvchi nomi
        constraint ukr43af9ap4edm43mmtq01oddj6
            unique,
    organization_id  bigint -- foydalanuvchi tashkiloti ID raqami (organization.id)
        constraint fk9q8fdenwsqjwrjfivd5ovv5k3
            references public.organization,
    warehouse_id     bigint, -- foydalanuvchi ombori ID raqami
    passport_number  varchar(255), -- foydalanuvchining pasport raqami
    pinfl            varchar(255), -- foydalanuvchining PINFL raqami
    create_by        bigint -- foydalanuvchini yaratgan foydalanuvchi ID raqami
);

create table public.application_signers
-- Jadval: ariza hujjatlarini imzolovchilar va ularning qarori.
-- Mazmuni: imzolovchi foydalanuvchi, tashkilot, ariza hujjati, imzo kaliti, imzolangan hujjat, holat (tasdiqlangan yoki rad etilgan).
-- Kalit so'zlar: imzolovchi, imzo, ariza imzosi, tasdiqlash, rad etish, elektron imzo.
(
    id                      bigint       not null -- ID raqam (primary key)
        primary key,
    create_by               bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created        timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated        timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    key                     text         not null -- imzo kaliti
    signed_document         text         not null, -- imzolangan hujjat
    application_document_id bigint       not null -- ariza hujjati ID raqami
        constraint fk5moxmnfn65hujd2slliorvcmy
            references public.application_documents,
    organization_id         bigint       not null -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkt38jhph23lqdm955q4vdfrhy1
            references public.organization,
    user_id                 bigint       not null -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fkeipiwetsxhxa7659m6mg5rfgl
            references public.users,
    status                  varchar(255) -- imzolovchi qarori: 'APPROVED' — tasdiqlangan, 'REJECTED' — rad etilgan
        constraint application_signers_status_check
            check ((status)::text = ANY
                   (ARRAY [('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text]))
);

create table public.eimzo
-- Jadval: E-IMZO (elektron raqamli imzo) sertifikatlari va tekshiruv natijalari.
-- Mazmuni: imzo egasi nomi, PINFL va STIR raqami, direktor, yuridik shaxs yoki yakka tartibdagi tadbirkorligi, seriya raqami, muvaffaqiyat va xatolik ma'lumotlari, foydalanuvchi.
-- Kalit so'zlar: E-IMZO, elektron imzo, ERI, imzo sertifikati, PINFL, STIR.
(
    id                         bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created           timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated           timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    data                       varchar(255), -- E-IMZO ma'lumotlari
    director_name              varchar(255), -- direktor ismi
    director_pinfl             varchar(255), -- direktor PINFL raqami
    error_code                 integer, -- xatolik kodi
    error_message              varchar(255), -- xatolik xabari
    is_individual_entrepreneur boolean, -- yakka tartibdagi tadbirkor (true/false)
    is_legal                   boolean, -- yuridik shaxsmi (true/false)
    name                       varchar(255), -- nomi
    pinfl                      varchar(255), -- PINFL
    serial_number              varchar(255), -- seriya raqami
    success                    boolean      not null, -- muvaffaqiyatli yoki yo'qligi (true/false)
    timestamp                  varchar(255), -- vaqt
    tin                        varchar(255), -- TIN raqami
    tin_pinfl                  varchar(255), -- TIN yoki PINFL raqami
    user_id                    bigint -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fk83wkr1kkoxsran7o8jt0gq9m9
            references public.users,
    secret_key                 varchar(255), -- maxfiy kalit
    create_by                  bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.user_1c_organization
-- Jadval: foydalanuvchilar va 1C tashkilotlarini bog'lovchi jadval (many-to-many).
-- Mazmuni: foydalanuvchi va tashkilot juftliklari.
-- Kalit so'zlar: foydalanuvchi tashkiloti, 1C tashkiloti.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    organization_id  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkgwpwqufxef9lh3vqb0irysxec
            references public.organization,
    user_id          bigint -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fklgrfbw5k5jb54j46w2nsl5it9
            references public.users,
    create_by        bigint -- yaratuvchi (foydalanuvchi) ID raqami
);

create table public.user_action_log
-- Jadval: foydalanuvchilar harakatlari jurnali.
-- Mazmuni: harakat tavsifi, so'rov yuborilgan URL, harakat vaqti, foydalanuvchi.
-- Kalit so'zlar: harakatlar jurnali, log, audit, foydalanuvchi faolligi.
(
    id            bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    action_info   varchar(255), -- foydalanuvchi harakati haqida ma'lumot
    requested_url varchar(255), -- so'rov yuborilgan URL manzili
    time          timestamp(6) not null, -- harakat vaqti
    user_id       bigint -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fk4u2mqi2ifkc6i5gdp71q6l4me
            references public.users
);

create table public.user_roles
-- Jadval: foydalanuvchilar va rollarni bog'lovchi jadval (many-to-many).
-- Mazmuni: users.id va roles.id juftliklari.
-- Kalit so'zlar: foydalanuvchi roli, huquqlar.
(
    user_id bigint  not null -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fkhfh9dx7w3ubf1co1vdev94g3f
            references public.users,
    role_id integer not null -- rol ID raqami (roles jadvalining id ustuni bilan bog'langan)
        constraint fkh8ciramu9cc9q3qcqiv4ue8a6
            references public.roles,
    primary key (user_id, role_id) -- ikki ustunli asosiy kalit (primary key)
);

create table public.wagon_numbers
-- Jadval: temir yo'l jo'natmalaridagi vagonlar va yuklar.
-- Mazmuni: vagon raqami, yuk ETSNG va GNG kodi va nomi, sof og'irlik. enaklodnoy_shipment ga shipment_id orqali bog'lanadi.
-- Kalit so'zlar: vagon raqami, vagon, yuk, ETSNG, GNG, sof og'irlik, netto.
-- Namunaviy savollar: Vagonda qanday yuk ketgan?
(
    shipment_id        bigint not null -- jo'natma ID raqami (enaklodnoy_shipment jadvalining id ustuni bilan bog'langan)
        constraint fksxhwos7w9asq9a1gbhk0n587k
            references public.enaklodnoy_shipment,
    wagon_number       varchar(255), -- vagon raqami
    product_etsng_code varchar(255), -- yukning ETSNG kodi
    product_etsng_name varchar(255), -- yukning ETSNG nomi
    product_gng_code   varchar(255), -- yukning GNG kodi
    product_gng_name   varchar(255), -- yukning GNG nomi
    weight_netto       double precision -- sof og'irlik (netto)
    id                 bigint generated by default as identity -- ID raqami
);

create table public.warehouse
-- Jadval: omborlar ro'yxati (ishlab chiqarish, saqlash va mijoz omborlari).
-- Mazmuni: ombor nomi va oldingi nomi, 1C identifikatori, manzili, koordinatalari, tumani, turi, egasi bo'lgan tashkilot va ombor bilan ishlayotgan zavod.
-- Qoidalar: umumiy savollarda (omborlar, ulardagi mahsulot miqdori va turlari) "Chiqim Ombor" va "Qoldiq" nomli omborlar hisobga olinmaydi. Omborlar umumiy soni: working_factory_id IS NOT NULL va is_deleted = false. Asosiy sana — datetime_created.
-- Kalit so'zlar: ombor, omborlar, sklad, vakolatli ombor, ishlab chiqarish ombori, ombor manzili, ombor soni.
-- Namunaviy savollar: Nechta ombor bor?; Navoiyazot bilan qaysi omborlar ishlaydi?; Samarqanddagi omborlar qaysilar?
(
    id                 bigint       not null -- id raqami (primary key)
        primary key,
    datetime_created   timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated   timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    name               varchar(255), -- ombor nomi
    warehouse1cid      varchar(255), -- omborning 1C dasturi identifikatori
    address            varchar(255), -- ombor manzili
    created_by_id      bigint -- ma'lumotni yaratgan foydalanuvchi identifikatori (users jadvalining id ustuni bilan bog'langan)
        constraint fk5afsyijpp50x66p7nkt2wil8h
            references public.users,
    district_id        bigint -- ombor joylashgan tuman identifikatori (district jadvalining id ustuni bilan bog'langan)
        constraint fkn9j18l8syelgwi3ikkrcx5ptx
            references public.district,
    organization_id    bigint -- ombor egasi bo'lgan tashkilot ID raqami (organization.id); vakolatli omborlarda bu korxona yoki zavod emas
        constraint fk363w26pip2e3j8p65pao5xkvc
            references public.organization,
    warehouse_type     varchar(255) -- ombor turi: 'CLIENT' — mijoz ombori, 'STORAGE' — saqlash ombori, 'PRODUCTION' — ishlab chiqarish ombori
        constraint warehouse_warehouse_type_check
            check ((warehouse_type)::text = ANY
                   (ARRAY [('CLIENT'::character varying)::text, ('STORAGE'::character varying)::text, ('PRODUCTION'::character varying)::text])),
    create_by          bigint, -- ma'lumotni yaratgan foydalanuvchi identifikatori
    latitude           double precision, -- omborning kenglik koordinatasi (geografik joylashuv)
    longitude          double precision, -- omborning uzunlik koordinatasi (geografik joylashuv)
    is_deleted         boolean default false, -- ombor o'chirilganmi (true/false); omborlar soni uchun is_deleted = false
    working_factory_id bigint -- ombor bilan ishlayotgan zavod yoki tashkilot ID raqami (organization.id); omborlar soni uchun working_factory_id IS NOT NULL
        constraint fk7ygdx2w2dnku4tr4egrxyah67
            references public.organization,
    previous_name      varchar(255) -- omborning oldingi nomi (agar nomi o'zgargan bo'lsa, bu ustunda saqlanadi)
);

create table public.camera
-- Jadval: omborlar va investitsiya loyihalaridagi videokuzatuv kameralari.
-- Mazmuni: kamera ID raqami, nomi (egasi bo'lgan tashkilot), ulanish manzili va porti, ombor yoki investitsiya loyihasi.
-- Kalit so'zlar: kamera, videokuzatuv, ombor kamerasi, loyiha kamerasi.
-- Namunaviy savollar: Omborda nechta kamera bor?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    camera_id        varchar(255) not null -- kamera ID raqami
        constraint uk83iofr88gx11wu0q67kk7xe05
            unique,
    host             varchar(255), -- kamera joylashgan server manzili
    password         varchar(255), -- kamera paroli
    path             varchar(255), -- kamera manzili
    port             varchar(255), -- kamera porti
    title            varchar(255), -- kameraga egalik qiluvchi tashkilot nomi
    url              varchar(255) not null, -- kamera URL manzili
    username         varchar(255), -- kamera foydalanuvchisi nomi
    investment_id    bigint -- investitsiya loyihasi ID raqami (investment_project jadvalining id ustuni bilan bog'langan)
        constraint fk19gjr563x0tnyv2uhyg5qy26g
            references public.investment_project,
    warehouse_id     bigint -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fkqbcjwxx1abbodbbqoe9vo00
            references public.warehouse
);

create table public.attachment
-- Jadval: kameralar olgan rasmlar (fayl havolalari).
-- Mazmuni: fayl manzili, ombor va kamera.
-- Kalit so'zlar: kamera rasmi, surat, fayl, ombor rasmi.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    file_url         varchar(255), -- fayl URL manzili
    warehouse_id     bigint -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fkfdbf7odfc9mipsonkv7ug4d9p
            references public.warehouse,
    camera_id        bigint -- kamera ID raqami (camera jadvalining id ustuni bilan bog'langan)
        constraint fk2evmblk2twvu7s6nym7dpjxk2
            references public.camera
);

create table public.queue_code
-- Jadval: omborlar uchun yuborilgan tasdiqlash kodlari.
-- Mazmuni: kod, muddati o'tganligi, juftlik belgisi, ombor.
-- Kalit so'zlar: tasdiqlash kodi, kod, ombor kodi.
(
    id               bigint generated by default as identity -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    code             integer, -- tasdiqlash kodi
    is_expired       boolean -- amal qilish muddati o'tganligi (true/false)
    pair             boolean, -- juftlik (true/false)
    warehouse_id     bigint -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fkotk2wlhoglopkv2evvtmuehys
            references public.warehouse
);

create table public.warehouse_amount
-- Jadval: omborlardagi mahsulotlar miqdori (qoldiqlari).
-- Mazmuni: ombor, tashkilot, mahsulot va uning miqdori. Tashkilot omborlaridagi mahsulot miqdori va qoldiqlari shu jadvaldan kuzatiladi.
-- Qoidalar: quantity kilogrammda, javob tonnada beriladi (quantity / 1000), hech qachon donada emas. date ustuni bo'sh, sana uchun datetime_created ishlatiladi.
-- Kalit so'zlar: ombordagi mahsulot, ombor qoldig'i, mahsulot qoldig'i, zaxira, tonna, kilogramm.
-- Namunaviy savollar: Omborlarda qancha karbamid bor?; Navoiyazot omborlarida qancha mahsulot qolgan?
(
    id               bigint default nextval('warehouse_amount_id_seq'::regclass) not null -- ID raqam
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    date             date, -- sana (bo'sh; sana uchun datetime_created ishlatiladi)
    quantity         double precision, -- ombordagi mahsulot miqdori (kilogrammda; javobda tonnada — quantity / 1000, hech qachon donada emas)
    organization_id  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fknnfecrjwcwhl2f2omnbji2dan
            references organization,
    product_id       bigint -- mahsulot ID raqami (product jadvalining id ustuni bilan bog'langan)
        constraint fk7fl5xps3o5ve3b9w7u3p8a6yb
            references product,
    warehouse_id     bigint -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fk4r1r8cvovrgoil2w5f8lgcxif
            references warehouse,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    constraint unique_warehouse_amount
        unique (organization_id, warehouse_id, product_id)
);

create table public.warehouse_bijra_contract
-- Jadval: omborlar va birja shartnomalarini bog'lovchi jadval (many-to-many).
-- Mazmuni: ombor ID raqami va birja shartnoma raqami.
-- Kalit so'zlar: birja shartnomasi, ombor shartnomasi, bijra, birja.
(
    warehouse_id    bigint       not null -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fkdfqqvfv57ygq473fp9xltjd2b
            references public.warehouse,
    contract_number varchar(255) not null, -- birja shartnoma raqami
    primary key (warehouse_id, contract_number)
);

create table public.warehouse_stock_income_output
-- Jadval: tashkilotlar ishlab chiqargan va omborlarda saqlanayotgan mahsulotlar miqdori (1C dan).
-- Mazmuni: ombor, tashkilot, mahsulot va MXIK kodi, davr, davr boshi va oxiridagi zaxira, o'lchov birligi. Ikki holatda ishlatiladi: tashkilotlarning ishlab chiqarish hajmi va ishlab chiqarish omborlaridagi qoldiqlar.
-- Qoidalar: har doim deleted = false. Asosiy sana — period. Qoldiqlar uchun: closing_stock > 0 (tonnada, 1000 ga bo'linmaydi); warehouse jadvaliga warehouse_id = warehouse.warehouse1cid orqali JOIN qilinadi, warehouse.warehouse1cid IS NOT NULL va warehouse.is_deleted = false; bir vaqtda organization.id = <tashkilot_id> va warehouse.organization_id = <tashkilot_id>; warehouse_type = 'PRODUCTION' sharti shart emas; mahsulot turi so'ralmasa tanlanmaydi. organization_id matn, JOIN da organization.id (bigint) bilan bir xil turga keltiriladi.
-- Kalit so'zlar: ishlab chiqarish hajmi, ishlab chiqarilgan mahsulot, ishlab chiqarish ombori, ombor qoldig'i, zaxira, davr oxiridagi qoldiq, tonna, 1C.
-- Namunaviy savollar: Navoiyazot bu oy qancha mahsulot ishlab chiqargan?; Ammofos-Maxam ishlab chiqarish omborlarida qancha qoldiq bor?
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    account          varchar(255), -- hisob raqami
    closing_stock    double precision, -- davr oxiridagi mahsulot zaxirasi — ishlab chiqarish omborlari qoldig'i uchun asosiy hajm ustuni; closing_stock > 0; qiymatlar tonnada, 1000 ga bo'linmaydi
    datetime_deleted timestamp(6), -- ma'lumot o'chirilgan sana va vaqt
    deleted          boolean, -- yozuv o'chirilganmi (true/false); ishlab chiqarish hajmi va qoldiqlar uchun har doim deleted = false
    inn              varchar(255), -- INN raqami
    mxik_code        varchar(255), -- mahsulot MXIK kodi. Asosiy kodlar: 03102001002000000 — Ammoniy sulfat, 03104001001000000 — Kaliy xlorid, 03105001001000000 — Kompleks o'g'itlar (Suprefos), 03103001002000000 — Ammoniy fosfat (Ammofos), 03103001001000000 — Fosforli o'g'itlar, 03102999999000000 — Ammiakli selitra, 03102002001000000 — Karbamid, 02827001001000001 — Ammoniy xlorid. Qoldiqlarning o'zi so'ralganda mahsulot turi tanlanmaydi
    opening_stock    integer, -- davr boshidagi zaxira
    organization_id  varchar(255), -- tashkilot ID raqami (organization.id); turi matn, organization.id esa bigint — JOIN da bir xil turga keltiriladi
    period           timestamp(6), -- hisobot davri — ishlab chiqarish hajmi va qoldiqlar uchun asosiy sana ustuni
    product_id       varchar(255), -- mahsulot ID raqami
    product_name     varchar(255), -- mahsulot nomi — ishlab chiqarish omborlari qoldig'i uchun asosiy mahsulot nomi ustuni
    warehouse_id     varchar(255), -- ombor ID raqami (warehouse.warehouse1cid bilan bog'langan)
    warehouse_name   varchar(255), -- ombor nomi
    unit             varchar(255), -- o'lchov birligi
    create_by        bigint -- yaratuvchi foydalanuvchi ID raqami
);

create table public.stock_income_output_detail
-- Jadval: omborlardagi mahsulotlar kirim-chiqimi tafsilotlari (1C dan).
-- Mazmuni: kirim yoki chiqim turi, zaxira miqdori, operatsiya turi va kodi, debet va kredit hisoblari, vagon raqami, qo'shimcha ma'lumotlar. warehouse_stock_income_output ga bog'lanadi.
-- Qoidalar: umumiy kirim-chiqim ma'lumotlari transfer jadvalidan olinadi. Har doim deleted = false va stock > 0. Ishlab chiqarish hajmi uchun faqat type = 'INCOME'.
-- Kalit so'zlar: kirim, chiqim, kirim-chiqim tafsiloti, ombor harakati, ishlab chiqarish hajmi, zaxira, 1C.
(
    id                               bigint       not null -- ID raqam (primary key)
        primary key,
    datetime_created                 timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated                 timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    account                          varchar(255), -- hisob raqami
    account_credit                   varchar(255), -- kredit hisob raqami
    account_debit                    varchar(255), -- debit hisob raqami
    datetime_deleted                 timestamp(6), -- ma'lumot o'chirilgan sana va vaqt
    deleted                          boolean, -- yozuv o'chirilganmi (true/false); har doim deleted = false
    stock                            double precision, -- zaxira miqdori; manfiy qiymatlar ham bor, har doim stock > 0
    sub1                             varchar(255), -- birinchi qo'shimcha ma'lumot
    sub2                             varchar(255), -- ikkinchi qo'shimcha ma'lumot
    type                             varchar(255) -- kirim-chiqim turi: 'INCOME' — kirim, 'OUTCOME' — chiqim; ishlab chiqarish hajmi uchun faqat 'INCOME'
        constraint stock_income_output_detail_type_check
            check ((type)::text = ANY
                   (ARRAY [('INCOME'::character varying)::text, ('OUTCOME'::character varying)::text])),
    warehouse_stock_income_output_id bigint -- warehouse_stock_income_output jadvalidagi yozuv ID raqami
        constraint fkgb6kpv8i2sd6kaopipe7po75g
            references public.warehouse_stock_income_output,
    operation_type                   varchar(255), -- operatsiya turi
    operation_type_code              varchar(255), -- operatsiya turi kodi
    sub1id                           varchar(255), -- birinchi qo'shimcha ma'lumot ID raqami
    sub2id                           varchar(255), -- ikkinchi qo'shimcha ma'lumot ID raqami
    create_by                        bigint, -- yaratuvchi foydalanuvchi ID raqami
    wagon_number                     varchar(255) -- vagon raqami
);

create table public.transfer
-- Jadval: tashkilotlar va omborlar o'rtasida mahsulot tashish, yetkazib berish va kirim-chiqim (bazada "transfer" deb yuritiladi).
-- Mazmuni: qaysi ombordan qaysi omborga, mahsulot nomi va MXIK kodi, umumiy miqdor, davr, transfer holati (yangi, yo'lda, yetkazilgan), ichki holat, tasdiqlangan sana va foydalanuvchi, haydovchi, transport, vagon raqami, ishonchnoma, e-nakladnoy raqami, lot, zavod, fermer va ombor tumani.
-- Qoidalar: tashkilotga organization_id, zavodga factory_id orqali (organization.id) bog'lanadi; omborlarga from_warehouse_id va to_warehouse_id orqali (warehouse.id).
-- Kalit so'zlar: transfer, kirim-chiqim, mahsulot tashish, yetkazib berish, jo'natma, yo'lda, yetkazilgan, ombordan omborga, haydovchi, transport, vagon, ishonchnoma.
-- Namunaviy savollar: Bu oyda Navoiyazotdan qancha mahsulot jo'natilgan?; Hozir yo'lda nechta transfer bor?; Qaysi omborga eng ko'p karbamid yetkazilgan?
(
    id                               bigint       not null -- ID raqami (primary key)
        primary key,
    datetime_created                 timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated                 timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    approved_date                    timestamp(6), -- tasdiqlangan sana
    status                           varchar(255) -- kirim-chiqimning ichki holati: 'ACTIVE' — faol, 'DELETE' — o'chirilgan, 'NO_VALID' — yaroqsiz, 'TEMP' — vaqtinchalik, 'DIS_ACTIVE' — faol emas, 'CANCELLED' — bekor qilingan
        constraint transfer_status_check
            check ((status)::text = ANY
                   (ARRAY [('ACTIVE'::character varying)::text, ('DELETE'::character varying)::text, ('NO_VALID'::character varying)::text, ('TEMP'::character varying)::text, ('DIS_ACTIVE'::character varying)::text, ('CANCELLED'::character varying)::text])),
    total_quantity                   double precision, -- mahsulotning umumiy miqdori
    transfer_status                  varchar(255) -- tashish holati: 'NEW' — yangi, 'ON_THE_ROAD' — yo'lda, 'DELIVERED' — yetkazilgan
        constraint transfer_transfer_status_check
            check ((transfer_status)::text = ANY
                   (ARRAY [('NEW'::character varying)::text, ('ON_THE_ROAD'::character varying)::text, ('DELIVERED'::character varying)::text])),
    approved_user_id                 bigint -- tasdiqlagan foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fkg6q395bm7k85hacl4w5704qp1
            references public.users,
    from_warehouse_id                bigint -- jo'natuvchi ombor ID raqami (warehouse.id)
        constraint fkaxhwbulyi26p3e6wu6xvnm4e9
            references public.warehouse,
    to_warehouse_id                  bigint -- qabul qiluvchi ombor ID raqami (warehouse.id)
        constraint fkfeutcfmjqkxv8tald4rf4eo1
            references public.warehouse,
    warehouse_stock_income_output_id bigint -- warehouse_stock_income_output jadvalidagi yozuv ID raqami
        constraint fkd2lc61j0riqku19w47b3eqlnw
            references public.warehouse_stock_income_output,
    organization_id                  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fko8jnpvkf53ksuavl9fba61bjc
            references public.organization,
    period                           date, -- kirim-chiqim davri
    product_id                       varchar(255), -- mahsulot ID raqami (product jadvalining id ustuni bilan bog'langan)
    product_name                     varchar(255), -- mahsulot nomi
    lot_id                           bigint, -- lot ID raqami (lot jadvalining id ustuni bilan bog'langan)
    doverennost_number               varchar(255), -- ishonchnoma raqami
    doverennost_id                   bigint -- ishonchnoma ID raqami (faktura_uz_document jadvalining id ustuni bilan bog'langan)
        constraint fkct8g2t15qs72d1w2rexc0w93w
            references public.faktura_uz_document,
    signature                        text, -- E-IMZO platformasidagi imzo kaliti
    product_name_in_lot              varchar(255), -- lotdagi mahsulot nomi
    driver_pinfl                     varchar(255), -- haydovchining PINFL raqami
    transport_number                 varchar(255), -- transport raqami
    transport_model                  varchar(255), -- transport modeli
    deliverer_pinfl                  varchar(255), -- yetkazib beruvchi PINFL raqami
    description                      text, -- kirim-chiqim tavsifi
    mxik_code                        varchar(255), -- MXIK kodi
    product_mxik_id                  bigint -- mahsulot MXIK ID raqami (product jadvalining id ustuni bilan bog'langan)
        constraint fkt64cfngn8jtqxne5hshhru07u
            references public.product,
    farmer_district_id               bigint -- fermer xo'jaligi joylashgan tuman ID raqami (district jadvalining id ustuni bilan bog'langan)
        constraint fkkhsdxqvd269eur9x8fpndpq70
            references public.district,
    warehouse_district_id            bigint -- ombor joylashgan tuman ID raqami (district jadvalining id ustuni bilan bog'langan)
        constraint fki8y1qoe9vhn119jqv7qotbrfe
            references public.district,
    transport_owner_pinfl            varchar(255), -- transport egasining PINFL raqami
    driver_name                      varchar(255), -- haydovchining ismi
    factory_id                       bigint -- zavod ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkgbkpv7tu50wdmxn0ayd0ou1f1
            references public.organization,
    create_by                        bigint, -- yaratuvchi foydalanuvchi
    e_nakladnoy_number               varchar(255), -- e-nakladnoy platformasidagi raqami
    wagon_number                     varchar(255), -- vagon raqami
    cancelled_by_user_id             bigint -- transferni bekor qilgan foydalanuvchi ID raqami (users.id)
        constraint fknv70egobii1dt1jct8x4xl6rv
            references public.users
);

create table public.warehouse_transfer_migration
-- Jadval: omborlarni tashkilotlar yoki zavodlar o'rtasida ko'chirish (biriktirish) tarixi.
-- Mazmuni: ombor, tashkilot, zavod va amalni bajargan foydalanuvchi.
-- Kalit so'zlar: ombor ko'chirish, ombor biriktirish, ombor tarixi.
(
    id               bigint       not null -- ID raqam (primary key)
        primary key,
    create_by        bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created timestamp(6) not null, -- ma'lumot yaratilgan sana va vaqt (asosiy sana ustuni)
    datetime_updated timestamp(6) not null, -- ma'lumot yangilangan sana va vaqt
    factory_id       bigint -- zavod ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fkggj10ntfmw74l9y75prdka0pt
            references public.organization,
    organization_id  bigint -- tashkilot ID raqami (organization jadvalining id ustuni bilan bog'langan)
        constraint fk6tyhr6xypv87x4ym5imp7ebb7
            references public.organization,
    user_id          bigint -- foydalanuvchi ID raqami (users jadvalining id ustuni bilan bog'langan)
        constraint fk1iwsghbulgc662k26nq185963
            references public.users,
    warehouse_id     bigint -- ombor ID raqami (warehouse jadvalining id ustuni bilan bog'langan)
        constraint fk3c0svp67x781wxolaxpigfrpb
            references public.warehouse
);

create table public.report_document
-- Jadval: hisobot hujjatlari (to'lov va xarajat hujjatlari, 1C dan).
-- Mazmuni: hujjat raqami va sanasi, summa, shartnoma summasi, pudratchi, to'lov maqsadi, xarajat yo'nalishi, operatsiya turi, tashabbuskor, tasdiqlovchi, qabul qiluvchi, mas'ul, ustuvorlik, holat.
-- Kalit so'zlar: hisobot hujjati, to'lov hujjati, xarajat yo'nalishi, to'lov maqsadi, pudratchi, tasdiqlovchi.
(
    id                   bigint                     not null -- ID raqam (primary key)
        primary key,
    create_by            bigint, -- yaratuvchi (foydalanuvchi) ID raqami
    datetime_created     timestamp(6) default now() not null, -- ma'lumot yaratilgan sana va vaqt
    datetime_updated     timestamp(6)               not null, -- ma'lumot yangilangan sana va vaqt
    account              varchar(255), -- hisob raqami
    amount               double precision, -- summa
    approver             varchar(255), -- tasdiqlovchi
    basis                varchar(255), -- asos
    contract_amount      numeric(38, 2), -- shartnoma summasi
    contractor           varchar(255), -- pudratchi
    contractor_agreement varchar(255), -- pudratchi bilan kelishuv
    created_at           timestamp(6), -- ma'lumot yaratilgan sana va vaqt
    currency             varchar(255), -- valyuta
    date                 timestamp(6), -- hujjat sanasi
    document_number      varchar(255), -- hujjat raqami
    expense_direction    varchar(255), -- xarajat yo'nalishi
    initiator            varchar(255), -- tashabbuskor
    inn                  varchar(255), -- INN raqami
    number               varchar(255), -- hujjat raqami
    operation_type       varchar(255), -- operatsiya turi
    payment_purpose      varchar(255), -- to'lov maqsadi
    priority             varchar(255), -- ustuvorlik
    recipient            varchar(255), -- qabul qiluvchi
    responsible          varchar(255), -- mas'ul
    status               varchar(255), -- holat
    status_code          integer, -- holat kodi
    c1id                 varchar(255) -- 1C dasturidagi ID raqami
        constraint uk81i9rtwpfsapj77agu0t3blsn
            unique,
    article1cid          varchar(255) -- 1C dasturidagi xarajat moddasi ID raqami
);