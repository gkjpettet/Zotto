#tag Class
Protected Class MCPClient
	#tag Method, Flags = &h0, Description = 53796E6368726F6E6F75736C792028692E652E20626C6F636B696E6729206578656375746573206120746F6F6C2063616C6C2076696120746865204D43502070726F746F636F6C20616E642072657475726E732074686520726573756C742E202D20746F6F6C4E616D653A20546865206E616D65206F662074686520746F6F6C20746F20696E766F6B652E202D20617267756D656E74733A2054686520746F6F6C20617267756D656E74732061732061204A534F4E4974656D2E2052657475726E7320746865204D4350546F6F6C526573756C7420636F6E7461696E696E67207465787420616E64206F7074696F6E616C20696D616765732E
		Function CallTool(toolName As String, arguments As JSONItem) As MCPToolResult
		  /// Synchronously (i.e. blocking) executes a tool call via the MCP protocol and
		  /// returns the result.
		  /// - toolName: The name of the tool to invoke.
		  /// - arguments: The tool arguments as a JSONItem.
		  /// Returns the MCPToolResult containing text and optional images.
		  
		  Var result As New MCPToolResult
		  
		  If Not mIsInitialised Then
		    result.AddText("Error: MCP client not initialised")
		    result.IsError = True
		    Return result
		  End If
		  
		  If mShell = Nil Or Not mShell.IsRunning Then
		    result.AddText("Error: MCP server not running")
		    result.IsError = True
		    Return result
		  End If
		  
		  // Build the tools/call request.
		  Var request As New JSONItem
		  request.Value("jsonrpc") = "2.0"
		  request.Value("id") = GetNextRequestID
		  request.Value("method") = "tools/call"
		  
		  Var params As New JSONItem
		  params.Value("name") = toolName
		  params.Value("arguments") = arguments
		  request.Value("params") = params
		  
		  // Send and wait for response.
		  Var response As JSONItem = SendRequest(request)
		  
		  If response = Nil Then
		    result.AddText("Error: No response from MCP server")
		    result.IsError = True
		    Return result
		  End If
		  
		  // Check for JSON-RPC error.
		  If response.HasKey("error") Then
		    Var errorObj As JSONItem = response.Value("error")
		    Var errMessage As String = _
		    "MCPClient.CallTool error: " + errorObj.Lookup("message", "Unknown error").StringValue
		    result.AddText(errMessage)
		    result.IsError = True
		    Return result
		  End If
		  
		  // Extract the result content.
		  Return ExtractToolResult(response)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D20636F6D6D616E643A20546865207061746820746F20746865204D4350207365727665722065786563757461626C652E202D20736572766572417267756D656E74733A204F7074696F6E616C20636F6D6D616E64206C696E6520617267756D656E747320666F7220746865207365727665722E
		Sub Constructor(command As String, serverArguments As String = "")
		  /// Constructor.
		  /// - command: The path to the MCP server executable.
		  /// - serverArguments: Optional command line arguments for the server.
		  
		  mServerCommand = command
		  mServerArguments = serverArguments
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub Destructor()
		  // Ensure cleanup.
		  Shutdown
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 526561647320616E6420646973636172647320616E7920646174612063757272656E746C7920696E20746865207368656C6C2773206F7574707574206275666665722E2043616C6C2074686973206265666F72652073656E64696E672061206E6577207265717565737420746F20636C656172207374616C6520726573706F6E7365732E
		Private Sub DrainBuffer()
		  /// Reads and discards any data currently in the shell's output buffer.
		  /// Call this before sending a new request to clear stale responses.
		  
		  If mShell = Nil Then Return
		  
		  mShell.Poll
		  
		  Var stale As String = mShell.ReadAll
		  
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45787472616374732061204A534F4E2D52504320726573706F6E7365206D61746368696E67207468652065787065637465642049442066726F6D20746865206275666665722E202D206275666665723A2054686520616363756D756C61746564206F7574707574206275666665722E202D20657870656374656449443A2054686520726571756573742049442077652772652077616974696E6720666F722E202D2072656D61696E696E674275666665723A204F757470757420706172616D6574657220666F7220756E636F6E73756D65642062756666657220646174612E2052657475726E7320746865206D61746368696E6720726573706F6E7365204A534F4E4974656D2C206F72204E696C206966206E6F7420666F756E64207965742E
		Private Function ExtractMatchingResponse(buffer As String, expectedID As Variant, ByRef remainingBuffer As String) As JSONItem
		  /// Extracts a JSON-RPC response matching the expected ID from the buffer.
		  /// - buffer: The accumulated output buffer.
		  /// - expectedID: The request ID we're waiting for.
		  /// - remainingBuffer: Output parameter for unconsumed buffer data.
		  /// Returns the matching response JSONItem, or Nil if not found yet.
		  ///
		  /// Uses brace matching to find complete JSON objects, properly handling
		  /// newlines embedded within JSON string values.
		  
		  remainingBuffer = buffer
		  
		  // Process the buffer looking for complete JSON objects.
		  While remainingBuffer.Length > 0
		    // Skip leading whitespace/newlines.
		    Var trimmed As String = remainingBuffer.TrimLeft
		    If trimmed.Length < remainingBuffer.Length Then
		      remainingBuffer = trimmed
		    End If
		    
		    // Look for the start of a JSON object.
		    If Not remainingBuffer.BeginsWith("{") Then
		      // No JSON object starts here. Find the next `{` or give up.
		      Var nextBrace As Integer = remainingBuffer.IndexOf("{")
		      If nextBrace < 0 Then
		        // No JSON object in buffer - keep it all for later.
		        Return Nil
		      End If
		      // Skip non-JSON content (e.g., stderr output).
		      remainingBuffer = remainingBuffer.Middle(nextBrace)
		    End If
		    
		    // Try to find a complete JSON object using brace matching.
		    Var jsonEnd As Integer = FindJsonObjectEnd(remainingBuffer)
		    
		    If jsonEnd < 0 Then
		      // Incomplete JSON object - need more data.
		      Return Nil
		    End If
		    
		    // Extract the complete JSON string.
		    Var jsonStr As String = remainingBuffer.Left(jsonEnd + 1)
		    remainingBuffer = remainingBuffer.Middle(jsonEnd + 1)
		    
		    // Try to parse it.
		    Try
		      Var json As New JSONItem(jsonStr)
		      
		      // Check if this is a response (has "id" field) or a notification.
		      If json.HasKey("id") Then
		        // It's a response - check if it matches our expected ID.
		        Var responseID As Variant = json.Value("id")
		        
		        If responseID = expectedID Or responseID.StringValue = expectedID.StringValue Then
		          // Found our response.
		          Return json
		        Else
		          // Response to a different request - log and discard.
		          System.DebugLog("MCPClient.ExtractMatchingResponse: Discarding response for id=" + _
		          responseID.StringValue + " (waiting for " + expectedID.StringValue + ")")
		        End If
		      Else
		        // It's a notification - log and discard.
		        Var method As String = json.Lookup("method", "unknown").StringValue
		        System.DebugLog("MCPClient.ExtractMatchingResponse: Received notification: " + method)
		      End If
		      
		    Catch e As JSONException
		      // Malformed JSON - log and skip.
		      System.DebugLog("MCPClient.ExtractMatchingResponse: Malformed JSON: " + e.Message)
		    End Try
		  Wend
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45787472616374732074686520636F6E74656E742066726F6D20616E204D435020746F6F6C20726573756C742C20696E636C7564696E67207465787420616E6420696D616765732E202D20726573706F6E73653A20546865204A534F4E2D52504320726573706F6E73652E2052657475726E7320616E204D4350546F6F6C526573756C7420636F6E7461696E696E672074686520657874726163746564207465787420616E6420696D616765732E
		Private Function ExtractToolResult(response As JSONItem) As MCPToolResult
		  /// Extracts the content from an MCP tool result, including text and images.
		  /// - response: The JSON-RPC response.
		  /// Returns an MCPToolResult containing the extracted text and images.
		  
		  Var toolResult As New MCPToolResult
		  
		  // Parses the MCP tool result and extracts content blocks.
		  
		  If Not response.HasKey("result") Then
		    Var errMessage As String = "MCPClient.ExtractToolResult: No result in response."
		    System.DebugLog(errMessage)
		    toolResult.AddText(errMessage)
		    Return toolResult
		  End If
		  
		  Var result As JSONItem = response.Value("result")
		  
		  // Check for the MCP isError flag which indicates tool execution failed.
		  If result.HasKey("isError") Then
		    toolResult.IsError = result.Value("isError").BooleanValue
		  End If
		  
		  // MCP tool results have a "content" array with content blocks.
		  If result.HasKey("content") Then
		    Var contentArray As JSONItem = result.Value("content")
		    
		    For i As Integer = 0 To contentArray.Count - 1
		      Var block As JSONItem = contentArray.ChildAt(i)
		      Var blockType As String = block.Lookup("type", "text").StringValue
		      
		      Select Case blockType
		      Case "text"
		        toolResult.AddText(block.Lookup("text", "").StringValue)
		        
		      Case "image"
		        // MCP image blocks have "data" (base64) and "mimeType" fields.
		        Var base64Data As String = block.Lookup("data", "").StringValue
		        Var mimeType As String = block.Lookup("mimeType", "image/png").StringValue
		        If base64Data <> "" Then
		          toolResult.AddImage(base64Data, mimeType)
		        End If
		        
		      Case "resource"
		        // Embedded resource content.
		        If block.HasKey("resource") Then
		          Var resource As JSONItem = block.Value("resource")
		          toolResult.AddText(resource.Lookup("text", "").StringValue)
		        End If
		      End Select
		    Next i
		    
		    Return toolResult
		  End If
		  
		  // Fallback: return the raw result as text.
		  toolResult.AddText(result.ToString)
		  Return toolResult
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 46696E64732074686520656E64206F66206120636F6D706C657465204A534F4E206F626A65637420696E20746865206275666665722C206163636F756E74696E6720666F72206E6573746564206F626A656374732C206172726179732C20616E6420737472696E672065736361706573
		Private Function FindJsonObjectEnd(buffer As String) As Integer
		  /// Finds the end of a complete JSON object in the buffer, accounting for
		  /// nested objects, arrays, and string escapes.
		  /// - buffer: The buffer starting with `{`.
		  /// Returns the index of the closing `}` or -1 if incomplete.
		  
		  If buffer.Length = 0 Or buffer.Middle(0, 1) <> "{" Then
		    Return -1
		  End If
		  
		  Var braceCount As Integer = 0
		  Var inString As Boolean = False
		  Var i As Integer = 0
		  Var bufLen As Integer = buffer.Length
		  
		  While i < bufLen
		    Var c As String = buffer.Middle(i, 1)
		    
		    If inString Then
		      // Inside a string - look for the closing quote or escape sequences.
		      If c = "\" Then
		        // Skip the next character (escaped).
		        i = i + 1
		      ElseIf c = """" Then
		        // End of string.
		        inString = False
		      End If
		    Else
		      // Outside a string.
		      Select Case c
		      Case """"
		        inString = True
		      Case "{"
		        braceCount = braceCount + 1
		      Case "}"
		        braceCount = braceCount - 1
		        If braceCount = 0 Then
		          // Found the matching closing brace.
		          Return i
		        End If
		      End Select
		    End If
		    
		    i = i + 1
		  Wend
		  
		  // Incomplete - didn't find the closing brace.
		  Return -1
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320746865206E65787420726571756573742049442E
		Private Function GetNextRequestID() As Integer
		  /// Returns the next request ID.
		  
		  mNextRequestID = mNextRequestID + 1
		  
		  Return mNextRequestID - 1
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5175657269657320746865204D43502073657276657220666F722069747320617661696C61626C6520746F6F6C7320616E6420636F6E7665727473207468656D20746F20616E206172726179206F6620546F6F6C206F626A656374732E
		Function ListTools() As LLMTool()
		  /// Queries the MCP server for its available tools and converts them to an array of
		  /// Tool objects.
		  
		  Var tools() As LLMTool
		  
		  If Not mIsInitialised Then
		    Return tools
		  End If
		  
		  If mShell = Nil Or Not mShell.IsRunning Then
		    Return tools
		  End If
		  
		  // Build the tools/list request.
		  Var request As New JSONItem
		  request.Value("jsonrpc") = "2.0"
		  request.Value("id") = GetNextRequestID
		  request.Value("method") = "tools/list"
		  
		  // Send and wait for response.
		  Var response As JSONItem = SendRequest(request)
		  
		  If response = Nil Then
		    System.DebugLog("MCPClient.ListTools: No response")
		    Return tools
		  End If
		  
		  If response.HasKey("error") Then
		    Var errorObj As JSONItem = response.Value("error")
		    System.DebugLog("MCPClient.ListTools error: " + errorObj.Lookup("message", "Unknown").StringValue)
		    Return tools
		  End If
		  
		  // Parse the result.
		  // MCP tools/list returns: { "tools": [ { "name": "...", "description": "...", "inputSchema": {...} }, ... ] }
		  If Not response.HasKey("result") Then
		    System.DebugLog("MCPClient.ListTools: No result in response")
		    Return tools
		  End If
		  
		  Var result As JSONItem = response.Value("result")
		  
		  If Not result.HasKey("tools") Then
		    System.DebugLog("MCPClient.ListTools: No tools array in result")
		    Return tools
		  End If
		  
		  Var toolsArray As JSONItem = result.Value("tools")
		  
		  For i As Integer = 0 To toolsArray.Count - 1
		    Var toolDef As JSONItem = toolsArray.ChildAt(i)
		    Var tool As LLMTool = ParseMCPToolDefinition(toolDef)
		    If tool <> Nil Then
		      tools.Add(tool)
		    End If
		  Next i
		  
		  Return tools
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21
		Private Function ParseMCPToolDefinition(toolDef As JSONItem) As LLMTool
		  /// Parses an MCP tool definition and converts it to a Tool.
		  /// - toolDef: The JSON tool definition from the MCP server.
		  /// Returns a Tool or Nil if parsing fails.
		  ///
		  /// MCP tool format:
		  /// {
		  ///   "name": "search",
		  ///   "description": "Search the web",
		  ///   "inputSchema": {
		  ///     "type": "object",
		  ///     "properties": {
		  ///       "query": { "type": "string", "description": "Search query" }
		  ///     },
		  ///     "required": ["query"]
		  ///   }
		  /// }
		  
		  // Extract the name and description.
		  Var toolName As String = toolDef.Lookup("name", "").StringValue
		  Var toolDescription As String = toolDef.Lookup("description", "").StringValue
		  
		  If toolName = "" Then
		    System.DebugLog("ParseMCPToolDefinition: Tool has no name")
		    Return Nil
		  End If
		  
		  // Create the Tool.
		  Var tool As New LLMTool(toolName, toolDescription)
		  
		  // Parse the input schema to extract parameters.
		  If toolDef.HasKey("inputSchema") Then
		    Var schema As JSONItem = toolDef.Value("inputSchema")
		    
		    // Get the required parameters array.
		    Var requiredParams() As String
		    If schema.HasKey("required") Then
		      Var reqArray As JSONItem = schema.Value("required")
		      For j As Integer = 0 To reqArray.Count - 1
		        requiredParams.Add(reqArray.ValueAt(j).StringValue)
		      Next j
		    End If
		    
		    // Parse properties.
		    If schema.HasKey("properties") Then
		      Var properties As JSONItem = schema.Value("properties")
		      
		      // Iterate over each property.
		      For Each propName As String In properties.Keys
		        Var propDef As JSONItem = properties.Value(propName)
		        
		        Var propType As String = propDef.Lookup("type", "string").StringValue
		        Var propDesc As String = propDef.Lookup("description", "").StringValue
		        Var isRequired As Boolean = (requiredParams.IndexOf(propName) >= 0)
		        
		        // Check for default value.
		        If propDef.HasKey("default") Then
		          // Add parameter with default value based on type.
		          Var defaultVal As Variant = propDef.Value("default")
		          
		          Select Case propType
		          Case "string"
		            tool.AddStringParameter(propName, propType, propDesc, defaultVal.StringValue)
		          Case "number", "integer"
		            tool.AddNumberParameter(propName, propType, propDesc, defaultVal.DoubleValue)
		          Case "boolean"
		            tool.AddBooleanParameter(propName, propType, propDesc, defaultVal.BooleanValue)
		          Else
		            // For complex types (object, array), add as required with no default.
		            tool.AddParameter(propName, propType, propDesc, isRequired)
		          End Select
		        Else
		          // No default value - add as a standard parameter.
		          tool.AddParameter(propName, propType, propDesc, isRequired)
		        End If
		      Next propName
		    End If
		  End If
		  
		  Return tool
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53796E6368726F6E6F75736C792073656E64732061204A534F4E2D525043207265717565737420616E6420776169747320666F7220746865206D61746368696E6720726573706F6E73652E202D20726571756573743A205468652072657175657374204A534F4E4974656D20746F2073656E642E202D2074696D656F75745365636F6E64733A204F7074696F6E616C2074696D656F757420696E207365636F6E647320286465666661756C74732074473020494E49545F54494D454F55545F5345434F4E4453292E2052657475726E73207468652070617273656420726573706F6E7365206F72204E696C206F6E2074696D656F75742F6572726F722E
		Private Function SendRequest(request As JSONItem, timeoutSeconds As Integer = 30) As JSONItem
		  /// Synchronously sends a JSON-RPC request and waits for the matching response.
		  /// - request: The request JSONItem to send.
		  /// - timeoutSeconds: Optional timeout in seconds (defaults to 30).
		  /// Returns the parsed response or Nil on timeout/error.
		  ///
		  /// Properly handles out-of-order responses and notifications.
		  
		  If mShell = Nil Or Not mShell.IsRunning Then Return Nil
		  
		  // Get the request ID we're waiting for.
		  Var expectedID As Variant = request.Value("id")
		  
		  // Drain any stale data from the buffer before sending.
		  // This prevents us from reading old responses.
		  DrainBuffer
		  
		  // Send the request (MCP uses newline-delimited JSON).
		  Var requestStr As String = request.ToString
		  mShell.WriteLine(requestStr)
		  
		  // Wait for the matching response.
		  Var buffer As String = ""
		  Var startTime As Double = System.Microseconds
		  Var timeoutMicros As Double = timeoutSeconds * 1000000
		  
		  While (System.Microseconds - startTime) < timeoutMicros
		    // Check if the shell has exited (command failed).
		    If Not mShell.IsRunning Then
		      System.DebugLog("MCPClient.SendRequest: Server process exited unexpectedly")
		      Return Nil
		    End If
		    
		    // Poll for available data.
		    mShell.Poll
		    
		    // Read any available output.
		    Var chunk As String = mShell.ReadAll
		    If chunk.Length > 0 Then
		      buffer = buffer + chunk
		    End If
		    
		    // Try to parse complete JSON objects from the buffer.
		    // MCP responses are newline-delimited, but we'll be defensive.
		    Var response As JSONItem = Nil
		    Var remainingBuffer As String = ""
		    
		    response = ExtractMatchingResponse(buffer, expectedID, remainingBuffer)
		    buffer = remainingBuffer
		    
		    If response <> Nil Then Return response
		    
		    // Small delay to avoid busy-waiting.
		    App.DoEvents(10)
		  Wend
		  
		  System.DebugLog("MCPClient.SendRequest: Timeout waiting for response (id=" + _
		  expectedID.StringValue + ")")
		  
		  Return Nil
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436C6F73657320746865204D43502073657276657220636F6E6E656374696F6E20677261636566756C6C792E
		Sub Shutdown()
		  /// Closes the MCP server connection gracefully.
		  
		  If mShell <> Nil And mShell.IsRunning Then
		    mShell.Close
		  End If
		  
		  mShell = Nil
		  mIsInitialised = False
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 53746172747320746865204D4350207365727665722070726F6365737320616E6420706572666F726D7320746865204A534F4E2D52504320696E697469616C69736174696F6E2068616E647368616B652E2052657475726E732054727565206F6E20737563636573732E
		Function Start() As Boolean
		  /// Starts the MCP server process and performs the JSON-RPC initialisation handshake.
		  /// Returns True on success.

		  // Create an interactive shell.
		  mShell = New Shell
		  mShell.ExecuteMode = Shell.ExecuteModes.Interactive
		  mShell.TimeOut = -1 // No timeout for interactive mode.

		  // Build the full command with arguments.
		  Var fullCommand As String = mServerCommand.Trim + " " + mServerArguments.Trim

		  // Start the MCP server process.
		  mShell.Execute(fullCommand)

		  // Give the process a moment to start and check if it's still running.
		  // If the command is invalid, the shell will exit almost immediately.
		  App.DoEvents(100)

		  If Not mShell.IsRunning Then
		    Return False
		  End If

		  // === INITIALISE HANDSHAKE ===

		  // Build the initialise request.
		  Var initRequest As New JSONItem
		  initRequest.Value("jsonrpc") = "2.0"
		  initRequest.Value("id") = GetNextRequestID
		  initRequest.Value("method") = "initialize"

		  Var params As New JSONItem
		  params.Value("protocolVersion") = "2024-11-05"

		  Var capabilities As New JSONItem
		  params.Value("capabilities") = capabilities

		  Var clientInfo As New JSONItem
		  clientInfo.Value("name") = App.Name

		  clientInfo.Value("version") = "1.0.0"
		  params.Value("clientInfo") = clientInfo

		  initRequest.Value("params") = params

		  // Send initialise and wait for response (use shorter timeout for init).
		  Var response As JSONItem = SendRequest(initRequest, INIT_TIMEOUT_SECONDS)

		  If response = Nil Then
		    Shutdown
		    Return False
		  End If

		  If response.HasKey("error") Then
		    Shutdown
		    Return False
		  End If

		  // Send the initialised notification.
		  Var notification As New JSONItem
		  notification.Value("jsonrpc") = "2.0"
		  notification.Value("method") = "notifications/initialized"

		  mShell.WriteLine(notification.ToString)

		  mIsInitialised = True
		  Return True

		End Function
	#tag EndMethod


	#tag Note, Name = About
		Manages a persistent MCP server subprocess using an interactive Shell.
		
		
	#tag EndNote


	#tag ComputedProperty, Flags = &h0, Description = 436865636B732069662074686520756E6465726C79696E67207368656C6C2070726F63657373206973207374696C6C2061637469766520616E642072657475726E7320547275652069662069742069732E
		#tag Getter
			Get
			  If mShell = Nil Then Return False
			  Return mShell.IsRunning
			End Get
		#tag EndGetter
		IsRunning As Boolean
	#tag EndComputedProperty

	#tag Property, Flags = &h21
		Private mIsInitialised As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mNextRequestID As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mServerArguments As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mServerCommand As String
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mShell As Shell
	#tag EndProperty


	#tag Constant, Name = INIT_TIMEOUT_SECONDS, Type = Double, Dynamic = False, Default = \"10", Scope = Private, Description = 54696D656F757420696E207365636F6E647320666F722074686520696E697469616C697A6174696F6E2068616E647368616B652E
	#tag EndConstant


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
		#tag ViewProperty
			Name="IsRunning"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
