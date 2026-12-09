--
-- PostgreSQL database dump
--

\restrict Bh7VQBhDSrf8FWHbn3orYmkMHql1Fbv8BhD7rmSiC3VxjTYi3ZwembyybcyrF6r

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

-- Started on 2026-12-09 11:45:03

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

--
-- TOC entry 248 (class 1255 OID 16591)
-- Name: create_medicine_batch(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.create_medicine_batch() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO medicine_batches (
        purchase_item_id,
        remaining_quantity
    )
    VALUES (
        NEW.purchase_item_id,
        NEW.quantity
    );

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.create_medicine_batch() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 16593)
-- Name: manage_sale_stock(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.manage_sale_stock() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    available_quantity INTEGER;
    medicine_expiry DATE;
    sale_status VARCHAR(20);
BEGIN

    -- INSERT
    IF TG_OP = 'INSERT' THEN

        SELECT status
        INTO sale_status
        FROM sales
        WHERE sale_id = NEW.sale_id;

        IF sale_status <> 'completed' THEN
            RAISE EXCEPTION
                'Cannot add items to a sale that is not completed.';
        END IF;

        SELECT mb.remaining_quantity, pi.expiry_date
        INTO available_quantity, medicine_expiry
        FROM medicine_batches mb
        JOIN purchase_items pi
            ON pi.purchase_item_id = mb.purchase_item_id
        WHERE mb.batch_id = NEW.batch_id
        FOR UPDATE OF mb;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Batch does not exist.';
        END IF;

        IF medicine_expiry < CURRENT_DATE THEN
            RAISE EXCEPTION 'Cannot sell expired medicine.';
        END IF;

        IF available_quantity < NEW.quantity THEN
            RAISE EXCEPTION 'Insufficient stock. Available: %',
                available_quantity;
        END IF;

        UPDATE medicine_batches
        SET remaining_quantity = remaining_quantity - NEW.quantity
        WHERE batch_id = NEW.batch_id;

        RETURN NEW;


    -- UPDATE
    ELSIF TG_OP = 'UPDATE' THEN

        UPDATE medicine_batches
        SET remaining_quantity = remaining_quantity + OLD.quantity
        WHERE batch_id = OLD.batch_id;

        SELECT mb.remaining_quantity, pi.expiry_date
        INTO available_quantity, medicine_expiry
        FROM medicine_batches mb
        JOIN purchase_items pi
            ON pi.purchase_item_id = mb.purchase_item_id
        WHERE mb.batch_id = NEW.batch_id
        FOR UPDATE OF mb;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Batch does not exist.';
        END IF;

        IF medicine_expiry < CURRENT_DATE THEN
            RAISE EXCEPTION 'Cannot sell expired medicine.';
        END IF;

        IF available_quantity < NEW.quantity THEN
            RAISE EXCEPTION 'Insufficient stock. Available: %',
                available_quantity;
        END IF;

        UPDATE medicine_batches
        SET remaining_quantity = remaining_quantity - NEW.quantity
        WHERE batch_id = NEW.batch_id;

        RETURN NEW;


    -- DELETE
    ELSIF TG_OP = 'DELETE' THEN

        UPDATE medicine_batches
        SET remaining_quantity = remaining_quantity + OLD.quantity
        WHERE batch_id = OLD.batch_id;

        RETURN OLD;

    END IF;

    RETURN NULL;
END;
$$;


ALTER FUNCTION public.manage_sale_stock() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 226 (class 1259 OID 16392)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    category_name character varying(100) NOT NULL,
    description text
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16391)
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.categories ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 234 (class 1259 OID 16452)
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    customer_id integer NOT NULL,
    full_name character varying(150) NOT NULL,
    phone character varying(20),
    email character varying(150),
    address text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16451)
-- Name: customers_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.customers ALTER COLUMN customer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customers_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 16437)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id integer NOT NULL,
    full_name character varying(150) NOT NULL,
    phone character varying(20),
    email character varying(150),
    job_title character varying(100),
    hire_date date DEFAULT CURRENT_DATE NOT NULL,
    salary numeric(10,2),
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT employees_salary_check CHECK ((salary >= (0)::numeric))
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16436)
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.employees ALTER COLUMN employee_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.employees_employee_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 240 (class 1259 OID 16521)
-- Name: medicine_batches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medicine_batches (
    batch_id integer NOT NULL,
    purchase_item_id integer NOT NULL,
    remaining_quantity integer NOT NULL,
    received_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT medicine_batches_remaining_quantity_check CHECK ((remaining_quantity >= 0))
);


