#tag Class
Protected Class LMStudioStreamConnection
Implements LLMStreamConnection
	#tag Method, Flags = &h21, Description = 416363756D756C6174652073747265616D696E6720746F6F6C2063616C6C206672616746EFBFBDEFBFBD320616EFBFBD072657475726EFBFBD36EFBFBDEFBFBDEFBFBD465206EFBFBDEFBFBD32
		Private Sub AccumulateToolCallChunk(toolCallsArray As JSONItem)
		  /// Accumulate streaming tool call fragments and build complete tool calls.
		  /// In streaming mode, tool calls arrive in chunks:
		  /// - First chunk has: index, id, type, function.name, function.arguments (empty or partial)
		  /// - Subsequent chunks have: index, function.arguments (fragment to append)
		  
		  For i As Integer = 0 To toolCallsArray.Count - 1
		    Var chunk As JSONItem = toolCallsArray.ChildAt(i)
		    
		    // Get the index - this identifies which tool call we're building
		    Var idx As Integer = 0
		    If chunk.HasKey("index") Then
		      idx = chunk.Value("index")
		    End If
		    
		    Var idxKey As String = Str(idx)
		    
		    // Check if we have an existing fragment for this index
		    If Not ToolCallFragments.HasKey(idxKey) Then
		      // First chunk for this tool call - initialise the fragment
		      Var fragment As New Dictionary
		      fragment.Value("id") = ""
		      fragment.Value("name") = ""
		      fragment.Value("arguments") = ""
		      ToolCallFragments.Value(idxKey) = fragment
		    End If
		    
		    Var fragment As Dictionary = ToolCallFragments.Value(idxKey)
		    
		    // Extract id if present (usually only in first chunk)
		    If chunk.HasKey("id") Then
		      Var idVal As Variant = chunk.Value("id")
		      If idVal <> Nil Then
		        fragment.Value("id") = idVal.StringValue
		      End If
		    End If
		    
		    // Extract function data
		    If chunk.HasKey("function") Then
		      Var funcData As JSONItem = chunk.Value("function")
		      
		      // Extract function name if present (usually only in first chunk)
		      If funcData.HasKey("name") Then
		        Var nameVal As Variant = funcData.Value("name")
		        If nameVal <> Nil Then
		          // Append name fragments (some APIs split the name too)
		          fragment.Value("name") = fragment.Value("name").StringValue + nameVal.StringValue
		        End If
		      End If
		      
		      // Extract and accumulate arguments (comes in fragments)
		      If funcData.HasKey("arguments") Then
		        Var argsVal As Variant = funcData.Value("arguments")
		        If argsVal <> Nil Then
		          fragment.Value("arguments") = fragment.Value("arguments").StringValue + argsVal.StringValue
		        End If
		      End If
		    End If
		  Next i
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616E63656C7320746869732073747265616D20636F6E6E656374696F6E20616E6420646973636F6E6E656374732066726F6D204C4D2053747564696F2E20546869732069732063616C6C6564207768656E20746865207573657220636C69636B73207468652073746F7020627574746F6E2E
		Sub Cancel()
		  /// Cancels this stream connection and disconnects from LM Studio.
		  /// This is called when the user clicks the stop button.
		  
		  // Set the flag to prevent HandleError from also sending notifications.
		  mIsCancelled = True
		  
		  // Send the stopped notification to the client FIRST, before disconnecting.
		  If CurrentDelegate <> Nil Then CurrentDelegate.OnStreamStopped
		  
		  // Now disconnect the URLConnection.
		  If Connection <> Nil Then
		    Connection.Disconnect
		  End If
		  
		  // Fire the complete event so LMStudioClient removes us from its array.
		  RaiseEvent Complete(Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E65772C2069736F6C617465642073747265616D20636F6E6E656374696F6E2E202D20636C69656E743A2054686520706172656E74204C4D53747564696F436C69656E74202D20726571756573743A20546865204A534F4E207265717565737420746F2073656E64202D2068616E646C65723A205468652064656C656761746520746F20726563656976652063616C6C6261636B73202D20636F6E766572736174696F6E3A2054686520636F6E766572736174696F6E20636F6E74657874
		Sub Constructor(client As LMStudioClient, request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Creates a new, isolated stream connection.
		  /// - client: The parent LMStudioClient
		  /// - request: The JSON request to send
		  /// - handler: The delegate to receive callbacks
		  /// - conversation: The conversation context
		  
		  mClient = client
		  mRequest = request
		  mBaseURL = client.BaseURL
		  
		  // Store the unique delegate and conversation for this stream.
		  Self.CurrentDelegate = handler
		  Self.CurrentConversation = conversation
		  
		  Self.StreamBuffer = ""
		  Self.AccumulatedContent = ""
		  Self.AccumulatedThinking = ""
		  Self.AccumulatedToolCalls.ResizeTo(-1)
		  Self.ToolCallFragments = New Dictionary
		  Self.mTagBuffer = ""
		  Self.mJustExitedThinkingBlock = False
		  
		  // Check if this model requires inline <think> tag parsing.
		  // Extract model name from the request to check against known patterns.
		  Var modelName As String = ""
		  If request.HasKey("model") Then
		    modelName = request.Value("model").StringValue
		  End If
		  
		  Self.mParseInlineThinkTags = client.RequiresInlineThinkTagParsing(modelName)
		  
		  // Check if this model starts in thinking mode without an opening <think> tag.
		  // This is auto-detected for known models like Minimax-M2, or can be manually enabled.
		  If Self.mParseInlineThinkTags And client.ModelRequiresImplicitThinking(modelName) Then
		    Self.mInsideThinkingBlock = True
		  Else
		    Self.mInsideThinkingBlock = False
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 456D697473206120636F6E74656E74206368756E6B20746F207468652064656C6567617465020616E6420616363756D756C617465732069742
		Private Sub EmitContentChunk(text As String)
		  /// Emits a content chunk to the delegate and accumulates it.
		  
		  If text = "" Then Return
		  
		  Var outputText As String = text
		  
		  // If we just exited a thinking block, trim leading whitespace from the first content chunk.
		  // This prevents extra blank lines between "Thinking..." output and the response.
		  If mJustExitedThinkingBlock Then
		    outputText = outputText.TrimLeft
		    mJustExitedThinkingBlock = False
		    If outputText = "" Then Return // Nothing left after trimming
		  End If
		  
		  // Record first token time
		  If Not mHasReceivedFirstToken Then
		    mFirstTokenTimeMicroseconds = System.Microseconds
		    mHasReceivedFirstToken = True
		  End If
		  
		  AccumulatedContent = AccumulatedContent + outputText
		  If CurrentDelegate <> Nil Then
		    CurrentDelegate.OnContentChunk(outputText, False)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 456D69747320612074686906E6B696E67206368756E6B20746F207468652064656C6567617460520616E6420616363756D756C617465732069742E
		Private Sub EmitThinkingChunk(text As String)
		  /// Emits a thinking chunk to the delegate and accumulates it.
		  
		  If text = "" Then Return
		  
		  // Record first token time
		  If Not mHasReceivedFirstToken Then
		    mFirstTokenTimeMicroseconds = System.Microseconds
		    mHasReceivedFirstToken = True
		  End If
		  
		  AccumulatedThinking = AccumulatedThinking + text
		  If CurrentDelegate <> Nil Then
		    CurrentDelegate.OnThinkingChunk(text)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4275696C6420636F6D706C65746520746F6F6C2063616C6C732066726F6D20616363756D756C6174656420667261676D656E74732E
		Private Sub FinalizeToolCalls()
		  /// Build complete tool calls from accumulated fragments.
		  /// Called when the stream is done (finish_reason is set).
		  
		  If ToolCallFragments = Nil Then Return
		  
		  For Each idxKey As Variant In ToolCallFragments.Keys
		    Var fragment As Dictionary = ToolCallFragments.Value(idxKey)
		    
		    Var id As String = fragment.Value("id").StringValue
		    Var name As String = fragment.Value("name").StringValue
		    Var argsString As String = fragment.Value("arguments").StringValue
		    
		    // Skip incomplete fragments (no name means incomplete)
		    If name = "" Then Continue
		    
		    // Generate ID if not provided
		    If id = "" Then
		      id = "call_" + Str(System.Microseconds)
		    End If
		    
		    // Parse arguments JSON
		    Var arguments As JSONItem
		    Try
		      If argsString <> "" Then
		        arguments = New JSONItem(argsString)
		      Else
		        arguments = New JSONItem
		      End If
		    Catch e As JSONException
		      // If parsing fails, create empty object
		      arguments = New JSONItem
		    End Try
		    
		    // Create the tool call and add to accumulated list
		    Var toolCall As New LLMToolCall(id, name, arguments, LLMToolCall.Providers.LMStudio)
		    AccumulatedToolCalls.Add(toolCall)
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6520696E636F6D696E672064617461206368756E6B732E2054686973206973207768657265205353452070617273696E672068617070656E732E
		Private Sub HandleDataReceived(data As String)
		  /// Handle incoming data chunks. This is where SSE parsing happens.
		  /// LM Studio uses "data: " prefixed lines for SSE.
		  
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
		      
		      // Check for stream end marker
		      If jsonStr = "[DONE]" Then
		        // Stream is complete
		        If FinalResponse <> Nil Then
		          // Calculate local timing metrics if not provided by the server
		          If FinalResponse.Usage <> Nil Then
		            Var endTimeMicroseconds As Double = System.Microseconds
		            
		            // Calculate TotalDuration if not provided
		            If FinalResponse.Usage.TotalDuration = 0 Then
		              FinalResponse.Usage.TotalDuration = (endTimeMicroseconds - mStartTimeMicroseconds) / 1000000.0
		            End If
		            
		            // Calculate TokensPerSecond if not provided
		            If FinalResponse.Usage.TokensPerSecond = 0 And mHasReceivedFirstToken Then
		              Var generationDuration As Double = (endTimeMicroseconds - mFirstTokenTimeMicroseconds) / 1000000.0
		              If generationDuration > 0 Then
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
		        End If
		        
		        // This stream is done, tell the client to remove us
		        RaiseEvent Complete(Self)
		        Return
		      End If
		      
		      Try
		        Var json As New JSONItem(jsonStr)
		        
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
		        
		        Var response As LLMResponse = LLMResponse.FromLMStudioJSON(json)
		        
		        // Store model info from first chunk
		        If FinalResponse = Nil Then
		          FinalResponse = New LLMResponse
		          FinalResponse.Model = response.Model
		          FinalResponse.ID = response.ID
		        End If
		        
		        // Accumulate thinking/reasoning content
		        If response.HasThinking And response.ThinkingContent <> "" Then
		          // Record first token time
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
		          If mParseInlineThinkTags Then
		            // For models that use inline <think> tags, parse the content
		            ProcessContentWithThinkTags(response.Content)
		          Else
		            // Standard path: emit content directly without parsing
		            If Not mHasReceivedFirstToken Then
		              mFirstTokenTimeMicroseconds = System.Microseconds
		              mHasReceivedFirstToken = True
		            End If
		            AccumulatedContent = AccumulatedContent + response.Content
		            If CurrentDelegate <> Nil Then
		              CurrentDelegate.OnContentChunk(response.Content, response.IsDone)
		            End If
		          End If
		        End If
		        
		        // Accumulate tool call fragments from raw JSON (not from parsed response)
		        // This is necessary because streaming tool calls come in fragments
		        If json.HasKey("choices") Then
		          Var choices As JSONItem = json.Value("choices")
		          If choices.Count > 0 Then
		            Var choice As JSONItem = choices.ChildAt(0)
		            If choice.HasKey("delta") Then
		              Var delta As JSONItem = choice.Value("delta")
		              If delta.HasKey("tool_calls") Then
		                Var toolCallsArray As JSONItem = delta.Value("tool_calls")
		                AccumulateToolCallChunk(toolCallsArray)
		              End If
		            End If
		          End If
		        End If
		        
		        // Capture usage stats from any chunk (they arrive in a separate final chunk
		        // with an empty choices array when stream_options.include_usage = true)
		        If response.Usage <> Nil Then
		          FinalResponse.Usage = response.Usage
		        End If
		        
		        // Process final response (when finish_reason is set)
		        If response.IsDone Then
		          // Finalise accumulated tool call fragments into complete tool calls
		          FinalizeToolCalls
		          
		          FinalResponse.IsDone = True
		          FinalResponse.Content = AccumulatedContent
		          FinalResponse.ThinkingContent = AccumulatedThinking
		          FinalResponse.ToolCalls = AccumulatedToolCalls
		          FinalResponse.HasContent = AccumulatedContent <> ""
		          FinalResponse.HasThinking = AccumulatedThinking <> ""
		          FinalResponse.HasToolCalls = (AccumulatedToolCalls.Count > 0)
		          FinalResponse.FinishReason = response.FinishReason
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
		  /// If cancelled by user, `Cancel()` already handled everything so we just return.
		  
		  #Pragma Unused sender
		  
		  // If cancelled by user, `Cancel()` already sent the stopped notification.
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
		  
		  #Pragma Unused sender
		  #Pragma Unused url
		  
		  If httpStatus < 200 Or httpStatus >= 300 Then
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamError("HTTP Error: " + httpStatus.ToString)
		    End If
		    
		    // This stream is done, tell the client to remove us
		    RaiseEvent Complete(Self)
		  End If
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F72207468652055524C436F6E6E656374696F6E2E526563656976696E6750726F67726573736564206576656E742E
		Private Sub HandleReceivingProgressed(sender As URLConnection, bytesReceived As Int64, totalBytes As Int64, newData As String)
		  /// Handler for the URLConnection.ReceivingProgressed event.
		  
		  #Pragma Unused sender
		  #Pragma Unused bytesReceived
		  #Pragma Unused totalBytes
		  
		  // Process the received data
		  HandleDataReceived(newData)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732054727565206966207468697320636F6E6E656374696F6E206973207573696E6720746865207370656369666965642064656C65676174652E
		Function HasDelegate(handler As LLMStreamDelegate) As Boolean
		  /// Returns True if this connection is using the specified delegate.
		  
		  Return CurrentDelegate = handler
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 50726F63657373657320636F6E74656E7420666F7220696E7465726C65617665642074686906E6B696E67207573696E67203C7468696E6B3E207460167732E20526F7574657320636F6E74656E7420746F2074686520617070726F70726961746502064656C6567617465206D6574686F642
		Private Sub ProcessContentWithThinkTags(content As String)
		  /// Processes content for interleaved thinking using <think> tags.
		  /// Routes content to the appropriate delegate method (thinking vs content).
		  /// Handles tags that may span multiple streaming chunks.
		  
		  If content = "" Then Return
		  
		  // Prepend any buffered partial tag from previous chunk
		  Var text As String = mTagBuffer + content
		  mTagBuffer = ""
		  
		  // Process the text character by character to handle tags
		  Var pos As Integer = 0
		  Var textLen As Integer = text.Length
		  
		  While pos < textLen
		    If mInsideThinkingBlock Then
		      // Look for </think> closing tag
		      Var closePos As Integer = text.IndexOf(pos, "</think>")
		      
		      If closePos >= 0 Then
		        // Found closing tag - emit thinking content up to the tag
		        Var thinkingText As String = text.Middle(pos, closePos - pos)
		        If thinkingText <> "" Then
		          EmitThinkingChunk(thinkingText)
		        End If
		        
		        // Move past the closing tag and exit thinking mode
		        pos = closePos + 8 // Length of "</think>"
		        mInsideThinkingBlock = False
		        mJustExitedThinkingBlock = True // Flag to trim leading whitespace from next content
		      Else
		        // No closing tag found - check if we might have a partial tag at the end
		        // Look for "<" near the end that could be start of "</think>"
		        Var remaining As String = text.Middle(pos)
		        Var partialTagPos As Integer = remaining.IndexOf("<")
		        
		        If partialTagPos >= 0 And partialTagPos >= remaining.Length - 8 Then
		          // Potential partial tag at end - buffer it and emit the rest
		          Var safeText As String = remaining.Left(partialTagPos)
		          If safeText <> "" Then
		            EmitThinkingChunk(safeText)
		          End If
		          mTagBuffer = remaining.Middle(partialTagPos)
		        Else
		          // No partial tag - emit all remaining as thinking
		          If remaining <> "" Then
		            EmitThinkingChunk(remaining)
		          End If
		        End If
		        
		        Return // Done processing this chunk
		      End If
		      
		    Else
		      // Not in thinking block - look for <think> opening tag
		      Var openPos As Integer = text.IndexOf(pos, "<think>")
		      
		      If openPos >= 0 Then
		        // Found opening tag - emit content up to the tag
		        Var contentText As String = text.Middle(pos, openPos - pos)
		        If contentText <> "" Then
		          EmitContentChunk(contentText)
		        End If
		        
		        // Move past the opening tag and enter thinking mode
		        pos = openPos + 7 // Length of "<think>"
		        mInsideThinkingBlock = True
		      Else
		        // No opening tag found - check for partial tag or </think> without <think>
		        Var remaining As String = text.Middle(pos)
		        
		        // Check for </think> without opening tag (edge case for some models)
		        Var closePos As Integer = remaining.IndexOf("</think>")
		        If closePos >= 0 Then
		          // Model started in thinking mode without <think> tag
		          // Treat everything before </think> as thinking
		          Var thinkingText As String = remaining.Left(closePos)
		          If thinkingText <> "" Then
		            EmitThinkingChunk(thinkingText)
		          End If
		          // Emit remaining after </think> as content (trim leading whitespace)
		          Var afterClose As String = remaining.Middle(closePos + 8).TrimLeft
		          If afterClose <> "" Then
		            EmitContentChunk(afterClose)
		          End If
		          Return
		        End If
		        
		        // Check for partial tag at end
		        Var partialTagPos As Integer = remaining.IndexOf("<")
		        
		        If partialTagPos >= 0 And partialTagPos >= remaining.Length - 7 Then
		          // Potential partial tag at end - buffer it and emit the rest
		          Var safeText As String = remaining.Left(partialTagPos)
		          If safeText <> "" Then
		            EmitContentChunk(safeText)
		          End If
		          mTagBuffer = remaining.Middle(partialTagPos)
		        Else
		          // No partial tag - emit all remaining as content
		          If remaining <> "" Then
		            EmitContentChunk(remaining)
		          End If
		        End If
		        
		        Return // Done processing this chunk
		      End If
		    End If
		  Wend
		End Sub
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
		  
		  // LM Studio native REST API endpoint
		  Var url As String = mBaseURL + "/api/v0/chat/completions"
		  
		  Connection.SetRequestContent(mRequest.ToString, "application/json")
		  
		  // LM Studio doesn't require authentication, but we set headers for compatibility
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
		Event Complete(connection As LMStudioStreamConnection)
	#tag EndHook


	#tag Note, Name = About
		Manages a single, concurrent streaming connection to the LM Studio native REST API.
		
		This class is designed to be instantiated by LMStudioClient for each
		call to `Chat`. It isolates the URLConnection, delegate, and
		stream buffers, preventing race conditions.
		
		Uses the native LM Studio REST API (/api/v0/chat/completions) which provides
		enhanced stats including tokens_per_second, time_to_first_token, and generation_time
		in non-streaming mode. In streaming mode, LM Studio does not provide these stats,
		so they are calculated locally based on request timing.
		
		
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

	#tag Property, Flags = &h21, Description = 54686520626173652055524C20666F7220746865204150492C20696E636C7564696E672074686520706F72742E
		Private mBaseURL As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 41207374726F6E67207265666572656E636520746F2074686520706172656E7420636C69656E742E
		Private mClient As LMStudioClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077068656E2074686520666972737420746F6B656E2077617320726563656970665642E
		Private mFirstTokenTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5768657468657220776520686176652072656365697665642074686520666972737420636F6E74656E7420746F6B656E2E
		Private mHasReceivedFirstToken As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 547261636B73207768657468657220776527726520696E7369646520612074686906E6B20626C6F636B20666F7220696E7465726C65617665642074686096E6B696E67206D6F64656C73206C696B65204D696E696D61782D4D322E
		Private mInsideThinkingBlock As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4120666C616720746F2070726576656E742048616E646C654572726F722066726F6D20616C736F2073656E64696E67206E6F74696669636174696F6E732E
		Private mIsCancelled As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 466C616720746F207472696D206C656164696E67207768697465737061636520066726F6D2074686520666972737420636F6E74656E74206368756E6B20616674657220657860974696E672061207468696E6B696E6720626C6F636B2E
		Private mJustExitedThinkingBlock As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5768657468657220746F20706172736520696E6C696E65203C7468696E6B3E207461677320696E2074686520636F6E74656E742E204F6E6C7920656E61626C656420666F72206B6E6F776E206D6F64656C73206F72207768656E20666F7263656420627920746865207573657202
		Private mParseInlineThinkTags As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2072657175657374204A534F4E2E
		Private mRequest As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E207468652072657175657374207761732073656E742
		Private mStartTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 427566666572020666F72207061727469616C6C79207265636569766564207461677320746861742006D6179207370616E206368756E6B732E
		Private mTagBuffer As String = ""
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 412062756666657220666F7220616363756D756C6174696E67207061727469616C205365727665722053696465204576656E747320285353452920646174612E
		Private StreamBuffer As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 466F7220616363756D756C6174696E6720746F6F6C2063616C6C206672616746D656E747320647572696E672073747265616D696E672E20496E64657865642062792074686520746F6F6C2063616C6C20696E6465782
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
