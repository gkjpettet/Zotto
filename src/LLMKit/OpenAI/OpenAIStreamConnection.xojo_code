#tag Class
Protected Class OpenAIStreamConnection
Implements LLMStreamConnection
	#tag Method, Flags = &h0, Description = 43616E63656C7320746869732073747265616D20636F6E6E656374696F6E
		Sub Cancel()
		  /// Cancels this stream connection and disconnects from OpenAI.
		  /// This is called when the user clicks the stop button.
		  
		  // Set the flag to prevent HandleError from also sending notifications.
		  mIsCancelled = True
		  
		  // Send the stopped notification to the client FIRST, before disconnecting.
		  If CurrentDelegate <> Nil Then CurrentDelegate.OnStreamStopped
		  
		  // Now disconnect the URLConnection.
		  If Connection <> Nil Then
		    Connection.Disconnect
		  End If
		  
		  // Fire the complete event so OpenAIClient removes us from its array.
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
		  finalResponse.ID = mResponseID
		  finalResponse.IsDone = True
		  finalResponse.Content = AccumulatedContent
		  finalResponse.ThinkingContent = AccumulatedThinking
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
		Sub Constructor(client As OpenAIClient, request As JSONItem, handler As LLMStreamDelegate, conversation As LLMConversation)
		  /// Creates a new, isolated stream connection.
		  /// - client: The parent OpenAIClient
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
		  Self.mCurrentSSEEventType = ""
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 46696E616C697A657320746F6F6C2063616C6C732066726F6D20616363756D756C617465642066726167656D656E7473
		Private Sub FinalizeToolCalls()
		  /// Build complete tool calls from accumulated fragments.
		  /// Called when the stream is done.
		  
		  If CurrentToolCalls = Nil Then Return
		  
		  For Each callId As Variant In CurrentToolCalls.Keys
		    Var toolData As Dictionary = CurrentToolCalls.Value(callId)
		    
		    Var id As String = toolData.Value("id").StringValue
		    Var name As String = toolData.Value("name").StringValue
		    Var argsString As String = toolData.Value("arguments").StringValue
		    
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
		    Var toolCall As New LLMToolCall(id, name, arguments, LLMToolCall.Providers.OpenAI)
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
		  /// OpenAI Responses API uses Server-Sent Events with event: and data: lines.
		  ///
		  /// Note: mCurrentSSEEventType persists across calls to handle cases where
		  /// SSE messages are split across network packets.
		  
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
		    
		    If line = "" Then
		      // Empty line marks end of SSE message, reset event type for next message
		      mCurrentSSEEventType = ""
		      Continue
		    End If
		    
		    // Parse event type
		    If line.BeginsWith("event: ") Then
		      mCurrentSSEEventType = line.Middle(7)
		      Continue
		    End If
		    
		    // Parse data
		    If line.BeginsWith("data: ") Then
		      Var jsonStr As String = line.Middle(6)
		      
		      // Debug: Log raw SSE data to system debug log (view in Console.app on macOS)
		      If DebugMode Then
		        System.DebugLog("[SSE] event: " + mCurrentSSEEventType + " | data: " + jsonStr)
		      End If
		      
		      Try
		        Var json As New JSONItem(jsonStr)
		        ProcessSSEEvent(mCurrentSSEEventType, json)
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
		  
		  #Pragma Unused sender
		  #Pragma Unused url
		  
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

	#tag Method, Flags = &h21, Description = 50726F63657373657320612073696E676C6520535345206576656E74
		Private Sub ProcessSSEEvent(eventType As String, json As JSONItem)
		  /// Processes a single SSE event from OpenAI Responses API.
		  /// - eventType: The event type (response.created, response.output_text.delta, etc.)
		  /// - json: The JSON data for this event
		  ///
		  /// Note: Some providers (like OpenRouter) embed the event type in the JSON's "type" field
		  /// rather than using SSE event: lines. We handle both formats.
		  
		  // If no event type from SSE, extract it from the JSON's "type" field (OpenRouter format)
		  If eventType = "" And json.HasKey("type") Then
		    eventType = json.Value("type")
		  End If
		  
		  Select Case eventType
		    
		  Case "response.created"
		    // Response metadata - extract ID
		    If json.HasKey("id") Then
		      mResponseID = json.Value("id")
		    End If
		    
		  Case "response.in_progress"
		    // Response is being generated
		    // Nothing special to do here
		    
		  Case "response.output_item.added"
		    // New output item created - could be message, function_call, reasoning, etc.
		    If json.HasKey("item") Then
		      Var item As JSONItem = json.Value("item")
		      If item.HasKey("type") Then
		        Var itemType As String = item.Value("type")
		        If itemType = "function_call" Then
		          // Start tracking a new function call
		          Var callId As String = ""
		          Var funcName As String = ""
		          Var funcArgs As String = ""
		          
		          If item.HasKey("call_id") Then
		            callId = item.Value("call_id")
		          ElseIf item.HasKey("id") Then
		            callId = item.Value("id")
		          End If
		          If item.HasKey("name") Then
		            funcName = item.Value("name")
		          End If
		          // Some providers (like Ollama) may include arguments directly
		          // rather than via delta events
		          If item.HasKey("arguments") Then
		            Var argsValue As Variant = item.Value("arguments")
		            If argsValue IsA JSONItem Then
		              funcArgs = JSONItem(argsValue).ToString
		            Else
		              funcArgs = argsValue.StringValue
		            End If
		          End If
		          
		          If callId <> "" Then
		            Var toolData As New Dictionary
		            toolData.Value("id") = callId
		            toolData.Value("name") = funcName
		            toolData.Value("arguments") = funcArgs
		            CurrentToolCalls.Value(callId) = toolData
		          End If
		          
		        ElseIf itemType = "reasoning" Then
		          // OpenRouter reasoning item - may contain summary array
		          If item.HasKey("summary") Then
		            Var summaryArray As JSONItem = item.Value("summary")
		            If summaryArray IsA JSONItem And summaryArray.IsArray Then
		              For i As Integer = 0 To summaryArray.Count - 1
		                Var summaryLine As String = summaryArray.ValueAt(i).StringValue
		                If summaryLine <> "" Then
		                  If Not mHasReceivedFirstToken Then
		                    mFirstTokenTimeMicroseconds = System.Microseconds
		                    mHasReceivedFirstToken = True
		                  End If
		                  AccumulatedThinking = AccumulatedThinking + summaryLine + EndOfLine
		                  If CurrentDelegate <> Nil Then
		                    CurrentDelegate.OnThinkingChunk(summaryLine + EndOfLine)
		                  End If
		                End If
		              Next
		            End If
		          End If
		        End If
		      End If
		    End If
		    
		  Case "response.output_text.delta"
		    // Regular text content delta
		    If json.HasKey("delta") Then
		      Var text As String = json.Value("delta")
		      
		      If Not mHasReceivedFirstToken Then
		        mFirstTokenTimeMicroseconds = System.Microseconds
		        mHasReceivedFirstToken = True
		      End If
		      
		      AccumulatedContent = AccumulatedContent + text
		      If CurrentDelegate <> Nil Then
		        CurrentDelegate.OnContentChunk(text, False)
		      End If
		    End If
		    
		  Case "response.output_text.done"
		    // Text content complete - contains final text
		    // We've already accumulated via deltas, so nothing to do
		    
		  Case "response.reasoning_text.delta"
		    // Thinking/reasoning content delta (o-series models)
		    If json.HasKey("delta") Then
		      Var thinking As String = json.Value("delta")
		      
		      If Not mHasReceivedFirstToken Then
		        mFirstTokenTimeMicroseconds = System.Microseconds
		        mHasReceivedFirstToken = True
		      End If
		      
		      AccumulatedThinking = AccumulatedThinking + thinking
		      If CurrentDelegate <> Nil Then
		        CurrentDelegate.OnThinkingChunk(thinking)
		      End If
		    End If
		    
		  Case "response.reasoning_text.done"
		    // Thinking complete - we've already accumulated via deltas
		    
		  Case "response.reasoning_summary_text.delta"
		    // Summary of reasoning (when full reasoning not available)
		    If json.HasKey("delta") Then
		      Var thinking As String = json.Value("delta")
		      
		      If Not mHasReceivedFirstToken Then
		        mFirstTokenTimeMicroseconds = System.Microseconds
		        mHasReceivedFirstToken = True
		      End If
		      
		      AccumulatedThinking = AccumulatedThinking + thinking
		      If CurrentDelegate <> Nil Then
		        CurrentDelegate.OnThinkingChunk(thinking)
		      End If
		    End If
		    
		  Case "response.function_call_arguments.delta"
		    // Tool call arguments delta
		    If json.HasKey("delta") Then
		      Var argDelta As String = json.Value("delta")
		      Var callId As String = ""
		      If json.HasKey("call_id") Then
		        callId = json.Value("call_id")
		      ElseIf json.HasKey("item_id") Then
		        callId = json.Value("item_id")
		      End If
		      
		      If callId <> "" And CurrentToolCalls.HasKey(callId) Then
		        Var toolData As Dictionary = CurrentToolCalls.Value(callId)
		        toolData.Value("arguments") = toolData.Value("arguments").StringValue + argDelta
		      End If
		    End If
		    
		  Case "response.function_call_arguments.done"
		    // Tool call arguments complete
		    // We've already accumulated via deltas
		    
		  Case "response.output_item.done"
		    // Output item complete - may contain full function call or reasoning data
		    If json.HasKey("item") Then
		      Var item As JSONItem = json.Value("item")
		      If item.HasKey("type") Then
		        Var itemType As String = item.Value("type")
		        If itemType = "function_call" Then
		          Var callId As String = ""
		          Var funcName As String = ""
		          Var funcArgs As String = ""
		          
		          If item.HasKey("call_id") Then
		            callId = item.Value("call_id")
		          ElseIf item.HasKey("id") Then
		            callId = item.Value("id")
		          End If
		          If item.HasKey("name") Then
		            funcName = item.Value("name")
		          End If
		          If item.HasKey("arguments") Then
		            Var argsValue As Variant = item.Value("arguments")
		            If argsValue IsA JSONItem Then
		              funcArgs = JSONItem(argsValue).ToString
		            Else
		              funcArgs = argsValue.StringValue
		            End If
		          End If
		          
		          // Update existing entry or create new one
		          If callId <> "" Then
		            If CurrentToolCalls.HasKey(callId) Then
		              Var toolData As Dictionary = CurrentToolCalls.Value(callId)
		              // Only update if we have better data
		              If funcName <> "" Then toolData.Value("name") = funcName
		              If funcArgs <> "" Then toolData.Value("arguments") = funcArgs
		            Else
		              Var toolData As New Dictionary
		              toolData.Value("id") = callId
		              toolData.Value("name") = funcName
		              toolData.Value("arguments") = funcArgs
		              CurrentToolCalls.Value(callId) = toolData
		            End If
		          End If
		          
		        ElseIf itemType = "reasoning" Then
		          // OpenRouter reasoning item complete - capture summary if not already captured
		          If item.HasKey("summary") Then
		            Var summaryArray As JSONItem = item.Value("summary")
		            If summaryArray IsA JSONItem And summaryArray.IsArray Then
		              // Only process if we haven't accumulated thinking yet
		              If AccumulatedThinking = "" Then
		                For i As Integer = 0 To summaryArray.Count - 1
		                  Var summaryLine As String = summaryArray.ValueAt(i).StringValue
		                  If summaryLine <> "" Then
		                    AccumulatedThinking = AccumulatedThinking + summaryLine + EndOfLine
		                    If CurrentDelegate <> Nil Then
		                      CurrentDelegate.OnThinkingChunk(summaryLine + EndOfLine)
		                    End If
		                  End If
		                Next
		              End If
		            End If
		          End If
		        End If
		      End If
		    End If
		    
		  Case "response.content_part.done"
		    // Content part complete - nothing special to do
		    
		  Case "response.completed"
		    // Response is complete - extract usage and finish
		    If json.HasKey("response") Then
		      Var response As JSONItem = json.Value("response")
		      
		      // Extract model name
		      If response.HasKey("model") Then
		        mModelName = response.Value("model")
		      End If
		      
		      // Extract stop reason
		      If response.HasKey("status") Then
		        mStopReason = response.Value("status")
		      End If
		      
		      // Extract usage
		      If response.HasKey("usage") Then
		        Var usage As JSONItem = response.Value("usage")
		        If usage.HasKey("input_tokens") Then
		          mInputTokens = usage.Value("input_tokens")
		        End If
		        If usage.HasKey("output_tokens") Then
		          mOutputTokens = usage.Value("output_tokens")
		        End If
		      End If
		      
		      // Extract function calls from output array (some providers include them here)
		      If response.HasKey("output") Then
		        Var outputArray As JSONItem = response.Value("output")
		        For i As Integer = 0 To outputArray.Count - 1
		          Var item As JSONItem = outputArray.ChildAt(i)
		          If item.HasKey("type") Then
		            Var itemType As String = item.Value("type")
		            If itemType = "function_call" Then
		              Var callId As String = ""
		              Var funcName As String = ""
		              Var funcArgs As String = ""
		              
		              If item.HasKey("call_id") Then
		                callId = item.Value("call_id")
		              ElseIf item.HasKey("id") Then
		                callId = item.Value("id")
		              End If
		              If item.HasKey("name") Then
		                funcName = item.Value("name")
		              End If
		              If item.HasKey("arguments") Then
		                Var argsValue As Variant = item.Value("arguments")
		                If argsValue IsA JSONItem Then
		                  funcArgs = JSONItem(argsValue).ToString
		                Else
		                  funcArgs = argsValue.StringValue
		                End If
		              End If
		              
		              If callId <> "" Then
		                If CurrentToolCalls.HasKey(callId) Then
		                  Var toolData As Dictionary = CurrentToolCalls.Value(callId)
		                  If funcName <> "" Then toolData.Value("name") = funcName
		                  If funcArgs <> "" Then toolData.Value("arguments") = funcArgs
		                Else
		                  Var toolData As New Dictionary
		                  toolData.Value("id") = callId
		                  toolData.Value("name") = funcName
		                  toolData.Value("arguments") = funcArgs
		                  CurrentToolCalls.Value(callId) = toolData
		                End If
		              End If
		            End If
		          End If
		        Next
		      End If
		    End If
		    
		    CompleteStream
		    
		  Case "response.incomplete"
		    // Response was terminated early
		    If json.HasKey("response") Then
		      Var response As JSONItem = json.Value("response")
		      If response.HasKey("incomplete_details") Then
		        Var details As JSONItem = response.Value("incomplete_details")
		        If details.HasKey("reason") Then
		          mStopReason = details.Value("reason")
		        End If
		      End If
		    End If
		    
		    CompleteStream
		    
		  Case "response.failed"
		    // Response failed - extract error and notify
		    Var errorMsg As String = "Response failed"
		    If json.HasKey("response") Then
		      Var response As JSONItem = json.Value("response")
		      If response.HasKey("error") Then
		        Var errorObj As JSONItem = response.Value("error")
		        If errorObj.HasKey("message") Then
		          errorMsg = errorObj.Value("message")
		        End If
		      End If
		    End If
		    
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamError(errorMsg)
		    End If
		    
		    RaiseEvent Complete(Self)
		    
		  Case "error"
		    // Stream error
		    Var errorMsg As String = "Stream error"
		    If json.HasKey("error") Then
		      Var errorObj As JSONItem = json.Value("error")
		      If errorObj.HasKey("message") Then
		        errorMsg = errorObj.Value("message")
		      End If
		    ElseIf json.HasKey("message") Then
		      errorMsg = json.Value("message")
		    End If
		    
		    If CurrentDelegate <> Nil Then
		      CurrentDelegate.OnStreamError(errorMsg)
		    End If
		    
		    RaiseEvent Complete(Self)
		    
		  Else
		    // Unhandled event type - log it in debug mode
		    If DebugMode And eventType <> "" Then
		      System.DebugLog("[SSE] Unhandled event type: " + eventType)
		    End If
		    
		  End Select
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 496E6974696174657320746865206173796E6368726F6E6F757320726571756573742E
		Sub Send()
		  /// Initiates the asynchronous request to the OpenAI Responses API.
		  
		  // Record start time for local timing calculations
		  mStartTimeMicroseconds = System.Microseconds
		  
		  // Create a new URLConnection for this stream only.
		  Connection = New URLConnection
		  
		  // Wire up its event handlers to methods on this object
		  AddHandler Connection.ReceivingProgressed, AddressOf HandleReceivingProgressed
		  AddHandler Connection.Error, AddressOf HandleError
		  AddHandler Connection.HeadersReceived, AddressOf HandleHeadersReceived
		  AddHandler Connection.ContentReceived, AddressOf HandleContentReceived
		  
		  // Build the OpenAI Responses API endpoint URL
		  Var url As String = mBaseURL + "/v1/responses"
		  
		  Connection.SetRequestContent(mRequest.ToString, "application/json")
		  
		  // Set OpenAI API headers
		  Connection.RequestHeader("Authorization") = "Bearer " + mAPIKey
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
		Event Complete(connection As OpenAIStreamConnection)
	#tag EndHook


	#tag Note, Name = About
		Manages a single, concurrent streaming connection to the OpenAI Responses API.
		
		This class is designed to be instantiated by OpenAIClient for each
		call to `Chat`. It isolates the URLConnection, delegate, and
		stream buffers, preventing race conditions.
		
		Uses the OpenAI Responses API which returns Server-Sent Events with
		the following event types:
		- response.created: Response metadata
		- response.in_progress: Generation underway
		- response.output_item.added: New output item (message, function_call)
		- response.output_text.delta: Incremental text content
		- response.output_text.done: Text content complete
		- response.reasoning_text.delta: Thinking/reasoning delta (o-series)
		- response.reasoning_text.done: Thinking complete
		- response.function_call_arguments.delta: Tool call arguments delta
		- response.function_call_arguments.done: Tool call arguments complete
		- response.output_item.done: Output item complete
		- response.completed: Response complete with usage
		- response.failed: Response failed with error
		
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C6174656420726567756C617220636F6E74656E742064757292696E672073747265616D696E672E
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

	#tag Property, Flags = &h21, Description = 466F7220616363756D756C6174696E6720746F6F6C2063616C6C206672616746D656E747320647572696E672073747265616D696E6
		Private CurrentToolCalls As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20747275652C206C6F6720535345206576656E747320746F207468652064656275672063686E6E656C2E
		DebugMode As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204150492D6B657920666F72204F70656E41492E
		Private mAPIKey As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520626173652055524C20666F7220746865204150492E
		Private mBaseURL As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 41207374726F6E67207265666572656E636520746F2074686520706172656E7420636C69656E742E
		Private mClient As OpenAIClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520637572726E7420535345206576656E742074797065206265696E672070726F6365737365642E20506572736973747320616372677373206E6574776F726B207061636B6574732E
		Private mCurrentSSEEventType As String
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

	#tag Property, Flags = &h21, Description = 546865206D6F64656C206E616D6520666F72207468697320726571756573742E
		Private mModelName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4F757470757420746F6B656E732066726F6D2074686520726573706F6E73652E
		Private mOutputTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2072657175657374204A534F4E2E
		Private mRequest As JSONItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520726573706F6E73652049442066726F6D20746865204150492E
		Private mResponseID As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657374616D7020286D6963726F7365636F6E6473292077686506E207468652072657175657374207761732073656E742
		Private mStartTimeMicroseconds As Double
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 53746F7020726561736F6E2066726F6D2074686520726573706F6E73652E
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
