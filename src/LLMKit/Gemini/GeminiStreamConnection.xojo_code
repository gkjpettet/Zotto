#tag Class
Protected Class GeminiStreamConnection
Implements LLMStreamConnection
	#tag Method, Flags = &h21, Description = 416363756D756C6174652073747265616D696E672066756E6374696F6E2063616C6C206672616746D656E747320616E642072657475726E20636F6D706C657465206F6E65732
		Private Sub AccumulateFunctionCallChunk(functionCall As JSONItem, index As Integer, thoughtSignature As String = "")
		  /// Accumulate streaming function call fragments.
		  /// Gemini may send function calls across multiple chunks.
		  /// - functionCall: The functionCall JSON object.
		  /// - index: The index of the function call in the parts array.
		  /// - thoughtSignature: The thought signature from the part (required for Gemini 3).
		  
		  Var idxKey As String = Str(index)
		  
		  // Check if we have an existing fragment for this index
		  If Not ToolCallFragments.HasKey(idxKey) Then
		    // First chunk for this function call - initialize the fragment
		    Var fragment As New Dictionary
		    fragment.Value("id") = "call_" + Str(System.Microseconds) + "_" + Str(index)
		    fragment.Value("name") = ""
		    fragment.Value("args") = New JSONItem
		    fragment.Value("thoughtSignature") = ""
		    ToolCallFragments.Value(idxKey) = fragment
		  End If
		  
		  Var fragment As Dictionary = ToolCallFragments.Value(idxKey)
		  
		  // Extract function name if present
		  If functionCall.HasKey("name") Then
		    Var nameVal As Variant = functionCall.Value("name")
		    If nameVal <> Nil Then
		      fragment.Value("name") = nameVal.StringValue
		    End If
		  End If
		  
		  // Extract and accumulate arguments
		  If functionCall.HasKey("args") Then
		    Var argsVal As Variant = functionCall.Value("args")
		    If argsVal <> Nil And argsVal IsA JSONItem Then
		      fragment.Value("args") = JSONItem(argsVal)
		    End If
		  End If
		  
		  // Store thought signature if provided (required for Gemini 3 thinking models)
		  If thoughtSignature <> "" Then
		    fragment.Value("thoughtSignature") = thoughtSignature
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616E63656C7320746869732073747265616D20636F6E6E656374696F6E20616E6420646973636F6E6E656374732066726F6D2047656D696E692E20546869732069732063616C6C6564207768656E20746865207573657220636C69636B73207468652073746F7020627574746F6E2E
		Sub Cancel()
		  /// Cancels this stream connection and disconnects from Gemini.
		  /// This is called when the user clicks the stop button.
		  
		  // Set the flag to prevent HandleError from also sending notifications.
		  mIsCancelled = True
		  
		  // Send the stopped notification to the client FIRST, before disconnecting.
		  If CurrentDelegate <> Nil Then CurrentDelegate.OnStreamStopped
		  
		  // Now disconnect the URLConnection.
		  If Connection <> Nil Then
		    Connection.Disconnect
		  End If
		  
		  // Fire the complete event so GeminiClient removes us from its array.
		  RaiseEvent Complete(Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E65772C2069736F6C617465642073747265616D20636F6E6E656374696F6E2E202D20636C69656E743A20546865207061656E742047656D696E69436C69656E74202D20726571756573743A20546865204A534F4E207265717565737420746F2073656E64202D2068616E646C65723A205468652064656C656761746520746F20726563656976652063616C6C6261636B73202D20636F6E766572736174696F6E3A2054686520636F6E766572736174696F6E20636F6E74657874
		Sub Constructor(client As GeminiClient, request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Creates a new, isolated stream connection.
		  /// - client: The parent GeminiClient
		  /// - request: The JSON request to send
		  /// - handler: The delegate to receive callbacks
		  /// - conversation: The conversation context
		  
		  mClient = client
		  mRequest = request
		  mBaseURL = client.BaseURL
		  mAPIKey = client.APIKey
		  
		  // Store the unique delegate and conversation for this stream.
		  Self.CurrentDelegate = handler
		  Self.CurrentConversation = conversation
		  
		  // Extract model name from conversation.
		  If conversation <> Nil Then
		    mModelName = conversation.ModelName
		  End If
		  
		  Self.StreamBuffer = ""
		  Self.AccumulatedContent = ""
		  Self.AccumulatedThinking = ""
		  Self.AccumulatedToolCalls.ResizeTo(-1)
		  Self.ToolCallFragments = New Dictionary
		  Self.mErrorBody = ""
		  Self.mHasHttpError = False
		  Self.mHttpStatus = 0
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4275696C6420636F6D706C65746520746F6F6C2063616C6C732066726F6D20616363756D756C61746564206672616746D656E74732
		Private Sub FinalizeToolCalls()
		  /// Build complete tool calls from accumulated fragments.
		  /// Called when the stream is done (finishReason is set).
		  
		  If ToolCallFragments = Nil Then Return
		  
		  For Each idxKey As Variant In ToolCallFragments.Keys
		    Var fragment As Dictionary = ToolCallFragments.Value(idxKey)
		    
		    Var id As String = fragment.Value("id").StringValue
		    Var name As String = fragment.Value("name").StringValue
		    Var arguments As JSONItem = fragment.Value("args")
		    Var thoughtSig As String = ""
		    If fragment.HasKey("thoughtSignature") Then
		      thoughtSig = fragment.Value("thoughtSignature").StringValue
		    End If
		    
		    // Skip incomplete fragments (no name means incomplete)
		    If name = "" Then Continue
		    
		    // Ensure we have valid arguments
		    If arguments = Nil Then
		      arguments = New JSONItem
		    End If
		    
		    // Create the tool call and add to accumulated list
		    Var toolCall As New LLMToolCall(id, name, arguments, LLMToolCall.Providers.Gemini)
		    toolCall.ThoughtSignature = thoughtSig
		    AccumulatedToolCalls.Add(toolCall)
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F72207468652055524C436F6E6E656374696F6E2E436F6E74656E745265636569766564206576656E742E
		Private Sub HandleContentReceived(sender As URLConnection, url As String, httpStatus As Integer, content As String)
		  /// Handler for the URLConnection.ContentReceived event.
		  /// This is called when the full response has been received.
		  
		  #Pragma Unused sender
		  #Pragma Unused url
		  #Pragma Unused httpStatus
		  #Pragma Unused content
		  
		  // If we had an HTTP error, now we can report it with the error body
		  If mHasHttpError Then
		    Var errorMsg As String = "HTTP Error " + Str(mHttpStatus) + ": "
		    
		    // Try to parse the error body as JSON for a better message
		    Try
		      Var errorJson As New JSONItem(mErrorBody)
		      If errorJson.HasKey("error") Then
		        Var errorObj As JSONItem = errorJson.Value("error")
		        If errorObj.HasKey("message") Then
		          errorMsg = errorMsg + errorObj.Value("message")
		        Else
		          errorMsg = errorMsg + mErrorBody
		        End If
		      Else
		        errorMsg = errorMsg + mErrorBody
		      End If
		    Catch
		      errorMsg = errorMsg + mErrorBody
		    End Try
		    
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamError(errorMsg)
		    End If
		    
		    RaiseEvent Complete(Self)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6520696E636F6D696E672064617461206368756E6B732E2054686973206973207768657265205353452070617273696E672068617070656E732E
		Private Sub HandleDataReceived(data As String)
		  /// Handle incoming data chunks. This is where SSE parsing happens.
		  /// Gemini uses "data: " prefixed lines for SSE when ?alt=sse is set.
		  
		  StreamBuffer = StreamBuffer + data
		  
		  // SSE uses LF (&u0A) as line endings per spec. Normalize to LF before splitting
		  // to ensure cross-platform compatibility (Windows uses CRLF natively).
		  Var normalizedBuffer As String = StreamBuffer.ReplaceAll(&u0D + &u0A, &u0A).ReplaceAll(&u0D, &u0A)
		  Var lines() As String = normalizedBuffer.Split(&u0A)
		  
		  If Not normalizedBuffer.EndsWith(&u0A) Then
		    StreamBuffer = lines(lines.LastIndex)
		    lines.RemoveAt(lines.LastIndex)
		  Else
		    StreamBuffer = ""
		  End If
		  
		  For Each line As String In lines
		    line = line.Trim
		    If line = "" Then Continue
		    
		    // SSE format: lines start with "data: "
		    If line.BeginsWith("data: ") Then
		      Var jsonStr As String = line.Middle(6) // Remove "data: " prefix
		      
		      Try
		        Var json As New JSONItem(jsonStr)
		        
		        // Check for error response
		        If json.HasKey("error") Then
		          If CurrentDelegate <> Nil Then
		            Var errorObj As JSONItem = json.Value("error")
		            Var errorMsg As String = "Unknown error"
		            If errorObj.HasKey("message") Then
		              errorMsg = errorObj.Value("message")
		            End If
		            CurrentDelegate.OnStreamError(errorMsg)
		          End If
		          Continue
		        End If
		        
		        Var response As LLMResponse = LLMResponse.FromGeminiJSON(json)
		        
		        // Store model info from first chunk
		        If FinalResponse = Nil Then
		          FinalResponse = New LLMResponse
		          FinalResponse.Model = mModelName
		          FinalResponse.ID = response.ID
		        End If
		        
		        // Accumulate thinking content (if Gemini supports it)
		        If response.HasThinking And response.ThinkingContent <> "" Then
		          If Not mHasReceivedFirstToken Then
		            mFirstTokenTimeMicroseconds = System.Microseconds
		            mHasReceivedFirstToken = True
		          End If
		          AccumulatedThinking = AccumulatedThinking + response.ThinkingContent
		          If CurrentDelegate <> Nil Then
		            CurrentDelegate.OnThinkingChunk(response.ThinkingContent)
		          End If
		        End If
		        
		        // Accumulate regular content
		        If response.HasContent And response.Content <> "" Then
		          If Not mHasReceivedFirstToken Then
		            mFirstTokenTimeMicroseconds = System.Microseconds
		            mHasReceivedFirstToken = True
		          End If
		          AccumulatedContent = AccumulatedContent + response.Content
		          If CurrentDelegate <> Nil Then
		            CurrentDelegate.OnContentChunk(response.Content, response.IsDone)
		          End If
		        End If
		        
		        // Handle function calls from raw JSON
		        If json.HasKey("candidates") Then
		          Var candidates As JSONItem = json.Value("candidates")
		          If candidates.Count > 0 Then
		            Var candidate As JSONItem = candidates.ChildAt(0)
		            If candidate.HasKey("content") Then
		              Var content As JSONItem = candidate.Value("content")
		              If content.HasKey("parts") Then
		                Var parts As JSONItem = content.Value("parts")
		                For i As Integer = 0 To parts.Count - 1
		                  Var part As JSONItem = parts.ChildAt(i)
		                  If part.HasKey("functionCall") Then
		                    Var functionCall As JSONItem = part.Value("functionCall")
		                    // Extract thoughtSignature if present (required for Gemini 3 thinking models)
		                    Var thoughtSig As String = ""
		                    If part.HasKey("thoughtSignature") Then
		                      thoughtSig = part.Value("thoughtSignature")
		                    End If
		                    AccumulateFunctionCallChunk(functionCall, i, thoughtSig)
		                  End If
		                Next i
		              End If
		            End If
		          End If
		        End If
		        
		        // Capture usage stats
		        If response.Usage <> Nil Then
		          FinalResponse.Usage = response.Usage
		        End If
		        
		        // Process final response
		        If response.IsDone Then
		          // Finalize accumulated function call fragments into complete tool calls
		          FinalizeToolCalls
		          
		          FinalResponse.IsDone = True
		          FinalResponse.Content = AccumulatedContent
		          FinalResponse.ThinkingContent = AccumulatedThinking
		          FinalResponse.ToolCalls = AccumulatedToolCalls
		          FinalResponse.HasContent = AccumulatedContent <> ""
		          FinalResponse.HasThinking = AccumulatedThinking <> ""
		          FinalResponse.HasToolCalls = (AccumulatedToolCalls.Count > 0)
		          FinalResponse.FinishReason = response.FinishReason
		          
		          // Calculate local timing metrics if not provided
		          If FinalResponse.Usage <> Nil Then
		            Var endTimeMicroseconds As Double = System.Microseconds
		            
		            If FinalResponse.Usage.TotalDuration = 0 Then
		              FinalResponse.Usage.TotalDuration = (endTimeMicroseconds - mStartTimeMicroseconds) / 1000000.0
		            End If
		            
		            If FinalResponse.Usage.TokensPerSecond = 0 And mHasReceivedFirstToken Then
		              Var generationDuration As Double = (endTimeMicroseconds - mFirstTokenTimeMicroseconds) / 1000000.0
		              If generationDuration > 0 And FinalResponse.Usage.ResponseTokens > 0 Then
		                FinalResponse.Usage.TokensPerSecond = FinalResponse.Usage.ResponseTokens / generationDuration
		              End If
		            End If
		          End If
		          
		          If CurrentConversation <> Nil Then
		            CurrentConversation.ProcessResponse(FinalResponse)
		          End If
		          
		          If FinalResponse.HasToolCalls And FinalResponse.ToolCalls.Count > 0 Then
		            If CurrentDelegate <> Nil Then
		              CurrentDelegate.OnToolCallsReceived(FinalResponse.ToolCalls)
		            End If
		          Else
		            If CurrentDelegate <> Nil Then
		              CurrentDelegate.OnStreamComplete(FinalResponse.Usage, FinalResponse.Model)
		            End If
		          End If
		          
		          // This stream is done, tell the client to remove us
		          RaiseEvent Complete(Self)
		          Return
		        End If
		        
		      Catch e As JSONException
		        Continue
		      End Try
		    End If
		  Next line
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F72207468652055524C436F6E6E656374696F6E206572726F72206576656E742E2049662063616E63656C6C656420627920757365722C2043616E63656C282920616C72656164792068616E646C65642065766572797468696E6720736F207765206A7573742072657475726E2E
		Private Sub HandleError(sender As URLConnection, err As RuntimeException)
		  /// Handler for the URLConnection error event.
		  /// If cancelled by user, Cancel() already handled everything so we just return.
		  
		  #Pragma Unused sender
		  
		  // If cancelled by user, Cancel() already sent the stopped notification.
		  If mIsCancelled Then
		    Return
		  End If
		  
		  If CurrentDelegate <> Nil Then
		    CurrentDelegate.OnStreamError("Connection error: " + err.Message)
		  End If
		  
		  // Fire the complete event to clean up.
		  RaiseEvent Complete(Self)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F72207468652055524C436F6E6E656374696F6E2E486561646572735265636569766564206576656E742E
		Private Sub HandleHeadersReceived(sender As URLConnection, url As String, httpStatus As Integer)
		  /// Handler for the URLConnection.HeadersReceived event.
		  
		  #Pragma Unused url
		  #Pragma Unused sender
		  
		  mHttpStatus = httpStatus
		  
		  If httpStatus < 200 Or httpStatus >= 300 Then
		    // Don't fire error yet - wait for content to get the error message
		    mHasHttpError = True
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F72207468652055524C436F6E6E656374696F6E2E526563656976696E6750726F67726573736564206576656E742E
		Private Sub HandleReceivingProgressed(sender As URLConnection, bytesReceived As Int64, totalBytes As Int64, newData As String)
		  /// Handler for the URLConnection.ReceivingProgressed event.
		  
		  #Pragma Unused sender
		  #Pragma Unused bytesReceived
		  #Pragma Unused totalBytes
		  
		  // If we have an HTTP error, accumulate the error body
		  If mHasHttpError Then
		    mErrorBody = mErrorBody + newData
		    Return
		  End If
		  
		  // Process the received data
		  HandleDataReceived(newData)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732054727565206966207468697320636F6E6E656374696F6E206973207573696E6720746865207370656369666965642064656C65676174652E
		Function HasDelegate(handler As LLMStreamDelegate) As Boolean
		  /// Returns True if this connection is using the specified delegate.
		  ///
		  /// Part of the LLMStreamConnection interface.
		  
		  Return CurrentDelegate = handler
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320746865206173796E6368726F6E6F757320726571756573742E
		Sub Send()
		  /// Initiates the asynchronous request.
		  
		  // Record start time for local timing calculations
		  mStartTimeMicroseconds = System.Microseconds
		  
		  // Create a new URLConnection for this stream only.
		  Connection = New URLConnection
		  
		  // Wire up its event handlers to methods on this object
		  AddHandler Connection.ReceivingProgressed, AddressOf HandleReceivingProgressed
		  AddHandler Connection.Error, AddressOf HandleError
		  AddHandler Connection.HeadersReceived, AddressOf HandleHeadersReceived
		  AddHandler Connection.ContentReceived, AddressOf HandleContentReceived
		  
		  // Build the Gemini streaming endpoint URL
		  // Format: https://generativelanguage.googleapis.com/v1beta/models/{model}:streamGenerateContent?alt=sse&key={apiKey}
		  Var url As String = mBaseURL + "/" + mModelName + ":streamGenerateContent?alt=sse&key=" + mAPIKey
		  
		  Connection.SetRequestContent(mRequest.ToString, "application/json")
		  
		  // Set headers for SSE
		  Connection.RequestHeader("Accept") = "text/event-stream"
		  
		  Try
		    Connection.Send("POST", url, DEFAULT_TIMEOUT_SECONDS)
		  Catch e As IOException
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamError("Failed to connect: " + e.Message)
		    End If
		    // Fire the complete event to clean up
		    RaiseEvent Complete(Self)
		  End Try
		End Sub
	#tag EndMethod


	#tag Hook, Flags = &h0, Description = 4669726564207768656E207468697320636F6E6E656374696F6E20697320636F6D706C6574656C792066696E697368656420286F7220686173206572726564292E
		Event Complete(connection As GeminiStreamConnection)
	#tag EndHook


	#tag Note, Name = About
		Manages a single, concurrent streaming connection to the Google Gemini API.
		
		This class is designed to be instantiated by GeminiClient for each
		call to `Chat`. It isolates the URLConnection, delegate, and
		stream buffers, preventing race conditions.
		
		Uses the Gemini streaming API (streamGenerateContent?alt=sse) which returns
		Server-Sent Events with GenerateContentResponse objects.
		
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C6174656420726567756C617220636F6E74656E7420647572696E672073747265616D696E672E
		Private AccumulatedContent As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 416363756D756C61746564207468696E6B696E6720636F6E74656E7420647572696E672073747265616D696E672E
		Private AccumulatedThinking As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 466F7220616363756D756C6174696E6720746F6F6C2063616C6C73206163726F7373206D756C7469706C652073747265616D206368756E6B732E
		Private AccumulatedToolCalls() As LLMToolCall
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 496E7465726E616C2055524C436F6E6E656374696F6E20666F72206173796E632072657175657374732E
		Private Connection As URLConnection
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652063757272656E7420636F6E766572736174696F6E20636F6E746578742E
		Private CurrentConversation As LLMConversation
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 43757272656E742064656C656761746520726563656976696E672063616C6C6261636B732E
		Private CurrentDelegate As LLMStreamDelegate
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652066696E616C20636F6D706C65746520726573706F6E73652E
		Private FinalResponse As LLMResponse
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204150492D6B657920666F722047656D696E692E
		Private mAPIKey As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520626173652055524C20666F7220746865204150492E
		Private mBaseURL As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 41207374726F6E67207265666572656E636520746F2074686520706172656E7420636C69656E742E
		Private mClient As GeminiClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 416363756D756C61746564206572726F7220626F647920666F7220485454502065727265726F72732E
		Private mErrorBody As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E2074686520666972737420746F6B656E20776173207265636569706565642
		Private mFirstTokenTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5768657468657220746865726520776173616E204854545020657272206F722E
		Private mHasHttpError As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5768657468657220776520686176652072656365697665642074686520666972737420636F6E74656E7420746F6B656E2E
		Private mHasReceivedFirstToken As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652048545450207374617475736565206F6465206F6620746865207265706F6E73652E
		Private mHttpStatus As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4120666C616720746F2070726576656E742048616E646C654572726F722066726F6D20616C736F2073656E64696E67206E6F74696669636174696F6E732E
		Private mIsCancelled As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206D6F64656C206E616D6520666F72207468697320726571756573742E
		Private mModelName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2072657175657374204A534F4E2E
		Private mRequest As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E207468652072657175657374207761732073656E742
		Private mStartTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 412062756666657220666F7220616363756D756C6174696E67207061727469616C205365727665722053696465204576656E747320285353452920646174612E
		Private StreamBuffer As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 466F7220616363756D756C6174696E6720746F6F6C2063616C6C206672616746D656E747320647572696E672073747265616D696E672
		Private ToolCallFragments As Dictionary
	#tag EndProperty


	#tag Constant, Name = DEFAULT_TIMEOUT_SECONDS, Type = Double, Dynamic = False, Default = \"180", Scope = Public, Description = 546865206E756D626572206F66207365636F6E647320746F207761697420666F72206120726573706F6E73652E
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
	#tag EndViewBehavior
End Class
#tag EndClass
