#tag Class
Protected Class OpenAIClient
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
		  /// For OpenAI-compatible endpoints that don't require authentication, an empty
		  /// API key is acceptable as long as the endpoint responds.
		  ///
		  /// - Returns: True if connection is possible and API key is valid (if required), False otherwise.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // Try to list models to verify connectivity and (if provided) key validity.
		  Var url As String = BaseURL + "/v1/models"
		  Var connection As New URLConnection
		  
		  // Set authorization header if we have an API key.
		  If APIKey <> "" Then
		    connection.RequestHeader("Authorization") = "Bearer " + APIKey
		  End If
		  
		  Try
		    Call connection.SendSync("GET", url, 5)
		    
		    // A 200 status code means the endpoint is reachable and key is valid (if required).
		    If connection.HTTPStatusCode = 200 Then
		      Return True
		    ElseIf connection.HTTPStatusCode = 401 Or connection.HTTPStatusCode = 403 Then
		      // Unauthorized or Forbidden means invalid API key.
		      Return False
		    Else
		      // Other errors - be conservative and return False.
		      Return False
		    End If
		    
		  Catch e As RuntimeException
		    // Catches NetworkException (server unreachable, no internet),
		    // IOException, and any other network-related errors.
		    Return False
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320616E206173796E6368726F6E6F757320636861742072657175657374
		Sub Chat(request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Initiates an asynchronous chat request using the Responses API.
		  /// - request: The JSONItem containing the chat request.
		  /// - handler: Delegate to receive streaming callbacks.
		  /// - conversation: The conversation context.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // 1. Create a new, isolated connection object for this request
		  Var conn As New OpenAIStreamConnection(Self, request, handler, conversation)
		  
		  // 2. Pass debug mode setting to the connection
		  conn.DebugMode = Self.DebugMode
		  
		  // 3. Add an event handler to know when it's done
		  AddHandler conn.Complete, AddressOf HandleStreamComplete
		  
		  // 4. Add it to our array to keep it alive
		  mConnections.Add(conn)
		  
		  // 5. Tell it to start
		  conn.Send
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206170694B65793A20546865204F70656E414920415049206B65792E202D206261736555524C3A204F7074696F6E616C20626173652055524C20666F7220746865204F70656E4149204150492E204966207370656369666965642C2073686F756C64206265207468652070617274206265666F726520222F76312E2E2E22
		Sub Constructor(apiKey As String, Optional baseURL As String = OpenAIClient.DEFAULT_BASE_URL)
		  /// Constructor.
		  /// - apiKey: The OpenAI API key.
		  /// - baseURL: Optional base URL for the OpenAI API. If specified, should be the part before "/v1..."
		  
		  Self.APIKey = apiKey
		  Self.BaseURL = baseURL
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732063617061626C65206F6620636861742E
		Function GetChatModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of model names that are capable of chat completions.
		  /// This is a blocking call that queries the OpenAI Models API.
		  ///
		  /// - timeoutSeconds: Timeout for each API call.
		  /// - Returns: Array of model names suitable for chat.
		  ///
		  /// Part of the LLMClient interface.
		  
		  Var chatModels() As String
		  
		  // Get all models from the API
		  Var allModels() As String = GetModelNames(timeoutSeconds)
		  
		  // Filter for chat-capable models (exclude embedding, tts, whisper, dall-e, etc.)
		  For Each modelName As String In allModels
		    Var lowerName As String = modelName.Lowercase
		    
		    // Skip embedding models
		    If lowerName.Contains("embedding") Then Continue
		    
		    // Skip text-to-speech models
		    If lowerName.Contains("tts") Then Continue
		    
		    // Skip speech-to-text models
		    If lowerName.Contains("whisper") Then Continue
		    
		    // Skip image generation models
		    If lowerName.Contains("dall-e") Then Continue
		    
		    // Skip moderation models
		    If lowerName.Contains("moderation") Then Continue
		    
		    // Skip deprecated/legacy models that aren't chat-capable
		    If lowerName.BeginsWith("babbage") Then Continue
		    If lowerName.BeginsWith("davinci") Then Continue
		    If lowerName.BeginsWith("curie") Then Continue
		    If lowerName.BeginsWith("ada") Then Continue
		    
		    chatModels.Add(modelName)
		  Next
		  
		  Return chatModels
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47657473206D6F64656C2064657461696C732E
		Function GetModelDetails(modelName As String, timeoutSeconds As Integer = 10) As LLMModel
		  /// Gets detailed information for a specific model.
		  /// Returns Nil if the model is not found or if an error occurs.
		  /// This is a blocking call.
		  ///
		  /// - modelName: The full name of the model (e.g., "gpt-4o").
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // OpenAI doesn't have a public model details API.
		  // Return a model with known default values based on model name.
		  
		  Var model As New OpenAIModel
		  model.Name = modelName
		  
		  // Set context length and capabilities based on known model info
		  If modelName.Contains("gpt-5-thinking") Then
		    model.MaxContextLength = 1000000 // 1M tokens
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "GPT-5 Thinking"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("gpt-5.2") Then
		    model.MaxContextLength = 1000000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "GPT-5.2"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("gpt-5.1") Then
		    model.MaxContextLength = 1000000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "GPT-5.1"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("gpt-5-mini") Then
		    model.MaxContextLength = 1000000
		    model.MaxOutputTokens = 32768
		    model.DisplayName = "GPT-5 Mini"
		    model.SupportsThinking = False
		  ElseIf modelName.Contains("gpt-5") Then
		    model.MaxContextLength = 1000000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "GPT-5"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("gpt-4.1") Then
		    model.MaxContextLength = 1047576 // 1M tokens
		    model.MaxOutputTokens = 32768
		    model.DisplayName = "GPT-4.1"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("gpt-4o-mini") Then
		    model.MaxContextLength = 128000
		    model.MaxOutputTokens = 16384
		    model.DisplayName = "GPT-4o Mini"
		    model.SupportsThinking = False
		  ElseIf modelName.Contains("gpt-4o") Then
		    model.MaxContextLength = 128000
		    model.MaxOutputTokens = 16384
		    model.DisplayName = "GPT-4o"
		    model.SupportsThinking = False
		  ElseIf modelName.Contains("o3") Then
		    model.MaxContextLength = 200000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "O3"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("o4-mini") Then
		    model.MaxContextLength = 200000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "O4 Mini"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("o1-pro") Then
		    model.MaxContextLength = 200000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "O1 Pro"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("o1-mini") Then
		    model.MaxContextLength = 128000
		    model.MaxOutputTokens = 65536
		    model.DisplayName = "O1 Mini"
		    model.SupportsThinking = True
		  ElseIf modelName.Contains("o1") Then
		    model.MaxContextLength = 200000
		    model.MaxOutputTokens = 100000
		    model.DisplayName = "O1"
		    model.SupportsThinking = True
		  Else
		    // Default values for unknown models
		    model.MaxContextLength = 128000
		    model.MaxOutputTokens = 16384
		    model.DisplayName = modelName
		    model.SupportsThinking = False
		  End If
		  
		  Return model
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732E
		Function GetModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of the names of all models served by OpenAI.
		  /// This is a blocking call that queries the OpenAI Models API.
		  ///
		  /// Part of the LLMClient interface.
		  
		  Var models() As String
		  
		  Var url As String = BaseURL + "/v1/models"
		  Var connection As New URLConnection
		  
		  // Set authorization header
		  connection.RequestHeader("Authorization") = "Bearer " + APIKey
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("OpenAIClient.GetModelNames: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return models
		    End If
		    
		    Var json As New JSONItem(response)
		    
		    If json.HasKey("data") Then
		      Var modelsArray As JSONItem = json.Value("data")
		      
		      For i As Integer = 0 To modelsArray.Count - 1
		        Var modelObj As JSONItem = modelsArray.ChildAt(i)
		        If modelObj.HasKey("id") Then
		          models.Add(modelObj.Value("id"))
		        End If
		      Next i
		    End If
		    
		  Catch e As IOException
		    System.DebugLog("OpenAIClient.GetModelNames: " + e.Message)
		    
		  Catch e As JSONException
		    System.DebugLog("OpenAIClient.GetModelNames: Invalid JSON response.")
		    
		  End Try
		  
		  Return models
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E20656D707479206172726179207369636E6520436C617564652069732061020636C6F75642D626173656420736572766963652
		Function GetRunningModels(timeoutSeconds As Integer = 5) As LLMRunningModel()
		  /// Returns an empty array since OpenAI is a cloud-based service.
		  /// OpenAI doesn't have the concept of 'running models'.
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // OpenAI is a cloud-based service, so there's no concept of "running models".
		  // Return an empty array for interface compliance.
		  Var runningModels() As OpenAIRunningModel
		  Return runningModels
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43616C6C6564207768656E20616E204F70656E414953747265616D436F6E6E656374696F6E2066696E6973686573
		Private Sub HandleStreamComplete(sender As OpenAIStreamConnection, connection As OpenAIStreamConnection)
		  /// Called when an OpenAIStreamConnection finishes its job.
		  /// - sender: The OpenAIStreamConnection that raised the event.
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
		Low-level client for communicating with the OpenAI Responses API.
		
		Requires an API key from OpenAI (https://platform.openai.com/).
		
		Supports:
		- Streaming responses via Server-Sent Events
		- Tool/function calling
		- Image inputs (base64 encoded)
		- Extended thinking/reasoning (for o-series models)
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686520415049206B657920666F72204F70656E41492E
		APIKey As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 426173652055524C20666F7220746865204F70656E4149204150492E
		BaseURL As String = "https://api.openai.com"
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20747275652C206C6F6720535345206576656E747320746F207468652064656275672063686E6E656C2E
		DebugMode As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 486F6C647320616C6C206163746976652C20636F6E63757272656E742073747265616D20636F6E6E656374696F6E732E
		Private mConnections() As OpenAIStreamConnection
	#tag EndProperty


	#tag Constant, Name = DEFAULT_BASE_URL, Type = String, Dynamic = False, Default = \"https://api.openai.com", Scope = Public, Description = 5468652064656661756C742076616C756520666F722074686520626173652055524C20666F7220746865204F70656E4149204150492E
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
			InitialValue="https://api.openai.com"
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
		#tag ViewProperty
			Name="DebugMode"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
