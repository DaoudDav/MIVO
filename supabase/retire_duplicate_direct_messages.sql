-- The canonical MIVO chat uses conversations, conversation_members, messages,
-- and mivo_conversation_reads. The earlier direct_messages table was empty
-- and has been removed to prevent two competing chat systems.
drop table if exists public.direct_messages;
