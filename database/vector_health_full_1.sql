--
-- PostgreSQL database dump
--

\restrict qZc759Y176c4ghn3oKShr84jw2K7n4TJGlowMR8rXq8wbiu839NvB0nPr81Rtjv

-- Dumped from database version 17.11
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: appointment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment (
    id_appointment integer NOT NULL,
    id_patient integer NOT NULL,
    id_doctor integer NOT NULL,
    id_slot integer NOT NULL,
    id_service integer NOT NULL,
    payment_type character varying(20) NOT NULL,
    status character varying(30) DEFAULT 'Запланирован'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    cancelled_at timestamp without time zone,
    CONSTRAINT chk_appointment_cancel_date CHECK (((cancelled_at IS NULL) OR (cancelled_at >= created_at))),
    CONSTRAINT chk_appointment_payment CHECK (((payment_type)::text = ANY ((ARRAY['ОМС'::character varying, 'ДМС'::character varying, 'Платно'::character varying])::text[]))),
    CONSTRAINT chk_appointment_status CHECK (((status)::text = ANY ((ARRAY['Запланирован'::character varying, 'Пришел'::character varying, 'Не пришел'::character varying, 'Отмена'::character varying, 'Завершен'::character varying])::text[])))
);


ALTER TABLE public.appointment OWNER TO postgres;

--
-- Name: appointment_id_appointment_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.appointment ALTER COLUMN id_appointment ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.appointment_id_appointment_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_log (
    id_audit integer NOT NULL,
    audit character varying(100) NOT NULL,
    table_name character varying(50) NOT NULL,
    record_id integer,
    action_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    details text
);


ALTER TABLE public.audit_log OWNER TO postgres;

--
-- Name: audit_log_id_audit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.audit_log ALTER COLUMN id_audit ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.audit_log_id_audit_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: consent; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consent (
    id_consent integer NOT NULL,
    id_patient integer NOT NULL,
    consent_type character varying(50) NOT NULL,
    consent_status character varying(20) DEFAULT 'Получено'::character varying NOT NULL,
    consent_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    revoked_at timestamp without time zone,
    CONSTRAINT chk_consent_status CHECK (((consent_status)::text = ANY ((ARRAY['Отказано'::character varying, 'Отклонено'::character varying, 'Действует'::character varying, 'Получено'::character varying])::text[])))
);


ALTER TABLE public.consent OWNER TO postgres;

--
-- Name: consent_id_consent_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.consent ALTER COLUMN id_consent ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.consent_id_consent_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: doctor; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctor (
    id_doctor integer NOT NULL,
    full_name character varying(150) NOT NULL,
    specialty character varying(100) NOT NULL,
    cabinet character varying(30) NOT NULL,
    rating numeric(3,2),
    CONSTRAINT chk_doctor_rating CHECK (((rating IS NULL) OR ((rating >= (0)::numeric) AND (rating <= (5)::numeric))))
);


ALTER TABLE public.doctor OWNER TO postgres;

--
-- Name: doctor_id_doctor_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.doctor ALTER COLUMN id_doctor ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.doctor_id_doctor_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: medical_record; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_record (
    id_medical_record bigint NOT NULL,
    id_appointment bigint NOT NULL,
    diagnosis text NOT NULL,
    recommendations text,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT chk_medical_record_diagnosis CHECK ((btrim(diagnosis) <> ''::text))
);


ALTER TABLE public.medical_record OWNER TO postgres;

--
-- Name: medical_record_id_medical_record_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.medical_record_id_medical_record_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.medical_record_id_medical_record_seq OWNER TO postgres;

--
-- Name: medical_record_id_medical_record_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.medical_record_id_medical_record_seq OWNED BY public.medical_record.id_medical_record;


