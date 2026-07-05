#tag Class
Protected Class LLMConversation
	#tag Method, Flags = &h0, Description = 4164647320616E20617373697374616E74206D65737361676520746F2074686520636F6E766572736174696F6E2E202D20636F6E74656E743A20546865206D65737361676520746578742E
		Sub AddAssistantMessage(content As String)
		  /// Adds an assistant message to the conversation.
		  /// - content: The message text.
		  
		  Var msg As New LLMMessage("assistant", content)
		  Messages.Add(msg)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 416464206120746F6F6C20746F207468697320636F6E766572736174696F6E2E202D20746F6F6C3A2054686520546F6F6C20746F206164642E
		Sub AddTool(tool As LLMTool)
		  /// Add a tool to this conversation.
		  /// - tool: The Tool to add.
		  
		  Tools.Add(tool)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 41646473206120746F6F6C20726573706F6E736520746F2074686520636F6E766572736174696F6E2E202D20746F6F6C43616C6C49443A20546865204944206F662074686520746F6F6C2063616C6C206265696E6720726573706F6E64656420746F2E202D20746F6F6C4E616D653A20546865206E616D65206F662074686520746F6F6C2F66756E6374696F6E2028726571756972656420666F722047656D696E69292E202D20636F6E74656E743A2054686520746F6F6C20726573756C742E202D206973457272726F723A20547275652069662074686520746F6F6C2063616C6C206661696C656420284D4350206973457272726F72206669656C64292E
		Sub AddToolResponse(toolCallID As String, toolName As String, content As String, isError As Boolean = False)
		  /// Adds a tool response to the conversation.
		  /// - toolCallID: The ID of the tool call being responded to.
		  /// - toolName: The name of the tool/function (required for Gemini).
		  /// - content: The tool result.
		  /// - isError: True if the tool call failed (MCP isError field).
		  
		  Var msg As New LLMMessage("tool", content)
		  msg.ToolCallID = toolCallID
		  msg.ToolName = toolName
		  msg.IsError = isError
		  Messages.Add(msg)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4164647320612075736572206D65737361676520746F2074686520636F6E766572736174696F6E2E202D20636F6E74656E743A20546865206D65737361676520746578742E202D20696D616765733A204F7074696F6E616C206172726179206F6620696D616765732E
		Sub AddUserMessage(content As String, Optional images() As LLMImage = Nil)
		  /// Adds a user message to the conversation.
		  /// - content: The message text.
		  /// - images: Optional array of images.
		  
		  Var msg As New LLMMessage("user", content)
		  
		  If images <> Nil Then
		    For Each img As LLMImage In images
		      msg.AddImage(img)
		    Next img
		  End If
		  
		  Messages.Add(msg)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4170706C6965732061206F6D706163746E6F70657261746F6E20746F207468697320636F6E766572736174696F6E2E
		Sub ApplyCompaction(summaryContent As String, preserveFromIndex As Integer)
		  /// Applies a compaction operation to this conversation.
		  /// Removes older messages and injects the summary into the system prompt.
		  /// - summaryContent: The generated summary of archived messages.
		  /// - preserveFromIndex: Index from which to preserve messages (earlier messages are removed).
		  
		  If summaryContent.Trim = "" Then Return
		  
		  // Build the summary injection text.
		  Var archiveCount As Integer = preserveFromIndex
		  Var injection As String = BuildSummaryInjection(summaryContent, archiveCount)
		  
		  // Inject summary into system prompt.
		  // First check if we already have a compaction summary in the system prompt.
		  Var currentSystemPrompt As String = mSystemPrompt
		  Var summaryMarker As String = "CONVERSATION SUMMARY ("
		  
		  If currentSystemPrompt.IndexOf(summaryMarker) >= 0 Then
		    // Already have a summary - replace it.
		    Var startPos As Integer = currentSystemPrompt.IndexOf(summaryMarker)
		    Var endMarker As String = "The conversation continues from here..."
		    Var endPos As Integer = currentSystemPrompt.IndexOf(endMarker)
		    
		    If endPos > startPos Then
		      // Found existing summary block - replace it.
		      Var beforeSummary As String = currentSystemPrompt.Left(startPos)
		      Var afterSummary As String = currentSystemPrompt.Middle(endPos + endMarker.Length)
		      Self.SystemPrompt = beforeSummary + summaryMarker + _
		      archiveCount.ToString + " older messages archived):" + Chr(10) + Chr(10) + _
		      summaryContent + Chr(10) + Chr(10) + endMarker + afterSummary
		    Else
		      // Marker found but malformed - append new summary.
		      Self.SystemPrompt = currentSystemPrompt + injection
		    End If
		  Else
		    // No existing summary - append.
		    Self.SystemPrompt = currentSystemPrompt + injection
		  End If
		  
		  // Remove older messages from the Messages array.
		  // Keep only messages from preserveFromIndex onwards.
		  If preserveFromIndex > 0 And preserveFromIndex < Messages.Count Then
		    // Create a new array with only the preserved messages.
		    Var preservedMessages() As LLMMessage
		    
		    // First, keep the system message if it exists.
		    If Messages.Count > 0 And Messages(0).Role = "system" Then
		      preservedMessages.Add(Messages(0))
		    End If
		    
		    // Then add the preserved messages (skipping system message if we already added it).
		    For i As Integer = preserveFromIndex To Messages.LastIndex
		      Var msg As LLMMessage = Messages(i)
		      If msg.Role <> "system" Then
		        preservedMessages.Add(msg)
		      End If
		    Next i
		    
		    // Replace the Messages array.
		    Messages.RemoveAll
		    For Each msg As LLMMessage In preservedMessages
		      Messages.Add(msg)
		    Next msg
		  End If
		  
		  // Mark as compacted.
		  mIsCompacted = True
		  
		  // Reset context usage estimate - it will be recalculated on next send.
		  // The compacted conversation should use significantly fewer tokens.
		  Self.EstimatedContextUsage = 0
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4275696C64732074686520737506D6D617279207465787420746F20626520696E6A656374656420696E746F2074686520737973746506D2070726F6D70742E
		Shared Function BuildSummaryInjection(summary As String, archivedCount As Integer) As String
		  /// Builds the summary text to be injected into the system prompt.
		  /// - summary: The generated summary text.
		  /// - archivedCount: Number of messages that were archived.
		  
		  Var injection As String = Chr(10) + Chr(10) + _
		  "CONVERSATION SUMMARY (" + archivedCount.ToString + " older messages archived):" + _
		  Chr(10) + Chr(10) + summary + Chr(10) + Chr(10) + _
		  "The conversation continues from here..."
		  
		  Return injection
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436C6561722074686520636F6E766572736174696F6E20686973746F727920286B656570696E672073797374656D2070726F6D707420696620736574292E
		Sub Clear()
		  /// Clear the conversation history (keeping system prompt if set).
		  
		  // Clear everything.
		  Messages.RemoveAll
		  
		  // If a system prompt is stored, re-apply it.
		  // By assigning the property to itself, we trigger the 'Set' block
		  // which will automatically regenerate the system message at index 0.
		  If SystemPrompt <> "" Then Self.SystemPrompt = Self.SystemPrompt
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F7220436C617564652070726F76696465722E202D206D6F64656C4E616D653A20546865206D6F64656C206E616D6520746F207573652E202D20636C69656E743A2054686520436C61756465436C69656E7420696E7374616E63652E
		Sub Constructor(modelName As String, client As ClaudeClient)
		  /// Constructor for Claude provider.
		  /// - modelName: The model name to use.
		  /// - client: The ClaudeClient instance.
		  
		  If client = Nil Then
		    Raise New InvalidArgumentException("LLMConversation.Constructor: `client` must not be Nil.")
		  End If
		  
		  Self.Provider = Providers.Anthropic
		  Self.ModelName = modelName
		  Self.mClaudeClient = client
		  
		  LoadModelDetails
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F722047656D696E692070726F76696465722E202D206D6F64656C4E616D653A20546865206D6F64656C206E616D6520746F207573652E202D20636C69656E743A205468652047656D696E69436C69656E7420696E7374616E63652E
		Sub Constructor(modelName As String, client As GeminiClient)
		  /// Constructor for Gemini provider.
		  /// - modelName: The model name to use.
		  /// - client: The GeminiClient instance.
		  
		  If client = Nil Then
		    Raise New InvalidArgumentException("LLMConversation.Constructor: `client` must not be Nil.")
		  End If
		  
		  Self.Provider = Providers.Gemini
		  Self.ModelName = modelName
		  Self.mGeminiClient = client
		  
		  LoadModelDetails
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F72204C4D2053747564696F2070726F76696465722E202D206D6F64656C4E616D653A20546865206D6F64656C206E616D6520746F207573652E202D20636C69656E743A20546865204C4D53747564696F436C69656E7420696E7374616E63652E
		Sub Constructor(modelName As String, client As LMStudioClient)
		  /// Constructor for LM Studio provider.
		  /// - modelName: The model name to use.
		  /// - client: The LMStudioClient instance.
		  
		  If client = Nil Then
		    Raise New InvalidArgumentException("LLMConversation.Constructor: `client` must not be Nil.")
		  End If
		  
		  Self.Provider = Providers.LMStudio
		  Self.ModelName = modelName
		  Self.mLMStudioClient = client
		  
		  LoadModelDetails
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F72204F6C6C616D612070726F76696465722E202D206D6F64656C4E616D653A20546865206D6F64656C206E616D6520746F207573652E202D20636C69656E743A20546865204F6C6C616D61436C69656E7420696E7374616E63652E
		Sub Constructor(modelName As String, client As OllamaClient)
		  /// Constructor for Ollama provider.
		  /// - modelName: The model name to use.
		  /// - client: The OllamaClient instance.
		  
		  If client = Nil Then
		    Raise New InvalidArgumentException("LLMConversation.Constructor: `client` must not be Nil.")
		  End If
		  
		  Self.Provider = Providers.Ollama
		  Self.ModelName = modelName
		  Self.mOllamaClient = client
		  
		  LoadModelDetails
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F72204F70656E41492070726F76696465722E202D206D6F64656C4E616D653A20546865206D6F64656C206E616D6520746F207573652E202D20636C69656E743A20546865204F70656E4149436C69656E7420696E7374616E63652E
		Sub Constructor(modelName As String, client As OpenAIClient)
		  /// Constructor for OpenAI provider.
		  /// - modelName: The model name to use.
		  /// - client: The OpenAIClient instance.
		  
		  If client = Nil Then
		    Raise New InvalidArgumentException("LLMConversation.Constructor: `client` must not be Nil.")
		  End If
		  
		  Self.Provider = Providers.OpenAI
		  Self.ModelName = modelName
		  Self.mOpenAIClient = client
		  
		  LoadModelDetails
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4665746368657320746865206D6F64656C27732064657461696C732C20696E636C7564696E67206361706162696C69746965732E
		Sub LoadModelDetails(Optional timeout As Integer = 10)
		  /// Fetches the model's details, including capabilities.
		  ///
		  /// This is a blocking call and should be run (once) before calling Send,
		  /// ideally on a background thread.
		  
		  Select Case Provider
		  Case Providers.Ollama
		    mOllamaModelDetails = OllamaModel(mOllamaClient.GetModelDetails(Self.ModelName, timeout))
		    
		    If mOllamaModelDetails = Nil Then
		      System.DebugLog("LLMConversation: WARNING - Could not load details for model: " + Self.ModelName)
		    Else
		      // Use the model's max context, but respect any user-imposed cap.
		      If mOllamaModelDetails.MaxContextLength > 0 Then
		        SetContextLength(mOllamaModelDetails.MaxContextLength, Self.MaxAllowedContextLength)
		      End If
		    End If
		    
		  Case Providers.LMStudio
		    Var details As LLMModel = mLMStudioClient.GetModelDetails(Self.ModelName, timeout)
		    
		    If details IsA LMStudioModel Then
		      mLMStudioModelDetails = LMStudioModel(details)
		    End If
		    
		    If mLMStudioModelDetails = Nil Then
		      System.DebugLog("LLMConversation: WARNING - Could not load details for model: " + Self.ModelName)
		    Else
		      // Use the model's max context, but respect any user-imposed cap.
		      If mLMStudioModelDetails.MaxContextLength > 0 Then
		        SetContextLength(mLMStudioModelDetails.MaxContextLength, Self.MaxAllowedContextLength)
		      End If
		    End If
		    
		  Case Providers.Gemini
		    Var details As LLMModel = mGeminiClient.GetModelDetails(Self.ModelName, timeout)
		    
		    If details IsA GeminiModel Then
		      mGeminiModelDetails = GeminiModel(details)
		    End If
		    
		    If mGeminiModelDetails = Nil Then
		      System.DebugLog("LLMConversation: WARNING - Could not load details for model: " + Self.ModelName)
		    Else
		      // Use the model's max context, but respect any user-imposed cap.
		      If mGeminiModelDetails.MaxContextLength > 0 Then
		        SetContextLength(mGeminiModelDetails.MaxContextLength, Self.MaxAllowedContextLength)
		      End If
		    End If
		    
		  Case Providers.Anthropic
		    Var claudeDetails As LLMModel = mClaudeClient.GetModelDetails(Self.ModelName, timeout)
		    
		    If claudeDetails IsA ClaudeModel Then
		      mClaudeModelDetails = ClaudeModel(claudeDetails)
		    End If
		    
		    If mClaudeModelDetails = Nil Then
		      System.DebugLog("LLMConversation: WARNING - Could not load details for model: " + Self.ModelName)
		    Else
		      // Use the model's max context, but respect any user-imposed cap.
		      If mClaudeModelDetails.MaxContextLength > 0 Then
		        SetContextLength(mClaudeModelDetails.MaxContextLength, Self.MaxAllowedContextLength)
		      End If
		    End If
		    
		  Case Providers.OpenAI
		    Var openAIDetails As LLMModel = mOpenAIClient.GetModelDetails(Self.ModelName, timeout)
		    
		    If openAIDetails IsA OpenAIModel Then
		      mOpenAIModelDetails = OpenAIModel(openAIDetails)
		    End If
		    
		    If mOpenAIModelDetails = Nil Then
		      System.DebugLog("LLMConversation: WARNING - Could not load details for model: " + Self.ModelName)
		    Else
		      // Use the model's max context, but respect any user-imposed cap.
		      If mOpenAIModelDetails.MaxContextLength > 0 Then
		        SetContextLength(mOpenAIModelDetails.MaxContextLength, Self.MaxAllowedContextLength)
		      End If
		    End If
		    
		  End Select
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520746F74616C206E756D626572206F66206D6573736167657320696E2074686520636F6E766572736174696F6E2E
		Function MessageCount() As Integer
		  /// Returns the total number of messages in the conversation.
		  
		  Return Messages.Count
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E766572747320616E204C4C4D4D65737361676520746F2061204A534F4E4974656D20666F722074686520436C61756465204150492E
		Private Function MessageToJSONForClaude(msg As LLMMessage) As JSONItem
		  /// Converts an LLMMessage to a JSONItem for the Claude API.
		  ///
		  /// Claude format:
		  /// { "role": "user"|"assistant", "content": [{ "type": "text", "text": "..." }, ...] }
		  /// Images: { "type": "image", "source": { "type": "base64", "media_type": "...", "data": "..." } }
		  /// Tool use: { "type": "tool_use", "id": "...", "name": "...", "input": {...} }
		  /// Tool result: { "type": "tool_result", "tool_use_id": "...", "content": "..." }
		  
		  Var json As New JSONItem
		  
		  // Handle tool response messages
		  If msg.Role = "tool" Then
		    json.Value("role") = "user"
		    Var contentArray As New JSONItem("[]")
		    Var toolResult As New JSONItem
		    toolResult.Value("type") = "tool_result"
		    toolResult.Value("tool_use_id") = msg.ToolCallID
		    toolResult.Value("content") = msg.Content
		    // Include is_error if this was a failed tool call (MCP isError field)
		    If msg.IsError Then
		      toolResult.Value("is_error") = True
		    End If
		    contentArray.Add(toolResult)
		    json.Value("content") = contentArray
		    Return json
		  End If
		  
		  json.Value("role") = msg.Role
		  
		  // Build content array
		  Var contentArray As New JSONItem("[]")
		  
		  // Add thinking content if present (for assistant messages being sent back)
		  // Claude requires the signature when echoing back thinking content
		  If msg.Thinking <> "" And msg.Role = "assistant" Then
		    Var thinkingBlock As New JSONItem
		    thinkingBlock.Value("type") = "thinking"
		    thinkingBlock.Value("thinking") = msg.Thinking
		    If msg.ThinkingSignature <> "" Then
		      thinkingBlock.Value("signature") = msg.ThinkingSignature
		    End If
		    contentArray.Add(thinkingBlock)
		  End If
		  
		  // Add text content
		  If msg.Content <> "" Then
		    Var textBlock As New JSONItem
		    textBlock.Value("type") = "text"
		    textBlock.Value("text") = msg.Content
		    contentArray.Add(textBlock)
		  End If
		  
		  // Add images if present
		  For Each img As LLMImage In msg.Images
		    Var imageBlock As New JSONItem
		    imageBlock.Value("type") = "image"
		    Var source As New JSONItem
		    source.Value("type") = "base64"
		    source.Value("media_type") = "image/" + img.Format
		    source.Value("data") = img.Base64Data
		    imageBlock.Value("source") = source
		    contentArray.Add(imageBlock)
		  Next
		  
		  // Add tool calls if present (for assistant messages)
		  For Each tc As LLMToolCall In msg.ToolCalls
		    Var toolUseBlock As New JSONItem
		    toolUseBlock.Value("type") = "tool_use"
		    toolUseBlock.Value("id") = tc.ID
		    toolUseBlock.Value("name") = tc.FunctionName
		    toolUseBlock.Value("input") = tc.Arguments
		    contentArray.Add(toolUseBlock)
		  Next
		  
		  // If content array is empty, add empty text
		  If contentArray.Count = 0 Then
		    Var textBlock As New JSONItem
		    textBlock.Value("type") = "text"
		    textBlock.Value("text") = ""
		    contentArray.Add(textBlock)
		  End If
		  
		  json.Value("content") = contentArray
		  
		  Return json
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E766572747320616E204C4C4D4D65737361676520746F2061204A534F4E4974656D20666F7220746865205065656D696E69204150492E
		Private Function MessageToJSONForGemini(msg As LLMMessage) As JSONItem
		  /// Converts an LLMMessage to a JSONItem for the Gemini API.
		  ///
		  /// Gemini format:
		  /// { "role": "user"|"model", "parts": [{ "text": "..." }, { "inlineData": {...} }] }
		  
		  Var json As New JSONItem
		  
		  // Map roles: assistant -> model, others stay the same
		  If msg.Role = "assistant" Then
		    json.Value("role") = "model"
		  ElseIf msg.Role = "tool" Then
		    // Tool response format for Gemini
		    // Gemini expects functionResponse in a message with role "user"
		    // Format: { role: "user", parts: [{ functionResponse: { name: "...", response: {...} } }] }
		    json.Value("role") = "user"
		    Var parts As New JSONItem("[]")
		    Var functionResponsePart As New JSONItem
		    Var functionResponse As New JSONItem
		    functionResponse.Value("name") = msg.ToolName  // Use the function name
		    // Build the response object - Gemini expects the response as a JSON object
		    Var responseObj As New JSONItem
		    responseObj.Value("output") = msg.Content
		    functionResponse.Value("response") = responseObj
		    functionResponsePart.Value("functionResponse") = functionResponse
		    parts.Add(functionResponsePart)
		    json.Value("parts") = parts
		    Return json
		  Else
		    json.Value("role") = msg.Role
		  End If
		  
		  // Build parts array
		  Var parts As New JSONItem("[]")
		  
		  // Add text content
		  If msg.Content <> "" Then
		    Var textPart As New JSONItem
		    textPart.Value("text") = msg.Content
		    parts.Add(textPart)
		  End If
		  
		  // Add images if present
		  For Each img As LLMImage In msg.Images
		    Var imagePart As New JSONItem
		    Var inlineData As New JSONItem
		    inlineData.Value("mimeType") = "image/" + img.Format
		    inlineData.Value("data") = img.Base64Data
		    imagePart.Value("inlineData") = inlineData
		    parts.Add(imagePart)
		  Next
		  
		  // Add function calls if present (for model/assistant messages)
		  For Each tc As LLMToolCall In msg.ToolCalls
		    Var functionCallPart As New JSONItem
		    functionCallPart.Value("functionCall") = tc.ToJSON
		    // Include thoughtSignature if present (required for Gemini 3 thinking models)
		    If tc.ThoughtSignature <> "" Then
		      functionCallPart.Value("thoughtSignature") = tc.ThoughtSignature
		    End If
		    parts.Add(functionCallPart)
		  Next
		  
		  json.Value("parts") = parts
		  
		  Return json
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E766572747320616E204C4C4D4D65737361676520746F2061204A534F4E4974656D20666F7220746865204C4D2053747564696F204150492E
		Private Function MessageToJSONForLMStudio(msg As LLMMessage) As JSONItem
		  /// Converts an LLMMessage to a JSONItem for the LM Studio API.
		  
		  Var json As New JSONItem
		  json.Value("role") = msg.Role
		  
		  // Handle multimodal content (text + images).
		  If msg.Images.Count > 0 Then
		    // LM Studio uses content array for multimodal messages.
		    Var contentArray As New JSONItem("[]")
		    
		    // Add text part first.
		    If msg.Content <> "" Then
		      Var textPart As New JSONItem
		      textPart.Value("type") = "text"
		      textPart.Value("text") = msg.Content
		      contentArray.Add(textPart)
		    End If
		    
		    // Add image parts.
		    For Each img As LLMImage In msg.Images
		      Var imagePart As New JSONItem
		      imagePart.Value("type") = "image_url"
		      Var imageUrl As New JSONItem
		      imageUrl.Value("url") = img.ToDataURI
		      imagePart.Value("image_url") = imageUrl
		      contentArray.Add(imagePart)
		    Next
		    
		    json.Value("content") = contentArray
		  Else
		    // Simple text content.
		    json.Value("content") = msg.Content
		  End If
		  
		  // Add reasoning content for thinking models if present.
		  If msg.Thinking <> "" Then
		    json.Value("reasoning") = msg.Thinking
		  End If
		  
		  // Add tool_call_id for tool response messages.
		  If msg.Role = "tool" And msg.ToolCallID <> "" Then
		    json.Value("tool_call_id") = msg.ToolCallID
		  End If
		  
		  // Add tool calls if present (for assistant messages).
		  If msg.ToolCalls.Count > 0 Then
		    Var toolCallsArray As New JSONItem("[]")
		    
		    For Each tc As LLMToolCall In msg.ToolCalls
		      toolCallsArray.Add(tc.ToJSON)
		    Next
		    
		    json.Value("tool_calls") = toolCallsArray
		  End If
		  
		  Return json
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E766572747320616E204C4C4D4D65737361676520746F2061204A534F4E4974656D20666F7220746865204F6C6C616D61204150492E
		Private Function MessageToJSONForOllama(msg As LLMMessage) As JSONItem
		  /// Converts an LLMMessage to a JSONItem for the Ollama API.
		  
		  Var json As New JSONItem
		  json.Value("role") = msg.Role
		  json.Value("content") = msg.Content
		  If msg.Thinking <> "" Then json.Value("thinking") = msg.Thinking
		  
		  // Add tool_call_id for tool response messages.
		  If msg.Role = "tool" And msg.ToolCallID <> "" Then
		    json.Value("tool_call_id") = msg.ToolCallID
		  End If
		  
		  // Add images if present.
		  If msg.Images.Count > 0 Then
		    Var imageArray As New JSONItem("[]")
		    
		    For Each img As LLMImage In msg.Images
		      imageArray.Add(img.Base64Data)
		    Next img
		    
		    json.Value("images") = imageArray
		  End If
		  
		  // Add tool calls if present.
		  If msg.ToolCalls.Count > 0 Then
		    Var toolCallsArray As New JSONItem("[]")
		    
		    For Each tc As LLMToolCall In msg.ToolCalls
		      toolCallsArray.Add(tc.ToJSON)
		    Next
		    
		    json.Value("tool_calls") = toolCallsArray
		  End If
		  
		  Return json
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E766572747320616E204C4C4D4D65737361676520746F204A534F4E20666F72204F70656E41492E
		Private Function MessageToJSONForOpenAI(msg As LLMMessage) As JSONItem
		  /// Converts an LLMMessage to JSON for the OpenAI Responses API.
		  /// - msg: The message to convert.
		  /// - Returns: A JSONItem representing the message.
		  ///
		  /// OpenAI Responses API input format:
		  /// { role: "user"|"assistant"|"system", content: "text" | [{type: "input_text", text: "..."}, {type: "input_image", image_url: "..."}] }
		  
		  Var msgJSON As New JSONItem
		  
		  // Tool results need special handling
		  If msg.Role = "tool" Then
		    msgJSON.Value("type") = "function_call_output"
		    msgJSON.Value("call_id") = msg.ToolCallID
		    msgJSON.Value("output") = msg.Content
		    Return msgJSON
		  End If
		  
		  msgJSON.Value("role") = msg.Role
		  
		  // Check if we have multimodal content (images)
		  If msg.Images <> Nil And msg.Images.Count > 0 Then
		    // Build multimodal content array
		    Var contentArray As New JSONItem("[]")
		    
		    // Add text content first if present
		    If msg.Content <> "" Then
		      Var textPart As New JSONItem
		      textPart.Value("type") = "input_text"
		      textPart.Value("text") = msg.Content
		      contentArray.Add(textPart)
		    End If
		    
		    // Add images
		    For Each img As LLMImage In msg.Images
		      Var imagePart As New JSONItem
		      imagePart.Value("type") = "input_image"
		      imagePart.Value("image_url") = img.ToDataURI
		      contentArray.Add(imagePart)
		    Next
		    
		    msgJSON.Value("content") = contentArray
		  Else
		    // Simple text content
		    msgJSON.Value("content") = msg.Content
		  End If
		  
		  // Note: Tool calls in assistant messages are handled separately in SendForOpenAI
		  // by adding function_call items after the assistant message
		  
		  Return msgJSON
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 50726F63657373206120636F6D706C6574656420726573706F6E736520616E642061646420746F20636F6E766572736174696F6E20686973746F72792E202D20726573706F6E73653A20546865204C4C4D526573706F6E736520746F2070726F636573732E
		Sub ProcessResponse(response As LLMResponse)
		  /// Process a completed response and add to conversation history.
		  /// - response: The LLMResponse to process.
		  
		  Var msg As New LLMMessage("assistant", response.Content)
		  
		  msg.Thinking = response.ThinkingContent
		  msg.ThinkingSignature = response.ThinkingSignature
		  
		  // Add any tool calls.
		  For Each toolCall As LLMToolCall In response.ToolCalls
		    msg.ToolCalls.Add(toolCall)
		  Next toolCall
		  
		  Messages.Add(msg)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E73206120737472696E672076657273696F6E206F66207468652070617373656420726561736F6E696E67206C6576656C2E204F6C6C616D61206F6E6C792E
		Private Function ReasoningLevelAsString(reasoningLevel As LLMConversation.ReasoningLevels) As String
		  /// Returns a string version of the passed reasoning level.
		  /// Ollama only.
		  
		  Select Case reasoningLevel
		  Case ReasoningLevels.Low
		    Return "low"
		    
		  Case ReasoningLevels.Medium
		    Return "medium"
		    
		  Case reasoningLevels.High
		    Return "high"
		    
		  Else
		    // This shouldn't happen but we'll default to medium.
		    Return "medium"
		  End Select
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4173796E6368726F6E6F75736C792073656E64732074686520636F6E766572736174696F6E20746F20746865206D6F64656C20616E6420676574206120726573706F6E73652E202D2068616E646C65723A205468652064656C656761746520746F20726563656976652073747265616D696E672063616C6C6261636B732E
		Sub Send(handler As LLMStreamDelegate)
		  /// Asynchronously sends the conversation to the model and get a response.
		  /// - handler: The delegate to receive streaming callbacks.
		  
		  Select Case Provider
		  Case Providers.Ollama
		    SendForOllama(handler)
		    
		  Case Providers.LMStudio
		    SendForLMStudio(handler)
		    
		  Case Providers.Gemini
		    SendForGemini(handler)
		    
		  Case Providers.Anthropic
		    SendForClaude(handler)
		    
		  Case Providers.OpenAI
		    SendForOpenAI(handler)
		    
		  End Select
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E64732074686520726571756573742075736906E6720436C6175646520666F726D61742
		Private Sub SendForClaude(handler As LLMStreamDelegate)
		  /// Sends the request using Claude format.
		  
		  // Build the request for Claude API
		  Var request As New JSONItem
		  
		  request.Value("model") = ModelName
		  request.Value("stream") = EnableStreaming
		  
		  // Handle system prompt separately (Claude uses top-level system parameter)
		  Var systemContent As String = ""
		  
		  // Build messages array
		  Var messagesArray As New JSONItem("[]")
		  
		  For Each msg As LLMMessage In Messages
		    If msg.Role = "system" Then
		      systemContent = msg.Content
		    Else
		      messagesArray.Add(MessageToJSONForClaude(msg))
		    End If
		  Next
		  
		  request.Value("messages") = messagesArray
		  
		  // Add system prompt if present
		  If systemContent <> "" Then
		    request.Value("system") = systemContent
		  End If
		  
		  // Determine the actual max_tokens to use
		  Var actualMaxTokens As Integer
		  If MaxTokens > 0 Then
		    actualMaxTokens = MaxTokens
		  ElseIf mClaudeModelDetails <> Nil And mClaudeModelDetails.MaxOutputTokens > 0 Then
		    // Use model's max output tokens if available
		    actualMaxTokens = mClaudeModelDetails.MaxOutputTokens
		  Else
		    // Default fallback
		    actualMaxTokens = 8192
		  End If
		  
		  // Enable extended thinking if requested
		  // Note: Extended thinking requires specific models and has budget requirements
		  // When thinking is enabled, budget_tokens must be less than max_tokens
		  If EnableThinking Then
		    Var thinking As New JSONItem
		    If ModelName.Contains("-4-6") Then
		      // Claude 4.6 models use adaptive thinking
		      thinking.Value("type") = "adaptive"
		    Else
		      thinking.Value("type") = "enabled"
		      // Budget tokens should be at least 1024 and less than max_tokens
		      // Use 80% of max_tokens for thinking budget, with a minimum of 1024
		      Var budgetTokens As Integer = actualMaxTokens * 8 / 10
		      If budgetTokens < 1024 Then budgetTokens = 1024
		      // Ensure budget is less than max_tokens
		      If budgetTokens >= actualMaxTokens Then budgetTokens = actualMaxTokens - 100
		      thinking.Value("budget_tokens") = budgetTokens
		    End If
		    request.Value("thinking") = thinking
		  End If
		  
		  request.Value("max_tokens") = actualMaxTokens
		  
		  // Add temperature (must be 1 when thinking is enabled)
		  If EnableThinking Then
		    request.Value("temperature") = 1.0
		  Else
		    request.Value("temperature") = Temperature
		  End If
		  
		  // Add tools if available
		  If Tools.Count > 0 Then
		    Var toolsArray As New JSONItem("[]")
		    
		    For Each tool As LLMTool In Tools
		      toolsArray.Add(tool.ToJSONForClaude)
		    Next
		    
		    request.Value("tools") = toolsArray
		  End If
		  
		  // Send to client
		  mClaudeClient.Chat(request, handler, Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E64732074686520726571756573742075736906E672047656D696E6920666F726D61742
		Private Sub SendForGemini(handler As LLMStreamDelegate)
		  /// Sends the request using Gemini format.
		  
		  // Build the request for Gemini API
		  Var request As New JSONItem
		  
		  // Build contents array (messages)
		  Var contentsArray As New JSONItem("[]")
		  
		  // Handle system instruction separately (Gemini uses systemInstruction)
		  Var hasSystemPrompt As Boolean = False
		  Var systemContent As String = ""
		  
		  For Each msg As LLMMessage In Messages
		    If msg.Role = "system" Then
		      hasSystemPrompt = True
		      systemContent = msg.Content
		    Else
		      contentsArray.Add(MessageToJSONForGemini(msg))
		    End If
		  Next
		  
		  request.Value("contents") = contentsArray
		  
		  // Add system instruction if present
		  If hasSystemPrompt Then
		    Var systemInstruction As New JSONItem
		    Var parts As New JSONItem("[]")
		    Var textPart As New JSONItem
		    textPart.Value("text") = systemContent
		    parts.Add(textPart)
		    systemInstruction.Value("parts") = parts
		    request.Value("systemInstruction") = systemInstruction
		  End If
		  
		  // Add generation config
		  Var generationConfig As New JSONItem
		  generationConfig.Value("temperature") = Temperature
		  
		  If MaxTokens > 0 Then
		    generationConfig.Value("maxOutputTokens") = MaxTokens
		  End If
		  
		  // Enable thinking/reasoning output for Gemini thinking models (e.g., Gemini 2.5/3)
		  // Gemini requires a nested thinkingConfig object
		  If EnableThinking Then
		    Var thinkingConfig As New JSONItem
		    thinkingConfig.Value("includeThoughts") = True
		    generationConfig.Value("thinkingConfig") = thinkingConfig
		  End If
		  
		  request.Value("generationConfig") = generationConfig
		  
		  // Add tools if available (function declarations)
		  If Tools.Count > 0 Then
		    Var toolsArray As New JSONItem("[]")
		    Var functionDeclarations As New JSONItem("[]")
		    
		    For Each tool As LLMTool In Tools
		      functionDeclarations.Add(tool.ToJSONForGemini)
		    Next
		    
		    Var toolItem As New JSONItem
		    toolItem.Value("functionDeclarations") = functionDeclarations
		    toolsArray.Add(toolItem)
		    
		    request.Value("tools") = toolsArray
		  End If
		  
		  // Send to client
		  mGeminiClient.Chat(request, handler, Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E64732074686520726571756573742075736906E67204C4D2053747564696F20666F726D61742
		Private Sub SendForLMStudio(handler As LLMStreamDelegate)
		  /// Sends the request using LM Studio format.
		  
		  // Build the request for LM Studio native API
		  Var request As New JSONItem
		  request.Value("model") = ModelName
		  request.Value("stream") = EnableStreaming
		  
		  // Add messages.
		  Var messagesArray As New JSONItem("[]")
		  For Each msg As LLMMessage In Messages
		    messagesArray.Add(MessageToJSONForLMStudio(msg))
		  Next
		  request.Value("messages") = messagesArray
		  
		  // ALWAYS send the tool definitions if they are available.
		  // The model needs this context on every turn.
		  If Tools.Count > 0 Then
		    Var toolsArray As New JSONItem("[]")
		    
		    For Each tool As LLMTool In Tools
		      toolsArray.Add(tool.ToJSON)
		    Next
		    
		    request.Value("tools") = toolsArray
		  End If
		  
		  // Add generation parameters
		  request.Value("temperature") = Temperature
		  
		  If MaxTokens > 0 Then
		    request.Value("max_tokens") = MaxTokens
		  End If
		  
		  // Request usage and stats in streaming mode
		  // The native API includes stats by default in non-streaming mode,
		  // but we need stream_options.include_usage for streaming responses.
		  If EnableStreaming Then
		    Var streamOptions As New JSONItem
		    streamOptions.Value("include_usage") = True
		    request.Value("stream_options") = streamOptions
		  End If
		  
		  // Send to client
		  mLMStudioClient.Chat(request, handler, Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E64732074686520726571756573742075736906E67204F6C6C616D6120666F726D61742
		Private Sub SendForOllama(handler As LLMStreamDelegate)
		  /// Sends the request using Ollama format.
		  
		  // Build the request
		  Var request As New JSONItem
		  request.Value("model") = ModelName
		  request.Value("stream") = EnableStreaming
		  
		  // Only request thinking if this model supports it and the user wants it enabled.
		  request.Value("think") = False
		  If EnableThinking Then
		    // The user wants the model to think. Only enable this if the model supports it.
		    If mOllamaModelDetails <> Nil Then
		      If mOllamaModelDetails.Name.Contains("gpt-oss") Then
		        // Edge case: gptoss family of models require the level of reasoning to be specified.
		        // Let's just use medium because testing has shown the models can get stuck in
		        // loops with high reasoning.
		        request.Value("think") = ReasoningLevelAsString(ReasoningLevels.Medium)
		      Else
		        request.Value("think") = mOllamaModelDetails.Capabilities.HasKey("thinking")
		      End If
		    End If
		  End If
		  
		  // Add messages.
		  Var messagesArray As New JSONItem("[]")
		  For Each msg As LLMMessage In Messages
		    messagesArray.Add(MessageToJSONForOllama(msg))
		  Next
		  request.Value("messages") = messagesArray
		  
		  // Only send tool definitions if the model supports tools.
		  // Not all Ollama models support function calling (e.g. deepseek-r1 returns HTTP 400).
		  Var modelSupportsTools As Boolean = False
		  If mOllamaModelDetails <> Nil Then
		    modelSupportsTools = mOllamaModelDetails.Capabilities.HasKey("tools")
		  End If
		  
		  If Tools.Count > 0 And modelSupportsTools Then
		    Var toolsArray As New JSONItem("[]")
		    
		    For Each tool As LLMTool In Tools
		      toolsArray.Add(tool.ToJSON)
		    Next
		    
		    request.Value("tools") = toolsArray
		  End If
		  
		  // Add options.
		  Var options As New JSONItem
		  options.Value("temperature") = Temperature
		  options.Value("num_predict") = MaxTokens
		  options.Value("num_ctx") = ContextLength
		  options.Value("keep_alive") = KeepAlive
		  
		  request.Value("options") = options
		  
		  // Send to client
		  mOllamaClient.Chat(request, handler, Self)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E6473207468697320636F6E766572736174696F6E20746F204F70656E41492E
		Private Sub SendForOpenAI(handler As LLMStreamDelegate)
		  /// Sends this conversation to the OpenAI Responses API.
		  /// - handler: The delegate to receive streaming callbacks.
		  
		  // Build the request JSON for the Responses API
		  Var request As New JSONItem
		  
		  // Set the model
		  request.Value("model") = Self.ModelName
		  
		  // Build the input array (conversation history)
		  Var inputArray As New JSONItem("[]")
		  
		  // Add system prompt as a system message if set
		  If mSystemPrompt <> "" Then
		    Var sysMsg As New JSONItem
		    sysMsg.Value("role") = "system"
		    sysMsg.Value("content") = mSystemPrompt
		    inputArray.Add(sysMsg)
		  End If
		  
		  // Add conversation messages
		  For Each msg As LLMMessage In Messages
		    If msg.Role <> "system" Then // System prompt already added above
		      
		      // For assistant messages with tool calls, add function_call items
		      // In the Responses API, the assistant's response with function calls is represented
		      // as function_call items, not as a message with role "assistant"
		      If msg.Role = "assistant" And msg.ToolCalls <> Nil And msg.ToolCalls.Count > 0 Then
		        // Only add the assistant message if it has actual text content
		        If msg.Content <> "" Then
		          Var msgJSON As JSONItem = MessageToJSONForOpenAI(msg)
		          inputArray.Add(msgJSON)
		        End If
		        
		        // Add function_call items for each tool call
		        For Each tc As LLMToolCall In msg.ToolCalls
		          Var funcCallItem As New JSONItem
		          funcCallItem.Value("type") = "function_call"
		          funcCallItem.Value("call_id") = tc.ID
		          funcCallItem.Value("name") = tc.FunctionName
		          funcCallItem.Value("arguments") = tc.Arguments.ToString
		          inputArray.Add(funcCallItem)
		        Next
		      Else
		        // Regular message (user, assistant without tools, or tool response)
		        Var msgJSON As JSONItem = MessageToJSONForOpenAI(msg)
		        inputArray.Add(msgJSON)
		      End If
		    End If
		  Next
		  
		  request.Value("input") = inputArray
		  
		  // Enable streaming
		  request.Value("stream") = True
		  
		  // Add tools if any are defined
		  If Tools.Count > 0 Then
		    Var toolsArray As New JSONItem("[]")
		    For Each tool As LLMTool In Tools
		      // Use the Responses API format for tools
		      toolsArray.Add(tool.ToJSONForOpenAI)
		    Next
		    request.Value("tools") = toolsArray
		  End If
		  
		  // Handle thinking/reasoning
		  Var isActualOpenAI As Boolean = (mOpenAIClient.BaseURL = OpenAIClient.DEFAULT_BASE_URL)
		  If EnableThinking Then
		    If isActualOpenAI Then
		      // OpenAI o-series models use the reasoning parameter
		      Var reasoning As New JSONItem
		      reasoning.Value("effort") = "high"
		      reasoning.Value("summary") = "auto" // Always request full reasoning output
		      request.Value("reasoning") = reasoning
		    Else
		      // OpenRouter and other OpenAI-compatible APIs use include_reasoning
		      // This is safe to send even if the endpoint doesn't support it (will be ignored)
		      request.Value("include_reasoning") = True
		    End If
		  End If
		  
		  // Set max output tokens if specified
		  If MaxOutputTokens > 0 Then
		    request.Value("max_output_tokens") = MaxOutputTokens
		  ElseIf MaxTokens > 0 Then
		    request.Value("max_output_tokens") = MaxTokens
		  End If
		  
		  // Set temperature if specified.
		  // Note: OpenAI o-series models ignore temperature, but we skip it only for actual OpenAI API.
		  // Other OpenAI-compatible APIs may use temperature normally.
		  If Temperature > 0 And Not (EnableThinking And isActualOpenAI) Then
		    request.Value("temperature") = Temperature
		  End If
		  
		  // Send the request
		  mOpenAIClient.Chat(request, handler, Self)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 536574732074686520636F6E74657874206C656E6774682C206F7074696F6E616C6C792063617070696E6720697420746F206120757365722D646566696E6564206D6178696D756D2E202D20646573697265644C656E6774683A20546865206465736972656420636F6E74657874206C656E67746820287479706963616C6C792066726F6D204D6F64656C44657461696C732E4D6178436F6E746578744C656E677468292E202D206D6178416C6C6F7765643A204F7074696F6E616C206D6178696D756D2E204966203E20302C2074686520636F6E74657874206C656E6774682077696C6C206E6F742065786365656420746869732076616C75652E
		Sub SetContextLength(desiredLength As Integer, Optional maxAllowed As Integer = 0)
		  /// Sets the context length, optionally capping it to a user-defined maximum.
		  /// - desiredLength: The desired context length (typically from ModelDetails.MaxContextLength).
		  /// - maxAllowed: Optional maximum. If > 0, the context length will not exceed this value.
		  ///
		  /// Use this when you want to respect a model's maximum context but also enforce
		  /// an upper limit (e.g., to conserve VRAM or based on user preferences).
		  
		  If maxAllowed > 0 And desiredLength > maxAllowed Then
		    // Cap to the user's maximum.
		    Self.ContextLength = maxAllowed
		  Else
		    // Use the desired length as-is.
		    Self.ContextLength = desiredLength
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5570646174657320696E7465726E616C20746F6B656E20657374696D61746573206261736564206F6E20746865206C617465737420726573706F6E73652E2048616E646C657320626F74682063616368652068697473202864656C7461732920616E64206361636865206D6973736573202866756C6C2072652D6576616C756174696F6E73292E
		Sub UpdateUsageEstimates(usage As LLMUsageStats)
		  /// Updates internal token estimates based on the latest response.
		  /// Handles both cache hits (deltas) and cache misses (full re-evaluations).
		  
		  If usage = Nil Then Return
		  
		  Select Case Provider
		  Case Providers.Ollama
		    // The total tokens reported by Ollama for this request (prompt + response)
		    Var reportedTotal As Integer = usage.PromptTokens + usage.ResponseTokens
		    
		    // HEURISTIC: Determine if this was a cache hit or miss.
		    //
		    // Cache Hit: usage.PromptTokens is small (just the new message).
		    // Cache Miss: usage.PromptTokens is large (entire history re-evaluated).
		    //
		    // We assume a hit if the reported prompt is less than 25% of what we thought
		    // the history size was.
		    If usage.PromptTokens < (Self.EstimatedContextUsage * 0.25) Then
		      
		      // --- CACHE HIT ---
		      // The reported tokens ARE the message cost.
		      Self.LastMessageUsage = reportedTotal
		      
		      // Add this delta to our running total.
		      Self.EstimatedContextUsage = Self.EstimatedContextUsage + reportedTotal
		      
		    Else
		      
		      // --- CACHE MISS / FIRST RUN ---
		      // The reported tokens include the whole history.
		      
		      // Calculate the message cost by subtracting the OLD history size.
		      // (If this is the first run, EstimatedContextUsage is 0, so this works).
		      Self.LastMessageUsage = reportedTotal - Self.EstimatedContextUsage
		      
		      // If the calculation went negative (rare edge case), clamp it.
		      If Self.LastMessageUsage < 0 Then Self.LastMessageUsage = 0
		      
		      // Reset our running total to exactly what the model reported.
		      // This "self-heals" any drift in our counts.
		      Self.EstimatedContextUsage = reportedTotal
		      
		    End If
		    
		  Case Providers.LMStudio
		    // The total tokens reported for this request (prompt + response)
		    Var reportedTotal As Integer = usage.PromptTokens + usage.ResponseTokens
		    
		    // Update estimates
		    Self.LastMessageUsage = usage.ResponseTokens
		    Self.EstimatedContextUsage = reportedTotal
		    
		  Case Providers.Gemini
		    // The total tokens reported for this request (prompt + response)
		    Var reportedTotal As Integer = usage.PromptTokens + usage.ResponseTokens
		    
		    // Update estimates
		    Self.LastMessageUsage = usage.ResponseTokens
		    Self.EstimatedContextUsage = reportedTotal
		    
		  Case Providers.Anthropic
		    // The total tokens reported for this request (prompt + response)
		    Var claudeTotal As Integer = usage.PromptTokens + usage.ResponseTokens
		    
		    // Update estimates
		    Self.LastMessageUsage = usage.ResponseTokens
		    Self.EstimatedContextUsage = claudeTotal
		    
		  Case Providers.OpenAI
		    // The total tokens reported for this request (prompt + response)
		    Var openAITotal As Integer = usage.PromptTokens + usage.ResponseTokens
		    
		    // Update estimates
		    Self.LastMessageUsage = usage.ResponseTokens
		    Self.EstimatedContextUsage = openAITotal
		    
		  End Select
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Manages a conversation with an LLM.
		
		Supports Ollama, LM Studio, Gemini, Anthropic (Claude), and OpenAI providers.
		Use the appropriate constructor for your provider:
		- Constructor(modelName, OllamaClient) for Ollama
		- Constructor(modelName, LMStudioClient) for LM Studio
		- Constructor(modelName, GeminiClient) for Gemini
		- Constructor(modelName, ClaudeClient) for Anthropic
		- Constructor(modelName, OpenAIClient) for OpenAI
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686520636F6E74657874206C656E6774682028696E20746F6B656E732920746F2075736520666F72207468697320636F6E766572736174696F6E2E
		ContextLength As Integer = 32764
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768657468657220746F20656E61626C652073747265616D696E672E
		EnableStreaming As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 456E61626C65207468696E6B696E672F726561736F6E696E67206F75747075742028666F7220726561736F6E696E67206D6F64656C73292E
		EnableThinking As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520657374696D61746564206E756D626572206F6620746F6B656E7320757365642062792074686520656E7469726520636F6E766572736174696F6E20636F6E746578742E
		EstimatedContextUsage As Integer = 0
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 52657475726E73205472756520696620746869732063206F6E766572736174696F6E2068617320626506656E20636F6D70616374656402
		#tag Getter
			Get
			  Return mIsCompacted
			End Get
		#tag EndGetter
		IsCompacted As Boolean
	#tag EndComputedProperty

	#tag Property, Flags = &h0, Description = 436F6E74726F6C7320686F77206C6F6E6720746865206D6F64656C20737461797320696E206D656D6F7279206166746572206120726571756573742E2028652E672E2C2027356D272C20273168272C20272D312720666F7220696E646566696E6974656C79292E204F6C6C616D61206F6E6C792E
		KeepAlive As String = "5m"
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E756D626572206F6620746F6B656E73207573656420627920746865206D6F737420726563656E742072657175657374202864656C7461206F6E6C79292E
		LastMessageUsage As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20616C6C6F77656420636F6E74657874206C656E67746820666F72207468697320636F6E766572736174696F6E2C20697272657370656374697665206F6620746865206D6F64656C2773206D6178696D756D20636F6E74657874206C656E6774682E20496620603060207468656E20746865206D6F64656C2773206D6178696D756D20697320757365642E
		MaxAllowedContextLength As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D206F757470757420746F6B656E7320666F72207468697320726571756573742028757365642062790204F70656E414920526573706F6E736573204150492
		MaxOutputTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20746F6B656E7320746F2067656E65726174652E20602D316020616C6C6F777320756E6C696D697465642F6D6F64656C2064656661756C742E
		MaxTokens As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520436C617564652020636C69656E74202877686506E2050726F7669646572203D20436C61756465292
		Private mClaudeClient As ClaudeClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D6F64656C2064657461696C7320666F7220436C617564652E
		Private mClaudeModelDetails As ClaudeModel
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520636F6E766572736174696F6E20686973746F72792E
		Messages() As LLMMessage
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652047656D696E6920636C69656E74202877686506E2050726F7669646572203D2047656D696E69292
		Private mGeminiClient As GeminiClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D6F64656C2064657461696C7320666F722047656D696E692E
		Private mGeminiModelDetails As GeminiModel
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 547275652069662074686973206F6E766572736174696F6E20686173206265656E206F6D706163746564
		Private mIsCompacted As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204C4D2053747564696F20636C69656E74202877686506E2050726F7669646572203D204C4D53747564696F292
		Private mLMStudioClient As LMStudioClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D6F64656C2064657461696C7320666F72204C4D2053747564696F2E
		Private mLMStudioModelDetails As LMStudioModel
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C206E616D6520746F207573652E
		ModelName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204F6C6C616D6120636C69656E74202877686506E2050726F7669646572203D204F6C6C616D61292
		Private mOllamaClient As OllamaClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D6F64656C2064657461696C7320666F72204F6C6C616D612E
		Private mOllamaModelDetails As OllamaModel
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865204F70656E414920636C69656E74202877686506E2050726F7669646572203D204F70656E4149292
		Private mOpenAIClient As OpenAIClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4D6F64656C2064657461696C7320666F72204F70656E41492E
		Private mOpenAIModelDetails As OpenAIModel
	#tag EndProperty

	#tag Property, Flags = &h21
		Private mSystemPrompt As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652070726F766964657220666F72207468697320636F6E766572736174696F6E2E
		Provider As LLMConversation.Providers
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 53797374656D2070726F6D707420286F7074696F6E616C292E
		#tag Getter
			Get
			  Return mSystemPrompt
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  mSystemPrompt = value
			  
			  // Ensures the "system" message in the history always matches this property
			  If Messages.Count > 0 And Messages(0).Role = "system" Then
			    Messages(0).Content = value
			  Else
			    Var systemMsg As New LLMMessage("system", value)
			    Messages.AddAt(0, systemMsg)
			  End If
			  
			End Set
		#tag EndSetter
		SystemPrompt As String
	#tag EndComputedProperty

	#tag Property, Flags = &h0, Description = 54656D70657261747572652073657474696E672028302E3020746F20322E302C2064656661756C7420302E38292E
		Temperature As Double = 0.8
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520746F6B656E206275646765742066206F72207468696E6B696E672F726561736F6E696E6720286F2D73657269657320616E64207468696E6B696E67206D6F64656C73292E
		ThinkingBudgetTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 417661696C61626C6520746F6F6C7320666F72207468697320636F6E766572736174696F6E2E
		Tools() As LLMTool
	#tag EndProperty


	#tag Enum, Name = Providers, Type = Integer, Flags = &h0, Description = 537570706F72746564204C4C4D2070726F7669646572732E
		Ollama
		  LMStudio
		  Gemini
		  Anthropic
		OpenAI
	#tag EndEnum

	#tag Enum, Name = ReasoningLevels, Type = Integer, Flags = &h0, Description = 536F6D65207468696E6B696E67206D6F64656C732028652E672E206770742D6F73732920726571756972652061207468696E6B696E67206C6576656C20746F2062652073706563696669656420726174686572207468616E2073696D706C792054727565206F722046616C73652E204F6C6C616D61206F6E6C792E
		Low
		  Medium
		High
	#tag EndEnum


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
			Name="ModelName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="EnableStreaming"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="EnableThinking"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MaxTokens"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Temperature"
			Visible=false
			Group="Behavior"
			InitialValue="0.8"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ContextLength"
			Visible=false
			Group="Behavior"
			InitialValue="32764"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="KeepAlive"
			Visible=false
			Group="Behavior"
			InitialValue="5m"
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="EstimatedContextUsage"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LastMessageUsage"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SystemPrompt"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="MaxAllowedContextLength"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MaxOutputTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingBudgetTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsCompacted"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
