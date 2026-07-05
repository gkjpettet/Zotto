#tag Module
Protected Module DatabaseManager
	#tag Method, Flags = &h1, Description = 41646473206120206275696C742D696E20746F6F6C207769746820616C6C206E656365737361727920666C6167732073657420617070726F7072696174656C792E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function AddBuiltInTool(name As String, command As String, description As String, arguments As String = "", canDelete As Boolean = False) As Boolean
		  /// Adds a built-in tool with all necessary flags set appropriately.
		  /// Built-in tools are not MCP servers and typically cannot be deleted.
		  /// Returns True if successful.
		  
		  If name.Trim = "" Or command.Trim = "" Then Return False
		  
		  Try
		    DB.ExecuteSQL("INSERT INTO tools (name, command, arguments, description, enabled, built_in, can_delete, is_mcp_server) VALUES (?, ?, ?, ?, 1, 1, ?, 0)", _
		    name.Trim, command.Trim, arguments, description, If(canDelete, 1, 0))
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.AddBuiltInTool error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 41646473206120746F6F6C206F66207468652073706563696669656420606E616D656020776974682060636F6D6D616E64602C206064657363726970696F6E60206F7074696F6E616C2060617267756D656E747360206173206120737472696E672E2052657475726E732054727565206966207468652073657276657220776173206164646564207375636365737366756C6C792E
		Protected Function AddTool(name As String, command As String, description As String, arguments As String = "") As Boolean
		  /// Adds a tool of the specified `name` with `command`, `description` and optional `arguments` as a string.
		  /// Returns True if the server was added successfully.
		  
		  If name.Trim = "" Or command.Trim = "" Then Return False
		  
		  Try
		    DB.ExecuteSQL("INSERT INTO tools (name, command, arguments, description) VALUES (?, ?, ?, ?)", _
		    name.Trim, command.Trim, arguments, description)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.AddTool error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4D61726B73206D657373616765732061732061726368697665642062792073657474696E6720617263686976656405F617420746F206E6F772E2052657475726E7320746865206E756D626572206F66206D6573736167657320617263686976656
		Protected Function ArchiveMessages(conversationID As Integer, beforeSortOrder As Integer) As Integer
		  /// Marks messages as archived by setting archived_at to now.
		  /// - conversationID: The conversation to archive messages from.
		  /// - beforeSortOrder: Archive messages with sort_order less than this value.
		  /// Returns the number of messages archived.
		  
		  If conversationID <= 0 Then Return 0
		  
		  Try
		    DB.ExecuteSQL("UPDATE messages SET archived_at = CURRENT_TIMESTAMP WHERE conversation_id = ? AND sort_order < ? AND archived_at IS NULL", _
		    conversationID, beforeSortOrder)
		    
		    // Get the number of affected rows.
		    Var rows As RowSet = DB.SelectSQL("SELECT changes() AS cnt")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("cnt").IntegerValue
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.ArchiveMessages error: " + e.Message)
		  End Try
		  
		  Return 0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 417474656D70747320746F20636F6E6E65637420746F207468652064617461626173652066696C652E2052657475726E732054727565206966207375636365737366756C206F722046616C7365206966206E6F742E
		Protected Function Connect() As Boolean
		  /// Attempts to connect to the database file. Returns True if successful or False if not.
		  
		  If DatabaseFile = Nil Then Return False
		  
		  If DatabaseFile.IsFolder Then Return False
		  
		  DB = New SQLiteDatabase
		  
		  DB.DatabaseFile = DatabaseFile
		  
		  Try
		    
		    If DatabaseFile.Exists Then
		      // File exists, just open it.
		      DB.Connect
		    Else
		      // File does not exist, create it (this also opens the connection).
		      DB.CreateDatabase
		    End If
		    
		    // Now we are connected, proceed with setup
		    DB.ExecuteSQL("PRAGMA foreign_keys = ON;")
		    
		    // This is safe to run because we use "CREATE TABLE IF NOT EXISTS".
		    CreateTables
		    
		    // Ensure default built-in tools exist in the database.
		    InitializeDefaultTools
		    
		    Return True
		    
		  Catch e As DatabaseException
		    
		    LogKit.Warning("Unable to connect to database `" + DatabaseFile.NativePath + "`:" + e.Message)
		    
		    Return False
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 437265617465732061206E657720636F6E766572736174696F6E207265636F72642E2052657475726E7320746865206E657720636F6E766572736174696F6E2049442C206F72202D31206F6E206572726F722E
		Protected Function CreateConversation(modelName As String, providerName As String = "", temperature As Double = 0.8, toolsConfig As String = "", projectPath As String = "", projectName As String = "") As Integer
		  /// Creates a new conversation record. Returns the new conversation ID, or -1 on error.
		  
		  If modelName.Trim = "" Then Return -1
		  
		  Try
		    DB.ExecuteSQL("INSERT INTO conversations (model_name, provider_name, temperature, tools_config, project_path, project_name) VALUES (?, ?, ?, ?, ?, ?)", _
		    modelName.Trim, providerName, temperature, toolsConfig, projectPath, projectName)
		    
		    // Get the last inserted row ID.
		    Var rows As RowSet = DB.SelectSQL("SELECT last_insert_rowid() AS id")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("id").IntegerValue
		    End If
		    
		    Return -1
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.CreateConversation error: " + e.Message)
		    Return -1
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732061206465666175756C7420636F6E766572736174696F6E207469746C6520696E2074686520666F726D617420225765206E6F77207469746C6564207468652064617465222E
		Protected Function DefaultConversationTitle(dateTime As DateTime = Nil) As String
		  /// Returns a default conversation title in the format "Untitled: 21 Jan 2025 21:30".
		  /// - dateTime: The date/time to use. If Nil, uses DateTime.Now.

		  If dateTime = Nil Then
		    dateTime = DateTime.Now
		  End If

		  Static months() As String = Array("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

		  Return "Untitled: " + dateTime.Day.ToString + " " + months(dateTime.Month - 1) + " " + _
		  dateTime.Year.ToString + " " + dateTime.Hour.ToString("00") + ":" + dateTime.Minute.ToString("00")

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E732054727565206966207468652073706563696669656420636F6C756D6E2065786973747320696E20746865207461626C652E
		Private Function ColumnExists(tableName As String, columnName As String) As Boolean
		  /// Returns True if the specified column exists in the table.
		  /// Used for schema migration checks.

		  Try
		    Var rows As RowSet = DB.SelectSQL("PRAGMA table_info(" + tableName + ")")
		    For Each row As DatabaseRow In rows
		      If row.Column("name").StringValue = columnName Then
		        Return True
		      End If
		    Next row
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.ColumnExists error: " + e.Message)
		  End Try

		  Return False

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4372656174657320746865206E6563657373617279207461626C6520736368656D6120696620697420646F6573206E6F742065786973742E
		Private Sub CreateTables()
		  /// Creates the necessary table schema if it does not exist.
		  
		  // Conversations table.
		  DB.ExecuteSQL("CREATE TABLE IF NOT EXISTS conversations (" + _
		  "id INTEGER PRIMARY KEY AUTOINCREMENT, " + _
		  "title TEXT, " + _
		  "model_name TEXT NOT NULL, " + _
		  "provider_name TEXT DEFAULT NULL, " + _
		  "temperature DOUBLE DEFAULT 0.8, " + _
		  "tools_config TEXT, " + _
		  "project_path TEXT DEFAULT NULL, " + _
		  "project_name TEXT DEFAULT NULL, " + _
		  "updated_at DATETIME DEFAULT CURRENT_TIMESTAMP, " + _
		  "deleted_at DATETIME DEFAULT NULL" + _
		  ");")
		  
		  // Messages table.
		  DB.ExecuteSQL("CREATE TABLE IF NOT EXISTS messages (" + _
		  "id INTEGER PRIMARY KEY AUTOINCREMENT, " + _
		  "conversation_id INTEGER NOT NULL, " + _
		  "role TEXT NOT NULL, " + _
		  "content TEXT, " + _
		  "thinking TEXT," + _
		  "tool_call_id TEXT, " + _
		  "tool_calls_json TEXT, " + _
		  "sort_order INTEGER NOT NULL, " + _
		  "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " + _
		  "archived_at DATETIME DEFAULT NULL, " + _
		  "is_summary INTEGER DEFAULT 0, " + _
		  "model_name TEXT DEFAULT NULL, " + _
		  "provider_name TEXT DEFAULT NULL, " + _
		  "FOREIGN KEY(conversation_id) REFERENCES conversations(id) ON DELETE CASCADE" + _
		  ");")

		  // Schema migration: Add model_name and provider_name columns if they don't exist.
		  // Check using PRAGMA table_info before attempting ALTER TABLE.
		  If Not ColumnExists("messages", "model_name") Then
		    DB.ExecuteSQL("ALTER TABLE messages ADD COLUMN model_name TEXT DEFAULT NULL")
		  End If

		  If Not ColumnExists("messages", "provider_name") Then
		    DB.ExecuteSQL("ALTER TABLE messages ADD COLUMN provider_name TEXT DEFAULT NULL")
		  End If

		  // Schema migration: Add thinking_signature column if it doesn't exist.
		  // Required by the Claude API when echoing back thinking blocks.
		  If Not ColumnExists("messages", "thinking_signature") Then
		    DB.ExecuteSQL("ALTER TABLE messages ADD COLUMN thinking_signature TEXT DEFAULT NULL")
		  End If

		  // Message images table (For multimodal history).
		  DB.ExecuteSQL("CREATE TABLE IF NOT EXISTS message_images (" + _
		  "id INTEGER PRIMARY KEY AUTOINCREMENT, " + _
		  "message_id INTEGER NOT NULL, " + _
		  "base64_data TEXT NOT NULL, " + _
		  "format TEXT, " + _
		  "FOREIGN KEY(message_id) REFERENCES messages(id) ON DELETE CASCADE" + _
		  ");")
		  
		  // Tools table.
		  // Stores Model Context Protocol server configurations and references to built-in tools.
		  DB.ExecuteSQL("CREATE TABLE IF NOT EXISTS tools (" + _
		  "id INTEGER PRIMARY KEY AUTOINCREMENT, " + _
		  "name TEXT NOT NULL UNIQUE, " + _
		  "command TEXT NOT NULL, " + _
		  "arguments TEXT DEFAULT '', " + _
		  "enabled INTEGER DEFAULT 1, " + _
		  "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " + _
		  "can_delete INTEGER DEFAULT 1, " + _
		  "built_in INTEGER DEFAULT 0, " + _
		  "is_mcp_server INTEGER DEFAULT 1, " + _
		  "description TEXT DEFAULT ''" + _
		  ");")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 506572616D6E656E746C792064656C6574657320206120636F6E766572736174696F6E20616E6420616C6C20697473206D6573736167657320284341534341444520646C65746573292E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function DeleteConversation(conversationID As Integer) As Boolean
		  /// Permanently deletes a conversation and all its messages (CASCADE). Returns True if successful.
		  
		  If conversationID <= 0 Then Return False
		  
		  Try
		    DB.ExecuteSQL("DELETE FROM conversations WHERE id = ?", conversationID)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.DeleteConversation error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 44656C657465732061207370656369666963207573657220746F6F6C20627920697473206964656E7469666965722E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function DeleteTool(id As Integer) As Boolean
		  /// Deletes a specific user tool by its identifier. Returns True if successful.
		  /// Built-in tools (can_delete = 0) cannot be deleted.
		  
		  Try
		    DB.ExecuteSQL("DELETE FROM tools WHERE id = ? AND can_delete = 1", id)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.DeleteTool error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657472696576657320616C6C206E6F6E2D6172636869766564206D6573736167657320666F72206120636F6E766572736174696F6E2C206F7264657265642062792073696F72745F6F7264657220415343322E
		Protected Function GetActiveMessagesForConversation(conversationID As Integer) As DBMessage()
		  /// Retrieves all non-archived messages for a conversation, ordered by sort_order ASC.
		  /// This excludes archived messages but includes summary messages.
		  
		  Var messages() As DBMessage
		  
		  If conversationID <= 0 Then Return messages
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM messages WHERE conversation_id = ? AND archived_at IS NULL ORDER BY sort_order ASC", conversationID)
		    
		    For Each row As DatabaseRow In rows
		      Var msg As New DBMessage
		      msg.ID = row.Column("id").IntegerValue
		      msg.ConversationID = row.Column("conversation_id").IntegerValue
		      msg.Role = row.Column("role").StringValue
		      msg.Content = row.Column("content").StringValue
		      msg.Thinking = row.Column("thinking").StringValue
		      msg.ThinkingSignature = row.Column("thinking_signature").StringValue
		      msg.ToolCallID = row.Column("tool_call_id").StringValue
		      msg.ToolCallsJSON = row.Column("tool_calls_json").StringValue
		      msg.SortOrder = row.Column("sort_order").IntegerValue
		      msg.CreatedAt = If(row.Column("created_at") <> Nil, row.Column("created_at").DateTimeValue, Nil)
		      msg.ArchivedAt = If(row.Column("archived_at") <> Nil, row.Column("archived_at").DateTimeValue, Nil)
		      msg.IsSummary = row.Column("is_summary").IntegerValue = 1
		      msg.ModelName = row.Column("model_name").StringValue
		      msg.ProviderName = row.Column("provider_name").StringValue

		      // Load images for this message.
		      msg.Images = GetImagesForMessage(msg.ID)

		      messages.Add(msg)
		    Next row

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetActiveMessagesForConversation error: " + e.Message)
		  End Try
		  
		  Return messages
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320746865206E756D626572206F662061726368697665642D206D65737361676507320666F722061206261636F6E766572736174696F6E2
		Protected Function GetArchivedMessageCount(conversationID As Integer) As Integer
		  /// Returns the number of archived messages for a conversation.
		  
		  If conversationID <= 0 Then Return 0
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT COUNT(*) AS cnt FROM messages WHERE conversation_id = ? AND archived_at IS NOT NULL", conversationID)
		    
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("cnt").IntegerValue
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetArchivedMessageCount error: " + e.Message)
		  End Try
		  
		  Return 0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320746865206E756D626572206F66206163746976652028206E6F6E2D64656C6574656429636F6E766572736174696F6E732E
		Protected Function GetConversationCount() As Integer
		  /// Returns the number of active (non-deleted) conversations.

		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT COUNT(*) AS cnt FROM conversations WHERE deleted_at IS NULL")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("cnt").IntegerValue
		    End If
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetConversationCount error: " + e.Message)
		  End Try

		  Return 0

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657472696576657320612073696E67656C20636F6E766572736174696F6E206279204944692E2052657475726E73204E696C206966206E6F7420666F756E642E
		Protected Function GetConversation(conversationID As Integer) As DBConversation
		  /// Retrieves a single conversation by ID. Returns Nil if not found.
		  
		  If conversationID <= 0 Then Return Nil
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM conversations WHERE id = ? AND deleted_at IS NULL", conversationID)
		    
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Var conv As New DBConversation
		      conv.ID = rows.Column("id").IntegerValue
		      conv.Title = rows.Column("title").StringValue
		      conv.ModelName = rows.Column("model_name").StringValue
		      conv.ProviderName = rows.Column("provider_name").StringValue
		      conv.Temperature = rows.Column("temperature").DoubleValue
		      conv.ToolsConfig = rows.Column("tools_config").StringValue
		      conv.ProjectPath = rows.Column("project_path").StringValue
		      conv.ProjectName = rows.Column("project_name").StringValue
		      conv.UpdatedAt = If(rows.Column("updated_at") <> Nil, rows.Column("updated_at").DateTimeValue, Nil)
		      conv.DeletedAt = If(rows.Column("deleted_at") <> Nil, rows.Column("deleted_at").DateTimeValue, Nil)
		      Return conv
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetConversation error: " + e.Message)
		  End Try
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657472696576657320616C6C20696D6167657320666F722061207370636966696320656D7373616765622E
		Protected Function GetImagesForMessage(messageID As Integer) As DBMessageImage()
		  /// Retrieves all images for a specific message.
		  
		  Var images() As DBMessageImage
		  
		  If messageID <= 0 Then Return images
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM message_images WHERE message_id = ?", messageID)
		    
		    For Each row As DatabaseRow In rows
		      Var img As New DBMessageImage
		      img.ID = row.Column("id").IntegerValue
		      img.MessageID = row.Column("message_id").IntegerValue
		      img.Base64Data = row.Column("base64_data").StringValue
		      img.Format = row.Column("format").StringValue
		      images.Add(img)
		    Next row
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetImagesForMessage error: " + e.Message)
		  End Try
		  
		  Return images
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657472696576657320616C6C206D6573736167657320666F72206120636F6E766572736174696F6E2C206F7264657265642062792073696F72745F6F7264657220415343322E
		Protected Function GetMessagesForConversation(conversationID As Integer) As DBMessage()
		  /// Retrieves all messages for a conversation, ordered by sort_order ASC.
		  
		  Var messages() As DBMessage
		  
		  If conversationID <= 0 Then Return messages
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM messages WHERE conversation_id = ? ORDER BY sort_order ASC", conversationID)
		    
		    For Each row As DatabaseRow In rows
		      Var msg As New DBMessage
		      msg.ID = row.Column("id").IntegerValue
		      msg.ConversationID = row.Column("conversation_id").IntegerValue
		      msg.Role = row.Column("role").StringValue
		      msg.Content = row.Column("content").StringValue
		      msg.Thinking = row.Column("thinking").StringValue
		      msg.ThinkingSignature = row.Column("thinking_signature").StringValue
		      msg.ToolCallID = row.Column("tool_call_id").StringValue
		      msg.ToolCallsJSON = row.Column("tool_calls_json").StringValue
		      msg.SortOrder = row.Column("sort_order").IntegerValue
		      msg.CreatedAt = If(row.Column("created_at") <> Nil, row.Column("created_at").DateTimeValue, Nil)
		      msg.ModelName = row.Column("model_name").StringValue
		      msg.ProviderName = row.Column("provider_name").StringValue

		      // Load images for this message.
		      msg.Images = GetImagesForMessage(msg.ID)

		      messages.Add(msg)
		    Next row

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetMessagesForConversation error: " + e.Message)
		  End Try
		  
		  Return messages
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320746865206E65787420736F72745F6F726465722076616C756520666F72206120636F6E76657274696F6E2E
		Protected Function GetNextSortOrder(conversationID As Integer) As Integer
		  /// Returns the next sort_order value for a conversation.
		  
		  If conversationID <= 0 Then Return 0
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT COALESCE(MAX(sort_order), -1) + 1 AS next_order FROM messages WHERE conversation_id = ?", conversationID)
		    
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("next_order").IntegerValue
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetNextSortOrder error: " + e.Message)
		  End Try
		  
		  Return 0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320726563656E7420636F6E766572736174696F6E7320286E6F7420736F66742D64656C65746564292C206F726465726564206279207570646174645F61742044455343322E
		Protected Function GetRecentConversations(limit As Integer = 50) As DBConversation()
		  /// Returns recent conversations (not soft-deleted), ordered by updated_at DESC.
		  
		  Var conversations() As DBConversation
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM conversations WHERE deleted_at IS NULL ORDER BY updated_at DESC LIMIT ?", limit)
		    
		    For Each row As DatabaseRow In rows
		      Var conv As New DBConversation
		      conv.ID = row.Column("id").IntegerValue
		      conv.Title = row.Column("title").StringValue
		      conv.ModelName = row.Column("model_name").StringValue
		      conv.ProviderName = row.Column("provider_name").StringValue
		      conv.Temperature = row.Column("temperature").DoubleValue
		      conv.ToolsConfig = row.Column("tools_config").StringValue
		      conv.ProjectPath = row.Column("project_path").StringValue
		      conv.ProjectName = row.Column("project_name").StringValue
		      conv.UpdatedAt = If(row.Column("updated_at") <> Nil, row.Column("updated_at").DateTimeValue, Nil)
		      conv.DeletedAt = If(row.Column("deleted_at") <> Nil, row.Column("deleted_at").DateTimeValue, Nil)
		      conversations.Add(conv)
		    Next row
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.GetRecentConversations error: " + e.Message)
		  End Try
		  
		  Return conversations
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 496E697469616C697A65732064656661756C74206275696C742D696E20746F6F6C732069662074686579206172656E277420616C726561647920696E207468652064617461626173652E
		Private Sub InitializeDefaultTools()
		  /// Initializes default built-in tools if they aren't already in the database.
		  /// This method is called during database connection to ensure default tools exist.
		  
		  // ========== ProjectOverview ==========
		  // Lightweight tool for initial codebase orientation (~300-500 tokens).
		  If Not ToolNameExists("ProjectOverview") Then
		    Var desc As String = "Returns a lightweight overview of the Xojo project structure. " + _
		    "Shows top-level folders and items with counts. Use this FIRST to orient yourself in a new codebase." + Chr(10) + Chr(10) + _
		    "OUTPUT: Project name, type, and list of top-level items with:" + Chr(10) + _
		    "- id: Node ID for drilling deeper" + Chr(10) + _
		    "- n: Name" + Chr(10) + _
		    "- t: Type (Folder, Class, Module, Window, etc.)" + Chr(10) + _
		    "- items/members: Count of contained items" + Chr(10) + Chr(10) + _
		    "NEXT STEPS: Use ListItems(nodeId) to explore a folder, or GetSignatures(nodeId) to see class APIs."
		    
		    Call AddBuiltInTool("ProjectOverview", "builtin-project-overview", desc, "", False)
		  End If
		  
		  // ========== ListItems ==========
		  // Lists children of a node (~500-1000 tokens).
		  If Not ToolNameExists("ListItems") Then
		    Var desc As String = "Lists the immediate children of a project node. " + _
		    "Use to drill down into folders, classes, or modules." + Chr(10) + Chr(10) + _
		    "REQUIRED: nodeId - Get this from ProjectOverview or a previous ListItems call." + Chr(10) + Chr(10) + _
		    "OUTPUT: Array of children with:" + Chr(10) + _
		    "- id: Node ID for further drilling" + Chr(10) + _
		    "- n: Name" + Chr(10) + _
		    "- t: Type" + Chr(10) + _
		    "- For methods: ret (return type), params (count)" + Chr(10) + _
		    "- For properties: dt (data type)" + Chr(10) + _
		    "- For containers: items/members count" + Chr(10) + Chr(10) + _
		    "NEXT STEPS: Use GetSignatures for class/module APIs, or ReadCode for method implementation."
		    
		    Call AddBuiltInTool("ListItems", "builtin-list-items", desc, "", False)
		  End If
		  
		  // ========== GetSignatures ==========
		  // Returns method/property signatures (~500-1000 tokens).
		  If Not ToolNameExists("GetSignatures") Then
		    Var desc As String = "Returns method and property signatures for a class or module WITHOUT code. " + _
		    "Use to understand a class's API before reading specific implementations." + Chr(10) + Chr(10) + _
		    "REQUIRED: nodeId - The class or module to inspect." + Chr(10) + _
		    "OPTIONAL: includePrivate - Include private members (default: false)." + Chr(10) + Chr(10) + _
		    "OUTPUT:" + Chr(10) + _
		    "- methods: [{id, n (name), a (access), ret (return), params}]" + Chr(10) + _
		    "- properties: [{n, dt (dataType), a}]" + Chr(10) + _
		    "- constants: [{n, dt, v (value)}]" + Chr(10) + _
		    "- events: [{id, n}]" + Chr(10) + _
		    "- For classes: super (superclass), interfaces" + Chr(10) + Chr(10) + _
		    "NEXT STEPS: Use ReadCode with a method's nodeId to see its implementation."
		    
		    Call AddBuiltInTool("GetSignatures", "builtin-get-signatures", desc, "", False)
		  End If
		  
		  // ========== ReadCode ==========
		  // Reads specific method/event code (~200-500 tokens overhead + code size).
		  If Not ToolNameExists("ReadCode") Then
		    Var desc As String = "Reads the actual code implementation of a specific method or event. " + _
		    "Use ONLY after identifying the method via GetSignatures." + Chr(10) + Chr(10) + _
		    "REQUIRED: nodeId - The method or event node ID from GetSignatures." + Chr(10) + Chr(10) + _
		    "OUTPUT:" + Chr(10) + _
		    "- Method signature as comment" + Chr(10) + _
		    "- Line count" + Chr(10) + _
		    "- Full code implementation" + Chr(10) + Chr(10) + _
		    "NOTE: Only works on Method and Event nodes. For properties, the value is in GetSignatures."
		    
		    Call AddBuiltInTool("ReadCode", "builtin-read-code", desc, "", False)
		  End If
		  
		  // ========== SearchCode ==========
		  // Grep-like code search (~500 tokens).
		  If Not ToolNameExists("SearchCode") Then
		    Var desc As String = "Searches the entire project for a text pattern (case-insensitive). " + _
		    "Use to find where something is used or defined." + Chr(10) + Chr(10) + _
		    "REQUIRED: pattern - The text to search for." + Chr(10) + _
		    "OPTIONAL: maxResults - Max matches to return (default: 20, max: 100)." + Chr(10) + Chr(10) + _
		    "OUTPUT: Array of matches with:" + Chr(10) + _
		    "- id: Node ID to read full code" + Chr(10) + _
		    "- n: Method/event name" + Chr(10) + _
		    "- t: Node type" + Chr(10) + _
		    "- parent: Containing class/module name" + Chr(10) + _
		    "- line: Line number of match" + Chr(10) + _
		    "- snippet: Code snippet containing match" + Chr(10) + Chr(10) + _
		    "NEXT STEPS: Use ReadCode with a match's nodeId to see full implementation."
		    
		    Call AddBuiltInTool("SearchCode", "builtin-search-code", desc, "", False)
		  End If

		  // ========== SearchDocs ==========
		  // Searches the Xojo documentation docset.
		  If Not ToolNameExists("SearchDocs") Then
		    Var desc As String = "Searches Xojo documentation and retrieves content as clean Markdown." + Chr(10) + Chr(10) + _
		    "PARAMETERS:" + Chr(10) + _
		    "- query: Search term (e.g., 'DesktopButton', 'TextField'). Required for search mode." + Chr(10) + _
		    "- maxResults: Max results to return (default: 10, max: 50)." + Chr(10) + _
		    "- entryPath: Documentation path to retrieve content for." + Chr(10) + _
		    "- sections: For API pages - 'overview' (default) or 'full'." + Chr(10) + _
		    "- member: For API pages - specific property/method/event name (e.g., 'Paint', 'Enabled')." + Chr(10) + Chr(10) + _
		    "MODES:" + Chr(10) + _
		    "1. SEARCH MODE (query): Find documentation entries." + Chr(10) + _
		    "2. OVERVIEW MODE (entryPath): Get class overview with tables (~2-5K chars)." + Chr(10) + _
		    "3. MEMBER MODE (entryPath + member): Get ONE specific member's details (~500 chars)." + Chr(10) + _
		    "4. FULL MODE (entryPath + sections='full'): Get everything (~20-50K chars)." + Chr(10) + Chr(10) + _
		    "EFFICIENCY GUIDE - Choose the right mode:" + Chr(10) + _
		    "- 'What properties does X have?' -> Use overview (default)" + Chr(10) + _
		    "- 'How does the Paint event work?' -> Use member='Paint'" + Chr(10) + _
		    "- 'Explain DesktopCanvas in full detail' -> Use sections='full'" + Chr(10) + _
		    "- Topic/guide pages -> Always return full content (no filtering available)" + Chr(10) + Chr(10) + _
		    "EXAMPLES:" + Chr(10) + _
		    "1. SearchDocs(query='DesktopCanvas') -> Find the class" + Chr(10) + _
		    "2. SearchDocs(entryPath='api/.../desktopcanvas.html') -> Get overview (tables)" + Chr(10) + _
		    "3. SearchDocs(entryPath='api/.../desktopcanvas.html', member='Paint') -> Get Paint event details" + Chr(10) + _
		    "4. SearchDocs(entryPath='api/.../desktopcanvas.html', sections='full') -> Get everything"
		    
		    Call AddBuiltInTool("SearchDocs", "builtin-search-docs", desc, "", False)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 5361766573206120206D65737361676520746F207468652064617461626173652E2052657475726E7320746865206D657373616765204944202C206F72202D31206F6E206572726F722E
		Protected Function SaveMessage(conversationID As Integer, role As String, content As String, thinking As String, thinkingSignature As String, toolCallID As String, toolCallsJSON As String, sortOrder As Integer, createdAt As DateTime, modelName As String = "", providerName As String = "") As Integer
		  /// Saves a message to the database. Returns the message ID, or -1 on error.
		  /// For assistant messages, `modelName` and `providerName` record which model generated the response.
		  /// The `thinkingSignature` is required by the Claude API when echoing back thinking blocks.
		  /// The `createdAt` parameter stores the message timestamp in local time to avoid timezone issues.

		  If conversationID <= 0 Or role.Trim = "" Then Return -1

		  Try
		    DB.ExecuteSQL("INSERT INTO messages (conversation_id, role, content, thinking, thinking_signature, tool_call_id, tool_calls_json, sort_order, created_at, model_name, provider_name) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)", _
		    conversationID, role.Trim, content, thinking, thinkingSignature, toolCallID, toolCallsJSON, sortOrder, createdAt, modelName, providerName)

		    // Get the last inserted row ID.
		    Var rows As RowSet = DB.SelectSQL("SELECT last_insert_rowid() AS id")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("id").IntegerValue
		    End If

		    Return -1

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SaveMessage error: " + e.Message)
		    Return -1
		  End Try

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 536176657320616E20696D61676520617474616368656420746F2061206D6573736167652E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function SaveMessageImage(messageID As Integer, base64Data As String, format As String) As Boolean
		  /// Saves an image attached to a message. Returns True if successful.
		  
		  If messageID <= 0 Or base64Data = "" Then Return False
		  
		  Try
		    DB.ExecuteSQL("INSERT INTO message_images (message_id, base64_data, format) VALUES (?, ?, ?)", _
		    messageID, base64Data, format)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SaveMessageImage error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 5361766573206120737506D6D617279206D65737361676520746F207468652064617461626173652E2052657475726E7320746865206D657373616765204944206F72202D31206F6E206572726F722
		Protected Function SaveSummaryMessage(conversationID As Integer, content As String, sortOrder As Integer) As Integer
		  /// Saves a summary message to the database.
		  /// Summary messages are marked with is_summary = 1 and have role = "system".
		  /// Returns the message ID, or -1 on error.
		  
		  If conversationID <= 0 Or content.Trim = "" Then Return -1
		  
		  Try
		    DB.ExecuteSQL("INSERT INTO messages (conversation_id, role, content, thinking, tool_call_id, tool_calls_json, sort_order, is_summary) VALUES (?, ?, ?, '', '', '', ?, 1)", _
		    conversationID, "system", content.Trim, sortOrder)
		    
		    // Get the last inserted row ID.
		    Var rows As RowSet = DB.SelectSQL("SELECT last_insert_rowid() AS id")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("id").IntegerValue
		    End If
		    
		    Return -1
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SaveSummaryMessage error: " + e.Message)
		    Return -1
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 536561726368657320636F6E766572736174696F6E7320627920636F6E74656E7420696E207573657220616E6420617373697374616E74206D657373616765732E
		Protected Function SearchConversations(query As String, limit As Integer = 50) As Dictionary()
		  /// Searches conversations by content in user and assistant messages.
		  /// Excludes tool role messages, thinking blocks, and summary messages.
		  /// Returns matching conversations with match context, ordered by updated_at DESC.
		  ///
		  /// @param query The search term to find in message content.
		  /// @param limit Maximum number of conversations to return.
		  /// @return Array of Dictionaries with keys: conversation (DBConversation), matchContent (String), matchRole (String).

		  Var results() As Dictionary

		  If query.Trim = "" Then Return results

		  Try
		    // Prepare the search pattern for LIKE matching (case-insensitive in SQLite by default for ASCII).
		    Var searchPattern As String = "%" + query.Trim + "%"

		    // Query for conversations with their first matching message.
		    // Uses GROUP BY to get one row per conversation.
		    // - Exclude tool role messages (tool results)
		    // - Exclude archived messages
		    // - Exclude summary messages
		    // - Search in content field only (not thinking or tool_calls_json)
		    Var rows As RowSet = DB.SelectSQL( _
		    "SELECT c.*, " + _
		    "COALESCE(m.content, '') AS match_content, " + _
		    "m.role AS match_role " + _
		    "FROM conversations c " + _
		    "INNER JOIN messages m ON c.id = m.conversation_id " + _
		    "WHERE c.deleted_at IS NULL " + _
		    "AND m.archived_at IS NULL " + _
		    "AND m.is_summary = 0 " + _
		    "AND m.role IN ('user', 'assistant') " + _
		    "AND m.content LIKE ? " + _
		    "GROUP BY c.id " + _
		    "ORDER BY c.updated_at DESC " + _
		    "LIMIT ?", _
		    searchPattern, limit)

		    For Each row As DatabaseRow In rows
		      Var conv As New DBConversation
		      conv.ID = row.Column("id").IntegerValue
		      conv.Title = row.Column("title").StringValue
		      conv.ModelName = row.Column("model_name").StringValue
		      conv.ProviderName = row.Column("provider_name").StringValue
		      conv.Temperature = row.Column("temperature").DoubleValue
		      conv.ToolsConfig = row.Column("tools_config").StringValue
		      conv.ProjectPath = row.Column("project_path").StringValue
		      conv.ProjectName = row.Column("project_name").StringValue
		      conv.UpdatedAt = If(row.Column("updated_at") <> Nil, row.Column("updated_at").DateTimeValue, Nil)
		      conv.DeletedAt = If(row.Column("deleted_at") <> Nil, row.Column("deleted_at").DateTimeValue, Nil)

		      Var matchContent As String = row.Column("match_content").StringValue
		      Var matchRole As String = row.Column("match_role").StringValue

		      Var result As New Dictionary
		      result.Value("conversation") = conv
		      result.Value("matchContent") = matchContent
		      result.Value("matchRole") = matchRole
		      results.Add(result)
		    Next row

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SearchConversations error: " + e.Message)
		  End Try

		  Return results

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 536574732074686520746F6F6C20656E61626C656420737461747573206279206964656E7469666965722E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function SetToolServerEnabled(id As Integer, enabled As Boolean) As Boolean
		  /// Sets the tool enabled status by identifier. Returns True if successful.
		  
		  Try
		    DB.ExecuteSQL("UPDATE tools SET enabled = ? WHERE id = ?", If(enabled, 1, 0), id)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SetToolEnabled error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 536F66742064656C6574657320206120636F6E766572736174696F6E206279207365747469676E672064656C657465645F61742E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function SoftDeleteConversation(conversationID As Integer) As Boolean
		  /// Soft deletes a conversation by setting deleted_at. Returns True if successful.
		  
		  If conversationID <= 0 Then Return False
		  
		  Try
		    DB.ExecuteSQL("UPDATE conversations SET deleted_at = CURRENT_TIMESTAMP WHERE id = ?", conversationID)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.SoftDeleteConversation error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732054727565206966206120746F6F6C207769746820746865207370656369666965642060746F6F6C4E616D656020616C726561647920657869737473206578636C7564696E6720746865206F6E65207769746820746865207370656369666965642060657863657074496460206964656E7469666965722E
		Protected Function ToolNameExists(toolName As String, exceptId As Integer = -1) As Boolean
		  /// Returns True if a tool with the specified `toolName` already exists excluding the one
		  /// with the specified `exceptId` identifier.
		  /// Use exceptId = -1 to check against all tools.
		  
		  Try
		    Var rows As RowSet
		    If exceptId > 0 Then
		      rows = DB.SelectSQL("SELECT COUNT(*) AS cnt FROM tools WHERE name = ? AND id != ?", _
		      toolName.Trim, exceptId)
		    Else
		      rows = DB.SelectSQL("SELECT COUNT(*) AS cnt FROM tools WHERE name = ?", toolName.Trim)
		    End If
		    
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("cnt").IntegerValue > 0
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.ToolNameExists error: " + e.Message)
		  End Try
		  
		  Return False
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320616E206172726179206F6620616C6C20746F6F6C732066726F6D207468652064617461626173652E
		Protected Function Tools() As DBTool()
		  /// Returns an array of all tools from the database.
		  
		  Var tools() As DBTool
		  
		  Try
		    Var rows As RowSet = DB.SelectSQL("SELECT * FROM tools ORDER BY name ASC")
		    
		    For Each row As DatabaseRow In rows
		      Var tool As New DBTool
		      tool.ID = row.Column("id").IntegerValue
		      tool.Name = row.Column("name").StringValue
		      tool.Command = row.Column("command").StringValue
		      tool.Arguments = row.Column("arguments").StringValue
		      tool.Enabled = row.Column("enabled").IntegerValue = 1
		      tool.CreatedAt = If(row.Column("created_at") <> Nil, row.Column("created_at").DateTimeValue, Nil)
		      tool.CanDelete = row.Column("can_delete").IntegerValue = 1
		      tool.BuiltIn = row.Column("built_in").IntegerValue = 1
		      tool.Description = row.Column("description").StringValue
		      tool.IsMCPServer = row.Column("is_mcp_server").IntegerValue = 1
		      tools.Add(tool)
		    Next row
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.Tools error: " + e.Message)
		  End Try
		  
		  Return tools
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 526573746F72657320616C6C206172636869766564206D65737361676573206279207365747469676E6720617263686976656405F617420746F204E696C2E2052657475726E7320746865206E756D626572206F66206D65737361676573207265737461746F7265642
		Protected Function UnarchiveMessages(conversationID As Integer) As Integer
		  /// Restores all archived messages by setting archived_at to Nil.
		  /// Also removes any summary messages from the conversation.
		  /// Returns the number of messages restored.
		  
		  If conversationID <= 0 Then Return 0
		  
		  Try
		    // First, delete any summary messages.
		    DB.ExecuteSQL("DELETE FROM messages WHERE conversation_id = ? AND is_summary = 1", conversationID)
		    
		    // Then restore archived messages.
		    DB.ExecuteSQL("UPDATE messages SET archived_at = NULL WHERE conversation_id = ? AND archived_at IS NOT NULL", conversationID)
		    
		    // Get the number of affected rows.
		    Var rows As RowSet = DB.SelectSQL("SELECT changes() AS cnt")
		    If rows <> Nil And Not rows.AfterLastRow Then
		      Return rows.Column("cnt").IntegerValue
		    End If
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.UnarchiveMessages error: " + e.Message)
		  End Try
		  
		  Return 0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 557064617465732074686520757064617465645F617420746969656D737461706D20746F206E6F772E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function UpdateConversationTimestamp(conversationID As Integer) As Boolean
		  /// Updates the updated_at timestamp to now. Returns True if successful.
		  
		  If conversationID <= 0 Then Return False
		  
		  Try
		    DB.ExecuteSQL("UPDATE conversations SET updated_at = CURRENT_TIMESTAMP WHERE id = ?", conversationID)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.UpdateConversationTimestamp error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 55706461746573207468652070726F6A65637420706174680D616E64206E616D6520666F7220616E206578697374696E6720636F6E766572736174696F6E2E
		Protected Function UpdateConversationProject(conversationID As Integer, projectPath As String, projectName As String) As Boolean
		  /// Updates the project path and name for an existing conversation.
		  /// Used when associating a conversation with a project mid-conversation.
		  /// Returns True if successful.

		  If conversationID <= 0 Then Return False

		  Try
		    DB.ExecuteSQL("UPDATE conversations SET project_path = ?, project_name = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?", _
		    projectPath, projectName, conversationID)
		    Return True

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.UpdateConversationProject error: " + e.Message)
		    Return False
		  End Try

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 5570646174657320746865207469746C65206F66206120636F6E766572736174696F6E2E2052657475726E73205472756520696620737563636573736675552E
		Protected Function UpdateConversationTitle(conversationID As Integer, title As String) As Boolean
		  /// Updates the title of a conversation. Returns True if successful.

		  If conversationID <= 0 Then Return False

		  Try
		    DB.ExecuteSQL("UPDATE conversations SET title = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?", _
		    title, conversationID)
		    Return True

		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.UpdateConversationTitle error: " + e.Message)
		    Return False
		  End Try

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 55706461746573207468652060636F6D6D616E64602C20606465736372697074696F6E60206F7220606172677360206F66206120746F6F6C2062792069747320696D6465746E69666965722E2052657475726E732054727565206966207375636365737366756C2E
		Protected Function UpdateTool(id As Integer, name As String, command As String, description As String, arguments As String) As Boolean
		  /// Updates the `name`, `command`, `description`, and `arguments` of a tool by its identifier.
		  /// Returns True if successful.
		  
		  If name.Trim = "" Or command.Trim = "" Then Return False
		  
		  Try
		    DB.ExecuteSQL("UPDATE tools SET name = ?, command = ?, arguments = ?, description = ? WHERE id = ?", _
		    name.Trim, command.Trim, arguments, description, id)
		    Return True
		    
		  Catch e As DatabaseException
		    LogKit.Error("DatabaseManager.UpdateTool error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod


	#tag Property, Flags = &h1, Description = 5468652066696C65206F6E206469736B20636F6E7461696E696E67207468652053514C6974652064617461626173652E
		Protected DatabaseFile As FolderItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 41207265666572656E636520746F207468652061637475616C2053514C206461746162617365206F626A6563742E
		Private DB As SQLiteDatabase
	#tag EndProperty

	#tag ComputedProperty, Flags = &h1
		#tag Getter
			Get
			  Return SpecialFolder.UserHome.Child(App.Name + ".data").NativePath
			End Get
		#tag EndGetter
		Protected DefaultDatabasePath As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h1, Description = 547275652069662074686520646174616261736520697320636F6E6E65637465642E
		#tag Getter
			Get
			  Return DB <> Nil And DB.IsConnected
			  
			End Get
		#tag EndGetter
		Protected IsConnected As Boolean
	#tag EndComputedProperty


	#tag ViewBehavior
		#tag ViewProperty
			Name="Name"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Index"
			Visible=true
			Group="ID"
			InitialValue="-2147483648"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Super"
			Visible=true
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Left"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=true
			Group="Position"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Module
#tag EndModule
