-- DrinkHub | PostgreSQL 17 | Upgrade schema installed by v0.2 to v0.3.
-- Run once in the existing drinkhub database. No data is reseeded.
BEGIN;
SET LOCAL search_path = drinkhub, pg_catalog;
SET LOCAL lock_timeout = '5s';

ALTER TABLE staff_account
    DROP CONSTRAINT staff_account_username_check,
    DROP CONSTRAINT staff_account_full_name_check;

ALTER TABLE store_setting
    DROP CONSTRAINT store_setting_name_check,
    DROP CONSTRAINT store_setting_address_check,
    DROP CONSTRAINT store_setting_phone_check,
    DROP CONSTRAINT store_setting_timezone_check;

ALTER TABLE category
    DROP CONSTRAINT category_name_check;

ALTER TABLE product
    DROP CONSTRAINT product_name_check;

ALTER TABLE product_size
    DROP CONSTRAINT product_size_name_check,
    DROP CONSTRAINT product_size_display_order_check,
    ADD CONSTRAINT product_size_display_order_check CHECK (display_order > 0);

ALTER TABLE sugar_level
    DROP CONSTRAINT sugar_level_percent_check,
    ADD CONSTRAINT sugar_level_percent_check CHECK (percent BETWEEN 0 AND 100);

ALTER TABLE ice_level
    DROP CONSTRAINT ice_level_code_check;

ALTER TABLE topping
    DROP CONSTRAINT topping_name_check;

ALTER TABLE customer_order
    DROP CONSTRAINT customer_order_order_code_check,
    DROP CONSTRAINT customer_order_customer_name_check,
    DROP CONSTRAINT customer_order_customer_phone_check,
    DROP CONSTRAINT customer_order_total_quantity_check,
    DROP CONSTRAINT customer_order_check11,
    DROP CONSTRAINT customer_order_check13,
    DROP CONSTRAINT customer_order_check14,
    ADD CONSTRAINT customer_order_total_quantity_check CHECK (total_quantity > 0);

ALTER TABLE order_item
    DROP CONSTRAINT order_item_line_no_check,
    DROP CONSTRAINT order_item_quantity_check,
    ADD CONSTRAINT order_item_line_no_check CHECK (line_no > 0),
    ADD CONSTRAINT order_item_quantity_check CHECK (quantity > 0);

ALTER TABLE order_status_history
    DROP CONSTRAINT order_status_history_check3;

ALTER TABLE payment
    DROP CONSTRAINT payment_method_check;

ALTER TABLE ai_request_log
    DROP CONSTRAINT ai_request_log_result_count_check,
    ADD CONSTRAINT ai_request_log_result_count_check CHECK (result_count >= 0);

ALTER TABLE checkout_attempt
    DROP CONSTRAINT checkout_attempt_idempotency_key_check,
    DROP CONSTRAINT checkout_attempt_payload_fingerprint_check;

ALTER TABLE customer_order
    RENAME CONSTRAINT customer_order_check12 TO customer_order_cancel_note_check;

-- Keep timestamps consistent for both API writes and direct SQL updates.
CREATE FUNCTION touch_updated_at() RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := statement_timestamp();
    RETURN NEW;
END;
$$;

CREATE TRIGGER staff_account_touch_updated_at
BEFORE UPDATE ON staff_account FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TRIGGER store_setting_touch_updated_at
BEFORE UPDATE ON store_setting FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TRIGGER category_touch_updated_at
BEFORE UPDATE ON category FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TRIGGER product_touch_updated_at
BEFORE UPDATE ON product FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TRIGGER topping_touch_updated_at
BEFORE UPDATE ON topping FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE TRIGGER customer_order_touch_updated_at
BEFORE UPDATE ON customer_order FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

CREATE OR REPLACE FUNCTION enforce_payment_integrity() RETURNS trigger
LANGUAGE plpgsql
SET search_path = drinkhub, pg_catalog
AS $$
DECLARE
    affected_ids bigint[];
    affected_id bigint;
    current_order customer_order%ROWTYPE;
    receipt payment%ROWTYPE;
BEGIN
    IF TG_TABLE_NAME = 'customer_order' AND TG_OP = 'UPDATE' THEN
        IF OLD.payment_status = 'PAID' AND NEW.total_amount IS DISTINCT FROM OLD.total_amount THEN
            RAISE EXCEPTION 'Paid amount cannot change for order %', OLD.id USING ERRCODE = '23514';
        END IF;
    END IF;

    IF TG_TABLE_NAME = 'payment' THEN
        affected_ids := CASE TG_OP WHEN 'INSERT' THEN ARRAY[NEW.order_id]
            WHEN 'DELETE' THEN ARRAY[OLD.order_id] ELSE ARRAY[OLD.order_id, NEW.order_id] END;
    ELSE
        affected_ids := ARRAY[NEW.id];
    END IF;

    FOREACH affected_id IN ARRAY affected_ids LOOP
        SELECT * INTO current_order FROM customer_order WHERE id = affected_id FOR UPDATE;
        IF NOT FOUND THEN
            CONTINUE;
        END IF;
        SELECT * INTO receipt FROM payment WHERE order_id = affected_id;
        IF (current_order.payment_status = 'PAID') <> (receipt.id IS NOT NULL)
            OR (receipt.id IS NOT NULL AND (
                receipt.amount <> current_order.total_amount
                OR receipt.received_at < current_order.ready_at
                OR receipt.received_at > current_order.completed_at
            )) THEN
            RAISE EXCEPTION 'Inconsistent payment for order %', affected_id USING ERRCODE = '23514';
        END IF;
    END LOOP;
    RETURN NULL;
END;
$$;

COMMIT;