--
-- Name: notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification (
    id_notification integer NOT NULL,
    id_patient integer NOT NULL,
    notification_type character varying(50) NOT NULL,
    message text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    sent_at timestamp without time zone,
    status character varying(20) DEFAULT 'Ожидает'::character varying NOT NULL,
    id_appointment integer,
    CONSTRAINT chk_notification_sent_at CHECK (((((status)::text = 'Отправлено'::text) AND (sent_at IS NOT NULL)) OR (((status)::text = ANY ((ARRAY['Ожидает'::character varying, 'Ошибка'::character varying])::text[])) AND (sent_at IS NULL)))),
    CONSTRAINT chk_timestamp_status CHECK (((status)::text = ANY ((ARRAY['Ожидает'::character varying, 'Отправлено'::character varying, 'Ошибка'::character varying])::text[])))
);


ALTER TABLE public.notification OWNER TO postgres;

--
-- Name: notification_id_notification_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.notification ALTER COLUMN id_notification ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.notification_id_notification_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: patient; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient (
    id_patient integer NOT NULL,
    full_name character varying(150) NOT NULL,
    birth_date date NOT NULL,
    phone character varying(20),
    email character varying(255),
    policy_number character varying(50),
    policy_type character varying(3),
    registration_date date DEFAULT CURRENT_DATE,
    CONSTRAINT chk_patient_contact CHECK (((phone IS NOT NULL) OR (email IS NOT NULL))),
    CONSTRAINT chk_policy_type CHECK ((((policy_type)::text = ANY ((ARRAY['ОМС'::character varying, 'ДМС'::character varying])::text[])) OR (policy_type IS NULL)))
);


ALTER TABLE public.patient OWNER TO postgres;

--
-- Name: patient_id_patient_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.patient ALTER COLUMN id_patient ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.patient_id_patient_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: service; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service (
    id_service integer NOT NULL,
    name character varying(150) NOT NULL,
    duration_min integer NOT NULL,
    price numeric(10,2) NOT NULL,
    specialty character varying(100) NOT NULL,
    CONSTRAINT chk_service_duration CHECK ((duration_min > 0)),
    CONSTRAINT chk_service_price CHECK ((price >= (0)::numeric))
);


ALTER TABLE public.service OWNER TO postgres;

--
-- Name: service_id_service_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.service ALTER COLUMN id_service ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.service_id_service_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: slot; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.slot (
    id_slot integer NOT NULL,
    id_doctor integer NOT NULL,
    slot_date date NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    status character varying(20) DEFAULT 'Свободен'::character varying NOT NULL,
    cabinet character varying(30) NOT NULL,
    CONSTRAINT chk_slot_status CHECK (((status)::text = ANY ((ARRAY['Свободен'::character varying, 'Занят'::character varying, 'Заблокирован'::character varying])::text[]))),
    CONSTRAINT chk_slot_time CHECK ((end_time > start_time))
);


ALTER TABLE public.slot OWNER TO postgres;

--
-- Name: slot_id_slot_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.slot ALTER COLUMN id_slot ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.slot_id_slot_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: medical_record id_medical_record; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_record ALTER COLUMN id_medical_record SET DEFAULT nextval('public.medical_record_id_medical_record_seq'::regclass);


