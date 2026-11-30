-- DrinkHub v0.3 | Run after DrinkHubDatabase.sql in a fresh development database.
BEGIN;
SET LOCAL search_path = drinkhub, public, pg_catalog;
SET LOCAL TIME ZONE 'UTC';

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM store_setting) OR EXISTS (SELECT 1 FROM staff_account)
        OR EXISTS (SELECT 1 FROM category) OR EXISTS (SELECT 1 FROM customer_order) THEN
        RAISE EXCEPTION 'DrinkHub demo requires an unseeded schema';
    END IF;
END;
$$;

INSERT INTO staff_account (username, password_hash, full_name, role)
VALUES
    ('admin.drinkhup@gmail.com', '$2a$12$H.HhIDqgoNo/fEtqRSijveDfjXPuVY5ueiAYCYaeTfGXQpxulzAly', 'Quản trị Demo', 'ADMIN'),
    ('staff.drinkhup@gmail.com', '$2a$12$XkVeHvY.NdMsVsS0d1uK6.5SQTQstruPqElPJ3NwfUcYUxsrvYday', 'Nhân viên Demo', 'STAFF');

INSERT INTO store_setting (name, address, phone)
VALUES ('DrinkHub Demo', '123 Đường Demo, TP. Hồ Chí Minh (địa chỉ mẫu)', '+84000000000');

INSERT INTO category (name, display_order)
VALUES ('Cà phê', 1), ('Trà', 2), ('Trà sữa', 3), ('Nước trái cây', 4);

INSERT INTO sugar_level (percent, label, display_order)
VALUES (0, '0%', 1), (30, '30%', 2), (50, '50%', 3), (70, '70%', 4), (100, '100%', 5);
INSERT INTO ice_level (code, label, display_order)
VALUES ('NONE', 'Không đá', 1), ('LESS', 'Ít đá', 2), ('NORMAL', 'Vừa đá', 3);

CREATE TEMP TABLE demo_menu (
    key text PRIMARY KEY, category_name text NOT NULL, name text NOT NULL UNIQUE,
    description text NOT NULL, temperature drink_temperature NOT NULL,
    has_coffee boolean, has_milk boolean, available boolean NOT NULL,
    visible boolean NOT NULL, customizable_sugar boolean NOT NULL,
    base_price integer NOT NULL, position integer NOT NULL
) ON COMMIT DROP;

INSERT INTO demo_menu VALUES
    ('black', 'Cà phê', 'Cà phê đen', 'Cà phê rang đậm, hậu vị nhẹ.', 'BOTH', true, false, true, true, true, 29000, 1),
    ('milk_coffee', 'Cà phê', 'Cà phê sữa', 'Cà phê phin và sữa đặc.', 'BOTH', true, true, true, true, true, 35000, 2),
    ('bac_xiu', 'Cà phê', 'Bạc xỉu', 'Sữa béo với một lớp cà phê.', 'COLD', true, true, true, true, true, 39000, 3),
    ('americano', 'Cà phê', 'Americano', 'Espresso pha với nước.', 'HOT', true, false, true, true, false, 34000, 4),
    ('peach', 'Trà', 'Trà đào cam sả', 'Trà đen, đào, cam và sả.', 'COLD', false, false, true, true, true, 42000, 1),
    ('lychee', 'Trà', 'Trà vải', 'Trà lài và vải.', 'COLD', false, false, true, true, true, 39000, 2),
    ('lemon_tea', 'Trà', 'Trà chanh', 'Trà đen với chanh tươi.', 'COLD', false, false, true, true, true, 29000, 3),
    ('ginger', 'Trà', 'Trà gừng mật ong', 'Trà gừng nóng và mật ong.', 'HOT', false, false, true, true, false, 35000, 4),
    ('hidden_tea', 'Trà', 'Trà đào thử nghiệm', 'Công thức mẫu đang ẩn.', 'COLD', false, false, true, false, true, 45000, 5),
    ('classic', 'Trà sữa', 'Trà sữa truyền thống', 'Trà đen và sữa.', 'COLD', false, true, true, true, true, 39000, 1),
    ('oolong', 'Trà sữa', 'Trà sữa ô long', 'Trà ô long rang nhẹ với sữa.', 'COLD', false, true, true, true, true, 45000, 2),
    ('matcha', 'Trà sữa', 'Matcha sữa', 'Matcha và sữa tươi.', 'BOTH', false, true, true, true, true, 49000, 3),
    ('cocoa', 'Trà sữa', 'Ca cao sữa', 'Ca cao với sữa tươi.', 'BOTH', false, true, true, true, true, 44000, 4),
    ('orange', 'Nước trái cây', 'Nước cam', 'Cam ép tươi.', 'COLD', false, false, true, true, false, 39000, 1),
    ('watermelon', 'Nước trái cây', 'Nước ép dưa hấu', 'Dưa hấu ép lạnh.', 'COLD', false, false, true, true, false, 35000, 2),
    ('pineapple', 'Nước trái cây', 'Nước ép dứa', 'Dứa ép tươi. Món mẫu đang hết.', 'COLD', false, false, false, true, false, 37000, 3),
    ('passion', 'Nước trái cây', 'Chanh dây', 'Chanh dây chua ngọt.', 'COLD', false, false, true, true, true, 36000, 4),
    ('soda', 'Nước trái cây', 'Soda chanh', 'Soda chanh, còn thiếu thuộc tính AI.', 'COLD', false, NULL, true, true, true, 33000, 5);

