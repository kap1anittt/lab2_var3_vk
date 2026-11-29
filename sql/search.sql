\echo Векторный поиск по учебному вектору вопроса
SELECT id, document_code, section,
       round((embedding <=> '[0.97,0.12,0.09]'::vector)::numeric, 4) AS distance
FROM chunks
ORDER BY embedding <=> '[0.97,0.12,0.09]'::vector
LIMIT 3;

\echo Полнотекстовый поиск и точный поиск по коду
SELECT id, document_code, section
FROM chunks
WHERE search_text @@ plainto_tsquery('russian', 'чеки')
   OR document_code = 'КМ-17'
ORDER BY (document_code = 'КМ-17') DESC,
         ts_rank(search_text, plainto_tsquery('russian', 'чеки')) DESC, id;

\echo Гибридная выдача
WITH vector_candidates AS (
    SELECT id, embedding <=> '[0.97,0.12,0.09]'::vector AS distance
    FROM chunks
    ORDER BY embedding <=> '[0.97,0.12,0.09]'::vector
    LIMIT 3
), vector_ranks AS (
    SELECT id, row_number() OVER (ORDER BY distance, id) AS rank
    FROM vector_candidates
), text_candidates AS (
    SELECT id, document_code = 'КМ-17' AS exact_code,
           ts_rank(search_text, plainto_tsquery('russian', 'чеки')) AS relevance
    FROM chunks
    WHERE search_text @@ plainto_tsquery('russian', 'чеки')
       OR document_code = 'КМ-17'
), text_ranks AS (
    SELECT id, row_number() OVER (ORDER BY exact_code DESC, relevance DESC, id) AS rank
    FROM text_candidates
    ORDER BY exact_code DESC, relevance DESC, id
    LIMIT 3
)
SELECT chunks.document_code, chunks.section, chunks.body,
       round((coalesce(1.0 / (60 + vector_ranks.rank), 0) +
              coalesce(1.0 / (60 + text_ranks.rank), 0))::numeric, 5) AS rrf
FROM vector_ranks
FULL JOIN text_ranks USING (id)
JOIN chunks ON chunks.id = coalesce(vector_ranks.id, text_ranks.id)
ORDER BY rrf DESC, chunks.id
LIMIT 3;