ALTER TABLE public.medicine_batches OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16404)
-- Name: medicines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medicines (
    medicine_id integer NOT NULL,
    medicine_name character varying(150) NOT NULL,
    category_id integer NOT NULL,
    description text,
    manufacturer character varying(150),
    unit_price numeric(10,2) NOT NULL,
    reorder_level integer DEFAULT 10 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    CONSTRAINT medicines_reorder_level_check CHECK ((reorder_level >= 0)),
    CONSTRAINT medicines_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public.medicines OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16494)
-- Name: purchase_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchase_items (
    purchase_item_id integer NOT NULL,
    purchase_id integer NOT NULL,
    medicine_id integer NOT NULL,
    batch_number character varying(100) NOT NULL,
    expiry_date date NOT NULL,
    quantity integer NOT NULL,
    unit_cost numeric(10,2) NOT NULL,
    CONSTRAINT purchase_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT purchase_items_unit_cost_check CHECK ((unit_cost >= (0)::numeric))
);


ALTER TABLE public.purchase_items OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16595)
-- Name: inventory_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.inventory_view AS
 SELECT m.medicine_id,
    m.medicine_name,
    c.category_name,
    pi.batch_number,
    pi.expiry_date,
    mb.remaining_quantity,
    pi.unit_cost,
    m.unit_price
   FROM (((public.medicines m
     JOIN public.categories c ON ((c.category_id = m.category_id)))
     JOIN public.purchase_items pi ON ((pi.medicine_id = m.medicine_id)))
     JOIN public.medicine_batches mb ON ((mb.purchase_item_id = pi.purchase_item_id)));


ALTER VIEW public.inventory_view OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16520)
-- Name: medicine_batches_batch_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.medicine_batches ALTER COLUMN batch_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.medicine_batches_batch_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 246 (class 1259 OID 16600)
-- Name: medicine_stock_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.medicine_stock_view AS
 SELECT m.medicine_id,
    m.medicine_name,
    m.reorder_level,
    COALESCE(sum(mb.remaining_quantity), (0)::bigint) AS total_stock
   FROM ((public.medicines m
     LEFT JOIN public.purchase_items pi ON ((pi.medicine_id = m.medicine_id)))
     LEFT JOIN public.medicine_batches mb ON ((mb.purchase_item_id = pi.purchase_item_id)))
  GROUP BY m.medicine_id, m.medicine_name, m.reorder_level;


ALTER VIEW public.medicine_stock_view OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16403)
-- Name: medicines_medicine_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.medicines ALTER COLUMN medicine_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.medicines_medicine_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 237 (class 1259 OID 16493)
-- Name: purchase_items_purchase_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.purchase_items ALTER COLUMN purchase_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.purchase_items_purchase_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 16466)
-- Name: purchases; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.purchases (
    purchase_id integer NOT NULL,
    supplier_id integer NOT NULL,
    employee_id integer NOT NULL,
    purchase_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    invoice_number character varying(100),
    status character varying(20) DEFAULT 'completed'::character varying NOT NULL,
    notes text,
    CONSTRAINT purchases_status_check CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE public.purchases OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16465)
-- Name: purchases_purchase_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.purchases ALTER COLUMN purchase_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.purchases_purchase_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 244 (class 1259 OID 16566)
-- Name: sale_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sale_items (
    sale_item_id integer NOT NULL,
    sale_id integer NOT NULL,
    batch_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    discount numeric(10,2) DEFAULT 0 NOT NULL,
    CONSTRAINT sale_items_check CHECK (((discount >= (0)::numeric) AND (discount <= (unit_price * (quantity)::numeric)))),
    CONSTRAINT sale_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT sale_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public.sale_items OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16565)
