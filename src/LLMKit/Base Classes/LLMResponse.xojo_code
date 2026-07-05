#tag Class
Protected Class LLMResponse
	#tag Method, Flags = &h0, Description = 506172736573206120436C617564652041504920726573706F6E73652E
		Shared Function FromClaudeJSON(json As JSONItem) As LLMResponse
		  /// Parses a Claude API response (non-streaming format).
		  /// - json: The JSONItem from the Claude API response.
		  ///
		  /// Claude format:
		  /// { id, type, role, content: [...], model, stop_reason, usage: {...} }
		  
		  Var response As New LLMResponse
		  
		  Try
		    If json.HasKey("id") Then
		      response.ID = json.Value("id")
		    End If
		    
		    If json.HasKey("model") Then
		      response.Model = json.Value("model")
		    End If
		    
		    If json.HasKey("stop_reason") Then
		      Var stopReason As Variant = json.Value("stop_reason")
		      response.IsDone = (stopReason <> Nil And stopReason <> "")
		      response.FinishReason = If(stopReason = Nil, "", stopReason.StringValue)
		    End If
		    
		    // Parse content array
		    If json.HasKey("content") Then
		      Var contentArray As JSONItem = json.Value("content")
		      
		      For i As Integer = 0 To contentArray.Count - 1
		        Var block As JSONItem = contentArray.ChildAt(i)
		        Var blockType As String = ""
		        If block.HasKey("type") Then
		          blockType = block.Value("type")
		        End If
		        
		        If blockType = "text" Then
		          // Regular text content
		          If block.HasKey("text") Then
		            response.Content = response.Content + block.Value("text")
		            response.HasContent = True
		          End If
		          
		        ElseIf blockType = "thinking" Then
		          // Thinking/reasoning content
		          If block.HasKey("thinking") Then
		            response.ThinkingContent = response.ThinkingContent + block.Value("thinking")
		            response.HasThinking = True
		          End If
		          
		        ElseIf blockType = "tool_use" Then
		          // Tool call
		          Var toolCall As LLMToolCall = LLMToolCall.FromJSON(block, LLMToolCall.Providers.Anthropic)
		          If toolCall <> Nil Then
		            response.ToolCalls.Add(toolCall)
		            response.HasToolCalls = True
		          End If
		        End If
		      Next i
		    End If
		    
		    // Extract usage stats if present
		    If json.HasKey("usage") Then
		      response.Usage = LLMUsageStats.FromClaudeJSON(json)
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50617273657320612047656D696E692041504920726573706F6E7365206368756E6B2E202D206A736F6E3A20546865204A534F4E4974656D2066726F6D207468652073747265616D696E6720726573706F6E73652E
		Shared Function FromGeminiJSON(json As JSONItem) As LLMResponse
		  /// Parses a Gemini API response chunk.
		  /// - json: The JSONItem from the streaming response.
		  
		  Var response As New LLMResponse
		  
		  Try
		    // Parse candidates array
		    If json.HasKey("candidates") Then
		      Var candidates As JSONItem = json.Value("candidates")
		      
		      If candidates.Count > 0 Then
		        Var candidate As JSONItem = candidates.ChildAt(0)
		        
		        // Check finishReason to determine if done
		        If candidate.HasKey("finishReason") Then
		          Var finishReason As Variant = candidate.Value("finishReason")
		          response.IsDone = (finishReason <> Nil And finishReason <> "")
		          response.FinishReason = If(finishReason = Nil, "", finishReason.StringValue)
		        End If
		        
		        // Extract content from candidate
		        If candidate.HasKey("content") Then
		          Var content As JSONItem = candidate.Value("content")
		          
		          // Parse parts array
		          If content.HasKey("parts") Then
		            Var parts As JSONItem = content.Value("parts")
		            
		            For i As Integer = 0 To parts.Count - 1
		              Var part As JSONItem = parts.ChildAt(i)
		              
		              // Check if this is a thinking/thought part (Gemini 3 thinking models)
		              Var isThoughtPart As Boolean = False
		              If part.HasKey("thought") Then
		                Var thoughtVal As Variant = part.Value("thought")
		                If thoughtVal <> Nil Then
		                  isThoughtPart = thoughtVal.BooleanValue
		                End If
		              End If
		              
		              // Text content - either thinking or regular
		              If part.HasKey("text") Then
		                Var textVal As Variant = part.Value("text")
		                If textVal <> Nil Then
		                  If isThoughtPart Then
		                    // This is thinking/reasoning content
		                    response.ThinkingContent = response.ThinkingContent + textVal.StringValue
		                    response.HasThinking = True
		                  Else
		                    // This is regular response content
		                    response.Content = response.Content + textVal.StringValue
		                    response.HasContent = True
		                  End If
		                End If
		              End If
		              
		              // Function calls (tool calls)
		              If part.HasKey("functionCall") Then
		                Var functionCall As JSONItem = part.Value("functionCall")
		                Var toolCall As LLMToolCall = LLMToolCall.FromJSON(functionCall, LLMToolCall.Providers.Gemini)
		                If toolCall <> Nil Then
		                  response.ToolCalls.Add(toolCall)
		                  response.HasToolCalls = True
		                End If
		              End If
		            Next i
		          End If
		        End If
		      End If
		    End If
		    
		    // Extract usage stats if present
		    If json.HasKey("usageMetadata") Then
		      response.Usage = LLMUsageStats.FromGeminiJSON(json)
		    End If
		    
		    // Extract model version if present
		    If json.HasKey("modelVersion") Then
		      response.Model = json.Value("modelVersion")
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50617273657320616E204C4D2053747564696F206E617469766520415049206368617420636F6D706C6574696F6E20726573706F6E73652E202D206A736F6E3A20546865204A534F4E4974656D2066726F6D2074686520726573706F6E73652E
		Shared Function FromLMStudioJSON(json As JSONItem) As LLMResponse
		  /// Parses an LM Studio native API chat completion response.
		  /// - json: The JSONItem from the streaming response.
		  
		  Var response As New LLMResponse
		  
		  Try
		    If json.HasKey("id") Then
		      response.ID = json.Value("id")
		    End If
		    
		    If json.HasKey("model") Then
		      response.Model = json.Value("model")
		    End If
		    
		    If json.HasKey("created") Then
		      // Unix timestamp
		      Var timestamp As Integer = json.Value("created")
		      response.CreatedAt = New DateTime(timestamp)
		    End If
		    
		    // Parse choices array
		    If json.HasKey("choices") Then
		      Var choices As JSONItem = json.Value("choices")
		      
		      If choices.Count > 0 Then
		        Var choice As JSONItem = choices.ChildAt(0)
		        
		        // Check finish_reason to determine if done
		        If choice.HasKey("finish_reason") Then
		          Var finishReason As Variant = choice.Value("finish_reason")
		          response.IsDone = (finishReason <> Nil And finishReason <> "")
		          response.FinishReason = If(finishReason = Nil, "", finishReason.StringValue)
		        End If
		        
		        // Handle streaming delta format
		        If choice.HasKey("delta") Then
		          Var delta As JSONItem = choice.Value("delta")
		          
		          // Regular content
		          If delta.HasKey("content") Then
		            Var contentVal As Variant = delta.Value("content")
		            If contentVal <> Nil Then
		              response.Content = contentVal.StringValue
		              response.HasContent = response.Content <> ""
		            End If
		          End If
		          
		          // Reasoning/thinking content (LM Studio extension)
		          If delta.HasKey("reasoning") Then
		            Var reasoningVal As Variant = delta.Value("reasoning")
		            If reasoningVal <> Nil Then
		              response.ThinkingContent = reasoningVal.StringValue
		              response.HasThinking = response.ThinkingContent <> ""
		            End If
		          End If
		          
		          // Tool calls in streaming
		          If delta.HasKey("tool_calls") Then
		            Var toolCallsArray As JSONItem = delta.Value("tool_calls")
		            
		            For i As Integer = 0 To toolCallsArray.Count - 1
		              Var toolCallJSON As JSONItem = toolCallsArray.ChildAt(i)
		              Var toolCall As LLMToolCall = LLMToolCall.FromJSON(toolCallJSON, LLMToolCall.Providers.LMStudio)
		              // FromJSON returns Nil for incomplete streaming chunks (e.g., argument fragments)
		              If toolCall <> Nil Then
		                response.ToolCalls.Add(toolCall)
		                response.HasToolCalls = True
		              End If
		            Next
		          End If
		          
		          // Handle non-streaming message format
		        ElseIf choice.HasKey("message") Then
		          Var message As JSONItem = choice.Value("message")
		          
		          // Regular content
		          If message.HasKey("content") Then
		            Var contentVal As Variant = message.Value("content")
		            If contentVal <> Nil Then
		              response.Content = contentVal.StringValue
		              response.HasContent = response.Content <> ""
		            End If
		          End If
		          
		          // Reasoning content
		          If message.HasKey("reasoning") Then
		            Var reasoningVal As Variant = message.Value("reasoning")
		            If reasoningVal <> Nil Then
		              response.ThinkingContent = reasoningVal.StringValue
		              response.HasThinking = response.ThinkingContent <> ""
		            End If
		          End If
		          
		          // Tool calls
		          If message.HasKey("tool_calls") Then
		            Var toolCallsArray As JSONItem = message.Value("tool_calls")
		            
		            For i As Integer = 0 To toolCallsArray.Count - 1
		              Var toolCallJSON As JSONItem = toolCallsArray.ChildAt(i)
		              Var toolCall As LLMToolCall = LLMToolCall.FromJSON(toolCallJSON, LLMToolCall.Providers.LMStudio)
		              // FromJSON returns Nil for incomplete data
		              If toolCall <> Nil Then
		                response.ToolCalls.Add(toolCall)
		                response.HasToolCalls = True
		              End If
		            Next
		          End If
		          
		          response.IsDone = True
		        End If
		      End If
		    End If
		    
		    // Extract usage stats if present.
		    // Note: With stream_options.include_usage = true, usage arrives in a separate
		    // final chunk with an empty choices array (so IsDone won't be set in that chunk).
		    If json.HasKey("usage") Then
		      response.Usage = LLMUsageStats.FromLMStudioJSON(json)
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50617273657320616E204F6C6C616D612041504920726573706F6E7365206368756E6B2E202D206A736F6E3A20546865204A534F4E4974656D2066726F6D207468652073747265616D696E6720726573706F6E73652E
		Shared Function FromOllamaJSON(json As JSONItem) As LLMResponse
		  /// Parses an Ollama API response chunk.
		  /// - json: The JSONItem from the streaming response.
		  
		  Var response As New LLMResponse
		  
		  Try
		    If json.HasKey("model") Then
		      response.Model = json.Value("model")
		    End If
		    
		    If json.HasKey("done") Then
		      response.IsDone = json.Value("done")
		    End If
		    
		    If json.HasKey("created_at") Then
		      // Parse ISO 8601 timestamp
		      Var timestamp As String = json.Value("created_at")
		      response.CreatedAt = ParseISO8601(timestamp)
		    End If
		    
		    // Extract message content
		    If json.HasKey("message") Then
		      Var message As JSONItem = json.Value("message")
		      
		      // Regular content
		      If message.HasKey("content") Then
		        response.Content = message.Value("content")
		        response.HasContent = response.Content <> ""
		      End If
		      
		      // Thinking content (separate field when think is enabled)
		      If message.HasKey("thinking") Then
		        response.ThinkingContent = message.Value("thinking")
		        response.HasThinking = response.ThinkingContent <> ""
		      End If
		      
		      // Check for tool calls
		      If message.HasKey("tool_calls") Then
		        Var toolCallsArray As JSONItem = message.Value("tool_calls")
		        
		        For i As Integer = 0 To toolCallsArray.Count - 1
		          Var toolCallJSON As JSONItem = toolCallsArray.ChildAt(i)
		          Var toolCall As LLMToolCall = LLMToolCall.FromJSON(toolCallJSON, LLMToolCall.Providers.Ollama)
		          response.ToolCalls.Add(toolCall)
		        Next
		        
		        response.HasToolCalls = True
		      End If
		    End If
		    
		    // Extract usage stats if this is the final response
		    If response.IsDone Then
		      response.Usage = LLMUsageStats.FromOllamaJSON(json)
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50617273657320616E204F70656E414920526573706F6E7365732041504920726573706F6E7365206368756E6B2E
		Shared Function FromOpenAIJSON(json As JSONItem) As LLMResponse
		  /// Parses an OpenAI Responses API response chunk.
		  /// - json: The JSONItem from the streaming response.
		  ///
		  /// OpenAI Responses API format uses streaming events like:
		  /// - response.output_text.delta: { delta: "text" }
		  /// - response.reasoning_text.delta: { delta: "thinking" }
		  /// - response.function_call_arguments.delta: { delta: "args", call_id: "..." }
		  /// - response.completed: { response: { usage: {...}, status: "..." } }
		  
		  Var response As New LLMResponse
		  
		  Try
		    // Check for response ID
		    If json.HasKey("id") Then
		      response.ID = json.Value("id")
		    End If
		    
		    // Check for model
		    If json.HasKey("model") Then
		      response.Model = json.Value("model")
		    End If
		    
		    // Handle completed response (contains full response object)
		    If json.HasKey("response") Then
		      Var respObj As JSONItem = json.Value("response")
		      
		      If respObj.HasKey("status") Then
		        Var status As String = respObj.Value("status")
		        response.IsDone = (status = "completed" Or status = "incomplete" Or status = "failed")
		        response.FinishReason = status
		      End If
		      
		      If respObj.HasKey("model") Then
		        response.Model = respObj.Value("model")
		      End If
		      
		      If respObj.HasKey("id") Then
		        response.ID = respObj.Value("id")
		      End If
		      
		      // Parse output array for content and tool calls
		      If respObj.HasKey("output") Then
		        Var outputArray As JSONItem = respObj.Value("output")
		        For i As Integer = 0 To outputArray.Count - 1
		          Var outputItem As JSONItem = outputArray.ChildAt(i)
		          Var itemType As String = ""
		          If outputItem.HasKey("type") Then
		            itemType = outputItem.Value("type")
		          End If
		          
		          If itemType = "message" Then
		            // Extract content from message
		            If outputItem.HasKey("content") Then
		              Var contentArray As JSONItem = outputItem.Value("content")
		              For j As Integer = 0 To contentArray.Count - 1
		                Var contentPart As JSONItem = contentArray.ChildAt(j)
		                Var partType As String = ""
		                If contentPart.HasKey("type") Then
		                  partType = contentPart.Value("type")
		                End If
		                If partType = "output_text" And contentPart.HasKey("text") Then
		                  response.Content = response.Content + contentPart.Value("text")
		                  response.HasContent = True
		                End If
		              Next j
		            End If
		            
		          ElseIf itemType = "function_call" Then
		            // Tool call
		            Var toolCall As LLMToolCall = LLMToolCall.FromJSON(outputItem, LLMToolCall.Providers.OpenAI)
		            If toolCall <> Nil Then
		              response.ToolCalls.Add(toolCall)
		              response.HasToolCalls = True
		            End If
		          End If
		        Next i
		      End If
		      
		      // Extract usage
		      If respObj.HasKey("usage") Then
		        response.Usage = LLMUsageStats.FromOpenAIJSON(respObj)
		      End If
		    End If
		    
		    // Handle streaming delta events
		    If json.HasKey("delta") Then
		      Var delta As Variant = json.Value("delta")
		      If delta <> Nil Then
		        response.Content = delta.StringValue
		        response.HasContent = response.Content <> ""
		      End If
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 50617273657320616E2049534F20383630312074696D657374616D702072656365697665642066726F6D204F6C6C616D612E202D2074696D657374616D703A2049534F203836303120666F726D617474656420737472696E672E
		Private Shared Function ParseISO8601(timestamp As String) As DateTime
		  /// Parses an ISO 8601 timestamp received from Ollama.
		  /// - timestamp: ISO 8601 formatted string.
		  
		  Try
		    // Remove timezone suffix for simple parsing
		    Var cleaned As String = timestamp.Replace("Z", "").Replace("T", " ")
		    
		    // Split date and time
		    Var parts() As String = cleaned.Split(" ")
		    If parts.Count < 2 Then Return DateTime.Now
		    
		    Var dateParts() As String = parts(0).Split("-")
		    Var timeParts() As String = parts(1).Split(":")
		    
		    If dateParts.Count < 3 Or timeParts.Count < 2 Then Return DateTime.Now
		    
		    Var year As Integer = Val(dateParts(0))
		    Var month As Integer = Val(dateParts(1))
		    Var day As Integer = Val(dateParts(2))
		    Var hour As Integer = Val(timeParts(0))
		    Var minute As Integer = Val(timeParts(1))
		    Var second As Integer = 0
		    
		    If timeParts.Count > 2 Then
		      // Remove fractional seconds if present
		      Var secondParts() As String = timeParts(2).Split(".")
		      second = Val(secondParts(0))
		    End If
		    
		    // Use the constructor with all parameters
		    Var dt As New DateTime(year, month, day, hour, minute, second)
		    Return dt
		    
		  Catch
		    Return DateTime.Now
		  End Try
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents a complete or partial response from an LLM.
		
		This unified class handles responses from Ollama, LM Studio, Gemini, and Claude APIs.
		Use the appropriate factory method to parse responses:
		- FromOllamaJSON() for Ollama API responses
		- FromLMStudioJSON() for LM Studio API responses
		- FromGeminiJSON() for Gemini API responses
		- FromClaudeJSON() for Claude API responses
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206D65737361676520636F6E74656E742066726F6D2074686520617373697374616E742E
		Content As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54696D657374616D70206F66206372656174696F6E2E
		CreatedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520726561736F6E2074686520726573706F6E73652066696E6973686564202865672E202273746F70222C20226C656E677468222C2022746F6F6C5F63616C6C7322292E
		FinishReason As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973206368756E6B20636F6E7461696E7320726567756C617220636F6E74656E742E
		HasContent As Boolean
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973206368756E6B20636F6E7461696E73207468696E6B696E6720636F6E74656E742E
		HasThinking As Boolean
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973206368756E6B20636F6E7461696E7320746F6F6C2063616C6C732E
		HasToolCalls As Boolean
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 556E69717565206964656E74696669657220666F72207468697320636F6D706C6574696F6E2E
		ID As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973206973207468652066696E616C206368756E6B20696E20612073747265616D696E6720726573706F6E73652E
		IsDone As Boolean
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D6F64656C206E616D65207573656420666F722067656E65726174696F6E2E
		Model As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 44656C69626572617465207468696E6B696E6720747261636520287768656E207468696E6B20697320656E61626C6564292E
		ThinkingContent As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652073696E676174757265206F66207468696E6B696E67206360F6E74656E7420287265717569726564206279203436C61756465292E
		ThinkingSignature As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E756D626572206F66207468696E6B696E6720746F6B656E73207573656420286966207265706F72746564292E
		ThinkingTokens As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546F6F6C2063616C6C73206D6164652062792074686520617373697374616E742E
		ToolCalls() As LLMToolCall
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5573616765207374617469737469637320286F6E6C792070726573656E7420696E2066696E616C20726573706F6E7365292E
		Usage As LLMUsageStats
	#tag EndProperty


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
			Name="Content"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="FinishReason"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasContent"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasThinking"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasToolCalls"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsDone"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Model"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingContent"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingSignature"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingTokens"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
