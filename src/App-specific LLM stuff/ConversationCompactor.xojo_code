#tag Module
Protected Module ConversationCompactor
	#tag Method, Flags = &h1, Description = 4275696C64732074686520737506D6D617269726174696F6E2070726F6D707420666F7220746865206F6C646572206D657373616765732
		Protected Function BuildSummarizationPrompt(conversation As LLMConversation, preserveCount As Integer) As String
		  /// Builds the summarization prompt for the older messages.
		  /// - conversation: The full conversation.
		  /// - preserveCount: Number of recent messages to exclude from summarization.
		  /// Returns a formatted string of the messages to summarize.
		  ///
		  /// Note: Tool result messages are skipped as they can be very large and the
		  /// assistant's response after a tool call typically captures the key insights.
		  
		  If conversation = Nil Or conversation.Messages.Count = 0 Then Return ""
		  
		  Var messagesToSummarize As Integer = conversation.Messages.Count - preserveCount
		  If messagesToSummarize <= 0 Then Return ""
		  
		  Var prompt As String = "Summarize the following conversation history concisely. " + _
		  "Focus on: key topics discussed, decisions made, important code/technical details, " + _
		  "and any context needed to continue the conversation coherently." + _
		  Chr(10) + Chr(10) + "CONVERSATION TO SUMMARIZE:" + Chr(10) + Chr(10)
		  
		  Var hasContent As Boolean = False
		  
		  For i As Integer = 0 To messagesToSummarize - 1
		    Var msg As LLMMessage = conversation.Messages(i)
		    
		    // Skip system messages.
		    If msg.Role = "system" Then Continue
		    
		    // Skip tool result messages - they can be very large and the assistant's
		    // response after a tool call typically summarizes the important information.
		    // We already note which tools were called in the assistant message.
		    If msg.Role = "tool" Then Continue
		    
		    // Build the message content, including thinking and tool calls.
		    Var messageContent As String = ""
		    
		    // Add regular content if present.
		    If msg.Content <> "" Then
		      messageContent = msg.Content
		    End If
		    
		    // For assistant messages, also include thinking content and tool calls.
		    If msg.Role = "assistant" Then
		      // Include thinking/reasoning if present (important for context).
		      If msg.Thinking <> "" Then
		        If messageContent <> "" Then messageContent = messageContent + Chr(10)
		        Var thinking As String = msg.Thinking
		        If thinking.Length > 1000 Then
		          thinking = thinking.Left(1000) + "... [truncated]"
		        End If
		        messageContent = messageContent + "[Reasoning: " + thinking + "]"
		      End If
		      
		      // Include tool call information if present.
		      If msg.ToolCalls <> Nil And msg.ToolCalls.Count > 0 Then
		        For Each tc As LLMToolCall In msg.ToolCalls
		          If messageContent <> "" Then messageContent = messageContent + Chr(10)
		          messageContent = messageContent + "[Called tool: " + tc.FunctionName + "]"
		        Next tc
		      End If
		    End If
		    
		    // Skip messages with no content at all.
		    If messageContent = "" Then Continue
		    
		    hasContent = True
		    
		    // Add the role prefix.
		    Select Case msg.Role
		    Case "user"
		      prompt = prompt + "USER: "
		    Case "assistant"
		      prompt = prompt + "ASSISTANT: "
		    Else
		      prompt = prompt + msg.Role.Uppercase + ": "
		    End Select
		    
		    // Truncate very long messages.
		    If messageContent.Length > 2000 Then
		      messageContent = messageContent.Left(2000) + "... [truncated]"
		    End If
		    prompt = prompt + messageContent + Chr(10) + Chr(10)
		  Next i
		  
		  // If no meaningful content was found, return empty string.
		  If Not hasContent Then Return ""
		  
		  prompt = prompt + "---" + Chr(10) + Chr(10) + _
		  "Provide a concise summary (2-4 paragraphs) that captures the essential context " + _
		  "needed to continue this conversation. Include specific details like variable names, " + _
		  "file paths, and technical decisions that were discussed."
		  
		  Return prompt
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 436865636B732069662074686520636F6E74657874207573616765206578636565647320746865207761726E696E67207468726573686F6C6420616E6420706F7374732061206E6F74696669636174696F6E206966206E65656465642E202D20636F6E766572736174696F6E3A205468652063757272656E74204C4C4D436F6E766572736174696F6E20746F20636865636B2E
		Protected Sub CheckContextUsage(conversation As LLMConversation)
		  /// Checks if the context usage exceeds the warning threshold and posts a notification if needed.
		  /// - conversation: The current LLMConversation to check.
		  
		  If conversation = Nil Then Return
		  
		  Var usagePercent As Double = GetContextUsagePercent(conversation)
		  
		  // Get threshold from preferences, with fallback to default.
		  Var threshold As Double = DEFAULT_WARNING_THRESHOLD
		  If App.Preferences <> Nil Then
		    threshold = App.Preferences.CompactionWarningThreshold
		  End If
		  
		  If usagePercent >= threshold Then
		    // Post notification with the usage percentage as data.
		    Var info As New Dictionary
		    info.Value("usagePercent") = usagePercent
		    info.Value("conversation") = conversation
		    NotificationCentre.Send(Nil, Notifications.CONTEXT_WARNING, info)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 436F756E7473206D6573736167657320746F2070726573657276652066726F6D2074686520656E64206F662074686520636F6E766572736174696F6E2E
		Protected Function CountMessagesToPreserve(conversation As LLMConversation) As Integer
		  /// Counts messages to preserve from the end of the conversation.
		  /// Preserves recent user/assistant pairs plus any trailing tool messages.
		  /// Also ensures we leave enough messages to make summarization worthwhile.
		  /// - conversation: The conversation to analyze.
		  
		  If conversation = Nil Or conversation.Messages.Count = 0 Then Return 0
		  
		  // Get preserve count from preferences, with fallback to default.
		  Var pairsToPreserve As Integer = MESSAGES_TO_PRESERVE
		  If App.Preferences <> Nil Then
		    pairsToPreserve = App.Preferences.CompactionPreserveCount
		  End If
		  
		  Var preserveCount As Integer = 0
		  Var userAssistantPairs As Integer = 0
		  
		  // Walk backwards through messages, counting user/assistant pairs.
		  For i As Integer = conversation.Messages.LastIndex DownTo 0
		    Var msg As LLMMessage = conversation.Messages(i)
		    
		    // Skip system messages.
		    If msg.Role = "system" Then Continue
		    
		    preserveCount = preserveCount + 1
		    
		    // Count user/assistant pairs.
		    If msg.Role = "user" Then
		      userAssistantPairs = userAssistantPairs + 1
		      If userAssistantPairs >= pairsToPreserve Then Exit
		    End If
		  Next i
		  
		  // Ensure we leave at least MIN_MESSAGES_TO_SUMMARIZE messages to summarize.
		  // This prevents situations where heavy tool usage preserves almost everything.
		  Var maxPreserve As Integer = conversation.Messages.Count - MIN_MESSAGES_TO_SUMMARIZE
		  If maxPreserve < 0 Then maxPreserve = 0
		  
		  Return Min(preserveCount, maxPreserve)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320746865020696E64657820696E20746865206D657373616765732061727261709207768657265206172636869766564206D6573736167657320656E642E
		Protected Function GetArchiveBoundaryIndex(conversation As LLMConversation, preserveCount As Integer) As Integer
		  /// Returns the index in the messages array where archived messages end.
		  /// Messages before this index will be archived; messages at/after will be preserved.
		  /// - conversation: The conversation.
		  /// - preserveCount: Number of messages to preserve at the end.
		  
		  If conversation = Nil Then Return 0
		  
		  Return Max(0, conversation.Messages.Count - preserveCount)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732074686520636F6E74657874207573616765206173206120666672616374696F6E202830202D2031292E
		Protected Function GetContextUsagePercent(conversation As LLMConversation) As Double
		  /// Returns the context usage as a fraction (0 - 1).
		  /// - conversation: The conversation to check.
		  
		  If conversation = Nil Then Return 0.0
		  
		  If conversation.ContextLength <= 0 Then Return 0.0
		  
		  Return conversation.EstimatedContextUsage / conversation.ContextLength
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732074686520737973746506D2070726F6D707420666F72207468652073756D6D6172697A6174696F6E207265717565737042E
		Protected Function GetSummarizationSystemPrompt() As String
		  /// Returns the system prompt for the summarization request.
		  
		  Return "You are a conversation summarizer. Your task is to create concise, " + _
		  "accurate summaries of conversation history that preserve essential context. " + _
		  "Focus on technical details, decisions made, and information that would be " + _
		  "needed to continue the conversation coherently. Be specific and factual. " + _
		  "Do not include any pleasantries or meta-commentary - just provide the summary."
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		ConversationCompactor provides utilities for compacting long conversations
		by summarising older messages when context usage gets high.
		
		WORKFLOW:
		1. CheckContextUsage() monitors usage after each exchange
		2. When threshold exceeded, CONTEXT_WARNING notification is posted
		3. User confirms compaction via UI
		4. StartCompaction() (in WinChat) creates CompactionStreamHandler
		5. Older messages are summarized, archived in DB, and replaced with summary
		
		
	#tag EndNote


	#tag Constant, Name = DEFAULT_WARNING_THRESHOLD, Type = Double, Dynamic = False, Default = \"0.8", Scope = Protected, Description = 44656661756C74207468726573686F6C64202861732061206672616374696F6E2920617420776869636820746F2073686F7720636F6E74657874207761726E696E672E
	#tag EndConstant

	#tag Constant, Name = MESSAGES_TO_PRESERVE, Type = Double, Dynamic = False, Default = \"3", Scope = Protected, Description = 4E756D626572206F6620726563656E7420757365722F617373697374616E7420706169727320746F206B656570207768656E20636F6D70616374696E672E
	#tag EndConstant

	#tag Constant, Name = MIN_MESSAGES_TO_SUMMARIZE, Type = Double, Dynamic = False, Default = \"5", Scope = Protected, Description = 4D696E696D756D206E756D626572206F66206D6573736167657320746F2073756D6D6172697A6520666F7220636F6D70616374696F6E20746F206265207573656675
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
End Module
#tag EndModule