-- Name: sale_items_sale_item_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.sale_items ALTER COLUMN sale_item_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sale_items_sale_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 242 (class 1259 OID 16540)
-- Name: sales; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales (
    sale_id integer NOT NULL,
    customer_id integer,
    employee_id integer NOT NULL,
    sale_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    payment_method character varying(20) DEFAULT 'cash'::character varying NOT NULL,
    status character varying(20) DEFAULT 'completed'::character varying NOT NULL,
    CONSTRAINT sales_payment_method_check CHECK (((payment_method)::text = ANY ((ARRAY['cash'::character varying, 'card'::character varying, 'wallet'::character varying])::text[]))),
    CONSTRAINT sales_status_check CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'completed'::character varying, 'cancelled'::character varying])::text[])))
);


ALTER TABLE public.sales OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16539)
-- Name: sales_sale_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.sales ALTER COLUMN sale_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sales_sale_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 247 (class 1259 OID 16605)
-- Name: sales_summary_view; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.sales_summary_view AS
 SELECT s.sale_id,
    s.sale_date,
    e.full_name AS employee_name,
    c.full_name AS customer_name,
    sum((((si.quantity)::numeric * si.unit_price) - si.discount)) AS total_amount
   FROM (((public.sales s
     JOIN public.employees e ON ((e.employee_id = s.employee_id)))
     LEFT JOIN public.customers c ON ((c.customer_id = s.customer_id)))
     JOIN public.sale_items si ON ((si.sale_id = s.sale_id)))
  WHERE ((s.status)::text = 'completed'::text)
  GROUP BY s.sale_id, s.sale_date, e.full_name, c.full_name;


ALTER VIEW public.sales_summary_view OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16427)
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    supplier_id integer NOT NULL,
    supplier_name character varying(150) NOT NULL,
    phone character varying(20),
    email character varying(150),
    address text
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16426)
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.suppliers ALTER COLUMN supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.suppliers_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5195 (class 0 OID 16392)
-- Dependencies: 226
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (category_id, category_name, description) FROM stdin;
1	Painkillers	Medicines used to relieve pain
2	Antibiotics	Medicines used to treat bacterial infections
\.


--
-- TOC entry 5203 (class 0 OID 16452)
-- Dependencies: 234
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (customer_id, full_name, phone, email, address, created_at) FROM stdin;
1	Mohamed Ali	01212345678	mohamed@example.com	Cairo, Egypt	2026-12-08 21:50:19.60809
\.


--
-- TOC entry 5201 (class 0 OID 16437)
-- Dependencies: 232
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (employee_id, full_name, phone, email, job_title, hire_date, salary, is_active) FROM stdin;
1	Ahmed Mohamed	01112345678	ahmed@example.com	Pharmacist	2026-12-08	8000.00	t
\.


--
-- TOC entry 5209 (class 0 OID 16521)
-- Dependencies: 240
-- Data for Name: medicine_batches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medicine_batches (batch_id, purchase_item_id, remaining_quantity, received_at) FROM stdin;
1	1	100	2026-12-08 21:50:28.389582
\.


--
-- TOC entry 5197 (class 0 OID 16404)
-- Dependencies: 228
-- Data for Name: medicines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medicines (medicine_id, medicine_name, category_id, description, manufacturer, unit_price, reorder_level, is_active) FROM stdin;
1	Panadol	1	Pain relief medicine	GSK	25.00	10	t
2	Augmentin	2	Antibiotic medicine	GSK	85.00	5	t
\.


--
-- TOC entry 5207 (class 0 OID 16494)
-- Dependencies: 238
-- Data for Name: purchase_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_items (purchase_item_id, purchase_id, medicine_id, batch_number, expiry_date, quantity, unit_cost) FROM stdin;
1	1	1	PAN-BATCH-001	2028-12-01	100	15.00
\.


--
-- TOC entry 5205 (class 0 OID 16466)
-- Dependencies: 236
-- Data for Name: purchases; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchases (purchase_id, supplier_id, employee_id, purchase_date, invoice_number, status, notes) FROM stdin;
1	1	1	2026-12-08 21:50:28.389582	INV-001	completed	\N
\.


--
-- TOC entry 5213 (class 0 OID 16566)
-- Dependencies: 244
-- Data for Name: sale_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sale_items (sale_item_id, sale_id, batch_id, quantity, unit_price, discount) FROM stdin;
\.


