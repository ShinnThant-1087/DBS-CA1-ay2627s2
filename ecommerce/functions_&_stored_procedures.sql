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

-- Create a new comment
CREATE OR REPLACE PROCEDURE create_comment(
    IN p_review_id INTEGER,
    IN p_member_id INTEGER,
    IN p_og_comment_id INTEGER,
    IN p_comment_text TEXT
)
AS $$
DECLARE
    v_author_id INTEGER;
    v_parent_review_id INTEGER;
BEGIN
    -- Validate inputs
    IF p_comment_text IS NULL OR LENGTH(TRIM(p_comment_text)) = 0 THEN
        RAISE EXCEPTION 'Comment text cannot be empty.';
    END IF;

    -- Verify review exists
    SELECT r.member_id INTO v_author_id
    FROM reviews r
    WHERE r.id = p_review_id;

    IF v_author_id IS NULL THEN
        RAISE EXCEPTION 'Review does not exist.';
    END IF;

    IF p_og_comment_id IS NULL THEN
        -- Top-level comment: review author cannot comment on their own review
        IF p_member_id = v_author_id THEN
            RAISE EXCEPTION 'Review authors cannot post top-level comments on their own reviews.';
        END IF;
    ELSE
        -- Reply: parent comment must exist and belong to the same review
        SELECT review_id INTO v_parent_review_id
        FROM comments
        WHERE id = p_og_comment_id;

        IF v_parent_review_id IS NULL THEN
            RAISE EXCEPTION 'Parent comment does not exist.';
        END IF;

        IF v_parent_review_id != p_review_id THEN
            RAISE EXCEPTION 'Parent comment does not belong to this review.';
        END IF;
    END IF;

    -- Insert comment
    INSERT INTO comments (review_id, member_id, og_comment_id, comment_text, created_at)
    VALUES (p_review_id, p_member_id, p_og_comment_id, TRIM(p_comment_text), CURRENT_TIMESTAMP);
END;
$$
LANGUAGE plpgsql;

-- Retrieve all comments of a review
CREATE OR REPLACE FUNCTION get_comments(
    IN p_review_id INTEGER
)
RETURNS TABLE (
    comment_id INTEGER,
    review_id INTEGER,
    member_id INTEGER,
    username VARCHAR(50),
    og_comment_id INTEGER,
    comment_text TEXT,
    created_at TIMESTAMP
)
AS $$
DECLARE
    v_existing_count INTEGER;
BEGIN
    -- Verify review exists
    SELECT COUNT(*) INTO v_existing_count
    FROM reviews
    WHERE id = p_review_id;

    IF v_existing_count = 0 THEN
        RAISE EXCEPTION 'Review does not exist.';
    END IF;

    -- Retrieve all comments for the review in chronological order
    RETURN QUERY
    SELECT 
        c.id AS comment_id,
        c.review_id,
        c.member_id,
        m.username,
        c.og_comment_id,
        c.comment_text,
        c.created_at
    FROM comments c
    JOIN member m ON c.member_id = m.id
    WHERE c.review_id = p_review_id
    ORDER BY c.created_at DESC, c.id ASC;
END;
$$
LANGUAGE plpgsql;

--- Delete an existing comment
CREATE OR REPLACE PROCEDURE delete_comment(
    IN p_member_id INTEGER,
    IN p_comment_id INTEGER
)
AS $$
DECLARE
    v_owner_id INTEGER;
BEGIN
    -- Verify comment exists and check ownership
    SELECT member_id INTO v_owner_id
    FROM comments
    WHERE id = p_comment_id;

    IF v_owner_id IS NULL THEN
        RAISE EXCEPTION 'Comment does not exist.';
    END IF;

    IF v_owner_id != p_member_id THEN
        RAISE EXCEPTION 'Access denied: You can only delete your own comments.';
    END IF;

    -- Delete the comment
    DELETE FROM comments
    WHERE id = p_comment_id;
END;
$$
LANGUAGE plpgsql;

-- Retrieve sale order summary with optional filters
DROP FUNCTION IF EXISTS get_sale_order_summary(DATE, DATE, VARCHAR, CHAR, VARCHAR, VARCHAR);

CREATE OR REPLACE FUNCTION get_sale_order_summary(
    p_start_date   DATE,
    p_end_date     DATE,
    p_status       VARCHAR(10),
    p_gender       CHAR(1),
    p_product_type VARCHAR(50),
    p_sort_by      VARCHAR(20)
)
RETURNS TABLE (
    status          VARCHAR(10),
    gender          CHAR(1),
    product_type    VARCHAR(50),
    total_orders    BIGINT,
    total_items     NUMERIC,
    total_revenue   NUMERIC,
    latest_order_dt TIMESTAMP
)
AS $$
BEGIN
    RETURN QUERY
    SELECT
        so.status,
        m.gender,
        p.product_type,
        COUNT(DISTINCT so.id)             AS total_orders,
        SUM(soi.quantity)                 AS total_items,
        SUM(soi.quantity * p.unit_price)  AS total_revenue,
        MAX(so.order_datetime)            AS latest_order_dt
    FROM sale_order so
    JOIN member m            ON m.id = so.member_id
    JOIN sale_order_item soi ON soi.sale_order_id = so.id
    JOIN product p           ON p.id = soi.product_id
    WHERE (p_start_date IS NULL   OR DATE_TRUNC('day', so.order_datetime) >= p_start_date)
      AND (p_end_date IS NULL     OR DATE_TRUNC('day', so.order_datetime) <= p_end_date)
      AND (p_status IS NULL       OR UPPER(so.status) = UPPER(p_status))
      AND (p_gender IS NULL       OR UPPER(m.gender) = UPPER(p_gender))
      AND (p_product_type IS NULL OR UPPER(p.product_type) = UPPER(p_product_type))
    GROUP BY so.status, m.gender, p.product_type
    ORDER BY
        CASE WHEN p_sort_by = 'revenue_desc' THEN SUM(soi.quantity * p.unit_price) END DESC,
        CASE WHEN p_sort_by = 'revenue_asc'  THEN SUM(soi.quantity * p.unit_price) END ASC,
        CASE WHEN p_sort_by = 'orders_desc'  THEN COUNT(DISTINCT so.id) END DESC,
        CASE WHEN p_sort_by = 'latest_date'  THEN MAX(so.order_datetime) END DESC;
END;
$$
LANGUAGE plpgsql;