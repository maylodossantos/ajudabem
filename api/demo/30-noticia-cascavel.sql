-- Notícia de exemplo para o feed da apresentação. Executar após 10-base.sql.gz.
BEGIN;

UPDATE publications
SET deleted = true, deleted_at = LOCALTIMESTAMP, updated_at = LOCALTIMESTAMP
WHERE id = 1 AND kind = 'NEWS' AND title = 'teste' AND NOT deleted;

INSERT INTO publications (
    id, kind, deleted, created_at, updated_at, author_user_id,
    title, subtitle, content, category, city, state
)
SELECT nextval('publications_seq'), 'NEWS', false,
       timestamp '2026-12-01 12:00:00', timestamp '2026-12-01 12:00:00', u.id,
       'Mutirão de alimentos abre vagas em Cascavel',
       'Voluntários vão ajudar a distribuir alimentos no sábado, 9 de janeiro.',
       'No dia 9 de janeiro de 2027, das 14h às 17h, a ONG Dev vai reunir voluntários em Cascavel para separar alimentos e entregá-los a pessoas em situação de vulnerabilidade.'
           || E'\n\n' ||
       'Quer participar? Abra a guia “Ser voluntário”, escolha a ação “Mutirão de distribuição de alimentos em Cascavel” e toque em “Candidatar”.',
       'VOLUNTEERING', 'Cascavel', 'PR'
FROM users u
WHERE u.email = 'admin@ajudabem.local' AND NOT u.deleted
  AND NOT EXISTS (
    SELECT FROM publications
    WHERE kind = 'NEWS' AND title = 'Mutirão de alimentos abre vagas em Cascavel' AND NOT deleted
);

COMMIT;
