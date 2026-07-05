#tag Class
Protected Class ClaudeClient
Implements LLMClient
	#tag Method, Flags = &h0, Description = 43616E63656C7320616E79206163746976652073747265616D20636F6E6E656374696F6E73207468617420617265207573696E6720746865207370656369666965642064656C65676174652E
		Sub CancelForDelegate(handler As LLMStreamDelegate)
		  /// Cancels any active stream connections that are using the specified delegate.
		  /// This is called when the user wants to stop generation.
		  /// - handler: The delegate whose connections should be cancelled.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // Iterate backwards since cancel may remove items from the array.
		  For i As Integer = mConnections.LastIndex DownTo 0
		    If mConnections(i).HasDelegate(handler) Then
		      mConnections(i).Cancel
		    End If
		  Next i
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73205472756520696620697420697320706F737369626C6520746F20636F6E6E65637420746F207468652070726F76696465722E20436865636B732074686174207468652041504920656E64706F696E7420697320726561636861626C6520616E642074686174207468652063757272656E74204150492D6B65792069732076616C69642E
		Function CanConnect() As Boolean
		  /// Returns True if it is possible to connect to the provider.
		  /// Checks that the API endpoint is reachable and that the current API key is valid.
		  ///
		  /// - Returns: True if connection is possible and API key is valid, False otherwise.
		  ///
		  /// Part of the LLMClient interface.

		  If APIKey = "" Then
		    Return False
		  End If

		  // Make a simple request to validate connectivity and the key.
		  // We'll use a minimal messages request.
		  Var url As String = BaseURL + "/v1/messages"
		  Var connection As New URLConnection

		  // Set headers.
		  connection.RequestHeader("x-api-key") = APIKey
		  connection.RequestHeader("anthropic-version") = ANTHROPIC_VERSION
		  connection.RequestHeader("content-type") = "application/json"

		  // Create a minimal request to test the key.
		  Var testRequest As New JSONItem
		  testRequest.Value("model") = "claude-haiku-4-5-20251001"
		  testRequest.Value("max_tokens") = 1
		  Var msg As New JSONItem
		  msg.Value("role") = "user"
		  msg.Value("content") = "test"
		  Var messages As New JSONItem
		  messages.Add(msg)
		  testRequest.Value("messages") = messages

		  connection.SetRequestContent(testRequest.ToString, "application/json")

		  Try
		    Call connection.SendSync("POST", url, 5)

		    // Only return False for authentication failures.
		    // Any other HTTP response (200, 400, 404, 429, 500, etc.) means the endpoint
		    // is reachable and the API key was accepted. Errors like 404 (model not found),
		    // 429 (rate limited), or 500+ (server errors) are transient or unrelated to
		    // the key's validity — they should not block the user from chatting.
		    If connection.HTTPStatusCode = 401 Or connection.HTTPStatusCode = 403 Then
		      // Unauthorized or Forbidden means invalid API key.
		      Return False
		    End If

		    // Any other HTTP response means the server is reachable and the key is valid.
		    Return True

		  Catch e As RuntimeException
		    // Catches NetworkException (server unreachable, no internet),
		    // IOException, and any other network-related errors.
		    Return False

		  End Try

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320616E206173796E6368726F6E6F757320636861742072657175657374
		Sub Chat(request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Initiates an asynchronous chat request.
		  /// - request: The JSONItem containing the chat request.
		  /// - handler: Delegate to receive streaming callbacks.
		  /// - conversation: The conversation context.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // 1. Create a new, isolated connection object for this request
		  Var conn As New ClaudeStreamConnection(Self, request, handler, conversation)
		  
		  // 2. Add an event handler to know when it's done
		  AddHandler conn.Complete, AddressOf HandleStreamComplete
		  
		  // 3. Add it to our array to keep it alive
		  mConnections.Add(conn)
		  
		  // 4. Tell it to start
		  conn.Send
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E
		Sub Constructor(apiKey As String, Optional baseURL As String = ClaudeClient.DEFAULT_BASE_URL)
		  /// Constructor.
		  /// - apiKey: The Claude API key from Anthropic.
		  /// - baseURL: Optional base URL for the Claude API.
		  
		  Self.APIKey = apiKey
		  Self.BaseURL = baseURL
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732063617061626C65206F6620636861742E
		Function GetChatModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of model names that are capable of chat completions.
		  /// This is a blocking call.
		  ///
		  /// - timeoutSeconds: Timeout for each API call.
		  /// - Returns: Array of model names suitable for chat.
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // Claude doesn't have an API to list models.
		  // Return the known model names.
		  Var chatModels() As String
		  
		  chatModels.Add("claude-opus-4-6")
		  chatModels.Add("claude-sonnet-4-6")
		  chatModels.Add("claude-opus-4-1-20250805")
		  chatModels.Add("claude-sonnet-4-5-20250929")
		  chatModels.Add("claude-haiku-4-5-20251001")
		  chatModels.Add("claude-opus-4-20250514")
		  chatModels.Add("claude-sonnet-4-20250514")
		  chatModels.Add("claude-3-7-sonnet-20250219")
		  chatModels.Add("claude-3-5-sonnet-20241022")
		  chatModels.Add("claude-3-5-haiku-20241022")
		  // Note: claude-3-opus-20240229 and claude-3-haiku-20240307 removed (deprecated by Anthropic).
		  
		  Return chatModels
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47657473206D6F64656C2064657461696C732E
		Function GetModelDetails(modelName As String, timeoutSeconds As Integer = 10) As LLMModel
		  /// Gets detailed information for a specific model.
		  /// Returns Nil if the model is not found or if an error occurs.
		  /// This is a blocking call.
		  ///
		  /// - modelName: The full name of the model (e.g., "claude-sonnet-4-20250514").
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // Claude doesn't have a model details API.
		  // Return a model with known default values based on model name.
		  
		  Var model As New ClaudeModel
		  model.Name = modelName
		  
		  // Set context length based on known model capabilities
		  // All Claude 3+ models have 200K context window
		  model.MaxContextLength = 200000
		  
		  // Set output limits based on model
		  If modelName.Contains("claude-haiku-4-5") Then
		    model.MaxOutputTokens = 64000 // Haiku 4.5 supports 64K output
		  ElseIf modelName.Contains("claude-opus-4") Or modelName.Contains("claude-sonnet-4") Then
		    model.MaxOutputTokens = 16000 // Claude 4 models have higher output
		  ElseIf modelName.Contains("claude-3-7") Then
		    model.MaxOutputTokens = 16000
		  Else
		    model.MaxOutputTokens = 8192 // Claude 3 default
		  End If
		  
		  // Set display name
		  If modelName.Contains("opus-4-6") Then
		    model.DisplayName = "Claude Opus 4.6"
		  ElseIf modelName.Contains("sonnet-4-6") Then
		    model.DisplayName = "Claude Sonnet 4.6"
		  ElseIf modelName.Contains("opus-4-1") Then
		    model.DisplayName = "Claude Opus 4.1"
		  ElseIf modelName.Contains("sonnet-4-5") Then
		    model.DisplayName = "Claude Sonnet 4.5"
		  ElseIf modelName.Contains("haiku-4-5") Then
		    model.DisplayName = "Claude Haiku 4.5"
		  ElseIf modelName.Contains("opus-4") Then
		    model.DisplayName = "Claude Opus 4"
		  ElseIf modelName.Contains("sonnet-4") Then
		    model.DisplayName = "Claude Sonnet 4"
		  ElseIf modelName.Contains("3-7-sonnet") Then
		    model.DisplayName = "Claude 3.7 Sonnet"
		  ElseIf modelName.Contains("3-5-sonnet") Then
		    model.DisplayName = "Claude 3.5 Sonnet"
		  ElseIf modelName.Contains("3-5-haiku") Then
		    model.DisplayName = "Claude 3.5 Haiku"
		  Else
		    model.DisplayName = modelName
		  End If
		  
		  Return model
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732E
		Function GetModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of the names of the models served by Claude.
		  /// This is a blocking call.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // Claude is the same as GetChatModelNames since all Claude models support chat.
		  Return GetChatModelNames(timeoutSeconds)
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E20656D707479206172726179207369636E6520436C617564652069732061020636C6F75642D626173656420736572766963652
		Function GetRunningModels(timeoutSeconds As Integer = 5) As LLMRunningModel()
		  /// Returns an empty array since Claude is a cloud-based service.
		  /// Claude doesn't have the concept of 'running models'.
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // Claude is a cloud-based service, so there's no concept of "running models".
		  // Return an empty array for interface compliance.
		  Var runningModels() As ClaudeRunningModel
		  Return runningModels
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43616C6C6564207768656E206120436C617564655374726561436F6E6E656374696F6E2066696E6973686573
		Private Sub HandleStreamComplete(sender As ClaudeStreamConnection, connection As ClaudeStreamConnection)
		  /// Called when a ClaudeStreamConnection finishes its job.
		  /// - sender: The ClaudeStreamConnection that raised the event.
		  /// - connection: The parameter from the event (which is also the sender).
		  
		  // We only need one reference to the object.
		  // This is a Xojo compiler quirk with how AddHandler works.
		  #Pragma Unused connection
		  
		  // Find and remove the connection from our active array.
		  For i As Integer = mConnections.LastIndex DownTo 0
		    If mConnections(i) = sender Then
		      mConnections.RemoveAt(i)
		      Return
		    End If
		  Next
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Low-level client for communicating with the Anthropic Claude API.
		
		Requires an API key from Anthropic (https://console.anthropic.com/).
		
		Supports:
		- Streaming and non-streaming chat completions
		- Tool/function calling
		- Image inputs (base64 encoded)
		- Extended thinking (for supported models)
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865204150492D6B657920666F7220436C617564652E
		APIKey As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 426173652055524C20666F72207468652020436C61756465204150492E
		BaseURL As String = "https://api.anthropic.com"
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 486F6C647320616C6C206163746976652C20636F6E63757272656E742073747265616D20636F6E6E656374696F6E732E
		Private mConnections() As ClaudeStreamConnection
	#tag EndProperty


	#tag Constant, Name = ANTHROPIC_VERSION, Type = String, Dynamic = False, Default = \"2023-06-01", Scope = Public, Description = 546865205865727369762020746F20757365207768656E206D616B696E6720415049206267697563737420746F20436C617564652E
	#tag EndConstant

	#tag Constant, Name = DEFAULT_BASE_URL, Type = String, Dynamic = False, Default = \"https://api.anthropic.com", Scope = Public, Description = 5468652064656661756C742076616C756520666F722074686520626173652055524C20666F722074686520416E7468726F70696320436C61756465204150492E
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
			Name="BaseURL"
			Visible=false
			Group="Behavior"
			InitialValue="https://api.anthropic.com"
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="APIKey"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