--
-- TOC entry 5211 (class 0 OID 16540)
-- Dependencies: 242
-- Data for Name: sales; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales (sale_id, customer_id, employee_id, sale_date, payment_method, status) FROM stdin;
1	1	1	2026-12-08 21:50:48.650493	cash	completed
\.


--
-- TOC entry 5199 (class 0 OID 16427)
-- Dependencies: 230
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.suppliers (supplier_id, supplier_name, phone, email, address) FROM stdin;
1	ABC Medical Supplies	01012345678	abc@example.com	Cairo, Egypt
\.


--
-- TOC entry 5219 (class 0 OID 0)
-- Dependencies: 225
-- Name: categories_category_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categories_category_id_seq', 2, true);


--
-- TOC entry 5220 (class 0 OID 0)
-- Dependencies: 233
-- Name: customers_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.customers_customer_id_seq', 1, true);


--
-- TOC entry 5221 (class 0 OID 0)
-- Dependencies: 231
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.employees_employee_id_seq', 1, true);


--
-- TOC entry 5222 (class 0 OID 0)
-- Dependencies: 239
-- Name: medicine_batches_batch_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.medicine_batches_batch_id_seq', 1, true);


--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 227
-- Name: medicines_medicine_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.medicines_medicine_id_seq', 2, true);


--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 237
-- Name: purchase_items_purchase_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchase_items_purchase_item_id_seq', 1, true);


--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 235
-- Name: purchases_purchase_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchases_purchase_id_seq', 1, true);


--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 243
-- Name: sale_items_sale_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sale_items_sale_item_id_seq', 2, true);


--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 241
-- Name: sales_sale_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.sales_sale_id_seq', 1, true);


--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 229
-- Name: suppliers_supplier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.suppliers_supplier_id_seq', 1, true);


--
-- TOC entry 4985 (class 2606 OID 16402)
-- Name: categories categories_category_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_category_name_key UNIQUE (category_name);


--
-- TOC entry 4987 (class 2606 OID 16400)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- TOC entry 4999 (class 2606 OID 16464)
-- Name: customers customers_phone_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_phone_key UNIQUE (phone);


--
-- TOC entry 5001 (class 2606 OID 16462)
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- TOC entry 4995 (class 2606 OID 16450)
-- Name: employees employees_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_email_key UNIQUE (email);


--
-- TOC entry 4997 (class 2606 OID 16448)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- TOC entry 5015 (class 2606 OID 16531)
-- Name: medicine_batches medicine_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medicine_batches
    ADD CONSTRAINT medicine_batches_pkey PRIMARY KEY (batch_id);


--
-- TOC entry 5017 (class 2606 OID 16533)
-- Name: medicine_batches medicine_batches_purchase_item_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medicine_batches
    ADD CONSTRAINT medicine_batches_purchase_item_id_key UNIQUE (purchase_item_id);


--
-- TOC entry 4991 (class 2606 OID 16420)
-- Name: medicines medicines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT medicines_pkey PRIMARY KEY (medicine_id);


--
-- TOC entry 5011 (class 2606 OID 16507)
-- Name: purchase_items purchase_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT purchase_items_pkey PRIMARY KEY (purchase_item_id);


--
-- TOC entry 5005 (class 2606 OID 16482)
-- Name: purchases purchases_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_invoice_number_key UNIQUE (invoice_number);


--
-- TOC entry 5007 (class 2606 OID 16480)
-- Name: purchases purchases_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_pkey PRIMARY KEY (purchase_id);


--
-- TOC entry 5025 (class 2606 OID 16580)
-- Name: sale_items sale_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT sale_items_pkey PRIMARY KEY (sale_item_id);


--
-- TOC entry 5021 (class 2606 OID 16554)
-- Name: sales sales_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_pkey PRIMARY KEY (sale_id);


--
-- TOC entry 4993 (class 2606 OID 16435)
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (supplier_id);


--
-- TOC entry 5013 (class 2606 OID 16509)
-- Name: purchase_items uq_purchase_batch; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT uq_purchase_batch UNIQUE (medicine_id, batch_number);


--
-- TOC entry 5008 (class 1259 OID 16615)
-- Name: idx_batch_expiry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_batch_expiry ON public.purchase_items USING btree (expiry_date);


--
-- TOC entry 4988 (class 1259 OID 16611)
-- Name: idx_medicines_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_medicines_category ON public.medicines USING btree (category_id);


