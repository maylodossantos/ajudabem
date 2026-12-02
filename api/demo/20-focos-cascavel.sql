-- Casos fictícios exclusivos da base local da apresentação do AjudaBem.
-- Coordenadas aproximadas por bairro, usando a malha urbana da carga CNES (V8).
-- Urgência: 0 = alta, 1 = média, 2 = baixa.
BEGIN;

CREATE TEMP TABLE focos_demo (
    bairro text, nome text PRIMARY KEY, lat float8, lon float8,
    risco smallint, em_atendimento boolean, necessidade text
) ON COMMIT DROP;

INSERT INTO focos_demo VALUES
    ('Centro', 'Helena', -24.9596, -53.4523, 0, false, 'Moradia'),
    ('Centro', 'Miguel', -24.9619, -53.4502, 0, false, 'Alimentação'),
    ('Centro', 'Cecília', -24.9604, -53.4481, 1, true, 'Saúde'),
    ('Centro', 'Otávio', -24.9587, -53.4498, 2, false, 'Roupas'),
    ('Centro', 'Lúcia', -24.9623, -53.4527, 1, true, 'Alimentação'),
    ('Centro', 'Joaquim', -24.9601, -53.454, 1, false, 'Apoio emocional'),
    ('Cancelli', 'Beatriz', -24.9418, -53.4652, 1, false, 'Alimentação'),
    ('Cancelli', 'Nelson', -24.9443, -53.4636, 1, true, 'Saúde'),
    ('Cancelli', 'Irene', -24.9422, -53.4614, 2, false, 'Roupas'),
    ('Cancelli', 'Samuel', -24.9446, -53.4616, 2, false, 'Alimentação'),
    ('Alto Alegre', 'Rosa', -24.9597, -53.4909, 0, false, 'Moradia'),
    ('Alto Alegre', 'Augusto', -24.9623, -53.4885, 1, true, 'Alimentação'),
    ('Alto Alegre', 'Elisa', -24.9602, -53.4873, 2, false, 'Roupas'),
    ('Parque São Paulo', 'Marta', -24.9774, -53.4586, 1, true, 'Saúde'),
    ('Parque São Paulo', 'Caio', -24.9799, -53.4569, 1, false, 'Moradia'),
    ('Parque São Paulo', 'Dora', -24.9781, -53.4552, 2, false, 'Alimentação'),
    ('Universitário', 'Raul', -24.9782, -53.4426, 2, true, 'Roupas'),
    ('Universitário', 'Celina', -24.981, -53.441, 2, false, 'Alimentação'),
    ('Universitário', 'Vicente', -24.9791, -53.439, 2, false, 'Apoio emocional'),
    ('Pacaembu', 'Joana', -24.9573, -53.4251, 0, false, 'Alimentação'),
    ('Pacaembu', 'Davi', -24.96, -53.4234, 1, true, 'Saúde'),
    ('Pacaembu', 'Teresa', -24.958, -53.4212, 1, false, 'Moradia'),
    ('Pacaembu', 'Elias', -24.9605, -53.4215, 2, false, 'Roupas'),
    ('Maria Luiza', 'Adélia', -24.968, -53.4448, 2, false, 'Roupas'),
    ('Maria Luiza', 'Rui', -24.9705, -53.4426, 2, true, 'Alimentação'),
    ('Brasília', 'Olívia', -24.9396, -53.425, 0, false, 'Moradia'),
    ('Brasília', 'Nilo', -24.9423, -53.4226, 1, true, 'Alimentação'),
    ('Claudete', 'Leonor', -24.94, -53.4763, 1, false, 'Apoio emocional'),
    ('Claudete', 'André', -24.9426, -53.4739, 2, true, 'Roupas');

DO $$
DECLARE
    autor bigint;
    ong bigint;
    indicacao timestamp := timestamp '2026-11-18 09:00:00';
    referencia text := 'Localização aproximada e fictícia para a apresentação.';
BEGIN
    SELECT id INTO STRICT autor FROM users WHERE email = 'usuario@ajudabem.local' AND NOT deleted;
    SELECT id INTO STRICT ong FROM organizations WHERE trade_name = 'ONG Dev' AND status = 'APPROVED' AND NOT deleted;
    IF EXISTS (SELECT FROM focos_demo f WHERE NOT EXISTS (SELECT FROM tags t WHERE t.name = f.necessidade)) THEN
        RAISE EXCEPTION 'A base da apresentação não contém todas as necessidades previstas';
    END IF;

    WITH incluidos AS (
        INSERT INTO assisted_people (
            id, deleted, created_at, updated_at, created_user_id, full_name, risk_level,
            neighborhood, city, state, country, latitude, longitude,
            location_description, location_pending, notes, care_status, organization_id,
            care_started_at, care_updated_at
        )
        SELECT nextval('assisted_people_seq'), false, indicacao,
               CASE WHEN f.em_atendimento THEN indicacao + interval '1 day' ELSE indicacao END,
               autor, f.nome, f.risco, f.bairro, 'Cascavel', 'PR', 'Brasil', f.lat, f.lon,
               referencia, false,
               CASE f.necessidade
                   WHEN 'Alimentação' THEN 'Solicita apoio com refeições e orientação sobre distribuição de alimentos.'
                   WHEN 'Moradia' THEN 'Precisa de orientação para encontrar acolhimento temporário.'
                   WHEN 'Saúde' THEN 'Pediu ajuda para chegar a uma unidade de saúde da região.'
                   WHEN 'Roupas' THEN 'Solicita roupas e informações sobre pontos de doação.'
                   WHEN 'Apoio emocional' THEN 'Gostaria de conversar com a equipe e conhecer os serviços de apoio.'
               END,
               CASE WHEN f.em_atendimento THEN 'IN_CARE' ELSE 'NOMINATED' END,
               CASE WHEN f.em_atendimento THEN ong END,
               CASE WHEN f.em_atendimento THEN indicacao + interval '1 day' END,
               CASE WHEN f.em_atendimento THEN indicacao + interval '1 day' END
        FROM focos_demo f
        WHERE NOT EXISTS (
            SELECT FROM assisted_people p
            WHERE p.created_user_id = autor AND p.full_name = f.nome AND p.location_description = referencia
        )
        RETURNING id, full_name
    )
    INSERT INTO assisted_person_tags (assisted_person_id, tag_id)
    SELECT i.id, t.id
    FROM incluidos i
    JOIN focos_demo f ON f.nome = i.full_name
    JOIN tags t ON t.name = f.necessidade;
END;
$$;

COMMIT;