INSERT INTO product (category_id, name, description, temperature, has_coffee, has_milk,
                     is_available, is_visible, display_order)
SELECT c.id, m.name, m.description, m.temperature, m.has_coffee, m.has_milk,
       m.available, m.visible, m.position
FROM demo_menu m JOIN category c ON c.name = m.category_name;

INSERT INTO product_size (product_id, name, price, display_order, is_default)
SELECT p.id, sizes.label, m.base_price + sizes.surcharge, sizes.position, sizes.position = 1
FROM demo_menu m JOIN product p USING (name)
CROSS JOIN (VALUES ('M', 0, 1), ('L', 8000, 2)) sizes(label, surcharge, position)
WHERE sizes.position = 1 OR m.key NOT IN ('americano', 'ginger');

INSERT INTO product_sugar_level (product_id, sugar_level_id, is_default)
SELECT p.id, s.id, s.percent = 50
FROM demo_menu m JOIN product p USING (name) CROSS JOIN sugar_level s
WHERE m.customizable_sugar;

INSERT INTO product_ice_level (product_id, ice_level_id, is_default)
SELECT p.id, i.id, i.code = 'NORMAL'
FROM product p CROSS JOIN ice_level i WHERE p.temperature IN ('COLD', 'BOTH');

INSERT INTO topping (name, price, is_available, is_active) VALUES
    ('Trân châu đen', 7000, true, true),
    ('Thạch dừa', 6000, true, true),
    ('Thạch vải', 8000, false, true),
    ('Kem sữa', 10000, true, true),
    ('Pudding cũ', 9000, true, false);

INSERT INTO product_topping (product_id, topping_id)
SELECT p.id, t.id FROM product p JOIN category c ON c.id = p.category_id
CROSS JOIN topping t
WHERE (c.name = 'Trà sữa' AND t.name IN ('Trân châu đen', 'Kem sữa', 'Pudding cũ'))
   OR (c.name = 'Trà' AND t.name IN ('Thạch dừa', 'Thạch vải'));

-- Active orders are dated today. Completed and cancelled orders are dated yesterday.
CREATE TEMP TABLE demo_orders ON COMMIT DROP AS
SELECT f.*, fixture.placed_at, fixture.pickup_until,
       '+84' || lpad(f.number::text, 9, '0') AS phone
FROM (VALUES
    (1, 'DH-TEST23', 'NEW'::order_status, 'UNPAID'::payment_status, 1, NULL::cancellation_reason),
    (2, 'DH-TEST24', 'CONFIRMED', 'UNPAID', 2, NULL),
    (3, 'DH-TEST25', 'PREPARING', 'UNPAID', 3, NULL),
    (4, 'DH-TEST26', 'READY', 'UNPAID', 4, NULL),
    (5, 'DH-TEST27', 'READY', 'PAID', 4, NULL),
    (6, 'DH-TEST28', 'COMPLETED', 'PAID', 5, NULL),
    (7, 'DH-TEST29', 'CANCELLED', 'UNPAID', 1, 'CUSTOMER_REQUEST'),
    (8, 'DH-TEST32', 'CANCELLED', 'UNPAID', 4, 'NO_SHOW')
) f(number, code, status, paid, progress, cancellation)
CROSS JOIN LATERAL (
    SELECT (CASE WHEN f.status IN ('COMPLETED', 'CANCELLED') THEN sample.day + time '10:00'
                 ELSE greatest(sample.day + s.open_time,
                               least(sample.local_now - interval '15 minutes',
                                     sample.day + s.close_time - interval '30 minutes'))
            END) AT TIME ZONE s.timezone AS placed_at,
           (sample.day + s.close_time + interval '30 minutes') AT TIME ZONE s.timezone AS pickup_until
    FROM store_setting s
    CROSS JOIN LATERAL (
        SELECT now() AT TIME ZONE s.timezone AS local_now,
               (now() AT TIME ZONE s.timezone)::date
                   - (f.status IN ('COMPLETED', 'CANCELLED'))::int AS day
    ) sample
) fixture;