--
-- Data for Name: appointment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.appointment (id_appointment, id_patient, id_doctor, id_slot, id_service, payment_type, status, created_at, cancelled_at) FROM stdin;
2	1	1	1	1	Платно	Отмена	2026-12-10 22:19:06.526289	2026-12-10 22:21:46.8707
12	31	2	3	4	ДМС	Запланирован	2026-12-11 20:25:22.468655	\N
11	30	4	26	7	ДМС	Отмена	2026-12-11 20:23:42.428952	2026-12-11 20:41:55.219054
13	32	4	26	7	ОМС	Отмена	2026-12-11 20:44:31.788549	2026-12-11 20:45:35.205918
14	33	2	27	4	ДМС	Отмена	2026-12-11 21:19:05.615676	2026-12-11 21:19:44.603327
15	34	2	28	4	ОМС	Отмена	2026-12-11 21:22:44.511499	2026-12-11 21:23:25.111913
16	35	1	2	1	ОМС	Запланирован	2026-12-11 21:30:47.822354	\N
19	38	19	33	5	ОМС	Запланирован	2026-12-13 05:01:49.692434	\N
20	39	2	28	4	Платно	Отмена	2026-12-13 05:05:17.561458	2026-12-13 05:07:42.570743
21	40	19	35	5	Платно	Запланирован	2026-12-15 21:00:56.172551	\N
22	41	5	36	5	Платно	Отмена	2026-12-15 21:06:41.194256	2026-12-15 21:08:12.634677
4	20	4	4	7	ДМС	Запланирован	2026-12-11 01:57:51.94673	\N
17	36	19	30	5	ДМС	Не пришел	2026-12-12 04:13:21.867804	\N
18	37	4	5	7	ОМС	Завершен	2026-12-13 04:57:53.581465	\N
23	42	2	27	4	ДМС	Запланирован	2026-12-15 23:33:27.900623	\N
24	43	3	37	3	ОМС	Запланирован	2026-12-14 15:50:47.639188	\N
\.


--
-- Data for Name: audit_log; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_log (id_audit, audit, table_name, record_id, action_date, details) FROM stdin;
1	INSERT	appointment	2	2026-12-10 22:48:27.240437	Создана запись на прием
2	UPDATE	appointment	2	2026-12-10 22:48:27.240437	Запись отменена
3	INSERT	consent	1	2026-12-10 22:48:27.240437	Добавлено согласие на обработку персональных данных
4	INSERT	appointment	4	2026-12-11 01:57:51.94673	Новая заявка №4 от Попова Ангелина Игоревна (ДМС)
7	UPDATE	appointment	11	2026-12-11 20:41:55.219054	[IP: 127.0.0.1] Запись №11 отменена администратором
8	INSERT	appointment	13	2026-12-11 20:44:31.788549	[IP: 127.0.0.1] Запись №13: KK k KKK -> Кузнецов Дмитрий Сергеевич
9	UPDATE	appointment	13	2026-12-11 20:45:35.205918	[IP: 127.0.0.1] Запись №13 отменена администратором
10	INSERT	appointment	14	2026-12-11 21:19:05.615676	[IP: 127.0.0.1] Запись №14: Попова Олеся Егоровна -> Михайловна Кристина Динисовна
11	UPDATE	appointment	14	2026-12-11 21:19:44.603327	[IP: 127.0.0.1] Запись №14 отменена администратором
12	INSERT	appointment	15	2026-12-11 21:22:44.511499	[IP: 127.0.0.1] Запись №15: Петров Александр Владимирович -> Михайловна Кристина Динисовна
13	UPDATE	appointment	15	2026-12-11 21:23:25.111913	[IP: 127.0.0.1] Запись №15 отменена администратором
14	INSERT	appointment	16	2026-12-11 21:30:47.822354	[IP: 127.0.0.1] Запись №16: Ивашова Елена Игоревна -> Попов Алексей Петрович
15	UPDATE	appointment	16	2026-12-12 04:05:54.736545	[IP: 127.0.0.1] Запись №16 перенесена на слот №2
16	INSERT	doctor	19	2026-12-12 04:08:43.896318	[IP: 127.0.0.1] Добавлен врач Булаеве Ева Игоревна (Хирург, каб. 199) + слоты на 2026-12-13
17	INSERT	appointment	17	2026-12-12 04:13:21.867804	[IP: 127.0.0.1] Запись №17: Попов Амирт Динисов -> Булаеве Ева Игоревна
18	UPDATE	appointment	17	2026-12-12 04:14:22.337229	[IP: 127.0.0.1] Запись №17 перенесена на слот №30
19	INSERT	appointment	18	2026-12-13 04:57:53.581465	[IP: 127.0.0.1] Запись №18: Гусеев Гусь Гусеевич -> Кузнецов Дмитрий Сергеевич
20	INSERT	appointment	19	2026-12-13 05:01:49.692434	[IP: 127.0.0.1] Запись №19: Алабовна Алиса Александровна -> Булаеве Ева Игоревна
21	UPDATE	appointment	18	2026-12-13 05:03:24.849271	[IP: 127.0.0.1] Запись №18 перенесена на слот №5
22	INSERT	appointment	20	2026-12-13 05:05:17.561458	[IP: 127.0.0.1] Запись №20: Гиберт Алина Владимирвна -> Михайловна Кристина Динисовна
23	UPDATE	appointment	20	2026-12-13 05:07:42.570743	[IP: 127.0.0.1] Запись №20 отменена
24	INSERT	slot	34	2026-12-13 05:12:49.831966	[IP: 127.0.0.1] Добавлен слот 2027-01-09 12:30:00 (60 мин, каб. 101)
25	INSERT	slot	35	2026-12-15 21:00:01.92855	[IP: 127.0.0.1] Добавлен слот 2026-12-27 20:20:00 (60 мин, каб. 199)
26	INSERT	appointment	21	2026-12-15 21:00:56.172551	[IP: 127.0.0.1] Запись №21: Попопв Егор Алексеевич -> Булаеве Ева Игоревна
27	INSERT	slot	36	2026-12-15 21:05:26.217906	[IP: 127.0.0.1] Добавлен слот 2026-12-16 11:00:00 (60 мин, каб. 210)
28	INSERT	appointment	22	2026-12-15 21:06:41.194256	[IP: 127.0.0.1] Запись №22: Иванова Елена Андреевна -> Попова Анна Игоревна
29	UPDATE	appointment	22	2026-12-15 21:08:12.634677	[IP: 127.0.0.1] Запись №22 отменена администратором
30	UPDATE	appointment	18	2026-12-15 23:01:12.584918	[IP: 127.0.0.1] Приём завершён. Диагноз: аааааааа. Рекомендации: 
31	INSERT	appointment	23	2026-12-15 23:33:27.900623	[IP: 127.0.0.1] Запись №23: Тестов Тест Тестович -> Михайловна Кристина Динисовна
32	INSERT	slot	37	2026-12-14 15:49:44.659695	[IP: 127.0.0.1] Добавлен слот 2026-12-31 11:00:00 (30 мин, каб. 104)
33	INSERT	appointment	24	2026-12-14 15:50:47.639188	[IP: 127.0.0.1] Запись №24: Крикова Олеся Игоревна -> Петров Иван Петрович
\.