--
-- TOC entry 4989 (class 1259 OID 16610)
-- Name: idx_medicines_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_medicines_name ON public.medicines USING btree (medicine_name);


--
-- TOC entry 5002 (class 1259 OID 16612)
-- Name: idx_purchase_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_purchase_date ON public.purchases USING btree (purchase_date);


--
-- TOC entry 5009 (class 1259 OID 16614)
-- Name: idx_purchase_items_medicine; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_purchase_items_medicine ON public.purchase_items USING btree (medicine_id);


--
-- TOC entry 5003 (class 1259 OID 16613)
-- Name: idx_purchase_supplier; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_purchase_supplier ON public.purchases USING btree (supplier_id);


--
-- TOC entry 5022 (class 1259 OID 16619)
-- Name: idx_sale_items_batch; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sale_items_batch ON public.sale_items USING btree (batch_id);


--
-- TOC entry 5023 (class 1259 OID 16618)
-- Name: idx_sale_items_sale; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sale_items_sale ON public.sale_items USING btree (sale_id);


--
-- TOC entry 5018 (class 1259 OID 16616)
-- Name: idx_sales_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sales_date ON public.sales USING btree (sale_date);


--
-- TOC entry 5019 (class 1259 OID 16617)
-- Name: idx_sales_employee; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sales_employee ON public.sales USING btree (employee_id);


--
-- TOC entry 5036 (class 2620 OID 16592)
-- Name: purchase_items trg_create_medicine_batch; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_create_medicine_batch AFTER INSERT ON public.purchase_items FOR EACH ROW EXECUTE FUNCTION public.create_medicine_batch();


--
-- TOC entry 5037 (class 2620 OID 16594)
-- Name: sale_items trg_manage_sale_stock; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_manage_sale_stock BEFORE INSERT OR DELETE OR UPDATE ON public.sale_items FOR EACH ROW EXECUTE FUNCTION public.manage_sale_stock();


--
-- TOC entry 5031 (class 2606 OID 16534)
-- Name: medicine_batches fk_batch_purchase_item; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medicine_batches
    ADD CONSTRAINT fk_batch_purchase_item FOREIGN KEY (purchase_item_id) REFERENCES public.purchase_items(purchase_item_id);


--
-- TOC entry 5026 (class 2606 OID 16421)
-- Name: medicines fk_medicine_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT fk_medicine_category FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 5027 (class 2606 OID 16488)
-- Name: purchases fk_purchase_employee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT fk_purchase_employee FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 5029 (class 2606 OID 16515)
-- Name: purchase_items fk_purchase_item_medicine; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT fk_purchase_item_medicine FOREIGN KEY (medicine_id) REFERENCES public.medicines(medicine_id);


--
-- TOC entry 5030 (class 2606 OID 16510)
-- Name: purchase_items fk_purchase_item_purchase; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT fk_purchase_item_purchase FOREIGN KEY (purchase_id) REFERENCES public.purchases(purchase_id);


--
-- TOC entry 5028 (class 2606 OID 16483)
-- Name: purchases fk_purchase_supplier; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT fk_purchase_supplier FOREIGN KEY (supplier_id) REFERENCES public.suppliers(supplier_id);


--
-- TOC entry 5032 (class 2606 OID 16555)
-- Name: sales fk_sale_customer; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT fk_sale_customer FOREIGN KEY (customer_id) REFERENCES public.customers(customer_id);


--
-- TOC entry 5033 (class 2606 OID 16560)
-- Name: sales fk_sale_employee; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT fk_sale_employee FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 5034 (class 2606 OID 16586)
-- Name: sale_items fk_sale_item_batch; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT fk_sale_item_batch FOREIGN KEY (batch_id) REFERENCES public.medicine_batches(batch_id);


--
-- TOC entry 5035 (class 2606 OID 16581)
-- Name: sale_items fk_sale_item_sale; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT fk_sale_item_sale FOREIGN KEY (sale_id) REFERENCES public.sales(sale_id);


-- Completed on 2026-12-09 11:45:04

--
-- PostgreSQL database dump complete
--

\unrestrict Bh7VQBhDSrf8FWHbn3orYmkMHql1Fbv8BhD7rmSiC3VxjTYi3ZwembyybcyrF6r

