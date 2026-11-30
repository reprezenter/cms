CREATE TABLE agents (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    slug VARCHAR(100) NOT NULL UNIQUE,
    description TEXT NULL,
    provider VARCHAR(50) NOT NULL DEFAULT 'gemini',
    model VARCHAR(150) NOT NULL,
    system_prompt MEDIUMTEXT NULL,
    tools_json JSON NULL,
    settings_json JSON NULL,
    is_enabled TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE conversations (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    agent_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255) NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    metadata_json JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_conversations_agent (agent_id),

    CONSTRAINT fk_conversations_agent
        FOREIGN KEY (agent_id) REFERENCES agents(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE messages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    conversation_id BIGINT UNSIGNED NOT NULL,
    role VARCHAR(30) NOT NULL,
    content MEDIUMTEXT NULL,
    tool_name VARCHAR(150) NULL,
    tool_call_id VARCHAR(150) NULL,
    metadata_json JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_messages_conversation (conversation_id),
    INDEX idx_messages_created (created_at),

    CONSTRAINT fk_messages_conversation
        FOREIGN KEY (conversation_id) REFERENCES conversations(id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE tasks (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    agent_id BIGINT UNSIGNED NOT NULL,
    conversation_id BIGINT UNSIGNED NULL,
    parent_task_id BIGINT UNSIGNED NULL,

    type VARCHAR(100) NOT NULL DEFAULT 'user_request',
    status VARCHAR(30) NOT NULL DEFAULT 'queued',
    priority INT NOT NULL DEFAULT 0,

    input_json JSON NULL,
    output_json JSON NULL,
    error_message TEXT NULL,

    requires_approval TINYINT(1) NOT NULL DEFAULT 0,
    approved_by VARCHAR(100) NULL,
    approved_at DATETIME NULL,

    scheduled_at DATETIME NULL,
    started_at DATETIME NULL,
    finished_at DATETIME NULL,

    attempts INT UNSIGNED NOT NULL DEFAULT 0,
    max_attempts INT UNSIGNED NOT NULL DEFAULT 3,

    worker_id VARCHAR(150) NULL,
    locked_at DATETIME NULL,

    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_tasks_queue (status, priority, scheduled_at),
    INDEX idx_tasks_agent (agent_id),
    INDEX idx_tasks_conversation (conversation_id),
    INDEX idx_tasks_parent (parent_task_id),

    CONSTRAINT fk_tasks_agent
        FOREIGN KEY (agent_id) REFERENCES agents(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_tasks_conversation
        FOREIGN KEY (conversation_id) REFERENCES conversations(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_tasks_parent
        FOREIGN KEY (parent_task_id) REFERENCES tasks(id)
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


CREATE TABLE task_events (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    task_id BIGINT UNSIGNED NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    message TEXT NULL,
    details_json JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_task_events_task (task_id),
    INDEX idx_task_events_created (created_at),

    CONSTRAINT fk_task_events_task
        FOREIGN KEY (task_id) REFERENCES tasks(id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `agents` (`id`, `name`, `slug`, `description`, `provider`, `model`, `system_prompt`, `tools_json`, `settings_json`, `is_enabled`, `created_at`, `updated_at`) VALUES
(1, 'Content Manager', 'content-manager', 'Agent zarządzający treściami strony', 'gemini', 'gemini-3.1-flash-lite', 'You are an AI content manager.', '[\"cms.read\", \"cms.create\"]', '{\"temperature\": 0.7, \"max_iterations\": 25}', 1, '2026-11-10 12:59:24', '2026-11-23 09:37:05');
