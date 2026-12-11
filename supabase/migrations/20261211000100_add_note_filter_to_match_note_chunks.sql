
DROP FUNCTION IF EXISTS public.match_note_chunks(
    extensions.vector,
    double precision,
    integer,
    uuid,
    uuid
);

CREATE OR REPLACE FUNCTION public.match_note_chunks(
    query_embedding extensions.vector,
    match_threshold double precision,
    match_count integer,
    p_user_id uuid,
    p_topic_id uuid DEFAULT NULL,
    p_note_id uuid DEFAULT NULL
)
RETURNS TABLE (
    id bigint,
    note_id uuid,
    note_title text,
    content text,
    similarity double precision
)
LANGUAGE sql
STABLE
SET search_path = public, extensions   -- lets the function find the <=> operator
AS $$
    SELECT
        nc.id,
        nc.note_id,
        n.title AS note_title,
        nc.content,
        1 - (nc.embedding <=> query_embedding) AS similarity
    FROM public.note_chunks AS nc
    JOIN public.notes AS n
        ON n.id = nc.note_id
        AND n.user_id = nc.user_id
    WHERE
        nc.user_id = p_user_id
        AND (p_topic_id IS NULL OR nc.topic_id = p_topic_id)
        AND (p_note_id IS NULL OR nc.note_id = p_note_id)
        AND 1 - (nc.embedding <=> query_embedding) >= match_threshold
    ORDER BY nc.embedding <=> query_embedding
    LIMIT match_count;
$$;

-- New signature, so permissions must be set again (the DROP removed the old grants)
REVOKE EXECUTE ON FUNCTION public.match_note_chunks(extensions.vector, double precision, integer, uuid, uuid, uuid)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.match_note_chunks(extensions.vector, double precision, integer, uuid, uuid, uuid)
    TO service_role;