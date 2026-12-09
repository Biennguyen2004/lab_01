-- Lab 1: tự hoàn thiện DDL theo business requirements và data contract.
-- Viết CREATE SCHEMA core, CREATE TABLE cho 6 entity, PK/FK/CHECK/UNIQUE,
-- index, và các câu SELECT kiểm chứng. Không nạp seed data ở Lab 1.


CREATE SCHEMA IF NOT EXISTS core;

CREATE TABLE core.categories (
  category_id        VARCHAR(10) PRIMARY KEY,
  category_name      VARCHAR(50) NOT NULL,
  parent_category_id VARCHAR(10) REFERENCES core.categories(category_id),
  created_at         TIMESTAMPTZ NOT NULL,
  updated_at         TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.customers (
  customer_id      VARCHAR(12) PRIMARY KEY,
  full_name        VARCHAR(100) NOT NULL,
  email            VARCHAR(100) NOT NULL UNIQUE,
  phone            VARCHAR(20),
  city             VARCHAR(50),
  customer_segment VARCHAR(20) NOT NULL CHECK (customer_segment IN ('Standard','Silver','Gold','Platinum')),
  status           VARCHAR(20) NOT NULL CHECK (status IN ('active','inactive')),
  source_system    VARCHAR(30) NOT NULL,
  created_at       TIMESTAMPTZ NOT NULL,
  updated_at       TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.products (
  product_id    VARCHAR(12) PRIMARY KEY,
  category_id   VARCHAR(10) NOT NULL REFERENCES core.categories(category_id),
  product_name  VARCHAR(100) NOT NULL,
  unit_price    NUMERIC(14,2) NOT NULL CHECK (unit_price >= 0),
  cost_price    NUMERIC(14,2) NOT NULL CHECK (cost_price >= 0),
  status        VARCHAR(20) NOT NULL CHECK (status IN ('active','inactive','discontinued')),
  source_system VARCHAR(30) NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL,
  updated_at    TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.orders (
  order_id      VARCHAR(12) PRIMARY KEY,
  customer_id   VARCHAR(12) NOT NULL REFERENCES core.customers(customer_id),
  order_date    TIMESTAMPTZ NOT NULL,
  status        VARCHAR(20) NOT NULL CHECK (status IN ('pending','confirmed','shipped','completed','cancelled')),
  shipping_city VARCHAR(50),
  channel       VARCHAR(20) NOT NULL CHECK (channel IN ('web','mobile_app','social')),
  order_total   NUMERIC(14,2) NOT NULL CHECK (order_total >= 0),
  source_system VARCHAR(30) NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL,
  updated_at    TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.order_items (
  order_item_id   VARCHAR(15) PRIMARY KEY,
  order_id        VARCHAR(12) NOT NULL REFERENCES core.orders(order_id),
  product_id      VARCHAR(12) NOT NULL REFERENCES core.products(product_id),
  quantity        INT NOT NULL CHECK (quantity > 0),
  unit_price      NUMERIC(14,2) NOT NULL CHECK (unit_price >= 0),
  discount_amount NUMERIC(14,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
  source_system   VARCHAR(30) NOT NULL,
  created_at      TIMESTAMPTZ NOT NULL,
  updated_at      TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.payments (
  payment_id     VARCHAR(12) PRIMARY KEY,
  order_id       VARCHAR(12) NOT NULL REFERENCES core.orders(order_id),
  payment_date   TIMESTAMPTZ NOT NULL,
  payment_method VARCHAR(20) NOT NULL CHECK (payment_method IN ('cash','card','bank_transfer','e_wallet')),
  payment_status VARCHAR(20) NOT NULL CHECK (payment_status IN ('success','failed','pending','refunded')),
  amount         NUMERIC(14,2) NOT NULL CHECK (amount >= 0),
  source_system  VARCHAR(30) NOT NULL,
  created_at     TIMESTAMPTZ NOT NULL,
  updated_at     TIMESTAMPTZ NOT NULL
);

CREATE INDEX ON core.orders(customer_id);
CREATE INDEX ON core.order_items(order_id);
CREATE INDEX ON core.order_items(product_id);
CREATE INDEX ON core.payments(order_id);