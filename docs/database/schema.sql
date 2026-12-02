-- Жаңа медицина: пациенттерді қабылдауға жазу және медициналық жазбалар жүйесі
-- Дерекқор: PostgreSQL (db-fiddle.com сайтында да іске қосылады)

-- 1. CREATE TABLE ---------------------------------------------------------

CREATE TABLE specialties (
    specialty_id INTEGER PRIMARY KEY,
    name         VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE doctors (
    doctor_id    INTEGER PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    specialty_id INTEGER NOT NULL,
    phone        VARCHAR(20)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    FOREIGN KEY (specialty_id) REFERENCES specialties (specialty_id)
);

CREATE TABLE patients (
    patient_id    INTEGER PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    birth_date    DATE         NOT NULL,
    phone         VARCHAR(20)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL
);

CREATE TABLE services (
    service_id INTEGER PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    price      NUMERIC(10,2) NOT NULL
);

CREATE TABLE appointments (
    appointment_id   INTEGER PRIMARY KEY,
    patient_id       INTEGER NOT NULL,
    doctor_id        INTEGER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status           VARCHAR(10) NOT NULL
                     CHECK (status IN ('pending', 'approved', 'rejected')),
    complaint        VARCHAR(200) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients (patient_id),
    FOREIGN KEY (doctor_id)  REFERENCES doctors (doctor_id),
    -- бір дәрігерге бір уақытқа екі рет жазылуға болмайды (Sequence-тегі alt қате тармағы)
    UNIQUE (doctor_id, appointment_date, appointment_time)
);

-- M:N байланыс: бір қабылдауда бірнеше қызмет, бір қызмет бірнеше қабылдауда
CREATE TABLE appointment_services (
    appointment_id INTEGER NOT NULL,
    service_id     INTEGER NOT NULL,
    PRIMARY KEY (appointment_id, service_id),
    FOREIGN KEY (appointment_id) REFERENCES appointments (appointment_id),
    FOREIGN KEY (service_id)     REFERENCES services (service_id)
);

CREATE TABLE medical_records (
    record_id      INTEGER PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE,
    diagnosis      VARCHAR(200) NOT NULL,
    prescription   VARCHAR(300) NOT NULL,
    record_date    DATE NOT NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments (appointment_id)
);

-- 2. INSERT (әр кестеге 3-5 жазба) ----------------------------------------

INSERT INTO specialties (specialty_id, name) VALUES
(1, 'Терапевт'),
(2, 'Кардиолог'),
(3, 'Невролог'),
(4, 'Педиатр');

INSERT INTO doctors (doctor_id, full_name, specialty_id, phone, email) VALUES
(1, 'Серікбаева Айгүл Нұрланқызы', 1, '+7 701 111 22 33', 'a.serikbayeva@newmed.kz'),
(2, 'Омаров Данияр Бауыржанұлы',   2, '+7 702 222 33 44', 'd.omarov@newmed.kz'),
(3, 'Қасымова Гүлнар Ерланқызы',   3, '+7 705 333 44 55', 'g.kasymova@newmed.kz'),
(4, 'Тұрсынов Асхат Маратұлы',     4, '+7 707 444 55 66', 'a.tursynov@newmed.kz');

INSERT INTO patients (patient_id, full_name, birth_date, phone, email, password_hash) VALUES
(1, 'Әлиев Нұрлан Ерболұлы',     '1999-03-14', '+7 777 100 20 30', 'nurlan.aliyev@mail.com',  'hash_n1'),
(2, 'Жақсылықова Дана Асқарқызы', '2001-07-22', '+7 747 200 30 40', 'dana.zhaksylykova@mail.com', 'hash_d2'),
(3, 'Бекенов Ерлан Сәкенұлы',     '1985-11-05', '+7 701 300 40 50', 'erlan.bekenov@mail.com', 'hash_e3'),
(4, 'Мұратова Айым Қайратқызы',   '2015-01-30', '+7 775 400 50 60', 'aiym.muratova@mail.com', 'hash_a4'),
(5, 'Садықов Тимур Алмасұлы',     '1992-09-18', '+7 708 500 60 70', 'timur.sadykov@mail.com', 'hash_t5');

INSERT INTO services (service_id, name, price) VALUES
(1, 'Бастапқы консультация', 5000.00),
(2, 'ЭКГ',                   4000.00),
(3, 'Жалпы қан талдауы',     3000.00),
(4, 'Қайта қабылдау',        3500.00),
(5, 'УДЗ тексеруі',          7000.00);

INSERT INTO appointments (appointment_id, patient_id, doctor_id, appointment_date, appointment_time, status, complaint) VALUES
(1, 1, 2, '2026-12-07', '10:00', 'approved', 'Жүрек тұсында ауыру'),
(2, 2, 1, '2026-12-07', '11:30', 'approved', 'Қызуы көтерілген, жөтел'),
(3, 3, 3, '2026-12-08', '09:30', 'pending',  'Бас ауыруы жиі қайталанады'),
(4, 4, 4, '2026-12-08', '14:00', 'approved', 'Профилактикалық тексеру'),
(5, 5, 2, '2026-12-09', '10:00', 'rejected', 'Қан қысымының көтерілуі');

INSERT INTO appointment_services (appointment_id, service_id) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 3),
(3, 1);

INSERT INTO medical_records (record_id, appointment_id, diagnosis, prescription, record_date) VALUES
(1, 1, 'Қан қысымы шамалы жоғары',        'Бақылау, 2 аптадан кейін қайта қабылдау', '2026-12-07'),
(2, 2, 'Жедел респираторлық инфекция',     'Парацетамол, көп сұйықтық ішу',           '2026-12-07'),
(3, 4, 'Дені сау, ауытқу анықталмады',     'Жылына бір рет тексеріліп тұру',          '2026-12-08');

-- 3. Сұраныстар ------------------------------------------------------------

-- Сұраныс 1 (4 кестені JOIN): қабылдау тізімі - пациент, дәрігер, мамандық, уақыты, статусы
SELECT a.appointment_id,
       p.full_name  AS patient,
       d.full_name  AS doctor,
       s.name       AS specialty,
       a.appointment_date,
       a.appointment_time,
       a.status
FROM appointments a
JOIN patients    p ON p.patient_id   = a.patient_id
JOIN doctors     d ON d.doctor_id    = a.doctor_id
JOIN specialties s ON s.specialty_id = d.specialty_id
ORDER BY a.appointment_date, a.appointment_time;

-- Сұраныс 2 (GROUP BY): әр дәрігердегі жазылулар саны
SELECT d.full_name AS doctor,
       COUNT(a.appointment_id) AS appointments_count
FROM doctors d
LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
GROUP BY d.doctor_id, d.full_name
ORDER BY appointments_count DESC, d.full_name;

-- Сұраныс 3 (3 кестені JOIN + GROUP BY): әр қабылдаудың қызметтер құны
SELECT a.appointment_id,
       p.full_name AS patient,
       COUNT(sv.service_id) AS services_count,
       SUM(sv.price)        AS total_price
FROM appointments a
JOIN patients             p  ON p.patient_id      = a.patient_id
JOIN appointment_services aps ON aps.appointment_id = a.appointment_id
JOIN services             sv ON sv.service_id     = aps.service_id
GROUP BY a.appointment_id, p.full_name
ORDER BY a.appointment_id;