--
-- Data for Name: consent; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.consent (id_consent, id_patient, consent_type, consent_status, consent_date, revoked_at) FROM stdin;
1	1	Обработка персональных данных	Получено	2026-12-10 22:30:13.213751	\N
9	30	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 20:23:42.428952	\N
10	31	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 20:25:22.468655	\N
11	32	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 20:44:31.788549	\N
12	33	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 21:19:05.615676	\N
13	34	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 21:22:44.511499	\N
14	35	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-11 21:30:47.822354	\N
15	36	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-12 04:13:21.867804	\N
16	37	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-13 04:57:53.581465	\N
17	38	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-13 05:01:49.692434	\N
18	39	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-13 05:05:17.561458	\N
19	40	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-15 21:00:56.172551	\N
20	41	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-15 21:06:41.194256	\N
21	42	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-15 23:33:27.900623	\N
22	43	Согласие на обработку ПДн (152-ФЗ) v1.0	Действует	2026-12-14 15:50:47.639188	\N
\.


--
-- Data for Name: doctor; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.doctor (id_doctor, full_name, specialty, cabinet, rating) FROM stdin;
1	Попов Алексей Петрович	Терапевт	101	4.80
2	Михайловна Кристина Динисовна	Кардиолог	211	5.00
3	Петров Иван Петрович	Педиатр	104	4.30
4	Кузнецов Дмитрий Сергеевич	Невролог	324	4.90
5	Попова Анна Игоревна	Хирург	210	4.95
19	Булаеве Ева Игоревна	Хирург	199	5.00
\.


