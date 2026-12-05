
-- A note cannot have two chunks with the same index.
ALTER TABLE public.note_chunks
ADD CONSTRAINT unique_note_chunk_index
UNIQUE (user_id, note_id, chunk_index);