CREATE TEMP TABLE demo_line_toppings ON COMMIT DROP AS
SELECT f.code, f.line_no, t.id AS topping_id, t.name AS topping_name, t.price AS topping_price
FROM (VALUES
    ('DH-TEST24', 1, 'Thạch dừa'),
    ('DH-TEST25', 1, 'Trân châu đen'),
    ('DH-TEST25', 1, 'Kem sữa'),
    ('DH-TEST27', 1, 'Kem sữa'),
    ('DH-TEST32', 1, 'Trân châu đen')
) f(code, line_no, topping_name)
JOIN topping t ON t.name = f.topping_name;

CREATE TEMP TABLE demo_lines ON COMMIT DROP AS
SELECT f.code, f.line_no, p.id AS product_id, s.id AS size_id, p.name AS product_name,
       s.name AS size_name, s.price AS size_price, f.temperature, f.sugar_label,
       CASE WHEN f.temperature = 'COLD' THEN 'Vừa đá' END AS ice_label,
       f.quantity, f.note, coalesce(extras.total, 0) AS toppings_total
FROM (VALUES
    ('DH-TEST23', 1, 'black', 'M', 'HOT'::drink_temperature, '30%', 1, NULL::text),
    ('DH-TEST23', 2, 'orange', 'M', 'COLD', NULL, 2, 'Lấy tại quầy cùng cà phê'),
    ('DH-TEST24', 1, 'peach', 'L', 'COLD', '50%', 1, NULL),
    ('DH-TEST25', 1, 'classic', 'M', 'COLD', '30%', 2, NULL),
    ('DH-TEST26', 1, 'ginger', 'M', 'HOT', NULL, 1, NULL),
    ('DH-TEST27', 1, 'matcha', 'M', 'COLD', '50%', 1, NULL),
    ('DH-TEST28', 1, 'milk_coffee', 'L', 'COLD', '30%', 2, NULL),
    ('DH-TEST28', 2, 'watermelon', 'M', 'COLD', NULL, 1, NULL),
    ('DH-TEST29', 1, 'lychee', 'M', 'COLD', '50%', 1, NULL),
    ('DH-TEST32', 1, 'oolong', 'M', 'COLD', '50%', 1, NULL)
) f(code, line_no, product_key, size_label, temperature, sugar_label, quantity, note)
JOIN demo_menu m ON m.key = f.product_key
JOIN product p ON p.name = m.name
JOIN product_size s ON s.product_id = p.id AND s.name = f.size_label
CROSS JOIN LATERAL (
    SELECT sum(t.topping_price) AS total FROM demo_line_toppings t
    WHERE t.code = f.code AND t.line_no = f.line_no
) extras;

INSERT INTO customer_order (
    order_code, customer_name, customer_phone, total_amount, total_quantity,
    status, payment_status, cancel_reason_code, cancel_reason_note, cancelled_by_type,
    cancelled_by_staff_id, cancelled_at, completed_at, ready_at, pickup_until, version,
    created_at, updated_at
)
SELECT d.code, 'Khách Demo ' || d.number, d.phone, cart.amount, cart.quantity,
       d.status, d.paid, d.cancellation,
       CASE d.cancellation WHEN 'CUSTOMER_REQUEST' THEN 'Khách đổi kế hoạch' END,
       CASE d.cancellation WHEN 'CUSTOMER_REQUEST' THEN 'CUSTOMER'::order_actor
                          WHEN 'NO_SHOW' THEN 'STAFF'::order_actor END,
       CASE WHEN d.cancellation = 'NO_SHOW' THEN staff.id END,
       CASE d.cancellation WHEN 'CUSTOMER_REQUEST' THEN d.placed_at + interval '1 minute'
                          WHEN 'NO_SHOW' THEN d.placed_at + interval '45 minutes' END,
       CASE WHEN d.status = 'COMPLETED' THEN d.placed_at + interval '15 minutes' END,
       CASE WHEN d.progress >= 4 THEN d.placed_at + interval '10 minutes' END,
       d.pickup_until, d.progress + (d.paid = 'PAID')::int + (d.cancellation IS NOT NULL)::int,
       d.placed_at,
       d.placed_at + CASE
           WHEN d.cancellation = 'NO_SHOW' THEN interval '45 minutes'
           WHEN d.cancellation IS NOT NULL THEN interval '1 minute'
           WHEN d.status = 'COMPLETED' THEN interval '15 minutes'
           WHEN d.paid = 'PAID' THEN interval '12 minutes'
           WHEN d.progress = 4 THEN interval '10 minutes'
           WHEN d.progress = 3 THEN interval '4 minutes'
           WHEN d.progress = 2 THEN interval '2 minutes'
           ELSE interval '0' END