--
-- Data for Name: medical_record; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medical_record (id_medical_record, id_appointment, diagnosis, recommendations, created_at) FROM stdin;
1	18	аааааааа	\N	2026-12-15 23:01:12.584918
\.


--
-- Data for Name: notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification (id_notification, id_patient, notification_type, message, created_at, sent_at, status, id_appointment) FROM stdin;
1	1	Системное	Ваша запись на прием создана. Дата: 15.12.2026, время: 09:00.	2026-12-10 22:39:39.358762	\N	Ожидает	\N
8	34	SMS	Ваша запись №15 отменена администратором.	2026-12-11 21:23:25.111913	2026-12-12 04:04:34.617203	Отправлено	\N
15	37	SMS	Ваш приём перенесён на 2026-12-15 в 12:00	2026-12-13 05:03:24.849271	\N	Ожидает	\N
13	37	SMS	Запись к Кузнецов Дмитрий Сергеевич на 2026-12-18 в 09:40, каб. 324	2026-12-13 04:57:53.581465	2026-12-13 05:03:48.850718	Отправлено	\N
16	39	SMS	Запись к Михайловна Кристина Динисовна на 2026-12-23 в 18:00, каб. 211	2026-12-13 05:05:17.561458	\N	Ожидает	\N
14	38	SMS	Запись к Булаеве Ева Игоревна на 2026-12-26 в 11:22, каб. 199	2026-12-13 05:01:49.692434	2026-12-13 05:06:25.635686	Отправлено	\N
17	39	SMS	Ваша запись №20 отменена.	2026-12-13 05:07:42.570743	\N	Ожидает	\N
6	33	SMS	Ваша запись №14 отменена администратором.	2026-12-11 21:19:44.603327	2026-12-13 05:13:05.282208	Отправлено	\N
19	41	SMS	Запись к Попова Анна Игоревна на 2026-12-16 в 11:00, каб. 210	2026-12-15 21:06:41.194256	\N	Ожидает	22
10	35	SMS	Ваш приём перенесён на 2026-12-15 в 09:30	2026-12-12 04:05:54.736545	2026-12-15 21:09:12.03305	Отправлено	\N
2	30	SMS	Ваша запись №11 отменена администратором.	2026-12-11 20:41:55.219054	2026-12-11 20:41:55.219054	Отправлено	\N
3	32	SMS	Запись к Кузнецов Дмитрий Сергеевич на 2026-12-18 в 09:40, каб. 324	2026-12-11 20:44:31.788549	2026-12-11 20:44:31.788549	Отправлено	\N
4	32	SMS	Ваша запись №13 отменена администратором.	2026-12-11 20:45:35.205918	2026-12-11 20:45:35.205918	Отправлено	\N
5	33	SMS	Запись к Михайловна Кристина Динисовна на 2026-12-20 в 11:00, каб. 211	2026-12-11 21:19:05.615676	2026-12-11 21:19:05.615676	Отправлено	\N
7	34	SMS	Запись к Михайловна Кристина Динисовна на 2026-12-23 в 18:00, каб. 211	2026-12-11 21:22:44.511499	2026-12-11 21:22:44.511499	Отправлено	\N
9	35	SMS	Запись к Попов Алексей Петрович на 2026-12-30 в 11:25, каб. 101	2026-12-11 21:30:47.822354	2026-12-11 21:30:47.822354	Отправлено	\N
11	36	SMS	Запись к Булаеве Ева Игоревна на 2026-12-26 в 11:22, каб. 199	2026-12-12 04:13:21.867804	2026-12-12 04:13:21.867804	Отправлено	\N
12	36	SMS	Ваш приём перенесён на 2026-12-13 в 09:00	2026-12-12 04:14:22.337229	2026-12-12 04:14:22.337229	Отправлено	\N
21	42	SMS	Запись к Михайловна Кристина Динисовна на 2026-12-20 в 11:00, каб. 211	2026-12-15 23:33:27.900623	\N	Ожидает	23
20	41	SMS	Ваша запись №22 отменена администратором.	2026-12-15 21:08:12.634677	2026-12-14 15:52:35.341868	Отправлено	22
18	40	SMS	Запись к Булаеве Ева Игоревна на 2026-12-27 в 20:20, каб. 199	2026-12-15 21:00:56.172551	2026-12-14 15:52:48.609982	Отправлено	21
22	43	SMS	Запись к Петров Иван Петрович на 2026-12-31 в 11:00, каб. 104	2026-12-14 15:50:47.639188	2026-12-14 15:52:54.804887	Отправлено	24
\.


