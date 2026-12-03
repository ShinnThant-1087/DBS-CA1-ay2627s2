-- Create a new review
CREATE OR REPLACE PROCEDURE create_review(
    IN p_member_id INTEGER,
    IN p_product_id INTEGER,
    IN p_rating INTEGER,
    IN p_review_text TEXT
)
AS $$
DECLARE
    v_existing_count INTEGER;
    v_completed_count INTEGER;
BEGIN
    -- Validate inputs
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5.';
    END IF;

    IF p_review_text IS NULL OR LENGTH(TRIM(p_review_text)) = 0 THEN
        RAISE EXCEPTION 'Review text cannot be empty.';
    END IF;

    -- Verify product exists
    SELECT COUNT(*) INTO v_existing_count
    FROM product
    WHERE id = p_product_id;

    IF v_existing_count = 0 THEN
        RAISE EXCEPTION 'Product does not exist.';
    END IF;

    -- Verify member has ordered this product in a COMPLETED order
    SELECT COUNT(*) INTO v_completed_count
    FROM sale_order s
    JOIN sale_order_item i ON s.id = i.sale_order_id
    WHERE s.member_id = p_member_id
      AND i.product_id = p_product_id
      AND UPPER(s.status) = 'COMPLETED';

    IF v_completed_count = 0 THEN
        RAISE EXCEPTION 'You can only review products from a completed order.';
    END IF;

    -- Prevent duplicate reviews by the same member on the same product
    SELECT COUNT(*) INTO v_existing_count
    FROM reviews
    WHERE member_id = p_member_id
      AND product_id = p_product_id;

    IF v_existing_count > 0 THEN
        RAISE EXCEPTION 'You have already reviewed this product.';
    END IF;

    -- Insert review
    INSERT INTO reviews (member_id, product_id, rating, review_text, last_updated)
    VALUES (p_member_id, p_product_id, p_rating, TRIM(p_review_text), CURRENT_TIMESTAMP);
END;
$$
LANGUAGE plpgsql;

-- Update an existing review
CREATE OR REPLACE PROCEDURE update_review(
    IN p_review_id INTEGER,
    IN p_member_id INTEGER,
    IN p_rating INTEGER,
    IN p_review_text TEXT
)
AS $$
DECLARE
    v_owner_id INTEGER;
BEGIN
    -- Validate inputs
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5.';
    END IF;

    IF p_review_text IS NULL OR LENGTH(TRIM(p_review_text)) = 0 THEN
        RAISE EXCEPTION 'Review text cannot be empty.';
    END IF;

    -- Verify review exists
    SELECT member_id INTO v_owner_id
    FROM reviews
    WHERE id = p_review_id;

    IF v_owner_id IS NULL THEN
        RAISE EXCEPTION 'Review does not exist.';
    END IF;

    IF v_owner_id != p_member_id THEN
        RAISE EXCEPTION 'Access denied: You can only update your own reviews.';
    END IF;

    -- Update review
	UPDATE reviews
    SET rating = p_rating,
        review_text = TRIM(p_review_text),
        last_updated = CURRENT_TIMESTAMP
    WHERE id = p_review_id;
END;
$$
LANGUAGE plpgsql;

-- Delete an existing review
CREATE OR REPLACE PROCEDURE delete_review(
    IN p_member_id INTEGER,
    IN p_review_id INTEGER
)
AS $$
DECLARE
    v_owner_id INTEGER;
BEGIN
    -- Verify review exists and check ownership
    SELECT member_id INTO v_owner_id
    FROM reviews
    WHERE id = p_review_id;

    IF v_owner_id IS NULL THEN
        RAISE EXCEPTION 'Review does not exist.';
    END IF;

    IF v_owner_id != p_member_id THEN
        RAISE EXCEPTION 'Access denied: You can only delete your own reviews.';
    END IF;

    -- Delete the review
    DELETE FROM reviews
    WHERE id = p_review_id;
END;
$$
LANGUAGE plpgsql;

-- Retrieve all reviews of a member
CREATE OR REPLACE FUNCTION get_reviews(
    IN p_member_id INTEGER
)
RETURNS TABLE (
    review_id INTEGER,
    product_id INTEGER,
    product_name VARCHAR(255),
    rating INTEGER,
    review_text TEXT,
    last_updated TIMESTAMP
)
AS $$
DECLARE
    v_member_count INTEGER;
BEGIN
    -- Verify member exists
    SELECT COUNT(*) INTO v_member_count
    FROM member
    WHERE id = p_member_id;

    IF v_member_count = 0 THEN
        RAISE EXCEPTION 'Member does not exist.';
    END IF;

    -- Retrieve all reviews belonging to the member
    RETURN QUERY
    SELECT 
        r.id AS review_id,
        r.product_id,
        p.name AS product_name,
        r.rating,
        r.review_text,
        r.last_updated
    FROM reviews r
    JOIN product p ON r.product_id = p.id
    WHERE r.member_id = p_member_id
    ORDER BY r.last_updated DESC, r.id DESC;
END;
$$
LANGUAGE plpgsql;