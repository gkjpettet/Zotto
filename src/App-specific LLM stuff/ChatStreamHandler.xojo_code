#tag Class
Protected Class ChatStreamHandler
Implements LLMStreamDelegate
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D20636861743A205468652057696E4368617420696E7374616E636520746F2075706461746520776974682073747265616D696E6720726573706F6E7365732E
		Sub Constructor(chat As WinChat)
		  /// Constructor.
		  /// - chat: The WinChat instance to update with streaming responses.
		  
		  mChat = chat
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20636F6E74656E74206368756E6B732061726520726563656976656420647572696E672073747265616D696E672E
		Sub OnContentChunk(content As String, isComplete As Boolean)
		  /// Called when content chunks are received during streaming.
		  /// - content: The text chunk received.
		  /// - isComplete: True if this is the final content chunk.
		  
		  // Accumulate the content.
		  mAccumulatedContent = mAccumulatedContent + content
		  
		  // Update the UI with the new chunk.
		  If mChat <> Nil Then
		    mChat.AppendToAssistantMessage(content)
		  End If
		  
		  #Pragma Unused isComplete
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E2074686520656E746972652073747265616D20697320636F6D706C65746520776974682066696E616C206D657461646174612E
		Sub OnStreamComplete(usage As LLMUsageStats, model As String)
		  /// Called when the entire stream is complete with final metadata.
		  /// - usage: Token usage statistics for the request.
		  /// - model: The model name that generated the response.
		  
		  // Finalise the assistant message in the UI.
		  If mChat <> Nil Then
		    mChat.FinalizeAssistantMessage
		    
		    // Display token usage metadata in the UI footer.
		    If usage <> Nil Then
		      mChat.DisplayTokenUsage(usage)
		    End If
		    
		    // Trigger persistence of the assistant message.
		    mChat.HandleStreamComplete(mAccumulatedContent, mAccumulatedThinking)
		  End If
		  
		  // Log usage stats if available.
		  If usage <> Nil Then
		    System.DebugLog("ChatStreamHandler: Stream complete. Model: " + model + _
		    ", Prompt tokens: " + Str(usage.PromptTokens) + _
		    ", Response tokens: " + Str(usage.ResponseTokens))
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20616E206572726F72206F636375727320647572696E672073747265616D696E672E
		Sub OnStreamError(errorMessage As String)
		  /// Called when an error occurs during streaming.
		  /// - errorMessage: Description of the error.
		  
		  System.DebugLog("ChatStreamHandler.OnStreamError: " + errorMessage)
		  
		  If mChat <> Nil Then
		    mChat.HandleStreamError(errorMessage)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468652073747265616D2077617320636163656C6C6564206279207468652075736572206265666F726520636F6D706C6574696F6E2E
		Sub OnStreamStopped()
		  /// Called when the stream was cancelled by the user before completion.
		  
		  System.DebugLog("ChatStreamHandler.OnStreamStopped: Stream cancelled by user")
		  
		  If mChat <> Nil Then
		    mChat.HandleStreamStopped
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468696E6B696E672F726561736F6E696E6720636F6E74656E7420697320726563656976656420647572696E672073747265616D696E672E
		Sub OnThinkingChunk(thinkingContent As String)
		  /// Called when thinking/reasoning content is received during streaming.
		  /// - thinkingContent: The thinking text chunk received.
		  
		  // Accumulate thinking content.
		  mAccumulatedThinking = mAccumulatedThinking + thinkingContent
		  
		  // Update the UI with the thinking chunk.
		  If mChat <> Nil Then
		    mChat.AppendToThinkingBlock(thinkingContent)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20746865206D6F64656C207265717565737473206F6E65206F72206D6F726520746F6F6C2063616C6C732E
		Sub OnToolCallsReceived(toolCalls() As LLMToolCall)
		  /// Called when the model requests one or more tool calls.
		  /// - toolCalls: Array of tool calls requested by the model.
		  
		  If mChat <> Nil Then
		    mChat.HandleToolCalls(toolCalls)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657365747320746865206163636506D756C617465642073746174652E2043616C6C207468697320616674657220636F6D706C6574696E672061206D6573736167652065786368616E676
		Sub Reset()
		  /// Resets the accumulated state.
		  /// Call this after completing a message exchange.
		  
		  mAccumulatedContent = ""
		  mAccumulatedThinking = ""
		  
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		ChatStreamHandler implements LLMStreamDelegate to handle streaming responses
		from LLM providers. It accumulates content and thinking chunks and updates
		the WinChat UI in real-time.
		
		This class acts as the bridge between the LLMKit streaming infrastructure
		and the WinChat user interface.
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C6174656420636F6E74656E742066726F6D207468652073747265616D2E
		Private mAccumulatedContent As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 416363756D756C61746564207468696E6B696E672F726561736F6E696E6720636F6E74656E742E
		Private mAccumulatedThinking As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5765616B207265666572656E636520746F207468652057696E4368617420696E7374616E63652E
		Private mChat As WinChat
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
	#tag EndViewBehavior
End Class
#tag EndClass