--
-- Data for Name: patient; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.patient (id_patient, full_name, birth_date, phone, email, policy_number, policy_type, registration_date) FROM stdin;
1	Булаева Ева Игоревна	2003-12-30	+70000000001	\N	TEST_POL_001	ОМС	2026-12-10
2	Суетнова Арина Евгеневна	2000-03-10	\N	arina@example.com	TEST_POL_002	ДМС	2026-12-10
3	Попов Антон Игоревич	1983-02-22	+70000000002	anton@example.com	\N	\N	2026-12-10
4	Сидоров Сергей Иванович	1997-04-02	+70000000003	serega@example.com	TEST_POL_004	ОМС	2026-12-10
5	Пашинова Екатерина Ивановна	2007-06-18	\N	kat@example.com	TEST_POL_005	ДМС	2026-12-10
6	Синицева Галина Евгеневна	1971-10-28	70000000004	\N	\N	\N	2026-12-10
7	Васильева Екатерина Игоревна	1999-06-20	70000000005	ekaterina@example.com	TEST_POL_007	ОМС	2026-12-10
8	Соколов Игорь Романович	1989-07-24	\N	igor@example.com	TEST_POL_008	ДМС	2026-12-10
9	Михайлов Кирилл Романович	2003-09-15	70000000006	kirill@example.com	\N	\N	2026-12-10
10	Морозова Варвара Романовна	1993-06-25	70000000007	vara@example.com	TEST_POL_010	ОМС	2026-12-10
20	Попова Ангелина Игоревна	2027-01-16	79991119911	\N	\N	\N	2026-12-11
30	hhh ddd ppprl	2001-01-22	\N	kkkk@r.f	8885858858885858	ОМС	2026-12-11
31	Синицева Елена Ивановна	1973-02-11	+79993320033	\N	8488488484848884	ОМС	2026-12-11
32	KK k KKK	2001-02-21	\N	kkk@kke.ee	4444004004040444	ДМС	2026-12-11
33	Попова Олеся Егоровна	1988-07-12	\N	jjjjj@qq.s	0101010102223033	ОМС	2026-12-11
34	Петров Александр Владимирович	2001-11-06	+79992226644	\N	1122121212299444	ОМС	2026-12-11
35	Ивашова Елена Игоревна	2003-12-09	+78882229911	\N	1234567890998776	ОМС	2026-12-11
36	Попов Амирт Динисов	2009-01-01	\N	ggg@ttr.vi	6646646466464646	\N	2026-12-12
37	Гусеев Гусь Гусеевич	2026-12-25	\N	gys@gys.s	6222727277272772	ОМС	2026-12-13
38	Алабовна Алиса Александровна	2026-12-16	+78882222288	\N	7755665656466464	ОМС	2026-12-13
39	Гиберт Алина Владимирвна	2026-12-20	+799999999999	\N	4646464646455555	\N	2026-12-13
40	Попопв Егор Алексеевич	2010-08-28	+79212221122	\N	7921222112233231	\N	2026-12-15
41	Иванова Елена Андреевна	2003-02-19	+78889991122	\N	7888999112233322	\N	2026-12-15
42	Тестов Тест Тестович	1999-01-01	+78883338833	\N	7888333883399499	ДМС	2026-12-15
43	Крикова Олеся Игоревна	1991-12-31	+79992221122	\N	7999222112244646	ОМС	2026-12-14
\.


