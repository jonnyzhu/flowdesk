-- =============================================================
-- FlowDesk - General Request System
-- Database Schema
-- =============================================================


-- =============================================================
-- USERS & PROJECTS
-- =============================================================

CREATE TABLE users (
    id         SERIAL PRIMARY KEY,
    ldap_id    VARCHAR(128) UNIQUE NOT NULL,  -- LDAP unique identifier
    name       VARCHAR(128) NOT NULL,
    email      VARCHAR(128) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE projects (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(128) NOT NULL,
    description TEXT,
    created_by  INT REFERENCES users(id),
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE project_users (
    id         SERIAL PRIMARY KEY,
    project_id INT REFERENCES projects(id) ON DELETE CASCADE,
    user_id    INT REFERENCES users(id) ON DELETE CASCADE,
    role       VARCHAR(32) NOT NULL,  -- owner / admin / member / approver
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE (project_id, user_id)
);


-- =============================================================
-- FORMS & FIELDS
-- =============================================================

CREATE TABLE forms (
    id          SERIAL PRIMARY KEY,
    project_id  INT REFERENCES projects(id) ON DELETE CASCADE,
    name        VARCHAR(128) NOT NULL,
    description TEXT,
    status      VARCHAR(32) DEFAULT 'draft',  -- draft / published / archived
    created_by  INT REFERENCES users(id),
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE form_fields (
    id          SERIAL PRIMARY KEY,
    form_id     INT REFERENCES forms(id) ON DELETE CASCADE,
    name        VARCHAR(128) NOT NULL,
    field_type  VARCHAR(32) NOT NULL,  -- text / number / dropdown / date / checkbox / file
    is_required BOOLEAN DEFAULT FALSE,
    options     JSONB,                 -- for dropdown / multi-select
    order_index INT DEFAULT 0,
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);


-- =============================================================
-- WORKFLOWS
-- =============================================================

CREATE TABLE workflows (
    id          SERIAL PRIMARY KEY,
    form_id     INT REFERENCES forms(id) ON DELETE CASCADE,
    name        VARCHAR(128) NOT NULL,
    description TEXT,
    created_by  INT REFERENCES users(id),
    created_at  TIMESTAMP DEFAULT NOW(),
    updated_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE workflow_nodes (
    id               SERIAL PRIMARY KEY,
    workflow_id      INT REFERENCES workflows(id) ON DELETE CASCADE,
    node_type        VARCHAR(32) NOT NULL,   -- start / approval / condition / end
    name             VARCHAR(128) NOT NULL,
    approver_role    VARCHAR(32),            -- for approval nodes
    approver_user_id INT REFERENCES users(id),
    condition        JSONB,                  -- for condition nodes
    order_index      INT DEFAULT 0,
    created_at       TIMESTAMP DEFAULT NOW(),
    updated_at       TIMESTAMP DEFAULT NOW()
);

CREATE TABLE workflow_edges (
    id           SERIAL PRIMARY KEY,
    workflow_id  INT REFERENCES workflows(id) ON DELETE CASCADE,
    from_node_id INT REFERENCES workflow_nodes(id) ON DELETE CASCADE,
    to_node_id   INT REFERENCES workflow_nodes(id) ON DELETE CASCADE,
    condition    JSONB,
    created_at   TIMESTAMP DEFAULT NOW()
);


-- =============================================================
-- REQUESTS (partitioned by year)
-- =============================================================

CREATE TABLE requests (
    id              BIGSERIAL,
    form_id         INT NOT NULL,
    workflow_id     INT NOT NULL,
    project_id      INT NOT NULL,
    requester_id    INT NOT NULL,
    status          VARCHAR(32) DEFAULT 'draft',  -- draft / submitted / in_progress / approved / rejected / returned
    current_node_id INT,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE requests_2025 PARTITION OF requests FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE requests_2026 PARTITION OF requests FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE requests_2027 PARTITION OF requests FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');


-- =============================================================
-- REQUEST DATA (partitioned by hash)
-- =============================================================

CREATE TABLE request_data (
    id         BIGSERIAL,
    request_id BIGINT NOT NULL,
    field_id   INT NOT NULL,
    value      TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (id, request_id)
) PARTITION BY HASH (request_id);

CREATE TABLE request_data_p0 PARTITION OF request_data FOR VALUES WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE request_data_p1 PARTITION OF request_data FOR VALUES WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE request_data_p2 PARTITION OF request_data FOR VALUES WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE request_data_p3 PARTITION OF request_data FOR VALUES WITH (MODULUS 4, REMAINDER 3);


-- =============================================================
-- APPROVALS (partitioned by hash)
-- =============================================================

CREATE TABLE approvals (
    id               BIGSERIAL,
    request_id       BIGINT NOT NULL,
    workflow_node_id INT,
    approver_id      INT NOT NULL,
    action           VARCHAR(32) NOT NULL,  -- approve / reject / return
    comment          TEXT,
    created_at       TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (id, request_id)
) PARTITION BY HASH (request_id);

CREATE TABLE approvals_p0 PARTITION OF approvals FOR VALUES WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE approvals_p1 PARTITION OF approvals FOR VALUES WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE approvals_p2 PARTITION OF approvals FOR VALUES WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE approvals_p3 PARTITION OF approvals FOR VALUES WITH (MODULUS 4, REMAINDER 3);


-- =============================================================
-- ATTACHMENTS (partitioned by hash)
-- =============================================================

CREATE TABLE attachments (
    id          BIGSERIAL,
    request_id  BIGINT NOT NULL,
    field_id    INT,
    filename    VARCHAR(256),
    filepath    VARCHAR(512),
    uploaded_by INT,
    uploaded_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (id, request_id)
) PARTITION BY HASH (request_id);

CREATE TABLE attachments_p0 PARTITION OF attachments FOR VALUES WITH (MODULUS 4, REMAINDER 0);
CREATE TABLE attachments_p1 PARTITION OF attachments FOR VALUES WITH (MODULUS 4, REMAINDER 1);
CREATE TABLE attachments_p2 PARTITION OF attachments FOR VALUES WITH (MODULUS 4, REMAINDER 2);
CREATE TABLE attachments_p3 PARTITION OF attachments FOR VALUES WITH (MODULUS 4, REMAINDER 3);


-- =============================================================
-- AUDIT LOGS (partitioned by year)
-- =============================================================

CREATE TABLE audit_logs (
    id         BIGSERIAL,
    user_id    INT,
    project_id INT,
    request_id BIGINT,
    action     VARCHAR(128),  -- e.g. created_form / submitted_request / approved_step
    details    JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE TABLE audit_logs_2025 PARTITION OF audit_logs FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE audit_logs_2026 PARTITION OF audit_logs FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');
CREATE TABLE audit_logs_2027 PARTITION OF audit_logs FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');
