CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE chunks (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    document_code text NOT NULL,
    document_title text NOT NULL,
    section text NOT NULL,
    body text NOT NULL,
    embedding vector(3) NOT NULL,
    search_text tsvector GENERATED ALWAYS AS
        (to_tsvector('russian'::regconfig, document_title || ' ' || body)) STORED
);

INSERT INTO chunks (document_code, document_title, section, body, embedding) VALUES
    ('КМ-17', 'Положение о командировках', '4. Возмещение',
     'Для возмещения расходов после служебной поездки подайте авансовый отчёт и приложите чеки.', '[0.96,0.14,0.10]'),
    ('КМ-17', 'Положение о командировках', '2. Согласование',
     'Перед служебной поездкой согласуйте её сроки и маршрут с руководителем.', '[0.75,0.55,0.10]'),
    ('БХ-08', 'Инструкция по работе с чеками', '3. Авансовый отчёт',
     'Приложите чеки к авансовому отчёту и сохраните оригиналы до проверки.', '[0.55,0.10,0.18]'),
    ('КД-04', 'Порядок подачи заявления на отпуск', '2. Сроки',
     'Заявление на отпуск подаётся через кадровый портал.', '[0.10,0.20,0.98]');

CREATE INDEX chunks_embedding_hnsw ON chunks USING hnsw (embedding vector_cosine_ops);
CREATE INDEX chunks_text_gin ON chunks USING gin (search_text);
CREATE INDEX chunks_code_idx ON chunks (document_code);
