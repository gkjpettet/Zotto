#tag Class
Protected Class TitleGenerationHandler
Implements LLMStreamDelegate
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E0A2D20636861743A205468652057696E4368617420696E7374616E636520746F206E6F74696679207768656E207469746C6520697320726561642E0A2D20636F6E76657273617469694F6E49443A205468652064617461626173652049442074682074686520636F6E766572736174696F6E2E
		Sub Constructor(chat As WinChat, conversationID As Integer)
		  /// Constructor.
		  /// - chat: The WinChat instance to notify when title is ready.
		  /// - conversationID: The database ID of the conversation.
		  
		  mChat = chat
		  mConversationID = conversationID
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20636F6E74656E74206368756E6B732061726520726563656976656420647572696E672073747265616D696E672E
		Sub OnContentChunk(content As String, isComplete As Boolean)
		  /// Called when content chunks are received during streaming.
		  /// Accumulates the title text from the LLM.
		  
		  mAccumulatedTitle = mAccumulatedTitle + content
		  
		  #Pragma Unused isComplete
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E2074686520656E746972652073747265616D20697320636F6D706C6574652077697468207469746C652067656E657261746564642E
		Sub OnStreamComplete(usage As LLMUsageStats, model As String)
		  /// Called when the stream is complete with title generated.
		  /// Cleans up and saves the title to the database, then notifies WinChat.
		  
		  // Clean up the title - remove quotes, trim, limit length.
		  Var title As String = mAccumulatedTitle.Trim
		  title = title.ReplaceAll("""", "")
		  title = title.ReplaceAll("'", "")

		  // Fallback if title is empty after cleanup.
		  If title.Trim = "" Then
		    title = DatabaseManager.DefaultConversationTitle
		  End If

		  // Limit title length to 50 characters.
		  If title.Length > 50 Then
		    title = title.Left(47) + "..."
		  End If
		  
		  // Save to database.
		  If DatabaseManager.UpdateConversationTitle(mConversationID, title) Then
		    // Notify WinChat to update UI.
		    If mChat <> Nil Then
		      mChat.HandleTitleGenerated(title)
		    End If
		  Else
		    LogKit.Warning("TitleGenerationHandler: Failed to save title to database")
		  End If
		  
		  #Pragma Unused usage
		  #Pragma Unused model
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20616E206572726F72206F636375727320647572696E67207469746C652067656E65726174696F6E2E
		Sub OnStreamError(errorMessage As String)
		  /// Called when an error occurs during title generation.
		  /// Not critical - just log and continue.
		  
		  LogKit.Warning("TitleGenerationHandler: Title generation failed: " + errorMessage)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468652073747265616D20776173206361636E656C6C65642E
		Sub OnStreamStopped()
		  /// Called when the stream was cancelled.
		  /// Title generation was interrupted - just log.
		  
		  LogKit.Normal("TitleGenerationHandler: Title generation cancelled")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468696E6B696E6720636F6E74656E7420697320726563656976656420287569676E6F72656420666F72207469746C652067656E65726174696F6E292E
		Sub OnThinkingChunk(thinkingContent As String)
		  /// Called when thinking content is received (ignored for title generation).
		  
		  #Pragma Unused thinkingContent
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20746F6F6C2063616C6C732061726520726563656976656420287568686F756C64206E6F7420686170656E20666F72207469746C652067656E65726174696F6E292E
		Sub OnToolCallsReceived(toolCalls() As LLMToolCall)
		  /// Called when tool calls are received (should not happen for title generation).
		  
		  #Pragma Unused toolCalls
		  
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		TitleGenerationHandler implements LLMStreamDelegate to handle title generation
		requests. After the first user-assistant exchange, WinChat asks the LLM to
		generate a short title for the conversation.
		
		This handler accumulates the generated title and saves it to the database
		when the stream completes.
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C61746564207469746C652074657874202066726F6D20746865204C4C4D2072657370706F6E73652E
		Private mAccumulatedTitle As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5765616B207265666572656E636520746F207468652057696E4368617420696E7374616E63652E
		Private mChat As WinChat
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520646174616261736520494420666F7220746865206C6F6E766572736174696F6E20776520617265206E616D696E672E
		Private mConversationID As Integer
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