FROM demo_orders d
CROSS JOIN LATERAL (
    SELECT sum((l.size_price::bigint + l.toppings_total) * l.quantity) AS amount,
           sum(l.quantity) AS quantity
    FROM demo_lines l WHERE l.code = d.code
) cart
JOIN staff_account staff ON staff.username = 'staff.drinkhup@gmail.com';

INSERT INTO order_item (
    order_id, line_no, product_id, product_size_id, product_name, size_name, size_price,
    temperature, sugar_label, ice_label, quantity, item_note, toppings_total
)
SELECT o.id, l.line_no, l.product_id, l.size_id, l.product_name, l.size_name, l.size_price,
       l.temperature, l.sugar_label, l.ice_label, l.quantity, l.note, l.toppings_total
FROM demo_lines l JOIN customer_order o ON o.order_code = l.code;

INSERT INTO order_item_topping (order_item_id, topping_id, topping_name, topping_price)
SELECT i.id, l.topping_id, l.topping_name, l.topping_price FROM demo_line_toppings l
JOIN customer_order o ON o.order_code = l.code
JOIN order_item i ON i.order_id = o.id AND i.line_no = l.line_no;

INSERT INTO order_status_history (order_id, from_status, to_status, actor_type, actor_staff_id, created_at)
SELECT o.id, step.previous, step.next, CASE WHEN step.position = 1 THEN 'CUSTOMER'::order_actor
                                          ELSE 'STAFF'::order_actor END,
       CASE WHEN step.position > 1 THEN staff.id END,
       d.placed_at + step.elapsed
FROM demo_orders d JOIN customer_order o ON o.order_code = d.code
JOIN staff_account staff ON staff.username = 'staff.drinkhup@gmail.com'
CROSS JOIN (VALUES
    (1, NULL::order_status, 'NEW'::order_status, interval '0'),
    (2, 'NEW', 'CONFIRMED', interval '2 minutes'),
    (3, 'CONFIRMED', 'PREPARING', interval '4 minutes'),
    (4, 'PREPARING', 'READY', interval '10 minutes'),
    (5, 'READY', 'COMPLETED', interval '15 minutes')
) step(position, previous, next, elapsed)
WHERE step.position <= d.progress;

INSERT INTO order_status_history (
    order_id, from_status, to_status, actor_type, actor_staff_id, reason_code, reason_note, created_at
)
SELECT id, CASE cancel_reason_code WHEN 'NO_SHOW' THEN 'READY'::order_status ELSE 'NEW'::order_status END,
       'CANCELLED', cancelled_by_type, cancelled_by_staff_id, cancel_reason_code, cancel_reason_note, cancelled_at
FROM customer_order WHERE status = 'CANCELLED';

INSERT INTO payment (order_id, amount, received_by_staff_id, received_at)
SELECT o.id, o.total_amount, s.id, o.created_at + interval '12 minutes'
FROM customer_order o JOIN staff_account s ON s.username = 'staff.drinkhup@gmail.com'
WHERE o.payment_status = 'PAID';

INSERT INTO checkout_attempt (idempotency_key, payload_fingerprint, order_id, created_at)
SELECT 'demo-attempt-' || order_code, encode(sha256(convert_to('fixture:' || order_code, 'UTF8')), 'hex'), id, created_at
FROM customer_order;

-- Expired, revoked sessions exercise history and cleanup without issuing usable session tokens.
INSERT INTO auth_session (staff_account_id, token_hash, scope, created_at, expires_at, revoked_at)
SELECT id, encode(sha256(convert_to(gen_random_uuid()::text, 'UTF8')), 'hex'), 'PASSWORD_CHANGE',
       now() - interval '1 day', now() - interval '16 hours', now() - interval '23 hours'
FROM staff_account WHERE username = 'staff.drinkhup@gmail.com';

INSERT INTO order_lookup_session (order_id, token_hash, created_at, expires_at, revoked_at)
SELECT id, encode(sha256(convert_to(gen_random_uuid()::text, 'UTF8')), 'hex'),
       created_at + interval '20 minutes', created_at + interval '50 minutes', created_at + interval '40 minutes'
