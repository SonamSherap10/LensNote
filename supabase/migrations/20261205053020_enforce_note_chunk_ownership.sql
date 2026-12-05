
-- 1. Allow topics to be referenced by both user_id and id.
ALTER TABLE public.topics
ADD CONSTRAINT topics_user_id_id_key
UNIQUE (user_id, id);


-- 2. Ensure a note's user actually owns its topic.
ALTER TABLE public.notes
ADD CONSTRAINT notes_user_topic_fkey
FOREIGN KEY (user_id, topic_id)
REFERENCES public.topics (user_id, id)
ON DELETE CASCADE;


-- 3. Allow note_chunks to reference the complete
--    ownership relationship of a note.
ALTER TABLE public.notes
ADD CONSTRAINT notes_user_topic_id_key
UNIQUE (user_id, topic_id, id);


-- 4. Ensure every chunk belongs to the same user
--    and topic as its parent note.
ALTER TABLE public.note_chunks
ADD CONSTRAINT note_chunks_note_ownership_fkey
FOREIGN KEY (user_id, topic_id, note_id)
REFERENCES public.notes (user_id, topic_id, id)
ON DELETE CASCADE;