--
-- Data for Name: service; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service (id_service, name, duration_min, price, specialty) FROM stdin;
3	Прием педиатра	30	2200.00	Педиатрия
6	УЗИ	30	2500.00	Диагностика
7	Прием невролога	45	2800.00	Неврология
4	Прием кардиолога	45	3000.00	Кардиолог
1	Первичный прием терапевта	30	2000.00	Терапевт
2	Поворный прием терапевта	30	1500.00	Терапевт
5	Консультация хирурга	60	3500.00	Хирург
\.


--
-- Data for Name: slot; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.slot (id_slot, id_doctor, slot_date, start_time, end_time, status, cabinet) FROM stdin;
6	5	2026-12-15	13:00:00	14:00:00	Свободен	210
1	1	2026-12-15	09:00:00	09:30:00	Свободен	101
3	2	2026-12-15	10:00:00	10:45:00	Занят	211
29	1	2026-12-30	11:25:00	11:55:00	Свободен	101
2	1	2026-12-15	09:30:00	10:00:00	Занят	101
31	19	2026-12-13	09:30:00	10:00:00	Свободен	199
32	19	2026-12-13	10:00:00	10:30:00	Свободен	199
30	19	2026-12-13	09:00:00	09:30:00	Занят	199
33	19	2026-12-26	11:22:00	12:22:00	Занят	199
26	4	2026-12-18	09:40:00	10:25:00	Свободен	324
28	2	2026-12-23	18:00:00	18:45:00	Свободен	211
34	1	2027-01-09	12:30:00	13:30:00	Свободен	101
35	19	2026-12-27	20:20:00	21:20:00	Занят	199
36	5	2026-12-16	11:00:00	12:00:00	Свободен	210
4	4	2026-12-15	11:00:00	11:45:00	Занят	324
5	4	2026-12-15	12:00:00	12:30:00	Занят	324
27	2	2026-12-20	11:00:00	11:45:00	Занят	211
37	3	2026-12-31	11:00:00	11:30:00	Занят	104
\.


--
-- Name: appointment_id_appointment_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.appointment_id_appointment_seq', 24, true);


--
-- Name: audit_log_id_audit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_log_id_audit_seq', 33, true);


--
-- Name: consent_id_consent_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.consent_id_consent_seq', 22, true);


--
-- Name: doctor_id_doctor_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.doctor_id_doctor_seq', 19, true);


--
-- Name: medical_record_id_medical_record_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.medical_record_id_medical_record_seq', 1, true);


--
-- Name: notification_id_notification_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notification_id_notification_seq', 22, true);


--
-- Name: patient_id_patient_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.patient_id_patient_seq', 43, true);


--
-- Name: service_id_service_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.service_id_service_seq', 7, true);


--
-- Name: slot_id_slot_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.slot_id_slot_seq', 37, true);


--
-- Name: appointment appointment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment
    ADD CONSTRAINT appointment_pkey PRIMARY KEY (id_appointment);


--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id_audit);


--
-- Name: consent consent_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consent
    ADD CONSTRAINT consent_pkey PRIMARY KEY (id_consent);


--
-- Name: doctor doctor_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor
    ADD CONSTRAINT doctor_pkey PRIMARY KEY (id_doctor);


--
-- Name: medical_record medical_record_id_appointment_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_record
    ADD CONSTRAINT medical_record_id_appointment_key UNIQUE (id_appointment);


--
-- Name: medical_record medical_record_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_record
    ADD CONSTRAINT medical_record_pkey PRIMARY KEY (id_medical_record);


--
-- Name: notification notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_pkey PRIMARY KEY (id_notification);


--
-- Name: patient patient_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_email_key UNIQUE (email);


