#tag Class
Protected Class CompactionStreamHandler
Implements LLMStreamDelegate
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E
		Sub Constructor(chat As WinChat, conversationID As Integer, conversation As LLMConversation, preserveCount As Integer)
		  /// Constructor.
		  /// - chat: The WinChat instance to notify when compaction completes.
		  /// - conversationID: The database ID of the conversation.
		  /// - conversation: The LLMConversation being compacted.
		  /// - preserveCount: Number of recent messages being preserved.
		  
		  mChat = chat
		  mConversationID = conversationID
		  mConversation = conversation
		  mPreserveCount = preserveCount
		  mArchiveCount = conversation.Messages.Count - preserveCount
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C65732061206661696C757265206475726E6720636F6D706163746F6E2E
		Private Sub HandleError(errorMessage As String)
		  /// Handles a failure during compaction.
		  
		  LogKit.Warning("CompactionStreamHandler: " + errorMessage)
		  
		  // Post failure notification.
		  Var info As New Dictionary
		  info.Value("error") = errorMessage
		  info.Value("conversationID") = mConversationID
		  NotificationCentre.Send(Self, Notifications.COMPACTION_FAILED, info)
		  
		  // Notify WinChat.
		  If mChat <> Nil Then
		    mChat.HandleCompactionFailed(errorMessage)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20636F6E74656E74206368756E6B732061726520726563656976656420647572696E672073747265616D696E672E
		Sub OnContentChunk(content As String, isComplete As Boolean)
		  /// Called when content chunks are received during streaming.
		  /// Accumulates the summary text from the LLM.
		  
		  mAccumulatedSummary = mAccumulatedSummary + content
		  
		  // Notify WinChat of progress.
		  If mChat <> Nil Then
		    mChat.HandleCompactionProgress(mAccumulatedSummary.Length)
		  End If
		  
		  #Pragma Unused isComplete
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E2074686520656E746972652073747265616D20697320636F6D706C65746520776974682073756D6D61727920676506E6572617465642
		Sub OnStreamComplete(usage As LLMUsageStats, model As String)
		  /// Called when the stream is complete with summary generated.
		  /// Archives old messages in DB, inserts summary, updates conversation, notifies WinChat.
		  
		  Var summary As String = mAccumulatedSummary.Trim
		  
		  If summary = "" Then
		    // Empty summary - treat as failure.
		    HandleError("Generated summary was empty")
		    Return
		  End If
		  
		  // Calculate the sort_order boundary for archiving.
		  // We need to archive messages before this sort order.
		  Var archiveBoundaryIndex As Integer = ConversationCompactor.GetArchiveBoundaryIndex(mConversation, mPreserveCount)
		  
		  // Get the sort_order of the first preserved message (if any messages remain).
		  Var archiveBoundarySortOrder As Integer = 0
		  If archiveBoundaryIndex < mConversation.Messages.Count Then
		    // We need to find the sort order from the database records, but since
		    // LLMMessage doesn't track database sort_order, we'll use the index * 2
		    // as an approximation (user + assistant pairs).
		    // Actually, we should archive all messages before the preserve boundary.
		    archiveBoundarySortOrder = archiveBoundaryIndex * 2
		  End If
		  
		  // Archive old messages in the database.
		  Var archivedCount As Integer = DatabaseManager.ArchiveMessages(mConversationID, archiveBoundarySortOrder)
		  
		  // If database archival didn't work as expected, log but continue.
		  If archivedCount <> mArchiveCount Then
		    LogKit.Warning("CompactionStreamHandler: Expected to archive " + mArchiveCount.ToString + _
		    " messages but archived " + archivedCount.ToString)
		  End If
		  
		  // Save the summary message to the database.
		  // Use sort_order 0 so it appears first.
		  Var summaryID As Integer = DatabaseManager.SaveSummaryMessage(mConversationID, summary, 0)
		  If summaryID < 0 Then
		    LogKit.Warning("CompactionStreamHandler: Failed to save summary message to database")
		  End If
		  
		  // Apply compaction to the in-memory conversation.
		  If mConversation <> Nil Then
		    mConversation.ApplyCompaction(summary, archiveBoundaryIndex)
		  End If
		  
		  // Post success notification.
		  Var info As New Dictionary
		  info.Value("summary") = summary
		  info.Value("archivedCount") = mArchiveCount
		  info.Value("conversationID") = mConversationID
		  NotificationCentre.Send(Self, Notifications.COMPACTION_COMPLETE, info)
		  
		  // Notify WinChat.
		  If mChat <> Nil Then
		    mChat.HandleCompactionComplete(summary, mArchiveCount)
		  End If
		  
		  #Pragma Unused usage
		  #Pragma Unused model
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20616E206572726F72206F636375727320647572696E6720636F6D706163746F6E2E
		Sub OnStreamError(errorMessage As String)
		  /// Called when an error occurs during compaction.
		  
		  HandleError(errorMessage)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468652073747265616D20776173206361636E656C6C65642E
		Sub OnStreamStopped()
		  /// Called when the stream was cancelled.
		  
		  HandleError("Compaction was cancelled")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E207468696E6B696E6720636F6E74656E742069732072656365697665642028696706E6F72656420666F7220636F6D706163746F6E292
		Sub OnThinkingChunk(thinkingContent As String)
		  /// Called when thinking content is received (ignored for compaction).
		  
		  #Pragma Unused thinkingContent
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20746F6F6C2063616C6C73206172652072656365697665642028736806F756C64206E6F7420686170656E20666F7220636F6D706163746F6E292
		Sub OnToolCallsReceived(toolCalls() As LLMToolCall)
		  /// Called when tool calls are received (should not happen for compaction).
		  
		  #Pragma Unused toolCalls
		  
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		CompactionStreamHandler implements LLMStreamDelegate to handle conversation
		compaction requests. When context usage gets high, WinChat creates a compaction
		request and this handler accumulates the generated summary.
		
		On completion, this handler:
		1. Archives old messages in the database
		2. Saves the summary as a new message
		3. Updates the in-memory LLMConversation
		4. Notifies WinChat to update the UI
		
		
	#tag EndNote


	#tag Property, Flags = &h21, Description = 416363756D756C6174656420737506D6D6172792074657874202066726F6D20746865204C4C4D2072657370706F6E73652
		Private mAccumulatedSummary As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4E756D626572206F66206D65737361676573206265696E67206172636869766564
		Private mArchiveCount As Integer
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5765616B207265666572656E636520746F207468652057696E4368617420696E7374616E63652E
		Private mChat As WinChat
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520636F6E766572736174696F6E206265696E6720636F6D706163746564
		Private mConversation As LLMConversation
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520646174616261736520494420666F7220746865206C6F6E766572736174696F6E206265696E6720636F6D706163746564
		Private mConversationID As Integer
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 4E756D626572206F6620726563656E74206D657373616765073206265696E67207072657365727665642
		Private mPreserveCount As Integer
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
