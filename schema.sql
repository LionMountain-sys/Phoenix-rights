-- ============================================================
-- PHOENIX RIGHTS MANAGEMENT SYSTEM - Supabase Schema
-- Run this in: Supabase Dashboard > SQL Editor
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- LOOKUP / MAINTENANCE TABLES
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS title_types (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS genres (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS durations (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS for_sale_comments (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS deal_types (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE,
  category TEXT CHECK(category IN ('Distribution','Production'))
);

CREATE TABLE IF NOT EXISTS contract_stages (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS company_types (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS currencies (
  id SERIAL PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  comments TEXT
);

CREATE TABLE IF NOT EXISTS rights_fee_types (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS languages (
  id SERIAL PRIMARY KEY,
  code TEXT,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS media_types (
  id SERIAL PRIMARY KEY,
  description TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS media_groups (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  legal_definition TEXT,
  comments TEXT
);

CREATE TABLE IF NOT EXISTS media_group_types (
  media_group_id INT REFERENCES media_groups(id) ON DELETE CASCADE,
  media_type_id INT REFERENCES media_types(id),
  PRIMARY KEY (media_group_id, media_type_id)
);

CREATE TABLE IF NOT EXISTS countries (
  id SERIAL PRIMARY KEY,
  code TEXT UNIQUE,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS country_languages (
  country_id INT REFERENCES countries(id) ON DELETE CASCADE,
  language_id INT REFERENCES languages(id),
  PRIMARY KEY (country_id, language_id)
);

CREATE TABLE IF NOT EXISTS territories (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  defining_company TEXT,
  defined_date DATE,
  comments TEXT
);

CREATE TABLE IF NOT EXISTS territory_countries (
  territory_id INT REFERENCES territories(id) ON DELETE CASCADE,
  country_id INT REFERENCES countries(id),
  PRIMARY KEY (territory_id, country_id)
);

-- ────────────────────────────────────────────────────────────
-- COMPANY
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS companies (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  country_id INT REFERENCES countries(id),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS company_type_assignments (
  company_id INT REFERENCES companies(id) ON DELETE CASCADE,
  type_id INT REFERENCES company_types(id),
  PRIMARY KEY (company_id, type_id)
);

-- ────────────────────────────────────────────────────────────
-- PRODUCTIONS & PROGRAMMES
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS productions (
  id SERIAL PRIMARY KEY,
  for_sale_tv BOOLEAN DEFAULT TRUE,
  for_sale_hv BOOLEAN DEFAULT TRUE,
  for_sale_comment TEXT,
  synopsis TEXT,
  duration_id INT REFERENCES durations(id),
  completion_date DATE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS production_genres (
  production_id INT REFERENCES productions(id) ON DELETE CASCADE,
  genre_id INT REFERENCES genres(id),
  PRIMARY KEY (production_id, genre_id)
);

CREATE TABLE IF NOT EXISTS production_titles (
  id SERIAL PRIMARY KEY,
  production_id INT REFERENCES productions(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  title_type_id INT REFERENCES title_types(id)
);

CREATE TABLE IF NOT EXISTS programmes (
  id SERIAL PRIMARY KEY,
  production_id INT REFERENCES productions(id) ON DELETE CASCADE,
  episode_no INT,
  synopsis TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS programme_titles (
  id SERIAL PRIMARY KEY,
  programme_id INT REFERENCES programmes(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  title_type_id INT REFERENCES title_types(id)
);

-- ────────────────────────────────────────────────────────────
-- CONTRACTS
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS contracts (
  id SERIAL PRIMARY KEY,
  client_company_id INT REFERENCES companies(id),
  deal_type_id INT REFERENCES deal_types(id),
  start_date DATE,
  end_date DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS contract_history (
  id SERIAL PRIMARY KEY,
  contract_id INT REFERENCES contracts(id) ON DELETE CASCADE,
  stage_id INT REFERENCES contract_stages(id),
  stage_date DATE,
  notes TEXT
);

CREATE TABLE IF NOT EXISTS contract_programmes (
  contract_id INT REFERENCES contracts(id) ON DELETE CASCADE,
  programme_id INT REFERENCES programmes(id),
  PRIMARY KEY (contract_id, programme_id)
);

-- ────────────────────────────────────────────────────────────
-- RIGHTS
-- ────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS rights (
  id SERIAL PRIMARY KEY,
  contract_id INT REFERENCES contracts(id),
  programme_id INT REFERENCES programmes(id),
  licensee_company_id INT REFERENCES companies(id),
  licensee_number TEXT,
  client_title_ref TEXT,
  number_of_runs INT,
  right_of_renewal BOOLEAN DEFAULT FALSE,
  renewal_term TEXT,
  renewal_last_date DATE,
  sales_reference TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS rights_fees (
  id SERIAL PRIMARY KEY,
  rights_id INT REFERENCES rights(id) ON DELETE CASCADE,
  fee_type_id INT REFERENCES rights_fee_types(id),
  currency_id INT REFERENCES currencies(id),
  amount NUMERIC(15,2),
  date_recorded DATE,
  comments TEXT
);

CREATE TABLE IF NOT EXISTS rights_license_details (
  id SERIAL PRIMARY KEY,
  rights_id INT REFERENCES rights(id) ON DELETE CASCADE,
  media_group_id INT REFERENCES media_groups(id),
  territory_id INT REFERENCES territories(id),
  language_id INT REFERENCES languages(id),
  start_date DATE,
  end_date DATE,
  is_restriction BOOLEAN DEFAULT FALSE,
  is_non_exclusive BOOLEAN DEFAULT FALSE,
  sales_reference TEXT,
  comment TEXT,
  last_modified TIMESTAMPTZ DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
-- INDEXES for performance
-- ────────────────────────────────────────────────────────────

CREATE INDEX IF NOT EXISTS idx_production_titles_production ON production_titles(production_id);
CREATE INDEX IF NOT EXISTS idx_programme_production ON programmes(production_id);
CREATE INDEX IF NOT EXISTS idx_programme_titles_programme ON programme_titles(programme_id);
CREATE INDEX IF NOT EXISTS idx_rights_contract ON rights(contract_id);
CREATE INDEX IF NOT EXISTS idx_rights_programme ON rights(programme_id);
CREATE INDEX IF NOT EXISTS idx_rights_licensee ON rights(licensee_company_id);
CREATE INDEX IF NOT EXISTS idx_rld_rights ON rights_license_details(rights_id);
CREATE INDEX IF NOT EXISTS idx_rld_end_date ON rights_license_details(end_date);
CREATE INDEX IF NOT EXISTS idx_rld_territory ON rights_license_details(territory_id);
CREATE INDEX IF NOT EXISTS idx_rld_media_group ON rights_license_details(media_group_id);
CREATE INDEX IF NOT EXISTS idx_rld_language ON rights_license_details(language_id);

-- ────────────────────────────────────────────────────────────
-- RPC FUNCTION: What Can We Sell Report
-- ────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION what_can_we_sell(
  p_territory_id INT DEFAULT NULL,
  p_country_ids INT[] DEFAULT NULL,
  p_media_group_id INT DEFAULT NULL,
  p_media_type_id INT DEFAULT NULL,
  p_language_id INT DEFAULT NULL,
  p_rights_end_date DATE DEFAULT NULL,
  p_completion_date_from DATE DEFAULT NULL,
  p_completion_date_to DATE DEFAULT NULL,
  p_for_sale_tv BOOLEAN DEFAULT TRUE
)
RETURNS TABLE (
  programme_id INT,
  production_id INT,
  programme_title TEXT,
  production_title TEXT,
  episode_no INT,
  completion_date DATE,
  for_sale_tv BOOLEAN,
  for_sale_hv BOOLEAN,
  for_sale_comment TEXT,
  has_non_exclusive TEXT,
  availability_note TEXT
) LANGUAGE plpgsql AS $$
BEGIN
  RETURN QUERY
  WITH target_territory_countries AS (
    -- Countries in the selected territory
    SELECT tc.country_id FROM territory_countries tc WHERE tc.territory_id = p_territory_id
    UNION
    SELECT unnest(p_country_ids)
  ),
  target_media_types AS (
    -- Media types in the selected media group or specific type
    SELECT mgt.media_type_id FROM media_group_types mgt WHERE mgt.media_group_id = p_media_group_id
    UNION
    SELECT p_media_type_id WHERE p_media_type_id IS NOT NULL
  ),
  -- Rights license details that BLOCK sale (exclusive, non-restricted, in-scope)
  blocking_rights AS (
    SELECT rld.rights_id, r.programme_id
    FROM rights_license_details rld
    JOIN rights r ON r.id = rld.rights_id
    WHERE rld.is_restriction = FALSE
      AND rld.is_non_exclusive = FALSE
      AND (p_rights_end_date IS NULL OR rld.end_date >= p_rights_end_date)
      -- Territory match: selected territory OR territory contains one of target countries
      AND (
        (p_territory_id IS NOT NULL AND rld.territory_id = p_territory_id)
        OR (p_country_ids IS NOT NULL AND rld.territory_id IN (
          SELECT DISTINCT tc.territory_id FROM territory_countries tc
          WHERE tc.country_id = ANY(p_country_ids)
        ))
      )
      -- Media match
      AND (
        (p_media_group_id IS NOT NULL AND rld.media_group_id = p_media_group_id)
        OR (p_media_type_id IS NOT NULL AND rld.media_group_id IN (
          SELECT mgt.media_group_id FROM media_group_types mgt WHERE mgt.media_type_id = p_media_type_id
        ))
      )
      -- Language match: ALL languages record always blocks; specific language match
      AND (
        rld.language_id = (SELECT id FROM languages WHERE name = 'All Languages' LIMIT 1)
        OR p_language_id IS NULL
        OR rld.language_id = p_language_id
      )
  ),
  -- Non-exclusive rights in scope (for notes)
  non_excl AS (
    SELECT DISTINCT r.programme_id,
           string_agg(DISTINCT c.name, ', ') AS licensees
    FROM rights_license_details rld
    JOIN rights r ON r.id = rld.rights_id
    JOIN companies c ON c.id = r.licensee_company_id
    WHERE rld.is_non_exclusive = TRUE
      AND rld.is_restriction = FALSE
      AND (p_rights_end_date IS NULL OR rld.end_date >= p_rights_end_date)
    GROUP BY r.programme_id
  ),
  final_programmes AS (
    SELECT DISTINCT p.id AS programme_id
    FROM programmes p
    JOIN productions prod ON prod.id = p.production_id
    WHERE (p_for_sale_tv IS NULL OR prod.for_sale_tv = p_for_sale_tv)
      AND (p_completion_date_from IS NULL OR prod.completion_date >= p_completion_date_from)
      AND (p_completion_date_to IS NULL OR prod.completion_date <= p_completion_date_to)
      AND p.id NOT IN (SELECT programme_id FROM blocking_rights)
  )
  SELECT
    prog.id,
    prod.id,
    COALESCE(pt.title, 'Untitled') AS programme_title,
    COALESCE(prodt.title, 'Untitled') AS production_title,
    prog.episode_no,
    prod.completion_date,
    prod.for_sale_tv,
    prod.for_sale_hv,
    prod.for_sale_comment,
    ne.licensees,
    CASE
      WHEN ne.licensees IS NOT NULL THEN 'Non-exclusive rights sold to: ' || ne.licensees
      ELSE 'Available'
    END
  FROM final_programmes fp
  JOIN programmes prog ON prog.id = fp.programme_id
  JOIN productions prod ON prod.id = prog.production_id
  LEFT JOIN programme_titles pt ON pt.programme_id = prog.id
    AND pt.title_type_id = (SELECT id FROM title_types WHERE description = 'AQUAVISION Final' LIMIT 1)
  LEFT JOIN production_titles prodt ON prodt.production_id = prod.id
    AND prodt.title_type_id = (SELECT id FROM title_types WHERE description = 'AQUAVISION Final' LIMIT 1)
  LEFT JOIN non_excl ne ON ne.programme_id = prog.id
  ORDER BY production_title, programme_title;
END;
$$;

-- ────────────────────────────────────────────────────────────
-- SEED DATA: Essential lookup values
-- ────────────────────────────────────────────────────────────

INSERT INTO title_types (description) VALUES
  ('AQUAVISION Final'), ('Working Title'), ('International Title'),
  ('Series Title'), ('Distributor Title'), ('Archive Title')
ON CONFLICT DO NOTHING;

INSERT INTO genres (description) VALUES
  ('Natural History'), ('Science'), ('Adventure'), ('Documentary'),
  ('Children'), ('Travel'), ('History'), ('Geography'), ('Wildlife')
ON CONFLICT DO NOTHING;

INSERT INTO durations (description) VALUES
  ('30 minutes'), ('45 minutes'), ('60 minutes'), ('90 minutes'), ('120 minutes'), ('Other')
ON CONFLICT DO NOTHING;

INSERT INTO deal_types (description, category) VALUES
  ('Co-production', 'Production'), ('Commission', 'Production'),
  ('Distributor', 'Distribution'), ('Sale', 'Distribution'), ('License', 'Distribution')
ON CONFLICT DO NOTHING;

INSERT INTO contract_stages (description) VALUES
  ('Draft'), ('Under Negotiation'), ('Approved'), ('Signed'), ('Executed'), ('Expired'), ('Terminated')
ON CONFLICT DO NOTHING;

INSERT INTO company_types (description) VALUES
  ('Broadcaster'), ('Distributor'), ('Co-producer'), ('Commissioner'),
  ('Fox Producer'), ('Home Video'), ('Licensor'), ('Other')
ON CONFLICT DO NOTHING;

INSERT INTO currencies (code, name, comments) VALUES
  ('USD', 'US Dollar', 'United States'), ('EUR', 'Euro', 'European Union'),
  ('GBP', 'British Pound Sterling', 'United Kingdom'),
  ('AUD', 'Australian Dollar', 'Australia'), ('NZD', 'New Zealand Dollar', 'New Zealand'),
  ('CAD', 'Canadian Dollar', 'Canada'), ('JPY', 'Japanese Yen', 'Japan')
ON CONFLICT DO NOTHING;

INSERT INTO rights_fee_types (description) VALUES
  ('License Fee'), ('Advance'), ('Co-production Fee'), ('Royalty'),
  ('Minimum Guarantee'), ('Distribution Fee')
ON CONFLICT DO NOTHING;

INSERT INTO languages (code, name) VALUES
  ('all', 'All Languages'), ('eng', 'English'), ('fre', 'French'), ('ger', 'German'),
  ('spa', 'Spanish'), ('ita', 'Italian'), ('jpn', 'Japanese'), ('zho', 'Chinese'),
  ('por', 'Portuguese'), ('dut', 'Dutch'), ('ara', 'Arabic'), ('kor', 'Korean'),
  ('imm', 'Immaterial')
ON CONFLICT DO NOTHING;

INSERT INTO media_types (description) VALUES
  ('Free (Standard) TV'), ('Pay TV'), ('Cable TV'), ('Satellite TV'), ('Internet / SVOD'),
  ('AVOD'), ('Home Video (DVD/Blu-ray)'), ('Home Video (VHS)'), ('Educational'),
  ('Theatrical'), ('Airline'), ('Closed Circuit'), ('PPV'), ('IPTV'), ('Mobile')
ON CONFLICT DO NOTHING;

INSERT INTO media_groups (name, comments) VALUES
  ('All Rights', 'All media types'),
  ('Free (Standard) TV', 'Single media type'),
  ('Pay TV', 'Single media type'),
  ('All TV Rights', 'All television broadcast rights'),
  ('Home Video', 'All home video formats'),
  ('Internet & VOD', 'Internet, SVOD, AVOD'),
  ('Educational Rights', 'Educational use only')
ON CONFLICT DO NOTHING;

-- Link media types to groups (examples)
INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'All Rights'
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'Free (Standard) TV' AND mt.description = 'Free (Standard) TV'
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'Pay TV' AND mt.description = 'Pay TV'
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'All TV Rights' AND mt.description IN ('Free (Standard) TV','Pay TV','Cable TV','Satellite TV')
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'Home Video' AND mt.description IN ('Home Video (DVD/Blu-ray)','Home Video (VHS)')
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'Internet & VOD' AND mt.description IN ('Internet / SVOD','AVOD','IPTV')
ON CONFLICT DO NOTHING;

INSERT INTO media_group_types (media_group_id, media_type_id)
SELECT mg.id, mt.id FROM media_groups mg, media_types mt
WHERE mg.name = 'Educational Rights' AND mt.description = 'Educational'
ON CONFLICT DO NOTHING;

-- Countries (ISO 3166 subset — key broadcasting markets)
INSERT INTO countries (code, name) VALUES
  ('AU', 'Australia'), ('NZ', 'New Zealand'), ('GB', 'United Kingdom'),
  ('US', 'United States'), ('CA', 'Canada'), ('DE', 'Germany'),
  ('FR', 'France'), ('IT', 'Italy'), ('ES', 'Spain'), ('NL', 'Netherlands'),
  ('JP', 'Japan'), ('CN', 'China'), ('KR', 'South Korea'), ('BR', 'Brazil'),
  ('MX', 'Mexico'), ('AR', 'Argentina'), ('ZA', 'South Africa'),
  ('IN', 'India'), ('SG', 'Singapore'), ('HK', 'Hong Kong'),
  ('BE', 'Belgium'), ('CH', 'Switzerland'), ('AT', 'Austria'),
  ('SE', 'Sweden'), ('NO', 'Norway'), ('DK', 'Denmark'), ('FI', 'Finland'),
  ('PT', 'Portugal'), ('PL', 'Poland'), ('CZ', 'Czech Republic'),
  ('IE', 'Ireland'), ('GR', 'Greece'), ('TR', 'Turkey'), ('IL', 'Israel')
ON CONFLICT DO NOTHING;

-- Territories (examples)
INSERT INTO territories (name, comments) VALUES
  ('Worldwide', 'All countries globally'),
  ('English-speaking World', 'UK, US, CA, AU, NZ, IE'),
  ('Western Europe', 'Major Western European markets'),
  ('Asia Pacific', 'Asian and Pacific markets'),
  ('Benelux', 'Belgium, Netherlands, Luxembourg'),
  ('Scandinavia', 'Norway, Sweden, Denmark, Finland'),
  ('AQUAVISION Holdback Territory NZ & China', 'New Zealand and China — AQUAVISION holdback')
ON CONFLICT DO NOTHING;

-- Link territories to countries
INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'Worldwide'
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'English-speaking World' AND c.code IN ('GB','US','CA','AU','NZ','IE')
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'Western Europe' AND c.code IN ('GB','DE','FR','IT','ES','NL','BE','CH','AT','PT','IE')
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'Asia Pacific' AND c.code IN ('JP','CN','KR','AU','NZ','SG','HK','IN')
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'Benelux' AND c.code IN ('BE','NL')
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'Scandinavia' AND c.code IN ('NO','SE','DK','FI')
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t, countries c
WHERE t.name = 'AQUAVISION Holdback Territory NZ & China' AND c.code IN ('NZ','CN')
ON CONFLICT DO NOTHING;

-- Also create single-country territories for each country
INSERT INTO territories (name, comments)
SELECT 'Country: ' || name, 'Single country territory for ' || name FROM countries
ON CONFLICT DO NOTHING;

INSERT INTO territory_countries (territory_id, country_id)
SELECT t.id, c.id FROM territories t
JOIN countries c ON t.name = 'Country: ' || c.name
ON CONFLICT DO NOTHING;

-- AQUAVISION as a company
INSERT INTO companies (name) VALUES ('AQUAVISION')
ON CONFLICT DO NOTHING;
INSERT INTO company_type_assignments (company_id, type_id)
SELECT c.id, ct.id FROM companies c, company_types ct
WHERE c.name = 'AQUAVISION' AND ct.description IN ('Fox Producer', 'Distributor')
ON CONFLICT DO NOTHING;

-- AQUAVISION Distributor contract (Contract #9000)
INSERT INTO contracts (id, client_company_id, deal_type_id, notes)
SELECT 9000, c.id, dt.id, 'AQUAVISION as Distributor — tracks rights sold by AQUAVISION directly'
FROM companies c, deal_types dt
WHERE c.name = 'AQUAVISION' AND dt.description = 'Distributor'
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
-- ROW LEVEL SECURITY (enable for production use)
-- ────────────────────────────────────────────────────────────
-- Uncomment and configure if you add Supabase Auth:
--
-- ALTER TABLE productions ENABLE ROW LEVEL SECURITY;
-- CREATE POLICY "Allow all for authenticated" ON productions
--   FOR ALL USING (auth.role() = 'authenticated');
-- (Repeat for all tables as needed)