--
-- Name: patient patient_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_phone_key UNIQUE (phone);


--
-- Name: patient patient_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT patient_pkey PRIMARY KEY (id_patient);


--
-- Name: service service_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_name_key UNIQUE (name);


--
-- Name: service service_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service
    ADD CONSTRAINT service_pkey PRIMARY KEY (id_service);


--
-- Name: slot slot_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.slot
    ADD CONSTRAINT slot_pkey PRIMARY KEY (id_slot);


--
-- Name: patient uq_patient_policy_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient
    ADD CONSTRAINT uq_patient_policy_number UNIQUE (policy_number);


--
-- Name: slot uq_slot_doctor_datetime; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.slot
    ADD CONSTRAINT uq_slot_doctor_datetime UNIQUE (id_doctor, slot_date, start_time, end_time);


--
-- Name: slot uq_slot_id_doctor; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.slot
    ADD CONSTRAINT uq_slot_id_doctor UNIQUE (id_slot, id_doctor);


--
-- Name: idx_appointment_doctor; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_appointment_doctor ON public.appointment USING btree (id_doctor);


--
-- Name: idx_appointment_patient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_appointment_patient ON public.appointment USING btree (id_patient, status);


--
-- Name: idx_audit_record; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_record ON public.audit_log USING btree (table_name, record_id, action_date DESC);


--
-- Name: idx_consent_patient; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_consent_patient ON public.consent USING btree (id_patient);


--
-- Name: idx_notification_appointment; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notification_appointment ON public.notification USING btree (id_appointment);


--
-- Name: idx_slot_date_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_slot_date_status ON public.slot USING btree (slot_date, status);


--
-- Name: idx_slot_doctor_date_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_slot_doctor_date_status ON public.slot USING btree (id_doctor, slot_date, status);


--
-- Name: uq_appointment_active_slot; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_appointment_active_slot ON public.appointment USING btree (id_slot) WHERE ((status)::text <> 'Отмена'::text);


--
-- Name: appointment appointment_id_doctor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment
    ADD CONSTRAINT appointment_id_doctor_fkey FOREIGN KEY (id_doctor) REFERENCES public.doctor(id_doctor);


--
-- Name: appointment appointment_id_patient_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment
    ADD CONSTRAINT appointment_id_patient_fkey FOREIGN KEY (id_patient) REFERENCES public.patient(id_patient);


--
-- Name: appointment appointment_id_service_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment
    ADD CONSTRAINT appointment_id_service_fkey FOREIGN KEY (id_service) REFERENCES public.service(id_service);


--
-- Name: consent consent_id_patient_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consent
    ADD CONSTRAINT consent_id_patient_fkey FOREIGN KEY (id_patient) REFERENCES public.patient(id_patient);


--
-- Name: appointment fk_appointment_slot_doctor; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment
    ADD CONSTRAINT fk_appointment_slot_doctor FOREIGN KEY (id_slot, id_doctor) REFERENCES public.slot(id_slot, id_doctor);


--
-- Name: medical_record fk_medical_record_appointment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_record
    ADD CONSTRAINT fk_medical_record_appointment FOREIGN KEY (id_appointment) REFERENCES public.appointment(id_appointment);


--
-- Name: notification notification_id_appointment_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_id_appointment_fkey FOREIGN KEY (id_appointment) REFERENCES public.appointment(id_appointment) ON DELETE SET NULL;


--
-- Name: notification notification_id_patient_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_id_patient_fkey FOREIGN KEY (id_patient) REFERENCES public.patient(id_patient);


--
-- Name: slot slot_id_doctor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.slot
    ADD CONSTRAINT slot_id_doctor_fkey FOREIGN KEY (id_doctor) REFERENCES public.doctor(id_doctor);


--
-- PostgreSQL database dump complete
--

\unrestrict qZc759Y176c4ghn3oKShr84jw2K7n4TJGlowMR8rXq8wbiu839NvB0nPr81Rtjv

