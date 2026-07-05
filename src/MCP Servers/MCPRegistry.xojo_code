#tag Module
Protected Module MCPRegistry
	#tag Method, Flags = &h21, Description = 436F6E666967757265732074686520706172616D657465727320666F7220612062756C69742D696E20746F6F6C2E
		Private Sub ConfigureBuiltInToolParameters(tool As LLMTool)
		  /// Configures the parameters for a built-in tool.
		  ///
		  /// This method adds appropriate parameters to each built-in tool
		  /// based on its name.
		  
		  Select Case tool.Name

		  Case "ProjectOverview"
		    // Lightweight project structure overview.
		    tool.AddStringParameter("projectPath", "string", _
		    "Path to .xojo_project file. Omit to use IDE-connected project.", "")
		    
		  Case "ListItems"
		    // Lists children of a node.
		    tool.AddStringParameter("projectPath", "string", _
		    "Path to .xojo_project file. Omit to use IDE-connected project.", "")
		    
		    tool.AddStringParameter("nodeId", "string", _
		    "REQUIRED. Node ID to list children of (from ProjectOverview or previous ListItems).", "")
		    
		  Case "GetSignatures"
		    // Returns method/property signatures.
		    tool.AddStringParameter("projectPath", "string", _
		    "Path to .xojo_project file. Omit to use IDE-connected project.", "")
		    
		    tool.AddStringParameter("nodeId", "string", _
		    "REQUIRED. Class or module node ID to get signatures from.", "")
		    
		    tool.AddBooleanParameter("includePrivate", "boolean", _
		    "Include private members in output. Default: false.", False)
		    
		  Case "ReadCode"
		    // Reads method/event code.
		    tool.AddStringParameter("projectPath", "string", _
		    "Path to .xojo_project file. Omit to use IDE-connected project.", "")
		    
		    tool.AddStringParameter("nodeId", "string", _
		    "REQUIRED. Method or event node ID from GetSignatures.", "")
		    
		  Case "SearchCode"
		    // Grep-like code search.
		    tool.AddStringParameter("projectPath", "string", _
		    "Path to .xojo_project file. Omit to use IDE-connected project.", "")
		    
		    tool.AddStringParameter("pattern", "string", _
		    "REQUIRED. Text pattern to search for (case-insensitive).", "")
		    
		    tool.AddNumberParameter("maxResults", "number", _
		    "Maximum results to return. Default: 20, Max: 100.", 20)
		    
		  Case "SearchDocs"
		    // Xojo documentation search tool.
		    tool.AddStringParameter("query", "string", _
		    "The search term to look for in the documentation (e.g., 'DesktopButton', 'JSONItem').", "")

		    tool.AddNumberParameter("maxResults", "number", _
		    "Maximum results to return. Default: 10, Max: 50.", 10)

		    tool.AddStringParameter("entryPath", "string", _
		    "If provided, returns the Markdown content for this specific documentation entry path.", "")

		    tool.AddStringParameter("sections", "string", _
		    "For API reference pages only. Controls which sections to include: " + _
		    "'overview' (default) = description + property/method/event tables only; " + _
		    "'full' = all content including detailed descriptions. " + _
		    "Topic/guide pages always return full content.", "overview")

		    tool.AddStringParameter("member", "string", _
		    "For API reference pages only. If provided, returns ONLY the detailed description " + _
		    "for this specific property, method, or event (e.g., 'Paint', 'Refresh', 'Enabled'). " + _
		    "Much more efficient than sections='full' when you need details on one member.", "")

		  End Select
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4578656375746573206120746F6F6C2063616C6C2C20726F7574696E6720746F2074686520617070726F707269617465204D4350207365727665722E202D20746F6F6C4E616D653A20546865206E616D65206F662074686520746F6F6C20746F2063616C6C2E202D20617267756D656E74733A2054686520746F6F6C20617267756D656E7473202866726F6D20746865206D6F64656C2C206173204A534F4E292E2052657475726E7320746865204D4350546F6F6C526573756C7420636F6E7461696E696E67207465787420616E64206F7074696F6E616C20696D616765732E
		Protected Function ExecuteTool(toolName As String, arguments As JSONItem) As MCPToolResult
		  /// Executes a tool call, routing to the appropriate MCP server or built-in handler.
		  /// - toolName: The name of the tool to call.
		  /// - arguments: The tool arguments (from the model, as JSON).
		  /// Returns the MCPToolResult containing text and optional images.
		  
		  // Check if this is a built-in tool first.
		  If IsBuiltInTool(toolName) Then
		    Return BuiltInTools.ExecuteTool(toolName, arguments)
		  End If
		  
		  // Find which server handles this tool.
		  If Not ToolNameServerMap.HasKey(toolName) Then
		    Var result As New MCPToolResult
		    result.AddText("Error: Unknown tool '" + toolName + "'")
		    Return result
		  End If
		  
		  Var serverCommandArgs As Pair = ToolNameServerMap.Value(toolName)
		  Var serverCommand As String = serverCommandArgs.Left
		  Var serverArguments As String = serverCommandArgs.Right
		  
		  // Get or create a client for this server.
		  Var client As MCPClient
		  
		  If ActiveClients.HasKey(serverCommand) Then
		    client = ActiveClients.Value(serverCommand)
		    
		    // Check if it's still running.
		    If Not client.IsRunning Then
		      // Restart it.
		      ActiveClients.Remove(serverCommand)
		      client = Nil
		    End If
		  End If
		  
		  If client = Nil Then
		    // Create and start a new client.
		    client = New MCPClient(serverCommand, serverArguments)
		    If Not client.Start Then
		      Var result As New MCPToolResult
		      result.AddText("Error: Failed to start MCP server: " + serverCommand + " " + serverArguments)
		      Return result
		    End If
		    ActiveClients.Value(serverCommand) = client
		  End If
		  
		  // Call the tool.
		  Return client.CallTool(toolName, arguments)
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732074686520646573637269707469696F6E20666F72206120746F6F6C2077697468207468652067697665206E616D652E2052657475726E7320616E20656D70747920737472696E67206966206E6F7420666F756E642E
		Protected Function GetToolDescriptionForName(toolName As String) As String
		  /// Returns the description for a tool with the given name.
		  /// Returns an empty string if not found.
		  
		  For Each tool As LLMTool In AvailableTools
		    If tool.Name = toolName Then
		      Return tool.Description
		    End If
		  Next tool
		  
		  Return ""
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320616E206172726179206F6620746F6F6C206E616D657320666F7220746865207365727665722077697468207468652067697665206E616D652E2052657475726E7320616E20656D7074792061727261792069662074686520736572766572206973206E6F7420666F756E642E
		Protected Function GetToolNamesForServer(serverName As String) As String()
		  /// Returns an array of tool names for the server with the given name.
		  /// Returns an empty array if the server is not found.
		  
		  Var toolNames() As String
		  
		  If ServerToolNamesMap.HasKey(serverName) Then
		    toolNames = ServerToolNamesMap.Value(serverName)
		  End If
		  
		  Return toolNames
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E73205472756520696620746865207265676973747279206B6E6F77732061626F7574207468697320746F6F6C2E
		Protected Function HasTool(toolName As String) As Boolean
		  /// Returns True if the registry knows about this tool.
		  
		  Return ToolNameServerMap.HasKey(toolName)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E73205472756520696620746865207370656369666965640746F6F6C206973206275696C742D696E20287261746865720746861206E204D435020736572766572292E
		Protected Function IsBuiltInTool(toolName As String) As Boolean
		  /// Returns True if the specified tool is built-in (rather than an MCP server).
		  
		  Return BuiltInToolNames.HasKey(toolName)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 5265667265736865732074686520617661696C61626C6520746F6F6C732062792072656164696E6720656E61626C6564204D435020736572766572732066726F6D207468652064617461626173652E2043616C6C207468697320617420617070206C61756E636820616E64207768656E204D4350207365727665727320617265206164646564206F722072656D6F7665642E
		Protected Sub RefreshServersFromDatabase()
		  /// Refreshes the available tools by reading enabled MCP servers from the database.
		  /// Call this at app launch and when MCP servers are added or removed.

		  // Shutdown any active clients and clear all mappings.
		  ShutdownAll
		  ToolNameServerMap.RemoveAll
		  AvailableTools.RemoveAll
		  ServerToolNamesMap.RemoveAll
		  BuiltInToolNames.RemoveAll

		  // Get all tools from the database.
		  Var tools() As DBTool = DatabaseManager.Tools

		  For Each tool As DBTool In tools
		    If Not tool.Enabled Then Continue

		    If tool.BuiltIn Then
		      // This is a built-in tool - add it directly without starting an MCP server.
		      RegisterBuiltInTool(tool)
		    ElseIf tool.IsMCPServer Then
		      // This is an MCP server - register it and discover its tools.
		      Var toolNames() As String = RegisterTool(tool.Command, tool.Arguments)

		      // Store the discovered tool names back on the server object.
		      tool.ToolNames = toolNames

		      // Store the tool names in the map so they can be retrieved later by server name.
		      ServerToolNamesMap.Value(tool.Name) = toolNames
		    End If
		  Next tool

		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5265676973746572732061206275696C742D696E20746F6F6C2066726F6D20612044425820746F6F6C20726563C6F726
		Private Sub RegisterBuiltInTool(tool As DBTool)
		  /// Registers a built-in tool from a DBTool record.
		  /// - tool: The DBTool record from the database.
		  ///
		  /// Built-in tools are added directly to AvailableTools without starting an
		  /// MCP server. They are tracked in BuiltInToolNames for later identification.
		  
		  // Create an LLMTool for this built-in tool.
		  // Built-in tools use their DB name as the tool name.
		  Var llmTool As New LLMTool(tool.Name, tool.Description)
		  
		  // Configure parameters based on the tool name.
		  ConfigureBuiltInToolParameters(llmTool)
		  
		  // Add to the available tools list.
		  AvailableTools.Add(llmTool)
		  
		  // Track this as a built-in tool.
		  BuiltInToolNames.Value(tool.Name) = True
		  
		  // Also add to ToolNameServerMap so HasTool() returns True.
		  // Use empty strings for command/arguments since this isn't an MCP server.
		  ToolNameServerMap.Value(tool.Name) = "" : ""
		  
		  // Store tool names for this "server" (the built-in tool itself).
		  Var toolNames() As String
		  toolNames.Add(tool.Name)
		  ServerToolNamesMap.Value(tool.Name) = toolNames
		  tool.ToolNames = toolNames
		  
		  // Sort the available tools alphabetically.
		  AvailableTools.Sort(AddressOf SortToolsByNameDelegate)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 526567697374657273206120746F6F6C20616E64206D6170732069747320746F6F6C7320666F72206C6174657220657865637574696F6E2E202D20746F6F6C436F6D6D616E643A2054686520636F6D6D616E642028652E672E206162736F6C7574652065786563757461626C6520706174682920746F2072756E2074686520746F6F6C2E202D20746F6F6C417267756D656E74733A204F7074696F6E616C20636F6D6D616E64206C696E6520617267756D656E747320746F207061737320746F2074686520746F6F6C2E2052657475726E732074686520646973636F766572656420746F6F6C206E616D65732E20496620616E206572726F72206F6363757273206974206973206C6F6767656420616E6420616E20656D7074792061727261792069732072657475726E65642E
		Protected Function RegisterTool(toolCommand As String, toolArguments As String = "") As String()
		  /// Registers a tool and maps its tools for later execution.
		  /// - toolCommand: The command (e.g. absolute executable path) to run the tool.
		  /// - toolArguments: Optional command line arguments to pass to the tool.
		  /// Returns the discovered tool names.
		  /// If an error occurs it is logged and an empty array is returned.

		  Var toolNames() As String

		  // Create a temporary client to discover the MCP server's tools.
		  Var client As New MCPClient(toolCommand, toolArguments)

		  If Not client.Start Then
		    Return toolNames
		  End If

		  // Discover this server's tools.
		  Var tools() As LLMTool = client.ListTools

		  For Each tool As LLMTool In tools
		    // Map the tool's name to this server.
		    ToolNameServerMap.Value(tool.Name) = toolCommand : toolArguments.Trim
		    toolNames.Add(tool.Name)

		    // Add to the available tools.
		    AvailableTools.Add(tool)
		  Next tool

		  // Shutdown the discovery client (we'll create new ones on demand or cache them).
		  client.Shutdown

		  // Sort the available tools alphabetically.
		  AvailableTools.Sort(AddressOf SortToolsByNameDelegate)

		  Return toolNames
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 436C65616E6C7920736875747320646F776E20616C6C20616374697665204D43502073657276657220636F6E6E656374696F6E732E
		Protected Sub ShutdownAll()
		  /// Cleanly shuts down all active MCP server connections.
		  
		  For Each serverCommand As Variant In ActiveClients.Keys
		    Var client As MCPClient = ActiveClients.Value(serverCommand)
		    If client <> Nil Then
		      client.Shutdown
		    End If
		  Next serverCommand
		  
		  ActiveClients.RemoveAll
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5573656420746F20736F727420616E206172726179206F66204C4C4D546F6F6C7320616C7068616265746963616C6C79206279206E616D652E
		Private Function SortToolsByNameDelegate(toolA As LLMTool, toolB As LLMTool) As Integer
		  /// Used to sort an array of LLMTools alphabetically by name.
		  
		  If toolA.Name < toolB.Name Then Return -1
		  If toolA.Name > toolB.Name Then Return 1
		  Return 0
		  
		End Function
	#tag EndMethod


	#tag ComputedProperty, Flags = &h21, Description = 52656164206F6E6C792061636365737320746F20612064696374696F6E6172792074686174206D617073204D43502073657276657220636F6D6D616E64732028652E672E207468652065786563757461626C6520706174682920746F202A2A6163746976652A2A204D4350436C69656E7420696E7374616E6365732E204B6579203D2073657276657220636F6D6D616E642028537472696E67292C2056616C7565203D204D4350436C69656E7420696E7374616E63652E
		#tag Getter
			Get
			  If mActiveClients = Nil Then
			    mActiveClients = New Dictionary
			  End If
			  
			  Return mActiveClients
			  
			End Get
		#tag EndGetter
		Private ActiveClients As Dictionary
	#tag EndComputedProperty

	#tag Property, Flags = &h1, Description = 416E206172726179206F6620616C6C20746F6F6C7320746861742068617665206265656E20726567697374657265642E
		Protected AvailableTools() As LLMTool
	#tag EndProperty

	#tag ComputedProperty, Flags = &h21, Description = 52656164206F6E6C792061636365737320746F20612064696374696F6E617279206D617070696E67206275696C742D696E20746F6F6C206E616D657320746F20547275652E204B6579203D20746F6F6C206E616D652028537472696E67292C2056616C7565203D20547275652E
		#tag Getter
			Get
			  If mBuiltInToolNames = Nil Then
			    mBuiltInToolNames = New Dictionary
			  End If
			  
			  Return mBuiltInToolNames
			  
			End Get
		#tag EndGetter
		Private BuiltInToolNames As Dictionary
	#tag EndComputedProperty

	#tag Property, Flags = &h21, Description = 4D617073204D4350207365727665722065786563757461626C6520636F6D6D616E64732028652E672E207468652065786563757461626C6520706174682920746F202A2A6163746976652A2A204D4350436C69656E7420696E7374616E6365732E204B6579203D2073657276657220636F6D6D616E642028537472696E67292C2056616C7565203D204D4350436C69656E7420696E7374616E63652E
		Private mActiveClients As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D61707320746F6F6C206E616D657320746F20612062F6F6C65616E20696E6469636174696E672074686579206172206275696C742D696E20746F6F6C732E204B6579203D20746F6F6C206E616D652028537472696E67292C2056616C7565203D205472756520696620747665206275696C742D696E2
		Private mBuiltInToolNames As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D617073207365727665722056616D657320746F207468656972206469736F63766572656420746F6F6C206E616D65732E204B6579203D20736572766572206E616D652028537472696E67292C2056616C7565203D206172726179206F6620746F6F6C206E616D657320284172726179206F6620537472696E67292E
		Private mServerToolNamesMap As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D61707320746F6F6C206E616D657320746F207468656972204D4350207365727665722065786563757461626C65207061746820616E6420636F6D6D616E64206C696E6520617267756D656E74732E204B6579203D20746F6F6C206E616D652028537472696E67292C2056616C7565203D2050616972202865786563757461626C6520706174682028537472696E6729203A20636F6D6D616E64206C696E6520617267756D656E74732028537472696E6729292E
		Private mToolNameServerMap As Dictionary
	#tag EndProperty

	#tag ComputedProperty, Flags = &h21, Description = 52656164206F6E6C792061636365737320746F20612064696374696F6E617279206D617070696E6720736572766572206E616D657320746F207468656972206469736F63766572656420746F6F6C206E616D65732E204B6579203D20736572766572206E616D652028537472696E67292C2056616C7565203D206172726179206F6620746F6F6C206E616D657320284172726179206F6620537472696E67292E
		#tag Getter
			Get
			  If mServerToolNamesMap = Nil Then
			    mServerToolNamesMap = New Dictionary
			  End If
			  
			  Return mServerToolNamesMap
			  
			End Get
		#tag EndGetter
		Private ServerToolNamesMap As Dictionary
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h21, Description = 52656164206F6E6C792061636365737320746F20612064696374696F6E617279206D617070696E6720746F6F6C206E616D657320746F207468656972204D43502073657276657220636F6D6D616E642028652E672E2065786563757461626C6520706174682920616E6420636F6D6D616E64206C696E6520617267756D656E74732E204B6579203D20746F6F6C206E616D652028537472696E67292C2056616C7565203D2050616972202873657276657220636F6D6D616E642028537472696E6729203A20636F6D6D616E64206C696E6520617267756D656E74732028537472696E6729292E
		#tag Getter
			Get
			  If mToolNameServerMap = Nil Then
			    mToolNameServerMap = New Dictionary
			  End If
			  
			  Return mToolNameServerMap
			  
			End Get
		#tag EndGetter
		Private ToolNameServerMap As Dictionary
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
