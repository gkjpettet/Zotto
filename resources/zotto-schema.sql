CREATE TABLE conversations (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, model_name TEXT NOT NULL, temperature DOUBLE DEFAULT 0.8, tools_config TEXT, project_path TEXT DEFAULT NULL, project_name TEXT DEFAULT NULL, updated_at DATETIME DEFAULT CURRENT_TIMESTAMP, deleted_at DATETIME DEFAULT NULL);

CREATE TABLE message_images (id INTEGER PRIMARY KEY AUTOINCREMENT, message_id INTEGER NOT NULL, base64_data TEXT NOT NULL, format TEXT, FOREIGN KEY(message_id) REFERENCES messages(id) ON DELETE CASCADE);

CREATE TABLE messages (id INTEGER PRIMARY KEY AUTOINCREMENT, conversation_id INTEGER NOT NULL, role TEXT NOT NULL, content TEXT, thinking TEXT,tool_call_id TEXT, tool_calls_json TEXT, sort_order INTEGER NOT NULL, created_at DATETIME DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(conversation_id) REFERENCES conversations(id) ON DELETE CASCADE);

-- Stores Model Context Protocol server configurations and references to built-in tools.
CREATE TABLE "tools" ("id" INTEGER PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL UNIQUE, "command" TEXT NOT NULL, "arguments" TEXT DEFAULT '', "enabled" INTEGER DEFAULT 1, "created_at" DATETIME DEFAULT (CURRENT_TIMESTAMP), "can_delete" INTEGER DEFAULT 1, "built_in" INTEGER DEFAULT 0, "is_mcp_server" INTEGER DEFAULT 1, "description" TEXT DEFAULT '');