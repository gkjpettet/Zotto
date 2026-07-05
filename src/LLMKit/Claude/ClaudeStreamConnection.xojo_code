#tag Class
Protected Class ClaudeStreamConnection
Implements LLMStreamConnection
	#tag Method, Flags = &h0, Description = 43616E63656C7320746869732073747265616D20636F6E6E656374696F6E
		Sub Cancel()
		  /// Cancels this stream connection and disconnects from Claude.
		  /// This is called when the user clicks the stop button.
		  
		  // Set the flag to prevent HandleError from also sending notifications.
		  mIsCancelled = True
		  
		  // Send the stopped notification to the client FIRST, before disconnecting.
		  If CurrentDelegate <> Nil Then CurrentDelegate.OnStreamStopped
		  
		  // Now disconnect the URLConnection.
		  If Connection <> Nil Then
		    Connection.Disconnect
		  End If
		  
		  // Fire the complete event so ClaudeClient removes us from its array.
		  RaiseEvent Complete(Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6D706C65746573207468652073747265616D20616E64206E6F7469666965732064656C6567617465
		Private Sub CompleteStream()
		  /// Completes the stream and notifies the delegate.
		  
		  // Finalize accumulated function call fragments into complete tool calls
		  FinalizeToolCalls
		  
		  // Build final response
		  Var finalResponse As New LLMResponse
		  finalResponse.Model = mModelName
		  finalResponse.ID = mMessageID
		  finalResponse.IsDone = True
		  finalResponse.Content = AccumulatedContent
		  finalResponse.ThinkingContent = AccumulatedThinking
		  finalResponse.ThinkingSignature = AccumulatedThinkingSignature
		  finalResponse.ToolCalls = AccumulatedToolCalls
		  finalResponse.HasContent = AccumulatedContent <> ""
		  finalResponse.HasThinking = AccumulatedThinking <> ""
		  finalResponse.HasToolCalls = (AccumulatedToolCalls.Count > 0)
		  finalResponse.FinishReason = mStopReason
		  
		  // Build usage stats
		  Var usage As New LLMUsageStats
		  usage.PromptTokens = mInputTokens
		  usage.ResponseTokens = mOutputTokens
		  usage.TotalTokens = mInputTokens + mOutputTokens
		  
		  // Calculate local timing metrics
		  Var endTimeMicroseconds As Double = System.Microseconds
		  usage.TotalDuration = (endTimeMicroseconds - mStartTimeMicroseconds) / 1000000.0
		  
		  If mHasReceivedFirstToken And mOutputTokens > 0 Then
		    Var generationDuration As Double = (endTimeMicroseconds - mFirstTokenTimeMicroseconds) / 1000000.0
		    If generationDuration > 0 Then
		      usage.TokensPerSecond = mOutputTokens / generationDuration
		    End If
		  End If
		  
		  finalResponse.Usage = usage
		  
		  If CurrentConversation <> Nil Then
		    CurrentConversation.ProcessResponse(finalResponse)
		  End If
		  
		  If finalResponse.HasToolCalls And finalResponse.ToolCalls.Count > 0 Then
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnToolCallsReceived(finalResponse.ToolCalls)
		    End If
		  Else
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamComplete(finalResponse.Usage, finalResponse.Model)
		    End If
		  End If
		  
		  // This stream is done, tell the client to remove us
		  RaiseEvent Complete(Self)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E65772C2069736F6C617465642073747265616D20636F6E6E656374696F6E
		Sub Constructor(client As ClaudeClient, request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Creates a new, isolated stream connection.
		  /// - client: The parent ClaudeClient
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
		  Self.CurrentToolCalls = New Dictionary
		  Self.mErrorBody = ""
		  Self.mHasHttpError = False
		  Self.mHttpStatus = 0
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 46696E616C697A657320746F6F6C2063616C6C732066726F6D20616363756D756C617465642066726167656D656E7473
		Private Sub FinalizeToolCalls()
		  /// Build complete tool calls from accumulated fragments.
		  /// Called when the stream is done.
		  
		  If CurrentToolCalls = Nil Then Return
		  
		  For Each idxKey As Variant In CurrentToolCalls.Keys
		    Var toolData As Dictionary = CurrentToolCalls.Value(idxKey)
		    
		    Var id As String = toolData.Value("id").StringValue
		    Var name As String = toolData.Value("name").StringValue
		    Var argsString As String = toolData.Value("input").StringValue
		    
		    // Skip incomplete fragments (no name means incomplete)
		    If name = "" Then Continue
		    
		    // Parse accumulated arguments JSON
		    Var arguments As JSONItem
		    Try
		      If argsString <> "" Then
		        arguments = New JSONItem(argsString)
		      Else
		        arguments = New JSONItem
		      End If
		    Catch
		      arguments = New JSONItem
		    End Try
		    
		    // Create the tool call and add to accumulated list
		    Var toolCall As New LLMToolCall(id, name, arguments, LLMToolCall.Providers.Anthropic)
		    AccumulatedToolCalls.Add(toolCall)
		  Next
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F722055524C436F6E6E656374696F6E2E436F6E74656E74526563656976656420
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

	#tag Method, Flags = &h21, Description = 48616E646C6520696E636F6D696E672064617461206368756E6B73
		Private Sub HandleDataReceived(data As String)
		  /// Handle incoming data chunks. This is where SSE parsing happens.
		  /// Claude uses Server-Sent Events with event: and data: lines.
		  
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
		  
		  Var currentEvent As String = ""
		  
		  For Each line As String In lines
		    line = line.Trim
		    
		    If line = "" Then
		      Continue
		    End If
		    
		    // Parse event type
		    If line.BeginsWith("event: ") Then
		      currentEvent = line.Middle(7)
		      Continue
		    End If
		    
		    // Parse data
		    If line.BeginsWith("data: ") Then
		      Var jsonStr As String = line.Middle(6)
		      
		      Try
		        Var json As New JSONItem(jsonStr)
		        ProcessSSEEvent(currentEvent, json)
		      Catch e As JSONException
		        Continue
		      End Try
		    End If
		  Next line
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F722055524C436F6E6E656374696F6E206572726F72206576656E74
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

	#tag Method, Flags = &h21, Description = 48616E646C657220666F722055524C436F6E6E656374696F6E2E486561646572735265636569766564206576656E74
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

	#tag Method, Flags = &h21, Description = 48616E646C657220666F722055524C436F6E6E656374696F6E2E526563656976696E6750726F677265737365646576656E74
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

	#tag Method, Flags = &h21, Description = 50726F63657373657320612073696E676C652053534520706576656E74
		Private Sub ProcessSSEEvent(eventType As String, json As JSONItem)
		  /// Processes a single SSE event from Claude.
		  /// - eventType: The event type (message_start, content_block_start, etc.)
		  /// - json: The JSON data for this event
		  
		  Select Case eventType
		    
		  Case "message_start"
		    // Message metadata - extract ID and model
		    If json.HasKey("message") Then
		      Var message As JSONItem = json.Value("message")
		      If message.HasKey("id") Then
		        mMessageID = message.Value("id")
		      End If
		      If message.HasKey("model") Then
		        mModelName = message.Value("model")
		      End If
		      // Extract input tokens from initial usage
		      If message.HasKey("usage") Then
		        Var usage As JSONItem = message.Value("usage")
		        If usage.HasKey("input_tokens") Then
		          mInputTokens = usage.Value("input_tokens")
		        End If
		      End If
		    End If
		    
		  Case "content_block_start"
		    // Start of a new content block (text, tool_use, or thinking)
		    If json.HasKey("content_block") Then
		      Var block As JSONItem = json.Value("content_block")
		      Var blockType As String = ""
		      If block.HasKey("type") Then
		        blockType = block.Value("type")
		      End If
		      
		      Var index As Integer = 0
		      If json.HasKey("index") Then
		        index = json.Value("index")
		      End If
		      
		      If blockType = "tool_use" Then
		        // Start of a tool call
		        Var toolData As New Dictionary
		        toolData.Value("id") = If(block.HasKey("id"), block.Value("id").StringValue, "")
		        toolData.Value("name") = If(block.HasKey("name"), block.Value("name").StringValue, "")
		        toolData.Value("input") = ""
		        CurrentToolCalls.Value(Str(index)) = toolData
		      ElseIf blockType = "thinking" Then
		        // Start of thinking block
		        mCurrentBlockIsThinking = True
		        mCurrentBlockIndex = index
		      Else
		        // Regular text block
		        mCurrentBlockIsThinking = False
		        mCurrentBlockIndex = index
		      End If
		    End If
		    
		  Case "content_block_delta"
		    // Incremental update to a content block
		    If json.HasKey("delta") Then
		      Var delta As JSONItem = json.Value("delta")
		      Var deltaType As String = ""
		      If delta.HasKey("type") Then
		        deltaType = delta.Value("type")
		      End If
		      
		      Var index As Integer = 0
		      If json.HasKey("index") Then
		        index = json.Value("index")
		      End If
		      
		      If deltaType = "text_delta" Then
		        // Regular text content
		        If delta.HasKey("text") Then
		          Var text As String = delta.Value("text")
		          
		          If Not mHasReceivedFirstToken Then
		            mFirstTokenTimeMicroseconds = System.Microseconds
		            mHasReceivedFirstToken = True
		          End If
		          
		          AccumulatedContent = AccumulatedContent + text
		          If CurrentDelegate <> Nil Then
		            CurrentDelegate.OnContentChunk(text, False)
		          End If
		        End If
		        
		      ElseIf deltaType = "thinking_delta" Then
		        // Thinking/reasoning content
		        If delta.HasKey("thinking") Then
		          Var thinking As String = delta.Value("thinking")
		          
		          If Not mHasReceivedFirstToken Then
		            mFirstTokenTimeMicroseconds = System.Microseconds
		            mHasReceivedFirstToken = True
		          End If
		          
		          AccumulatedThinking = AccumulatedThinking + thinking
		          If CurrentDelegate <> Nil Then
		            CurrentDelegate.OnThinkingChunk(thinking)
		          End If
		        End If
		        
		      ElseIf deltaType = "input_json_delta" Then
		        // Tool call arguments (streamed as JSON fragments)
		        If delta.HasKey("partial_json") Then
		          Var partialJson As String = delta.Value("partial_json")
		          Var idxKey As String = Str(index)
		          If CurrentToolCalls.HasKey(idxKey) Then
		            Var toolData As Dictionary = CurrentToolCalls.Value(idxKey)
		            toolData.Value("input") = toolData.Value("input").StringValue + partialJson
		          End If
		        End If
		        
		      ElseIf deltaType = "signature_delta" Then
		        // Signature for thinking block (required when echoing back)
		        If delta.HasKey("signature") Then
		          AccumulatedThinkingSignature = delta.Value("signature")
		        End If
		      End If
		    End If
		    
		  Case "content_block_stop"
		    // End of a content block - nothing special to do
		    // Note: Signature is captured from signature_delta event, not here
		    
		  Case "message_delta"
		    // End of message - contains stop_reason and final usage
		    If json.HasKey("delta") Then
		      Var delta As JSONItem = json.Value("delta")
		      If delta.HasKey("stop_reason") Then
		        mStopReason = delta.Value("stop_reason")
		      End If
		    End If
		    
		    If json.HasKey("usage") Then
		      Var usage As JSONItem = json.Value("usage")
		      If usage.HasKey("output_tokens") Then
		        mOutputTokens = usage.Value("output_tokens")
		      End If
		    End If
		    
		  Case "message_stop"
		    // Message is complete
		    CompleteStream
		    
		  Case "error"
		    // Error event
		    If json.HasKey("error") Then
		      Var errorObj As JSONItem = json.Value("error")
		      Var errorMsg As String = "Unknown error"
		      If errorObj.HasKey("message") Then
		        errorMsg = errorObj.Value("message")
		      End If
		      If CurrentDelegate <> Nil Then
		        CurrentDelegate.OnStreamError(errorMsg)
		      End If
		    End If
		    
		  End Select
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
		  AddHandler Connection.ContentReceived, AddressOf HandleContentReceived
		  
		  // Build the Claude messages endpoint URL
		  Var url As String = mBaseURL + "/v1/messages"
		  
		  Connection.SetRequestContent(mRequest.ToString, "application/json")
		  
		  // Set Claude API headers
		  Connection.RequestHeader("x-api-key") = mAPIKey
		  Connection.RequestHeader("anthropic-version") = ClaudeClient.ANTHROPIC_VERSION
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


	#tag Hook, Flags = &h0, Description = 4669726564207768656E207468697320636F6E6E656374696F6E20697320636F6D706C6574656C792066696E69736865642E
		Event Complete(connection As ClaudeStreamConnection)
	#tag EndHook


	#tag Note, Name = About
		Manages a single, concurrent streaming connection to the Anthropic Claude API.
		
		This class is designed to be instantiated by ClaudeClient for each
		call to `Chat`. It isolates the URLConnection, delegate, and
		stream buffers, preventing race conditions.
		
		Uses the Claude streaming API which returns Server-Sent Events with
		the following event types:
		- message_start: Message metadata
		- content_block_start: Start of text, tool_use, or thinking block
		- content_block_delta: Incremental text/thinking/tool input
		- content_block_stop: End of a content block
		- message_delta: Stop reason and final usage
		- message_stop: Message complete
		
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C6174656420726567756C617220636F6E74656E742064757292696E672073747265616D696E672E
		Private AccumulatedContent As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 416363756D756C61746564207468696E6B696E6720636F6E74656E7420647572696E672073747265616D696E672E
		Private AccumulatedThinking As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652073696E676174757265206F66207468696E6B696E6720626C6F636B202872657175697265642062792020436C61756465292E
		Private AccumulatedThinkingSignature As String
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

	#tag Property, Flags = &h21, Description = 466F7220616363756D756C6174696E6720746F6F6C2063616C6C206672616746D656E747320647572696E672073747265616D696E672
		Private CurrentToolCalls As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204150492D6B657920666F7220436C617564652E
		Private mAPIKey As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520626173652055524C20666F7220746865204150492E
		Private mBaseURL As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 41207374726F6E67207265666572656E636520746F2074686520706172656E7420636C69656E742E
		Private mClient As ClaudeClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 496E64657820666F72207468652063757272656E7420626C6F636B206265696E6720737472657265616D65642E
		Private mCurrentBlockIndex As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5768657468657220746865206375727265656E7420626C6F636B206973207468696E6B696E6720636F6E74656E742E
		Private mCurrentBlockIsThinking As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 416363756D756C61746564206572726F7220626F647920666F7220485454502065727265726F72732E
		Private mErrorBody As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E2074686520666972737420746F6B656E2077617320726563656965656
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

	#tag Property, Flags = &h21, Description = 496E70757420746F6B656E732066726F6D2074686520726573706F6E73652E
		Private mInputTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4120666C616720746F2070726576656E742048616E646C654572726F722066726F6D20616C736F2073656E64696E67206E6F74696669636174696F6E732E
		Private mIsCancelled As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206D657373616765204944206661726F6D20746865206D6573736167655F7374617274206576656E742E
		Private mMessageID As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206D6F64656C206E616D6520666F72207468697320726571756573742E
		Private mModelName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4F757470757420746F6B656E732066726F6D2074686520726573706F6E73652E
		Private mOutputTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2072657175657374204A534F4E2E
		Private mRequest As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E207468652072657175657374207761732073656E742
		Private mStartTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 53746F7020726561736F6E2066726F6D206D6573736167655F64656C7461206576656E742E
		Private mStopReason As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 412062756666657220666F7220616363756D756C6174696E67207061727469616C205365727665722053696465204576656E747320285353452920646174612E
		Private StreamBuffer As String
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