FROM customer_order WHERE order_code = 'DH-TEST28';

INSERT INTO audit_log (actor_staff_id, action, entity_type, entity_id, old_value, new_value)
SELECT admin.id, 'ACCOUNT_CREATED', 'staff_account', staff.id, NULL,
       jsonb_build_object('role', staff.role, 'is_active', staff.is_active)
FROM staff_account admin CROSS JOIN staff_account staff
WHERE admin.username = 'admin.drinkhup@gmail.com' AND staff.username = 'staff.drinkhup@gmail.com'
UNION ALL
SELECT admin.id, 'AVAILABILITY_TOGGLED', 'product', p.id, '{"is_available":true}'::jsonb,
       '{"is_available":false}'::jsonb
FROM staff_account admin CROSS JOIN product p
WHERE admin.username = 'admin.drinkhup@gmail.com' AND p.name = 'Nước ép dứa';

INSERT INTO ai_request_log (result_status, result_count, latency_ms, error_code, created_at)
VALUES
    ('SUCCESS', 3, 430, NULL, now() - interval '40 minutes'),
    ('NO_MATCH', 0, 251, NULL, now() - interval '35 minutes'),
    ('NO_CANDIDATES', 0, 17, NULL, now() - interval '30 minutes'),
    ('REPHRASE_REQUIRED', 0, 24, NULL, now() - interval '25 minutes'),
    ('AI_ERROR', 0, 930, 'INVALID_OUTPUT', now() - interval '20 minutes'),
    ('TIMEOUT', 0, 7580, 'DEADLINE_EXCEEDED', now() - interval '15 minutes'),
    ('OUT_OF_SCOPE', 0, 120, NULL, now() - interval '10 minutes'),
    ('OFF_TOPIC', 0, 150, NULL, now() - interval '5 minutes');

DO $$
BEGIN
    IF (SELECT count(*) FROM product) <> 18 OR (SELECT count(*) FROM customer_order) <> 8
        OR (SELECT count(*) FROM payment) <> 2 THEN
        RAISE EXCEPTION 'Unexpected DrinkHub demo row counts';
    END IF;

    IF (SELECT count(DISTINCT result_status) FROM ai_request_log) <> cardinality(enum_range(NULL::ai_result))
        OR NOT EXISTS (
            SELECT 1 FROM order_item i JOIN customer_order o ON o.id = i.order_id
            WHERE o.order_code = 'DH-TEST25' AND i.line_total = 112000
                AND (SELECT count(*) FROM order_item_topping t WHERE t.order_item_id = i.id) = 2
        ) OR EXISTS (
            SELECT 1 FROM customer_order
            WHERE (created_at AT TIME ZONE 'Asia/Ho_Chi_Minh')::date <>
                (now() AT TIME ZONE 'Asia/Ho_Chi_Minh')::date
                - (status IN ('COMPLETED', 'CANCELLED'))::int
        ) THEN
        RAISE EXCEPTION 'DrinkHub demo coverage is incomplete';
    END IF;

    IF EXISTS (
        SELECT 1 FROM customer_order o
        CROSS JOIN LATERAL (
            SELECT sum(i.line_total) AS amount, sum(i.quantity) AS quantity
            FROM order_item i WHERE i.order_id = o.id
        ) cart
        WHERE cart.amount IS DISTINCT FROM o.total_amount OR cart.quantity IS DISTINCT FROM o.total_quantity
           OR o.status IS DISTINCT FROM (
               SELECT h.to_status FROM order_status_history h WHERE h.order_id = o.id
               ORDER BY h.created_at DESC, h.id DESC LIMIT 1
           )
    ) THEN
        RAISE EXCEPTION 'DrinkHub demo totals or history are inconsistent';
    END IF;

    IF EXISTS (
        SELECT 1 FROM order_item i WHERE i.toppings_total <> coalesce(
            (SELECT sum(t.topping_price) FROM order_item_topping t WHERE t.order_item_id = i.id), 0
        )
    ) OR EXISTS (
        SELECT 1 FROM product p WHERE
            (SELECT count(*) FROM product_size s WHERE s.product_id = p.id AND s.is_default) <> 1
            OR (SELECT count(*) FROM product_ice_level i WHERE i.product_id = p.id AND i.is_default)
                 <> (p.temperature IN ('COLD', 'BOTH'))::int
    ) THEN
        RAISE EXCEPTION 'DrinkHub demo configuration is inconsistent';
    END IF;
END;
$$;

COMMIT;
