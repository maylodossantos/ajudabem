-- O mutirão fica disponível para a primeira organização do perfil dev.
INSERT INTO volunteer_actions (
    id, deleted, created_at, updated_at, organization_id, title, action_date,
    start_time, end_time, volunteers_needed, street, number, city, state, zip_code,
    description, tasks, requirements, notes, status
)
SELECT nextval('volunteer_actions_seq'), false, timestamp '2026-11-23 12:00:00',
       timestamp '2026-11-23 12:00:00', o.id, 'Mutirão de distribuição de alimentos em Cascavel',
       date '2027-01-09', time '14:00', time '17:00', 12, o.street, o.number, o.city, o.state, o.zip_code,
       'A ONG Dev reúne voluntários para montar kits de alimentos e distribuir refeições a pessoas em situação de vulnerabilidade em Cascavel.',
       'Separar os alimentos, montar os kits e acompanhar a distribuição com a equipe da ONG.',
       'Não é necessária experiência. A equipe dará as orientações no início do encontro.',
       'Ponto de encontro na sede da ONG Dev. Ação fictícia para a demonstração do AjudaBem.', 'ACTIVE'
FROM organizations o
JOIN users u ON u.id = o.owner_user_id
WHERE u.email = 'ong@ajudabem.local' AND o.status = 'APPROVED' AND NOT o.deleted
  AND NOT EXISTS (
      SELECT FROM volunteer_actions a
      WHERE a.organization_id = o.id AND a.title = 'Mutirão de distribuição de alimentos em Cascavel'
        AND NOT a.deleted
  );
