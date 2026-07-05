#tag Class
Protected Class GeminiClient
Implements LLMClient
	#tag Method, Flags = &h0, Description = 43616E63656C7320616E79206163746976652073747265616D20636F6E6E656374696F6E73207468617420617265207573696E6720746865207370656369666965642064656C65676174652E20546869732069732063616C6C6564207768656E2074686520757365722077616E747320746F2073746F702067656E65726174696F6E2E202D2068616E646C65723A205468652064656C65676174652077686F736520636F6E6E656374696F6E732073686F756C642062652063616E63656C6C65642E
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
		  
		  // Try to list models with the API key to verify both connectivity and key validity.
		  Var url As String = BaseURL + "?key=" + APIKey
		  Var connection As New URLConnection
		  
		  Try
		    Call connection.SendSync("GET", url, 5)
		    
		    // A 200 status code means the endpoint is reachable and key is valid.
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

	#tag Method, Flags = &h0, Description = 496E6974696174657320616E206173796E6368726F6E6F7573206368617420726571756573742E202D20726571756573743A20546865204A534F4E4974656D20636F6E7461696E696E6720746865206368617420726571756573742E202D2068616E646C65723A2044656C656761746520746F20726563656976652073747265616D696E672063616C6C6261636B732E202D20636F6E766572736174696F6E3A2054686520636F6E766572736174696F6E20636F6E746578742E
		Sub Chat(request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Initiates an asynchronous chat request.
		  /// - request: The JSONItem containing the chat request.
		  /// - handler: Delegate to receive streaming callbacks.
		  /// - conversation: The conversation context.
		  ///
		  /// Part of the LLMClient interface.
		  
		  // 1. Create a new, isolated connection object for this request
		  Var conn As New GeminiStreamConnection(Self, request, handler, conversation)
		  
		  // 2. Add an event handler to know when it's done
		  AddHandler conn.Complete, AddressOf HandleStreamComplete
		  
		  // 3. Add it to our array to keep it alive
		  mConnections.Add(conn)
		  
		  // 4. Tell it to start
		  conn.Send
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206170694B65793A20546865204765656D696E69204150492D6B65792E202D206261736555524C3A204F7074696F6E616C20626173652055524C20666F722047656D696E692E
		Sub Constructor(apiKey As String, Optional baseURL As String = GeminiClient.DEFAULT_BASE_URL)
		  /// Constructor.
		  /// - apiKey: The Gemini API key.
		  /// - baseURL: Optional base URL for Gemini.
		  
		  Self.APIKey = apiKey
		  Self.BaseURL = baseURL
		  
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
		  
		  // First get all model names.
		  Var allModelNames() As String = GetModelNames(timeoutSeconds)
		  
		  // Filter out embedding-only models.
		  For Each modelName As String In allModelNames
		    Var lowerName As String = modelName.Lowercase
		    
		    // Skip models with "embedding" in the name.
		    If lowerName.Contains("embedding") Then
		      Continue
		    End If
		    
		    // Skip AQA models (Answer Quality Assessment - not for chat).
		    If lowerName.Contains("aqa") Then
		      Continue
		    End If
		    
		    chatModels.Add(modelName)
		  Next modelName
		  
		  Return chatModels
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 476574732064657461696C656420696E666F726D6174696F6E20666F722061207370656369666963206D6F64656C2C20696E636C7564696E672069747320636F6E74657874206C656E6774682C20706172616D65746572732C206574632E2052657475726E73204E696C20696620746865206D6F64656C206973206E6F7420666F756E64206F7220696620616E206572726F72206F63637572732E2054686973206973206120626C6F636B696E672063616C6C2E
		Function GetModelDetails(modelName As String, timeoutSeconds As Integer = 10) As LLMModel
		  /// Gets detailed information for a specific model, including its context length, parameters, etc.
		  /// Returns Nil if the model is not found or if an error occurs.
		  /// This is a blocking call.
		  ///
		  /// - modelName: The full name of the model (e.g., "gemini-1.5-flash").
		  ///
		  /// Part of the LLMClient interface.
		  
		  // Strip "models/" prefix if present since BaseURL already includes it.
		  Var cleanModelName As String = modelName
		  If cleanModelName.BeginsWith("models/") Then
		    cleanModelName = cleanModelName.Middle(7)
		  End If
		  
		  Var url As String = BaseURL + "/" + cleanModelName + "?key=" + APIKey
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode = 404 Then
		      System.DebugLog("GeminiClient.GetModelDetails: Model not found: " + modelName)
		      Return Nil
		    ElseIf connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("GeminiClient.GetModelDetails: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return Nil
		    End If
		    
		    Var json As New JSONItem(response)
		    Return GeminiModel.FromJSON(json)
		    
		  Catch e As IOException
		    System.DebugLog("GeminiClient.GetModelDetails: " + e.Message)
		    Return Nil
		    
		  Catch e As JSONException
		    System.DebugLog("GeminiClient.GetModelDetails: Invalid JSON response.")
		    Return Nil
		    
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620746865206E616D6573206F6620746865206D6F64656C73207365727665642062792047656D696E692E2054686973206973206120626C6F636B696E672063616C6C2E20546F20676574206D6F72652064657461696C73206F6E2061206D6F64656C2C2075736520604765744D6F64656C44657461696C732829602E
		Function GetModelNames(timeoutSeconds As Integer = 5) As String()
		  /// Returns an array of the names of the models served by Gemini.
		  /// This is a blocking call.
		  /// To get more details on a model, use `GetModelDetails()`.
		  
		  Var models() As String
		  
		  Var url As String = BaseURL + "?key=" + APIKey
		  Var connection As New URLConnection
		  
		  Try
		    Var response As String = connection.SendSync("GET", url, timeoutSeconds)
		    
		    // Check for HTTP error.
		    If connection.HTTPStatusCode <> 200 Then
		      System.DebugLog("GeminiClient.GetModelNames: HTTP Error " + connection.HTTPStatusCode.ToString)
		      Return models
		    End If
		    
		    Var json As New JSONItem(response)
		    
		    If json.HasKey("models") Then
		      Var modelsArray As JSONItem = json.Value("models")
		      
		      For i As Integer = 0 To modelsArray.Count - 1
		        Var modelObj As JSONItem = modelsArray.ChildAt(i)
		        If modelObj.HasKey("name") Then
		          // Remove the "models/" prefix for consistency with other providers.
		          Var name As String = modelObj.Value("name")
		          If name.BeginsWith("models/") Then
		            name = name.Middle(7) // Remove "models/" prefix.
		          End If
		          models.Add(name)
		        End If
		      Next i
		    End If
		    
		  Catch e As IOException
		    System.DebugLog("GeminiClient.GetModelNames: " + e.Message)
		    
		  Catch e As JSONException
		    System.DebugLog("GeminiClient.GetModelNames: Invalid JSON response.")
		    
		  End Try
		  
		  Return models
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E20656D707479206172726179207369662047656D696E6920697320612020636C6F75642D626173656420736572766963652E2047656D696E6920646F65736E277420686176652074686520636F6E63657074206F66207468652027202772756E6E696E67206D6F64656C73272E
		Function GetRunningModels(timeoutSeconds As Integer = 5) As LLMRunningModel()
		  /// Returns an empty array since Gemini is a cloud-based service.
		  /// Gemini doesn't have the concept of 'running models'.
		  ///
		  /// Part of the LLMClient interface.
		  
		  #Pragma Unused timeoutSeconds
		  
		  // Gemini is a cloud-based service, so there's no concept of "running models".
		  // Return an empty array for interface compliance.
		  Var runningModels() As GeminiRunningModel
		  Return runningModels
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 43616C6C6564207768656E2061204765666D696E6953747265616D436F6E6E656374696F6E2066696E697368657320697473206A6F622E202D2073656E6465723A205468652047656D696E6953747265616D436F6E6E656374696F6E20746861742072616973656420746865206576656E742E202D20636F6E6E656374696F6E3A2054686520706172616D657465722066726F6D20746865206576656E742028776869636820697320616C736F207468652073656E646572292E
		Private Sub HandleStreamComplete(sender As GeminiStreamConnection, connection As GeminiStreamConnection)
		  /// Called when a GeminiStreamConnection finishes its job.
		  /// - sender: The GeminiStreamConnection that raised the event.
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
		Low-level client for communicating with the Google Gemini API.
		
		Requires an API key from Google AI Studio (https://aistudio.google.com/).
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865204150492D6B657920666F722047656D696E692E
		APIKey As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 426173652055524C20666F7220746865204765656D696E69204150492E
		BaseURL As String = "https://generativelanguage.googleapis.com/v1beta/models"
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 486F6C647320616C6C206163746976652C20636F6E63757272656E742073747265616D20636F6E6E656374696F6E732E
		Private mConnections() As GeminiStreamConnection
	#tag EndProperty


	#tag Constant, Name = DEFAULT_BASE_URL, Type = String, Dynamic = False, Default = \"https://generativelanguage.googleapis.com/v1beta/models", Scope = Public, Description = 5468652064656661756C742076616C756520666F722074686520626173652055524C20666F722074686520476F6F676C652047656D696E69204150492E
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
			InitialValue="https://generativelanguage.googleapis.com/v1beta/models"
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
