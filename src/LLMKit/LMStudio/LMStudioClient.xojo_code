#tag Class
Protected Class LMStudioClient
Implements LLMClient
	#tag Method, Flags = &h0, Description = 4164647320061206D6F64656C206E616D65207061747465726E20746F20746865206C697374206F66206D6F64656C732074686174207374617270420696E207468696E6B696E67206D6F6465207769074686F757420616E206F70656E696E67203C7468696E6B3E207461672
		Sub AddImplicitThinkingModelPattern(pattern As String)
		  /// Adds a model name pattern to the list of models that start in thinking mode
		  /// without an opening <think> tag.
		  ///
		  /// - pattern: The model name pattern to add (e.g., "my-custom-model")
		  
		  If pattern <> "" Then
		    mImplicitThinkingModelPatterns.Add(pattern)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4164647320061206D6F64656C206E616D65207061747465726E20746F20746865206C697374206F66206D6F64656C7320746861742072657175697260520696E6C696E65203C7468696E6B3E2074616720706172736906E672
		Sub AddInlineThinkTagModelPattern(pattern As String)
		  /// Adds a model name pattern to the list of models that require inline <think> tag parsing.
		  /// The pattern is matched case-insensitively and as a substring.
		  ///
		  /// - pattern: The model name pattern to add (e.g., "my-custom-model")
		  
		  If pattern <> "" Then
		    mInlineThinkTagModelPatterns.Add(pattern)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616E63656C7320616E79206163746976652073747265616D20636F6E6E656374696F6E73207468617420617265207573696E6720746865207370656369666965642064656C65676174652E20546869732069732063616C6C6564207768656E2074686520757365722077616E747320746F2073746F702067656E65726174696F6E2E
		Sub CancelForDelegate(handler As LLMStreamDelegate)
		  /// Cancels any active stream connections that are using the specified delegate.
		  /// This is called when the user wants to stop generation.
		  ///
		  /// - handler: The delegate whose connections should be cancelled.
		  
		  // Iterate backwards since cancel may remove items from the array.
		  For i As Integer = mConnections.LastIndex DownTo 0
		    If mConnections(i).HasDelegate(handler) Then
		      mConnections(i).Cancel
		    End If
		  Next i
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73205472756520696620697420697320706F737369626C6520746F20636F6E6E65637420746F2074686520656E64706F696E742E204C4D2053747564696F20646F6573206E6F74207265717569726520616E204150492D6B65792C20736F20746869732073696D706C7920636865636B73206966207468652073657276657220697320726561636861626C652E
		Function CanConnect() As Boolean
		  /// Returns True if it is possible to connect to the endpoint.
		  /// LM Studio does not require an API key, so this simply checks if the server is reachable.
		  ///
		  /// - Returns: True if the server responds successfully, False otherwise.
		  ///
		  /// Part of the LLMClient interface.
		  
		  Var url As String = BaseURL + "/api/v0/models"
		  Var connection As New URLConnection
		  
		  Try
		    Call connection.SendSync("GET", url, 5)
		    
		    // A 200 status means the server is reachable and responding.
		    Return connection.HTTPStatusCode = 200
		    
		  Catch e As RuntimeException
		    // Catches NetworkException, IOException, and any other network errors.
		    Return False
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320616E206173796E6368726F6E6F7573206368617420726571756573742E202D20726571756573743A20546865204A534F4E4974656D20636F6E7461696E696E6720746865206368617420726571756573742E202D2068616E646C65723A2044656C656761746520746F20726563656976652073747265616D696E672063616C6C6261636B732E202D20636F6E766572736174696F6E3A2054686520636F6E766572736174696F6E20636F6E746578742E
		Sub Chat(request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Initiates an asynchronous chat request.
		  /// - request: The JSONItem containing the chat request.
		  /// - handler: Delegate to receive streaming callbacks.
		  /// - conversation: The conversation context.
		  
		  // 1. Create a new, isolated connection object for this request
		  Var conn As New LMStudioStreamConnection(Self, request, handler, conversation)
		  
		  // 2. Add an event handler to know when it's done
		  AddHandler conn.Complete, AddressOf HandleStreamComplete
		  
		  // 3. Add it to our array to keep it alive
		  mConnections.Add(conn)
		  
		  // 4. Tell it to start
		  conn.Send
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206261736555524C3A204F7074696F6E616C20626173652055524C20666F72204C4D2053747564696F2E
		Sub Constructor(Optional baseURL As String = LMStudioClient.DEFAULT_BASE_URL)
		  /// Constructor.
		  /// - baseURL: Optional base URL for LM Studio.
		  
		  Self.BaseURL = baseURL
		  
		  // Initialise known models that require inline <think> tag parsing.
		  // These models embed thinking in the content field using <think>...</think> tags
		  // instead of using a separate "reasoning" field in the JSON response.
		  mInlineThinkTagModelPatterns.Add("minimax-m2")
		  
		  // Initialise known models that start in thinking mode without an opening <think> tag.
		  // These models output thinking content immediately, only ending with </think>.
		  mImplicitThinkingModelPatterns.Add("minimax-m2")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F66206D6F64656C206E616D65732074686174206172652063617061626C65206F66206368617420636F6D706C6574696F6E732028692E652E206E6F7420656D62656464696E672D6F6E6C79206D6F64656C73292E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetChatModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of model names that are capable of chat completions
		  /// (i.e. not embedding-only models). This is a blocking call.
		  ///
		  /// - timeoutSeconds: Timeout for each API call.
		  /// - Returns: Array of model names suitable for chat.
		  
		  Var chatModels() As String
		  
		  // First get all models
		  Var allModelNames() As String = GetModelNames(timeoutSeconds)
		  
		  // Filter out embedding models
		  For Each modelName As String In allModelNames
		    Var lowerName As String = modelName.Lowercase
		    
		    // Skip models with "embed" in the name
		    If lowerName.Contains("embed") Then
		      Continue
		    End If
		    
		    chatModels.Add(modelName)
		  Next modelName
		  
		  Return chatModels
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4765647320646507461696C656420696E666F726D6174696F6E20666F72206120737065636966696320204D53747564696F206D6F64656C2E2052657475726E73204E696C206966206D6F64656C206E6F7420666F756E642E2054686973206973206120626C6F636B696E672063616C6C2
		Function GetModelDetails(modelName As String, timeoutSeconds As Integer = 10) As LLMModel
		  /// Gets detailed information for a specific LM Studio model.
		  /// Returns Nil if model not found. This is a blocking call.
		  ///
		  /// - modelName: The model identifier.
		  /// - timeoutSeconds: Timeout for the API call.
		  
		  // LM Studio's native /api/v0/models endpoint returns model list
		  // We need to find the specific model in that list
		  
		  Var url As String = BaseURL + "/api/v0/models"
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("LMStudioClient.GetModelDetails: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return Nil
		    End If
		    
		    Var responseJSON As New JSONItem(response)
		    
		    If responseJSON.HasKey("data") Then
		      Var modelsArray As JSONItem = responseJSON.Value("data")
		      
		      For i As Integer = 0 To modelsArray.Count - 1
		        Var modelJSON As JSONItem = modelsArray.ChildAt(i)
		        
		        // Check if this is the model we're looking for
		        If modelJSON.HasKey("id") Then
		          Var modelId As String = modelJSON.Value("id")
		          If modelId = modelName Then
		            Return LMStudioModel.FromJSON(modelJSON)
		          End If
		        End If
		      Next
		    End If
		    
		  Catch e As IOException
		    System.DebugLog("LMStudioClient.GetModelDetails: " + e.Message)
		    
		  Catch e As JSONException
		    System.DebugLog("LMStudioClient.GetModelDetails: Invalid JSON response.")
		    
		  End Try
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620746865206E616D6573206F6620746865206D6F64656C73207365727665642062792074686973204C4D2053747564696F207365727665072E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of the names of the models served by this LM Studio server.
		  /// This is a blocking call.
		  
		  Var models() As String
		  
		  Var url As String = BaseURL + "/api/v0/models"
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("LMStudioClient.GetModelNames: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return models
		    End If
		    
		    Var responseJSON As New JSONItem(response)
		    
		    // LM Studio format: { "data": [ { "id": "model-name", ... }, ... ] }
		    If responseJSON.HasKey("data") Then
		      Var modelsArray As JSONItem = responseJSON.Value("data")
		      
		      For i As Integer = 0 To modelsArray.Count - 1
		        Var modelJSON As JSONItem = modelsArray.ChildAt(i)
		        If modelJSON.HasKey("id") Then
		          models.Add(modelJSON.Value("id"))
		        End If
		      Next
		    End If
		    
		  Catch e As IOException
		    System.DebugLog("LMStudioClient.GetModelNames: " + e.Message)
		    
		  Catch e As JSONException
		    System.DebugLog("LMStudioClient.GetModelNames: Invalid JSON response.")
		    
		  End Try
		  
		  Return models
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620746865206D6F64656C732063757272656E746C79206C6F6164656420696E204C4D2053747564696F2E20546869732069732061020626C6F636B696E672063616C6C2
		Function GetRunningModels(timeoutSeconds As Integer = 5) As LLMRunningModel()
		  /// Returns an array of the models currently loaded in LM Studio.
		  /// This is a blocking call.
		  
		  Var runningModels() As LLMRunningModel
		  
		  Var url As String = BaseURL + "/api/v0/models"
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("LMStudioClient.GetRunningModels: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return runningModels
		    End If
		    
		    Var responseJSON As New JSONItem(response)
		    
		    // In LM Studio, models with state="loaded" are currently running
		    If responseJSON.HasKey("data") Then
		      Var modelsArray As JSONItem = responseJSON.Value("data")
		      
		      For i As Integer = 0 To modelsArray.Count - 1
		        Var modelJSON As JSONItem = modelsArray.ChildAt(i)
		        
		        // Check if model is loaded
		        Var isLoaded As Boolean = False
		        If modelJSON.HasKey("state") Then
		          isLoaded = (modelJSON.Value("state") = "loaded")
		        End If
		        
		        If isLoaded Then
		          runningModels.Add(LMStudioRunningModel.FromJSON(modelJSON))
		        End If
		      Next
		    End If
		    
		  Catch e As IOException
		    System.DebugLog("LMStudioClient.GetRunningModels: " + e.Message)
		    
		  Catch e As JSONException
		    System.DebugLog("LMStudioClient.GetRunningModels: Invalid JSON response.")
		    
		  End Try
		  
		  Return runningModels
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43616C6C6564207768656E20616E204C4D53747564696F53747265616D436F6E6E656374696F6E2066696E697368657320697473206A6F622E202D2073656E6465723A20546865204C4D53747564696F53747265616D436F6E6E656374696F6E20746861742072616973656420746865206576656E742E202D20636F6E6E656374696F6E3A2054686520706172616D657465722066726F6D20746865206576656E742028776869636820697320616C736F207468652073656E646572292E
		Private Sub HandleStreamComplete(sender As LMStudioStreamConnection, connection As LMStudioStreamConnection)
		  /// Called when an LMStudioStreamConnection finishes its job.
		  /// - sender: The LMStudioStreamConnection that raised the event.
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

	#tag Method, Flags = &h0, Description = 52657475726E7320746865206C697374206F66206D6F64656C206E616D65207061747465726E7320746861742072657175697206520696E6C696E65203C7468696E6B3E2074616720706172736096E672E
		Function InlineThinkTagModelPatterns() As String()
		  /// Returns the list of model name patterns that require inline <think> tag parsing.
		  
		  Return mInlineThinkTagModelPatterns
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73205472756520696620746865207370656369666965064206D6F64656C20737461727470320696E207468696E6B696E67206D6F6465207769074686F757420616E206F70656E696E67203C7468696E6B3E207461672
		Function ModelRequiresImplicitThinking(modelName As String) As Boolean
		  /// Returns True if the specified model starts in thinking mode without an opening <think> tag.
		  /// Checks both the manual override and the known model list.
		  ///
		  /// - modelName: The model name to check (e.g., "minimax-m2:latest")
		  /// - Returns: True if implicit thinking mode should be enabled.
		  
		  // Check manual override first
		  If AssumeImplicitThinking Then Return True
		  
		  // Check against known model patterns (case-insensitive partial match)
		  Var lowerModelName As String = modelName.Lowercase
		  
		  For Each pattern As String In mImplicitThinkingModelPatterns
		    If lowerModelName.Contains(pattern.Lowercase) Then
		      Return True
		    End If
		  Next
		  
		  Return False
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73205472756520696620746865207370656369666965064206D6F64656C207265717569726570320696E6C696E65203C7468696E6B3E2074616720706172736906E672E20436865636B7320626F746820746865206D616E75616C206F7665727269646520616E6420746865206B6E6F776E206D6F64656C206C6973742
		Function RequiresInlineThinkTagParsing(modelName As String) As Boolean
		  /// Returns True if the specified model requires inline <think> tag parsing.
		  /// Checks both the manual override and the known model list.
		  ///
		  /// - modelName: The model name to check (e.g., "minimax-m2:latest")
		  /// - Returns: True if inline think tag parsing should be enabled.
		  
		  // Check manual override first
		  If ForceParseInlineThinkTags Then Return True
		  
		  // Check against known model patterns (case-insensitive partial match)
		  Var lowerModelName As String = modelName.Lowercase
		  
		  For Each pattern As String In mInlineThinkTagModelPatterns
		    If lowerModelName.Contains(pattern.Lowercase) Then
		      Return True
		    End If
		  Next
		  
		  Return False
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Low-level client for communicating with the LM Studio native REST API.
		Uses the /api/v0/ endpoints which provide enhanced stats and model information.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 57068656E205470275652C206173730756D6573207468652006D6F64656C207307461727473206096E207468696E6B696E67206D6F6465207769074686F7574200616E206F70656E0696E672074686096E6B207461672E2004F6E6C792072656C6576616E74207768656E2050617270365496E6C696E655468696E6B5461677320697320656E61626C65642E
		AssumeImplicitThinking As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 426173652055524C20666F7220746865204C4D2053747564696F204150492E
		BaseURL As String = "http://localhost:1234"
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20547275652C20666F7263657320696E6C696E65203C7468696E6B3E2074616720706172736906E6720666F7220616C6C206D6F64656C732E205768656E2046616C73652C207573657320746865206B6E6F776E206D6F64656C206C69737420666F722060175746F2D6465746506374696F6E2
		ForceParseInlineThinkTags As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 486F6C647320616C6C206163746976652C20636F6E63757272656E742073747265616D20636F6E6E656374696F6E732E
		Private mConnections() As LMStudioStreamConnection
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4C697374206F66206D6F64656C206E616D65207061747465726E73207468617420737461727420696E207468696E6B696E67206D6F6465207769074686F757420616E206F70656E696E67203C7468696E6B3E207461672
		Private mImplicitThinkingModelPatterns() As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4C697374206F66206D6F64656C206E616D65207061747465726E7320746861742072657175697206520696E6C696E65203C7468696E6B3E20746167200706172736906E672
		Private mInlineThinkTagModelPatterns() As String
	#tag EndProperty


	#tag Constant, Name = DEFAULT_BASE_URL, Type = String, Dynamic = False, Default = \"http://localhost:1234", Scope = Public, Description = 5468652064656661756C742076616C756520666F722074686520626173652055524C20666F7220616E204C4D2053747564696F207365727665722E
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
			InitialValue="http://localhost:1234"
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="AssumeImplicitThinking"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ForceParseInlineThinkTags"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
