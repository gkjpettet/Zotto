#tag DesktopWindow
Begin DesktopWindow WinChat Implements NotificationListener
   Backdrop        =   0
   BackgroundColor =   &cFFFFFF
   Composite       =   False
   DefaultLocation =   2
   FullScreen      =   False
   HasBackgroundColor=   False
   HasCloseButton  =   True
   HasFullScreenButton=   False
   HasMaximizeButton=   True
   HasMinimizeButton=   True
   HasTitleBar     =   True
   Height          =   680
   ImplicitInstance=   False
   MacProcID       =   0
   MaximumHeight   =   32000
   MaximumWidth    =   32000
   MenuBar         =   341952511
   MenuBarVisible  =   False
   MinimumHeight   =   64
   MinimumWidth    =   64
   Resizeable      =   True
   Title           =   "Zotto"
   Type            =   0
   Visible         =   True
   Width           =   1200
   Begin DesktopHTMLViewer ConversationViewer
      AutoDeactivate  =   True
      Enabled         =   True
      Height          =   681
      Index           =   -2147483648
      InitialParent   =   ""
      Left            =   0
      LockBottom      =   True
      LockedInPosition=   False
      LockLeft        =   True
      LockRight       =   True
      LockTop         =   True
      Renderer        =   0
      Scope           =   2
      TabIndex        =   0
      TabPanelIndex   =   0
      TabStop         =   True
      Tooltip         =   ""
      Top             =   0
      Visible         =   True
      Width           =   1200
   End
End
#tag EndDesktopWindow

#tag WindowCode
	#tag Event
		Sub Closing()
		  /// Cleans up resources when the window is closed.
		  ///
		  /// Cancels any active streaming connection to prevent orphaned requests
		  /// and removes any pending timer handlers.
		  ///
		  /// On Windows and Linux, also quits the application since there's no way
		  /// to reopen the window without relaunching. On macOS, the app stays running
		  /// and can be reopened via Dock click.
		  
		  // Unregister from notifications.
		  Self.StopListening
		  
		  // Cancel any active streaming connection.
		  If mIsStreaming And mClient <> Nil And mStreamHandler <> Nil Then
		    mClient.CancelForDelegate(mStreamHandler)
		  End If
		  
		  // Clean up the connection check timer if it's still running.
		  If mConnectionCheckTimer <> Nil Then
		    RemoveHandler mConnectionCheckTimer.Action, AddressOf ConnectionCheckTimerAction
		    mConnectionCheckTimer = Nil
		  End If
		  
		  // On Windows and Linux, quit the app when the main window closes.
		  #If TargetWindows Or TargetLinux Then
		    Quit
		  #EndIf
		  
		End Sub
	#tag EndEvent

	#tag Event
		Sub Opening()
		  /// Initialises the chat window.
		  ///
		  /// Gets the default provider from preferences, creates the appropriate LLM client,
		  /// and loads the chat HTML template. Connection verification is deferred to happen
		  /// asynchronously after the window is displayed.
		  ///
		  /// If provider/client creation fails, the window stays open in a "disconnected" state
		  /// with an error message in the input placeholder. The user can then configure
		  /// settings and the window will attempt to reconnect when settings change.
		  
		  Me.Top = 70
		  
		  // Get the default provider from settings.
		  mProvider = LLMClientFactory.GetDefaultProvider
		  
		  If mProvider = Nil Then
		    // No providers configured - set error state but continue loading.
		    mHasValidProvider = False
		    If App.Preferences.HasLaunchedBefore Then
		      mConnectionError = "No provider configured. Open Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,) to configure."
		    Else
		      mConnectionError = "Welcome to Zotto! Configure a provider in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,) to get started."
		    End If
		  Else
		    // Store the model name.
		    mModelName = mProvider.DefaultModel
		    
		    // Create the LLM client for this provider.
		    mClient = LLMClientFactory.CreateClient(mProvider)
		    
		    If mClient = Nil Then
		      // Failed to create client - likely missing API key for cloud providers.
		      mHasValidProvider = False
		      Select Case mProvider.Name.Lowercase
		      Case "anthropic", "claude", "openai", "gemini", "google"
		        mConnectionError = "API key missing for " + mProvider.Name + ". Configure in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		      Else
		        mConnectionError = "Failed to create client for " + mProvider.Name + ". Check Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		      End Select
		    Else
		      // Client created successfully - will verify connection after HTML loads.
		      mHasValidProvider = True
		    End If
		  End If
		  
		  // Set initial title.
		  Self.Title = "Zotto"
		  
		  // Load the chat HTML template.
		  // The connection check will happen asynchronously after the HTML loads (if we have a valid provider).
		  // RefreshConversationsList is called in DocumentComplete after HTML is ready.
		  LoadChatTemplate
		  
		  // Register for notifications.
		  Self.ListenForKey(Notifications.THEME_CHANGED)
		  Self.ListenForKey(Notifications.MODEL_CHANGED)
		  Self.ListenForKey(Notifications.IDE_CONNECTED)
		  Self.ListenForKey(Notifications.IDE_DISCONNECTED)
		  Self.ListenForKey(Notifications.IDE_ERROR)
		  Self.ListenForKey(Notifications.IDE_PROJECT_SELECTED)
		  Self.ListenForKey(Notifications.CONTEXT_WARNING)
		  
		End Sub
	#tag EndEvent


	#tag MenuHandler
		Function EditFind() As Boolean Handles EditFind.Action
		  /// Opens the find bar in the conversation.
		  
		  ConversationViewer.ExecuteJavaScript("showFindBar();")
		  Return True
		  
		End Function
	#tag EndMenuHandler

	#tag MenuHandler
		Function FileClose() As Boolean Handles FileClose.Action
		  /// Closes this window when Cmd-W is pressed.
		  
		  Self.Close
		  Return True
		  
		End Function
	#tag EndMenuHandler


	#tag Method, Flags = &h0, Description = 417070656E647320616E20617373697374616E74206D65737361676520636F6E74656E74206368756E6B20746F2074686520554920647572696E672073747265616D696E672E
		Sub AppendToAssistantMessage(chunk As String)
		  /// Appends an assistant message content chunk to the UI during streaming.
		  /// - chunk: The text chunk to append.
		  
		  Var escapedChunk As String = EscapeJSString(chunk)
		  ConversationViewer.ExecuteJavaScript("appendToAssistantMessage('" + escapedChunk + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 417070656E6473206120F7468696E6B696E6720636F6E74656E74206368756E6B20746F207468652055492064757210696E672073747265616D696E672
		Sub AppendToThinkingBlock(chunk As String)
		  /// Appends a thinking content chunk to the UI during streaming.
		  /// - chunk: The thinking text chunk to append.
		  
		  Var escapedChunk As String = EscapeJSString(chunk)
		  ConversationViewer.ExecuteJavaScript("appendToThinkingBlock('" + escapedChunk + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 537461727473206173796E6368726F6E6F757320636F6E6E656374696F6E20766572696669636174696F6E207573696E672061207469C6D657220746F2061766F696420626C6F636B696E67207468652055492
		Private Sub CheckConnectionAsync()
		  /// Starts asynchronous connection verification using a timer to avoid blocking the UI.
		  ///
		  /// This method is called after the HTML template has loaded. It creates a timer
		  /// that will perform the connection check on the next event loop iteration,
		  /// allowing the window to display first.
		  
		  // Create and configure the timer.
		  mConnectionCheckTimer = New Timer
		  mConnectionCheckTimer.Period = 100 // Short delay to let UI update.
		  mConnectionCheckTimer.RunMode = Timer.RunModes.Single
		  
		  // Add the handler.
		  AddHandler mConnectionCheckTimer.Action, AddressOf ConnectionCheckTimerAction
		  
		  // Start the timer.
		  mConnectionCheckTimer.Enabled = True
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436865636B73206966207377697463686696E6720746F2061206E65772070726F6A6563742073686F756C642073686F7720612077617261696E6
		Private Sub CheckProjectSwitch(projectIndex As Integer)
		  /// Checks if switching to a new project should show a warning.
		  ///
		  /// If the conversation has messages and was started with a different project,
		  /// shows a warning dialog. Otherwise, proceeds with the switch.
		  ///
		  /// @param projectIndex The 0-based index of the project to switch to.
		  
		  // Ensure IDEClient is available and connected.
		  If App.IDEClient = Nil Or App.IDEClient.CurrentState <> IDEConnectionState.Connected Then
		    Return
		  End If
		  
		  // Find the target project.
		  Var targetProject As IDEProject = Nil
		  For Each proj As IDEProject In App.IDEClient.OpenProjects
		    If proj.Index = projectIndex Then
		      targetProject = proj
		      Exit
		    End If
		  Next proj
		  
		  If targetProject = Nil Then Return
		  
		  // If selecting the already-selected project, just proceed (no-op).
		  If targetProject.IsSelected Then
		    SelectIDEProject(projectIndex)
		    Return
		  End If
		  
		  // If selecting the original project for this conversation, allow without warning.
		  // This handles the case where the user is reconnecting to the correct project.
		  // Compare both path and name to handle any path format differences.
		  If targetProject.ShellPath = mOriginalProjectPath Or targetProject.DisplayName = mOriginalProjectName Then
		    SelectIDEProject(projectIndex)
		    Return
		  End If
		  
		  // If conversation has no messages yet (unsaved), allow switch without warning.
		  If mConversationDBID = -1 Then
		    SelectIDEProject(projectIndex)
		    Return
		  End If
		  
		  // If no original project was set (conversation started without IDE), allow switch.
		  If mOriginalProjectPath = "" Then
		    SelectIDEProject(projectIndex)
		    Return
		  End If
		  
		  // Show warning dialog.
		  Var escapedName As String = EscapeJSString(mOriginalProjectName)
		  ConversationViewer.ExecuteJavaScript("showProjectSwitchDialog('" + escapedName + "', " + Str(projectIndex) + ");")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657220666F722074686520636F6E6E656374696F6E20636865636B2074696D65722E20506572666F726D732074686520636F6E6E656374696F6E20636865636B20616E6420757064617465732074686520554920616363C6F7264696E676C792
		Private Sub ConnectionCheckTimerAction(sender As Timer)
		  /// Handler for the connection check timer. Performs the connection check
		  /// and updates the UI accordingly.
		  ///
		  /// @param sender The timer that triggered this event.
		  
		  #Pragma Unused sender
		  
		  // Clean up the timer.
		  If mConnectionCheckTimer <> Nil Then
		    RemoveHandler mConnectionCheckTimer.Action, AddressOf ConnectionCheckTimerAction
		    mConnectionCheckTimer = Nil
		  End If
		  
		  // Verify we can connect to the provider.
		  Var canConnect As Boolean = False
		  Try
		    canConnect = mClient.CanConnect
		  Catch e As RuntimeException
		    // Connection attempt threw an exception - treat as unable to connect.
		    canConnect = False
		  End Try
		  
		  If canConnect Then
		    // Connection succeeded - enable the UI.
		    EnableChatUI
		  Else
		    // Connection failed.
		    HandleConnectionFailure
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 417474656D70747320746F20636F6E6E65637420746F2074686520586F6A6F2049444520776865C6E207265717565737465642066726F6D2074686520554
		Private Sub ConnectToIDEFromUI()
		  /// Attempts to connect to the Xojo IDE when requested from the UI.
		  ///
		  /// Called when the user clicks the "Connect to IDE" button in the sidebar popup.
		  /// Updates the UI status indicator after the connection attempt.
		  
		  // Attempt connection via the App method.
		  Call App.ConnectToIDE()
		  
		  // Update the IDE status indicator to reflect the new state.
		  UpdateIDEStatusIndicator
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4372656174657320746865204C4C4D436F6E766572736174696F6E20696E7374616E636520666F72207468697320636861742073657373696F6E2E
		Private Sub CreateConversation()
		  /// Creates the LLMConversation instance for this chat session.
		  ///
		  /// Initialises the conversation with the appropriate provider client
		  /// and adds any enabled tools from the MCP registry.
		  
		  // Create conversation based on provider type.
		  // Wrap in try-catch to handle network errors when the provider is unavailable
		  // (e.g., Ollama not running). The LLMConversation constructor calls LoadModelDetails
		  // which makes network requests that can throw NetworkException.
		  Try
		    Select Case mProvider.Name.Lowercase
		    Case "anthropic", "claude"
		      mConversation = New LLMConversation(mModelName, ClaudeClient(mClient))
		      
		    Case "openai"
		      mConversation = New LLMConversation(mModelName, OpenAIClient(mClient))
		      
		    Case "gemini", "google"
		      mConversation = New LLMConversation(mModelName, GeminiClient(mClient))
		      
		    Case "ollama"
		      mConversation = New LLMConversation(mModelName, OllamaClient(mClient))
		      
		    Case "lm studio", "lmstudio"
		      mConversation = New LLMConversation(mModelName, LMStudioClient(mClient))
		      
		    Else
		      // Default to treating unknown providers as OpenAI-compatible.
		      System.DebugLog("WinChat.CreateConversation: Unknown provider '" + mProvider.Name + "', trying OpenAI")
		      mConversation = New LLMConversation(mModelName, OpenAIClient(mClient))
		    End Select
		    
		  Catch e As RuntimeException
		    // Handle network errors (e.g., provider not running).
		    LogKit.Error("WinChat.CreateConversation: Failed to create conversation - " + e.Message)
		    ConversationViewer.ExecuteJavaScript("showStreamError('Unable to connect to " + EscapeJSString(mProvider.Name) + ". Please check that the provider is running or change provider in Settings.');")
		    Return
		  End Try
		  
		  // Apply max context length cap from provider settings.
		  If mProvider.MaxContextLength > 0 Then
		    mConversation.MaxAllowedContextLength = mProvider.MaxContextLength
		    // Re-apply the cap since LoadModelDetails already ran in the constructor.
		    If mConversation.ContextLength > mProvider.MaxContextLength Then
		      mConversation.ContextLength = mProvider.MaxContextLength
		    End If
		  End If
		  
		  // Add enabled tools from MCP registry.
		  For Each tool As LLMTool In MCPRegistry.AvailableTools
		    mConversation.AddTool(tool)
		  Next tool
		  
		  // Set the system prompt based on user preferences.
		  // Guard against IDEClient being Nil (user may have skipped IDE connection or IDE not installed).
		  Var ideConnected As Boolean = (App.IDEClient <> Nil And App.IDEClient.IsConnected)
		  Var selectedProjectName As String = ""
		  If ideConnected And App.IDEClient.SelectedProject <> Nil Then
		    selectedProjectName = App.IDEClient.SelectedProject.DisplayName
		  End If
		  mConversation.SystemPrompt = App.Preferences.BuildSystemPrompt(selectedProjectName, ideConnected)
		  
		  // Create database record if this is a new conversation.
		  If mConversationDBID <= 0 Then
		    // Build tools config JSON.
		    Var toolsConfig As String = ""
		    If MCPRegistry.AvailableTools.Count > 0 Then
		      Var toolsJSON As New JSONItem("[]")
		      For Each tool As LLMTool In MCPRegistry.AvailableTools
		        toolsJSON.Add(tool.Name)
		      Next tool
		      toolsConfig = toolsJSON.ToString
		    End If
		    
		    // Get project info if available (from IDE integration).
		    Var projectPath As String = ""
		    Var projectName As String = ""
		    If App.IDEClient <> Nil And App.IDEClient.CurrentState = IDEConnectionState.Connected Then
		      If App.IDEClient.SelectedProject <> Nil Then
		        projectPath = App.IDEClient.SelectedProject.ShellPath
		        projectName = App.IDEClient.SelectedProject.DisplayName
		      End If
		    End If
		    
		    // Track the original project for this conversation.
		    mOriginalProjectPath = projectPath
		    mOriginalProjectName = projectName
		    
		    mConversationDBID = DatabaseManager.CreateConversation( _
		    mModelName, _
		    mProvider.Name, _
		    mConversation.Temperature, _
		    toolsConfig, _
		    projectPath, _
		    projectName)
		    
		    If mConversationDBID > 0 Then
		      mNextSortOrder = 0
		      mNeedsTitleGeneration = True
		      mMessageCount = 0
		      System.DebugLog("WinChat.CreateConversation: Created conversation with ID " + Str(mConversationDBID))
		      
		      // Add the new conversation to the sidebar.
		      Var now As DateTime = DateTime.Now
		      Var displayTitle As String = DatabaseManager.DefaultConversationTitle(now)
		      Var updatedAt As String = now.ToString("yyyy-MM-dd HH:mm")
		      ConversationViewer.ExecuteJavaScript("prependConversation(" + mConversationDBID.ToString + ", """ + EscapeJSString(displayTitle) + """, """ + updatedAt + """);")
		      ConversationViewer.ExecuteJavaScript("selectConversation(" + mConversationDBID.ToString + ");")
		    Else
		      LogKit.Warning("WinChat.CreateConversation: Failed to create conversation in database")
		    End If
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 44656C6574657320612063EFBFBDEFBFBD5727361746EFBFBDEFBFBDEFBFBD6726EFBFBDEFBFBD46EFBFBD520646174616261736520616EFBFBD0736EFBFBD46562617
		Private Sub DeleteConversation(conversationID As Integer)
		  /// Deletes a conversation from the database and removes it from the sidebar.
		  /// - conversationID: The ID of the conversation to delete.
		  
		  // Soft-delete from database.
		  Call DatabaseManager.SoftDeleteConversation(conversationID)
		  
		  // Remove from JavaScript sidebar.
		  ConversationViewer.ExecuteJavaScript("removeConversation(" + conversationID.ToString + ");")
		  
		  // If deleting the current conversation, start a new one.
		  If conversationID = mConversationDBID Then
		    StartNewConversation
		  End If
		  
		  // Refresh the sidebar after the conversation list changes.
		  RefreshConversationsList
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 44656C6574657320206D756C7469706C65D636F6E76657273617469EFBFBD6E7366726F6D207468652064617461626173652
		Private Sub DeleteConversations(idsJson As String)
		  /// Deletes multiple conversations from the database.
		  /// - idsJson: A JSON array of conversation IDs to delete.
		  
		  // Parse the JSON array.
		  Try
		    Var json As New JSONItem(idsJson)
		    If Not json.IsArray Then Return
		    
		    // Track if we need to start a new conversation.
		    Var needsNewConversation As Boolean = False
		    
		    // Delete each conversation.
		    For i As Integer = 0 To json.Count - 1
		      Var conversationID As Integer = json.ValueAt(i).IntegerValue
		      
		      // Soft-delete from database.
		      Call DatabaseManager.SoftDeleteConversation(conversationID)
		      
		      // Remove from JavaScript sidebar.
		      ConversationViewer.ExecuteJavaScript("removeConversation(" + conversationID.ToString + ");")
		      
		      // Check if we're deleting the current conversation.
		      If conversationID = mConversationDBID Then
		        needsNewConversation = True
		      End If
		    Next
		    
		    // If we deleted the current conversation, start a new one.
		    If needsNewConversation Then
		      StartNewConversation
		    End If
		    
		    // Refresh the sidebar after the conversation list changes.
		    RefreshConversationsList
		    
		  Catch e As JSONException
		    LogKit.Error("WinChat.DeleteConversations: Invalid JSON - " + e.Message)
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 44697361626C6573207468652063686174205549206164206469736C747320616E206572726F72206D6573736167652077686E2070726F766964657220636F6E6E656374696F6E206661696C732E
		Private Sub DisableChatUI(errorMessage As String)
		  /// Disables the chat UI and shows an error message.
		  /// Called when provider connection fails.
		  ///
		  /// @param errorMessage The error message to display in the input placeholder.
		  
		  mHasValidProvider = False
		  mConnectionError = errorMessage
		  
		  // Disable input and show error in placeholder.
		  // Use setDisconnectedMode instead of setInputEnabled to show "Disconnected" rather than "Stop".
		  ConversationViewer.ExecuteJavaScript("setDisconnectedMode(true);")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('" + EscapeJSString(errorMessage) + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 446973636F6E6E656374732066726F6D2074686520586F6A6F20494445207768656E207265717565737465642066726F6D2074686520554922
		Private Sub DisconnectFromIDEFromUI()
		  /// Disconnects from the Xojo IDE when requested from the UI.
		  ///
		  /// Called when the user clicks the "Disconnect IDE" button in the sidebar popup.
		  /// Updates the UI status indicator after disconnecting.
		  
		  // Disconnect via the App's IDEClient.
		  If App.IDEClient <> Nil Then
		    App.IDEClient.Disconnect
		  End If
		  
		  // Clear the parsed project reference.
		  App.ParsedProject = Nil
		  
		  // Update the IDE status indicator to reflect the disconnected state.
		  UpdateIDEStatusIndicator
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 446973706C61797320746F6B656E20757361676520286D6574616461746120696E207468652055492E
		Sub DisplayTokenUsage(usage As LLMUsageStats)
		  /// Displays token usage metadata in the UI footer.
		  /// - usage: The usage statistics from the completed stream.
		  
		  If mConversation = Nil Then Return
		  
		  // Update the conversation's usage estimates with the latest data.
		  mConversation.UpdateUsageEstimates(usage)
		  
		  // Get cumulative context usage and limit from conversation.
		  Var tokensUsed As Integer = mConversation.EstimatedContextUsage
		  Var contextLimit As Integer = mConversation.ContextLength
		  Var tokensPerSecond As Double = usage.TokensPerSecond
		  
		  // Build and execute JavaScript call.
		  Var js As String = "displayTokenUsage(" + _
		  Str(tokensUsed) + ", " + _
		  Str(contextLimit) + ", " + _
		  Str(tokensPerSecond) + ");"
		  
		  ConversationViewer.ExecuteJavaScript(js)
		  
		  // Check if context usage is high and show warning if needed.
		  // Only check if not already compacting.
		  If Not mIsCompacting Then
		    ConversationCompactor.CheckContextUsage(mConversation)
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 456E61626C65732074686520636861742055492061667465722073756363657373667566206C4C4D20636F6E6E656374696F6E2E
		Private Sub EnableChatUI()
		  /// Enables the chat UI after successful LLM connection.
		  ///
		  /// Updates the window title and enables the input field via JavaScript.
		  
		  mHasValidProvider = True
		  mConnectionError = ""
		  
		  // Mark first successful launch if not already done.
		  If Not App.Preferences.HasLaunchedBefore Then
		    App.Preferences.HasLaunchedBefore = True
		  End If
		  
		  // Enable the input field and update placeholder via JavaScript.
		  ConversationViewer.ExecuteJavaScript("setInputEnabled(true);")
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 45736361706573206120737472696E6720666F7220736166652075736520617320612004A61766153637269707420737472696E67206C69746572616C2
		Private Function EscapeJSString(s As String) As String
		  /// Escapes a string for safe use as a JavaScript string literal.
		  /// - s: The string to escape.
		  /// Returns the escaped string.
		  
		  // Escape backslashes first (must be first to avoid double-escaping).
		  Var result As String = s.ReplaceAll("\", "\\")
		  
		  // Escape single quotes.
		  result = result.ReplaceAll("'", "\'")
		  
		  // Escape newlines and carriage returns.
		  result = result.ReplaceAll(Chr(10), "\n")
		  result = result.ReplaceAll(Chr(13), "\r")
		  
		  // Escape tabs.
		  result = result.ReplaceAll(Chr(9), "\t")
		  
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 457874726163747320612073206E69707065742066726F6D2074657874206172726F756E64206120736561726368207465726D2E
		Private Function ExtractSnippet(text As String, query As String, maxLength As Integer = 80) As String
		  /// Extracts a snippet from text around a search term.
		  /// Returns a portion of the text centered on the first occurrence of the query,
		  /// with ellipsis added if truncated.
		  ///
		  /// @param text The full text to extract from.
		  /// @param query The search term to center the snippet around.
		  /// @param maxLength Maximum length of the returned snippet.
		  /// @return A snippet of text around the search term.
		  
		  If text.Trim = "" Or query.Trim = "" Then Return ""
		  
		  // Clean up the text - remove newlines and extra whitespace.
		  Var cleanText As String = text.ReplaceAll(Chr(10), " ").ReplaceAll(Chr(13), " ")
		  While cleanText.IndexOf("  ") >= 0
		    cleanText = cleanText.ReplaceAll("  ", " ")
		  Wend
		  cleanText = cleanText.Trim
		  
		  // Find the position of the query (case-insensitive).
		  Var matchPos As Integer = cleanText.IndexOf(query, ComparisonOptions.CaseInsensitive)
		  If matchPos < 0 Then
		    // Query not found, return beginning of text.
		    If cleanText.Length <= maxLength Then
		      Return cleanText
		    Else
		      Return cleanText.Left(maxLength - 3) + "..."
		    End If
		  End If
		  
		  // Calculate snippet boundaries centered on the match.
		  Var halfLength As Integer = (maxLength - query.Length) / 2
		  Var startPos As Integer = Max(0, matchPos - halfLength)
		  Var endPos As Integer = Min(cleanText.Length, matchPos + query.Length + halfLength)
		  
		  // Extract the snippet.
		  Var snippet As String = cleanText.Middle(startPos, endPos - startPos)
		  
		  // Add ellipsis if truncated.
		  If startPos > 0 Then
		    snippet = "..." + snippet
		  End If
		  If endPos < cleanText.Length Then
		    snippet = snippet + "..."
		  End If
		  
		  Return snippet
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 46696E616C69736573207468652063757272656E74206173736973746174206D65737361676520616674657220737265616D696E6720636F6D706C657465732E
		Sub FinalizeAssistantMessage()
		  /// Finalises the current assistant message after streaming completes.
		  
		  ConversationViewer.ExecuteJavaScript("finalizeAssistantMessage();")
		  
		  // Re-enable input.
		  ConversationViewer.ExecuteJavaScript("setInputEnabled(true);")
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		  
		  // Mark streaming as complete.
		  mIsStreaming = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 47656E657261746573206120636F6E766572736174696F6E207469746C65207573696E6720746865204C4C4D20616674657220746865206669727374206578636861676E652E
		Private Sub GenerateConversationTitle()
		  /// Generates a conversation title using the LLM after the first exchange.
		  /// Creates a lightweight request asking the model for a 3-6 word title.
		  
		  If mConversation = Nil Or mConversationDBID <= 0 Then Return
		  
		  // Build a summary of the first exchange for title generation.
		  Var userMessage As String = ""
		  Var assistantResponse As String = ""
		  
		  For Each msg As LLMMessage In mConversation.Messages
		    If msg.Role = "user" And userMessage = "" Then
		      userMessage = msg.Content
		    ElseIf msg.Role = "assistant" And assistantResponse = "" Then
		      assistantResponse = msg.Content
		    End If
		    If userMessage <> "" And assistantResponse <> "" Then Exit
		  Next msg
		  
		  If userMessage = "" Then Return
		  
		  // Create a separate conversation for title generation.
		  Var titleConv As LLMConversation
		  
		  // Use the same provider/client as the main conversation.
		  Select Case mProvider.Name.Lowercase
		  Case "anthropic", "claude"
		    titleConv = New LLMConversation(mModelName, ClaudeClient(mClient))
		  Case "openai"
		    titleConv = New LLMConversation(mModelName, OpenAIClient(mClient))
		  Case "gemini", "google"
		    titleConv = New LLMConversation(mModelName, GeminiClient(mClient))
		  Case "ollama"
		    titleConv = New LLMConversation(mModelName, OllamaClient(mClient))
		  Case "lm studio", "lmstudio"
		    titleConv = New LLMConversation(mModelName, LMStudioClient(mClient))
		  Else
		    titleConv = New LLMConversation(mModelName, OpenAIClient(mClient))
		  End Select
		  
		  // Configure for short response.
		  titleConv.MaxTokens = 50
		  titleConv.EnableThinking = False
		  
		  // Set system prompt for title generation.
		  titleConv.SystemPrompt = "Generate a very short title (3-6 words) for a conversation. " + _
		  "Respond with ONLY the title text, no quotes, no punctuation, no explanation."
		  
		  // Build the prompt with conversation context.
		  Var prompt As String = "User message: " + userMessage.Left(500)
		  If assistantResponse <> "" Then
		    prompt = prompt + EndOfLine + "Assistant response: " + assistantResponse.Left(500)
		  End If
		  
		  titleConv.AddUserMessage(prompt)
		  
		  // Create the title handler and send.
		  Var titleHandler As New TitleGenerationHandler(Self, mConversationDBID)
		  titleConv.Send(titleHandler)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573207468652F636F6D7061637420736C617368206F6D6D616E642E
		Private Sub HandleCompactCommand()
		  /// Handles the /compact slash command.
		  /// Checks if compaction is possible and either starts it or shows an error.
		  
		  // Can't compact if no conversation exists.
		  If mConversation = Nil Or mConversation.Messages.Count = 0 Then
		    ShowSystemNotice("Nothing to compact - no messages in conversation.")
		    Return
		  End If
		  
		  // Can't compact if already compacting or streaming.
		  If mIsCompacting Then
		    ShowSystemNotice("Compaction already in progress.")
		    Return
		  End If
		  
		  If mIsStreaming Then
		    ShowSystemNotice("Cannot compact while waiting for a response.")
		    Return
		  End If
		  
		  // Check if there are enough messages to compact.
		  Var preserveCount As Integer = ConversationCompactor.CountMessagesToPreserve(mConversation)
		  Var messagesToArchive As Integer = mConversation.Messages.Count - preserveCount
		  
		  If messagesToArchive <= 0 Then
		    ShowSystemNotice("Nothing to compact yet." + Chr(10) + _
		    "Have " + mConversation.Messages.Count.ToString + " messages, preserving " + preserveCount.ToString + "." + Chr(10) + _
		    "Need more conversation history before compaction is useful.")
		    Return
		  End If
		  
		  // Show the compaction dialog with current stats (manual trigger).
		  Var usagePercent As Double = ConversationCompactor.GetContextUsagePercent(mConversation)
		  Var usagePercentInt As Integer = Floor(usagePercent * 100)
		  ConversationViewer.ExecuteJavaScript("showCompactionDialog(" + usagePercentInt.ToString + ", " + messagesToArchive.ToString + ", false);")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48610D646C657320636F6D706163746E20636F6D706C6574696F6E2E
		Sub HandleCompactionComplete(summary As String, archivedCount As Integer)
		  /// Handles compaction completion.
		  /// Updates the UI to show the compaction was successful.
		  
		  mIsCompacting = False
		  mCompactionHandler = Nil
		  
		  // Hide progress, show success marker, and re-enable input.
		  Var escapedSummary As String = EscapeJSString(summary)
		  ConversationViewer.ExecuteJavaScript("hideCompactionProgress(); showCompactionMarker('" + escapedSummary + "', " + archivedCount.ToString + "); setCompactionMode(false);")
		  
		  // Update token display - the conversation's EstimatedContextUsage has been reset.
		  // The next LLM response will update the actual usage.
		  ConversationViewer.ExecuteJavaScript("displayTokenUsage(0, " + mConversation.ContextLength.ToString + ", 0);")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C657320636F6D706163746E206661696C7572652E
		Sub HandleCompactionFailed(errorMessage As String)
		  /// Handles compaction failure.
		  /// Shows an error message in the UI.
		  
		  mIsCompacting = False
		  mCompactionHandler = Nil
		  
		  // Hide progress, show error, and re-enable input.
		  Var escapedError As String = EscapeJSString(errorMessage)
		  ConversationViewer.ExecuteJavaScript("hideCompactionProgress(); showStreamError('Compaction failed: " + escapedError + "'); setCompactionMode(false);")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C65206F6D706163746E2070726F67726573732075706461746573
		Sub HandleCompactionProgress(summaryLength As Integer)
		  /// Handles compaction progress updates.
		  /// Updates the UI to show progress.
		  
		  ConversationViewer.ExecuteJavaScript("showCompactionProgress('Summarising... (" + summaryLength.ToString + " chars)');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320636F6E6E656374696F6E206661696C75726520627920646973706C6179696E6720616E206572726F72206D65737361676520696E20746865205549
		Private Sub HandleConnectionFailure()
		  /// Handles connection failure by displaying an error message in the UI.
		  /// The window remains open so the user can update settings and reconnect.
		  
		  Var errorMsg As String
		  
		  // Provide specific guidance based on provider type.
		  Select Case mProvider.Name.Lowercase
		  Case "lm studio", "lmstudio"
		    errorMsg = "LM Studio not running. Start it and load a model, or change provider in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		  Case "ollama"
		    errorMsg = "Ollama not running. Start it, or change provider in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		  Case "anthropic", "claude", "openai", "gemini", "google"
		    errorMsg = "Cannot connect to " + mProvider.Name + ". Check API key and internet in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		  Else
		    errorMsg = "Cannot connect to " + mProvider.Name + ". Check Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		  End Select
		  
		  DisableChatUI(errorMsg)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320746865206F6E74657874207761726E696E67206E6F74696669636174696F6E2E
		Private Sub HandleContextWarning(data As Dictionary)
		  /// Handles the context warning notification.
		  /// Either auto-compacts or shows a warning banner in the UI when context usage is high.
		  
		  If data = Nil Then Return
		  
		  // Don't process if already compacting or streaming.
		  If mIsCompacting Or mIsStreaming Then Return
		  
		  Var usagePercent As Double = data.Value("usagePercent")
		  Var messagesToArchive As Integer = mConversation.Messages.Count - ConversationCompactor.CountMessagesToPreserve(mConversation)
		  
		  // Only proceed if there are messages worth archiving.
		  If messagesToArchive <= 0 Then Return
		  
		  // Check if auto-compact is enabled.
		  If App.Preferences.AutoCompactEnabled Then
		    // Auto-compact without prompting the user.
		    StartCompaction
		  Else
		    // Show the compaction dialog (automatic trigger).
		    Var usagePercentInt As Integer = Floor(usagePercent * 100)
		    ConversationViewer.ExecuteJavaScript("showCompactionDialog(" + usagePercentInt.ToString + ", " + messagesToArchive.ToString + ", true);")
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320746865204944455F50524F4A4543545F53454C4543544544206E6F74696669636174696F6E2E
		Private Sub HandleIDEProjectSelected(data As Variant)
		  /// Handles the IDE_PROJECT_SELECTED notification.
		  ///
		  /// When a project is selected in the IDE, this method determines the appropriate
		  /// action based on the current conversation state:
		  /// - No active conversation: Just update the status indicator.
		  /// - Conversation has no project: Associate with the new project.
		  /// - Same project: Just update the status indicator.
		  /// - Different project: Show warning dialog.
		  
		  #Pragma Unused data
		  
		  // Always update the status indicator first.
		  UpdateIDEStatusIndicator
		  
		  // Get the selected project info.
		  If App.IDEClient = Nil Or App.IDEClient.SelectedProject = Nil Then
		    Return
		  End If
		  
		  Var newProjectPath As String = App.IDEClient.SelectedProject.ShellPath
		  Var newProjectName As String = App.IDEClient.SelectedProject.DisplayName
		  
		  // If no active conversation (unsaved), no association needed yet.
		  If mConversationDBID = -1 Then
		    Return
		  End If
		  
		  // If conversation has no project yet, associate it now.
		  If mOriginalProjectPath = "" Then
		    mOriginalProjectPath = newProjectPath
		    mOriginalProjectName = newProjectName
		    Call DatabaseManager.UpdateConversationProject(mConversationDBID, newProjectPath, newProjectName)
		    Return
		  End If
		  
		  // If same project (reconnecting), nothing to do.
		  If newProjectPath = mOriginalProjectPath Or newProjectName = mOriginalProjectName Then
		    Return
		  End If
		  
		  // Different project - show warning dialog.
		  Var escapedOriginalName As String = EscapeJSString(mOriginalProjectName)
		  Var escapedNewPath As String = EscapeJSString(newProjectPath)
		  Var escapedNewName As String = EscapeJSString(newProjectName)
		  ConversationViewer.ExecuteJavaScript("showProjectConnectDialog('" + escapedOriginalName + "', '" + escapedNewPath + "', '" + escapedNewName + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573207468652F726566726573682073C617368206F6D6D616E642
		Private Sub HandleRefreshCommand()
		  /// Handles the /refresh slash command.
		  /// Sends a message to the LLM asking it to call ProjectOverview to refresh its project knowledge.
		  
		  // Show a system notice to confirm the command was received.
		  ShowSystemNotice("Requesting project refresh...")
		  
		  // Send a predefined message to the LLM.
		  // This will be displayed in the conversation and trigger the LLM to call ProjectOverview.
		  Var refreshPrompt As String = "I have made changes to my project. Please call the ProjectOverview tool to refresh your understanding of the current project structure."
		  HandleSendMessage(refreshPrompt)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C6573206120636F6E766572736174696F6E207365617263682072657175657374206672726F6D207468652055492E
		Private Sub HandleSearchConversations(query As String)
		  /// Handles a conversation search request from the UI.
		  /// Searches the database and sends results back to JavaScript.
		  ///
		  /// @param query The search term to find in conversations.
		  
		  // Keep search results aligned with the sidebar's conversation history range.
		  Var limit As Integer = CONVERSATION_DISPLAY_LIMIT
		  
		  // Search the database.
		  Var results() As Dictionary = DatabaseManager.SearchConversations(query, limit)
		  
		  // Build JSON array of results.
		  Var json As New JSONItem("[]")
		  For Each result As Dictionary In results
		    Var conv As DBConversation = result.Value("conversation")
		    Var matchContent As String = result.Value("matchContent")
		    Var matchRole As String = result.Value("matchRole")
		    
		    Var item As New JSONItem
		    item.Value("id") = conv.ID
		    
		    // Display title or "Untitled" with date.
		    If conv.Title <> "" Then
		      item.Value("title") = conv.Title
		    Else
		      item.Value("title") = DatabaseManager.DefaultConversationTitle(conv.UpdatedAt)
		    End If
		    
		    If conv.UpdatedAt <> Nil Then
		      item.Value("updatedAt") = conv.UpdatedAt.ToString("yyyy-MM-dd HH:mm")
		    Else
		      item.Value("updatedAt") = ""
		    End If
		    
		    // Extract and add the snippet.
		    Var snippet As String = ExtractSnippet(matchContent, query)
		    item.Value("snippet") = snippet
		    item.Value("matchRole") = matchRole
		    
		    json.Add(item)
		  Next result
		  
		  // Send results to JavaScript.
		  Var escapedQuery As String = EscapeJSString(query)
		  ConversationViewer.ExecuteJavaScript("setSearchResults(" + json.ToString + ", """ + escapedQuery + """);")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C65732061206D65737361676520736574206279207468652075736572207669612074686520636861742055492E
		Private Sub HandleSendMessage(message As String)
		  /// Handles a message sent by the user via the chat UI.
		  ///
		  /// This method is called when JavaScript calls executeInXojo('sendMessage', message)
		  /// which triggers the JavaScriptRequest event. It processes the message and
		  /// sends it to the LLM.
		  ///
		  /// @param message The message text entered by the user.
		  
		  // Ignore empty messages.
		  If message.Trim = "" Then
		    Return
		  End If
		  
		  // Check for slash commands - these are handled locally, not sent to the LLM.
		  If message.Trim.Left(1) = "/" Then
		    HandleSlashCommand(message)
		    Return
		  End If
		  
		  // Ignore if we're already streaming a response.
		  If mIsStreaming Then
		    Return
		  End If
		  
		  // Create conversation if needed.
		  If mConversation = Nil Then
		    CreateConversation
		  End If
		  
		  // If CreateConversation failed (e.g., provider not running), mConversation will be Nil.
		  // The error message was already shown to the user, so just return.
		  If mConversation = Nil Then
		    Return
		  End If
		  
		  // Create stream handler if needed.
		  If mStreamHandler = Nil Then
		    mStreamHandler = New ChatStreamHandler(Self)
		  Else
		    // Reset the handler for a new message.
		    mStreamHandler.Reset
		  End If
		  
		  // Disable input while waiting for response.
		  ConversationViewer.ExecuteJavaScript("setInputEnabled(false);")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Waiting for response...');")
		  
		  // Display the user's message in the UI.
		  Var timestamp As String = DateTime.Now.ToString("HH:mm")
		  Var escapedMessage As String = EscapeJSString(message)
		  ConversationViewer.ExecuteJavaScript("appendUserMessage('" + escapedMessage + "', '" + timestamp + "');")
		  
		  // Add user message to the conversation.
		  mConversation.AddUserMessage(message)
		  
		  // Save the user message to the database.
		  Var lastMsg As LLMMessage = mConversation.Messages(mConversation.Messages.LastIndex)
		  SaveMessageToDatabase(lastMsg)
		  mMessageCount = mMessageCount + 1
		  
		  // Refresh the expand preferences in case they changed since the window loaded.
		  Var expandThinking As Boolean = App.Preferences.ExpandThinkingByDefault
		  ConversationViewer.ExecuteJavaScript("setExpandThinkingDefault(" + If(expandThinking, "true", "false") + ");")
		  Var expandToolCalls As Boolean = App.Preferences.ExpandToolCallsByDefault
		  ConversationViewer.ExecuteJavaScript("setExpandToolCallsDefault(" + If(expandToolCalls, "true", "false") + ");")
		  
		  // Start the assistant message for streaming (pass provider and model name for display).
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  Var escapedModel As String = EscapeJSString(providerPrefix + mModelName)
		  ConversationViewer.ExecuteJavaScript("startAssistantMessage('" + timestamp + "', '" + escapedModel + "');")
		  
		  // Mark as streaming.
		  mIsStreaming = True
		  
		  // Send to the LLM.
		  mConversation.Send(mStreamHandler)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C65732061207375736572207375626D6974746564207C617368206F6D6D616E642E
		Private Sub HandleSlashCommand(command As String)
		  /// Handles a user-submitted slash command.
		  /// Slash commands are not sent to the LLM or saved to the conversation.
		  /// - command: The full command string including the leading slash.
		  
		  // Parse the command (case-insensitive).
		  Var trimmedCommand As String = command.Trim.Lowercase
		  
		  // Extract the command name (first word after /).
		  Var spacePos As Integer = trimmedCommand.IndexOf(" ")
		  Var commandName As String
		  Var commandArgs As String = ""
		  
		  If spacePos > 0 Then
		    commandName = trimmedCommand.Left(spacePos)
		    commandArgs = trimmedCommand.Middle(spacePos + 1).Trim
		  Else
		    commandName = trimmedCommand
		  End If
		  
		  // Handle the command.
		  Select Case commandName
		    
		  Case "/compact"
		    // Trigger conversation compaction.
		    HandleCompactCommand
		    
		  Case "/clear"
		    // Start a new conversation.
		    StartNewConversation
		    ShowSystemNotice("Conversation cleared.")
		    
		  Case "/refresh"
		    // Request the LLM to refresh its project context.
		    HandleRefreshCommand
		    
		  Case "/help"
		    // Show available commands.
		    ShowSystemNotice("Available commands:" + Chr(10) + _
		    "  /clear - Clear the current conversation and start fresh" + Chr(10) + _
		    "  /compact - Summarize older messages to reduce context usage" + Chr(10) + _
		    "  /refresh - Ask the assistant to refresh its knowledge of the project" + Chr(10) + _
		    "  /help - Show this help message")
		    
		  Else
		    // Unknown command.
		    ShowSystemNotice("Unknown command: " + commandName + Chr(10) + "Type /help for available commands.")
		    
		  End Select
		  
		  #Pragma Unused commandArgs
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C6573207468652073747265616D20636F6D706C6574696E6720F6166746572207468652061736973747461746E6574206D657373616765206973206669616E616C697A65642
		Sub HandleStreamComplete(content As String, thinking As String)
		  /// Called after streaming completes to save the assistant message and trigger title generation.
		  /// - content: The full assistant message content.
		  /// - thinking: The thinking/reasoning content if any.
		  
		  // Get the last message (should be the assistant's response).
		  If mConversation <> Nil And mConversation.Messages.Count > 0 Then
		    Var lastMsg As LLMMessage = mConversation.Messages(mConversation.Messages.LastIndex)
		    If lastMsg.Role = "assistant" Then
		      // Save the assistant message to the database.
		      SaveMessageToDatabase(lastMsg)
		      mMessageCount = mMessageCount + 1
		      
		      // Check if we need to generate a title (after first exchange: 1 user + 1 assistant).
		      If mNeedsTitleGeneration And mMessageCount >= 2 Then
		        GenerateConversationTitle
		        mNeedsTitleGeneration = False
		      End If
		    End If
		  End If
		  
		  // Update conversation timestamp in the database.
		  If mConversationDBID > 0 Then
		    Call DatabaseManager.UpdateConversationTimestamp(mConversationDBID)
		  End If
		  
		  // Refresh the sidebar to show updated timestamp.
		  RefreshConversationsList
		  
		  #Pragma Unused content
		  #Pragma Unused thinking
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C657320616E206572726F7220746861742C6F636375727265642064757010696E672073747265616D696E672E
		Sub HandleStreamError(errorMessage As String)
		  /// Handles an error that occurred during streaming.
		  /// - errorMessage: The error message to display.
		  
		  System.DebugLog("WinChat.HandleStreamError: " + errorMessage)
		  
		  Var escapedMessage As String = EscapeJSString(errorMessage)
		  ConversationViewer.ExecuteJavaScript("showStreamError('" + escapedMessage + "');")
		  
		  // Re-enable input.
		  ConversationViewer.ExecuteJavaScript("setInputEnabled(true);")
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		  
		  // Mark streaming as complete.
		  mIsStreaming = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C6573207468652075736572207374706F70696E67207468652073747265616D2E
		Sub HandleStreamStopped()
		  /// Handles the user stopping the stream.
		  
		  ConversationViewer.ExecuteJavaScript("showStreamStopped();")
		  
		  // Re-enable input.
		  ConversationViewer.ExecuteJavaScript("setInputEnabled(true);")
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		  
		  // Mark streaming as complete.
		  mIsStreaming = False
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C657320746865204C4C4D2067656E65726174696E672061207469746C6520666F72207468652063757272656E7420636F6E766572736174696F6E2E
		Sub HandleTitleGenerated(title As String)
		  /// Called when the LLM has generated a title for the conversation.
		  /// - title: The generated title text.
		  
		  mConversationTitle = title
		  
		  // Update the sidebar to show the new title.
		  If mConversationDBID > 0 Then
		    Var escapedTitle As String = EscapeJSString(title)
		    ConversationViewer.ExecuteJavaScript("updateConversationTitle(" + mConversationDBID.ToString + ", """ + escapedTitle + """);")
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C657320746F6F6C2063616C6C732066726F6D20746865206D6F64656C2E
		Sub HandleToolCalls(toolCalls() As LLMToolCall)
		  /// Handles tool calls from the model.
		  /// - toolCalls: Array of tool calls requested by the model.
		  ///
		  /// For each tool call:
		  /// - MCP tools are executed via MCPRegistry.ExecuteTool
		  /// - Built-in tools are executed via their respective handlers
		  /// - Results are added to the conversation and the UI is updated
		  /// - After all tools complete, the conversation is sent back to the LLM
		  
		  // Save the assistant message that contains these tool calls.
		  // ProcessResponse already added it to the conversation before OnToolCallsReceived was called.
		  If mConversation <> Nil And mConversation.Messages.Count > 0 Then
		    Var lastMsg As LLMMessage = mConversation.Messages(mConversation.Messages.LastIndex)
		    If lastMsg.Role = "assistant" And lastMsg.ToolCalls.Count > 0 Then
		      SaveMessageToDatabase(lastMsg)
		      mMessageCount = mMessageCount + 1
		    End If
		  End If
		  
		  For Each toolCall As LLMToolCall In toolCalls
		    System.DebugLog("WinChat.HandleToolCalls: Executing tool '" + toolCall.FunctionName + _
		    "' with ID: " + toolCall.ID)
		    
		    // Display the tool call in the UI with "running" status.
		    Var escapedToolCallID As String = EscapeJSString(toolCall.ID)
		    Var escapedToolName As String = EscapeJSString(toolCall.FunctionName)
		    Var escapedParameters As String = ""
		    If toolCall.Arguments <> Nil Then
		      escapedParameters = EscapeJSString(toolCall.Arguments.ToString)
		    End If
		    
		    ConversationViewer.ExecuteJavaScript("appendToolCallBlock('" + escapedToolCallID + _
		    "', '" + escapedToolName + "', '" + escapedParameters + "', 'running');")
		    
		    // Execute the tool and get the result.
		    Var resultText As String
		    Var isError As Boolean = False
		    
		    If MCPRegistry.HasTool(toolCall.FunctionName) Then
		      // Execute the tool via the registry (handles both built-in and MCP tools).
		      Var result As MCPToolResult = MCPRegistry.ExecuteTool(toolCall.FunctionName, toolCall.Arguments)
		      resultText = result.TextContent
		      isError = result.IsError
		      
		      // TODO: Handle images in the result if present.
		      // For now, we only handle text results.
		      
		    Else
		      // Unknown tool - return an error.
		      resultText = "Unknown tool '" + toolCall.FunctionName + "'."
		      isError = True
		    End If
		    
		    // Update the UI with the result.
		    Var escapedResult As String = EscapeJSString(resultText)
		    Var statusStr As String = If(isError, "error", "completed")
		    ConversationViewer.ExecuteJavaScript("updateToolCallResult('" + escapedToolCallID + _
		    "', '" + escapedResult + "', '" + statusStr + "');")
		    
		    // Add the tool response to the conversation and save it.
		    mConversation.AddToolResponse(toolCall.ID, toolCall.FunctionName, resultText, isError)
		    Var toolMsg As LLMMessage = mConversation.Messages(mConversation.Messages.LastIndex)
		    SaveMessageToDatabase(toolMsg)
		    mMessageCount = mMessageCount + 1
		    
		    System.DebugLog("WinChat.HandleToolCalls: Tool '" + toolCall.FunctionName + _
		    "' completed with " + If(isError, "error", "success"))
		  Next toolCall
		  
		  // All tool calls have been executed. Send the conversation back to the LLM
		  // so it can continue based on the tool results.
		  System.DebugLog("WinChat.HandleToolCalls: All " + Str(toolCalls.Count) + _
		  " tool call(s) executed, continuing conversation")
		  
		  // Reset the stream handler for the continuation.
		  If mStreamHandler <> Nil Then
		    mStreamHandler.Reset
		  End If
		  
		  // Finalize the previous assistant message (removes spinner, applies final rendering).
		  ConversationViewer.ExecuteJavaScript("finalizeAssistantMessage();")
		  
		  // Start a new assistant message block for the continuation.
		  // This ensures each assistant turn is displayed separately, matching how
		  // messages are stored in the database.
		  Var timestamp As String = DateTime.Now.ToString
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  Var escapedModel As String = EscapeJSString(providerPrefix + mModelName)
		  ConversationViewer.ExecuteJavaScript("startAssistantMessage('" + timestamp + "', '" + escapedModel + "');")
		  
		  // Continue the conversation with the tool results.
		  mConversation.Send(mStreamHandler)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4869646573207468E20636F6D706163746E20776572616E696E672062616E6E65722
		Private Sub HideCompactionWarning()
		  /// Hides the compaction warning/dialog in the UI.
		  
		  ConversationViewer.ExecuteJavaScript("hideCompactionDialog();")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4C6F61647320746865206368617420485448544D4C2074656D706C61746520696E746F2074686520636F6E766572736174696F6E207669657765722E
		Private Sub LoadChatTemplate()
		  /// Loads the chat HTML template into the conversation viewer.
		  ///
		  /// The template is stored in the `web/` folder within the app's resources
		  /// and uses {{CSS}} and {{JS}} placeholders that get replaced with the
		  /// actual CSS and JavaScript content.
		  ///
		  /// NOTE: Requires a Copy Files build step to copy the `web` folder to Resources.
		  
		  // Get the web folder from the app's resources.
		  // This requires a Copy Files build step to copy the `web` folder.
		  mWebFolder = SpecialFolder.Resource("web")
		  
		  If mWebFolder = Nil Or Not mWebFolder.Exists Then
		    MessageBox("Unable to locate the web resources folder. " + _
		    "Ensure the 'web' folder is included in the build's Copy Files step.")
		    Return
		  End If
		  
		  // Load the HTML template.
		  Var htmlFile As FolderItem = mWebFolder.Child("chat.html")
		  If htmlFile = Nil Or Not htmlFile.Exists Then
		    MessageBox("Unable to locate chat.html template.")
		    Return
		  End If
		  
		  Var htmlContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(htmlFile)
		    htmlContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read chat.html: " + e.Message)
		    Return
		  End Try
		  
		  // Load the CSS file.
		  Var cssFile As FolderItem = mWebFolder.Child("chat.css")
		  If cssFile = Nil Or Not cssFile.Exists Then
		    MessageBox("Unable to locate chat.css stylesheet.")
		    Return
		  End If
		  
		  Var cssContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(cssFile)
		    cssContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read chat.css: " + e.Message)
		    Return
		  End Try
		  
		  // Load the JavaScript file.
		  Var jsFile As FolderItem = mWebFolder.Child("chat.js")
		  If jsFile = Nil Or Not jsFile.Exists Then
		    MessageBox("Unable to locate chat.js script.")
		    Return
		  End If
		  
		  Var jsContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(jsFile)
		    jsContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read chat.js: " + e.Message)
		    Return
		  End Try
		  
		  // Load marked.min.js (Markdown parser).
		  // Inlined to avoid cross-platform path resolution issues with external script src.
		  Var markedFile As FolderItem = mWebFolder.Child("marked.min.js")
		  If markedFile = Nil Or Not markedFile.Exists Then
		    MessageBox("Unable to locate marked.min.js script.")
		    Return
		  End If
		  
		  Var markedContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(markedFile)
		    markedContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read marked.min.js: " + e.Message)
		    Return
		  End Try
		  
		  // Load prism.js (syntax highlighter).
		  Var prismFile As FolderItem = mWebFolder.Child("prism.js")
		  If prismFile = Nil Or Not prismFile.Exists Then
		    MessageBox("Unable to locate prism.js script.")
		    Return
		  End If
		  
		  Var prismContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(prismFile)
		    prismContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read prism.js: " + e.Message)
		    Return
		  End Try
		  
		  // Load prism-xojo.js (Xojo language support for Prism).
		  Var prismXojoFile As FolderItem = mWebFolder.Child("prism-xojo.js")
		  If prismXojoFile = Nil Or Not prismXojoFile.Exists Then
		    MessageBox("Unable to locate prism-xojo.js script.")
		    Return
		  End If
		  
		  Var prismXojoContent As String
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(prismXojoFile)
		    prismXojoContent = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    MessageBox("Unable to read prism-xojo.js: " + e.Message)
		    Return
		  End Try
		  
		  // Get the active theme and generate CSS variables.
		  // The theme CSS is appended AFTER chat.css to override the defaults.
		  // In CSS, later declarations win in the cascade.
		  Var theme As Theme = ThemeManager.GetActiveTheme
		  Var themeCSS As String = theme.GenerateCSS
		  
		  // Append theme CSS after the main CSS content.
		  // This ensures theme :root variables override the defaults in chat.css.
		  cssContent = cssContent + EndOfLine.UNIX + EndOfLine.UNIX + themeCSS
		  
		  // Replace the CSS placeholder with the combined CSS content.
		  htmlContent = htmlContent.ReplaceAll("{{CSS}}", cssContent)
		  
		  // Replace the script placeholders with the actual JavaScript content.
		  // These are inlined to avoid cross-platform path resolution issues.
		  htmlContent = htmlContent.ReplaceAll("{{MARKED_JS}}", markedContent)
		  htmlContent = htmlContent.ReplaceAll("{{PRISM_JS}}", prismContent)
		  htmlContent = htmlContent.ReplaceAll("{{PRISM_XOJO_JS}}", prismXojoContent)
		  htmlContent = htmlContent.ReplaceAll("{{JS}}", jsContent)
		  
		  // Load the HTML into the viewer.
		  // The base folder is used for resolving relative paths in the HTML.
		  ConversationViewer.LoadPage(htmlContent, mWebFolder)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4C6F61647320616E206578697374696E6720636F6E766572736174696F6E2066726F6D207468652064617461626173652E
		Private Sub LoadConversationFromDatabase(conversationID As Integer)
		  /// Loads a conversation from the database and populates the UI.
		  /// - conversationID: The database ID of the conversation to load.
		  
		  // Get the conversation record.
		  Var conv As DBConversation = DatabaseManager.GetConversation(conversationID)
		  If conv = Nil Then
		    LogKit.Error("WinChat.LoadConversationFromDatabase: Failed to load conversation " + Str(conversationID))
		    Return
		  End If
		  
		  // Reset state for the new conversation.
		  mConversationDBID = conversationID
		  mConversationTitle = conv.Title
		  mNeedsTitleGeneration = (conv.Title = "")
		  mNextSortOrder = DatabaseManager.GetNextSortOrder(conversationID)
		  mOriginalProjectPath = conv.ProjectPath
		  mOriginalProjectName = conv.ProjectName
		  
		  // Look up the provider that was used for this conversation.
		  // If the provider no longer exists, fall back to the current default.
		  If conv.ProviderName <> "" Then
		    Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		    For Each p As ModelProviderDetails In providers
		      If p.Name = conv.ProviderName Then
		        mProvider = p
		        mClient = LLMClientFactory.CreateClient(mProvider)
		        Exit For p
		      End If
		    Next p
		  End If
		  
		  // Create a new LLMConversation with the saved model.
		  mModelName = conv.ModelName
		  mConversation = Nil
		  CreateConversation
		  
		  // If CreateConversation failed (e.g., provider not running), mConversation will be Nil.
		  // The error message was already shown to the user, so just return.
		  If mConversation = Nil Then
		    Return
		  End If
		  
		  // Clear the HTML viewer.
		  ConversationViewer.ExecuteJavaScript("clearConversation();")
		  
		  // Load active (non-archived) messages from database.
		  Var messages() As DBMessage = DatabaseManager.GetActiveMessagesForConversation(conversationID)
		  mMessageCount = messages.Count
		  
		  For Each dbMsg As DBMessage In messages
		    // Handle summary messages specially - inject into system prompt, don't display.
		    If dbMsg.IsSummary Then
		      Var injection As String = LLMConversation.BuildSummaryInjection(dbMsg.Content, _
		      DatabaseManager.GetArchivedMessageCount(conversationID))
		      mConversation.SystemPrompt = mConversation.SystemPrompt + injection
		      Continue
		    End If
		    
		    // Add to LLMConversation.
		    Var msg As New LLMMessage(dbMsg.Role, dbMsg.Content)
		    msg.Thinking = dbMsg.Thinking
		    msg.ThinkingSignature = dbMsg.ThinkingSignature
		    msg.ToolCallID = dbMsg.ToolCallID
		    
		    // Parse tool calls JSON if present.
		    If dbMsg.ToolCallsJSON <> "" Then
		      Try
		        Var toolsJSON As New JSONItem(dbMsg.ToolCallsJSON)
		        If toolsJSON.IsArray Then
		          For i As Integer = 0 To toolsJSON.Count - 1
		            Var toolCall As LLMToolCall = LLMToolCall.FromJSON(toolsJSON.ChildAt(i))
		            If toolCall <> Nil Then
		              msg.ToolCalls.Add(toolCall)
		            End If
		          Next i
		        End If
		      Catch e As JSONException
		        LogKit.Warning("WinChat.LoadConversationFromDatabase: Failed to parse tool calls JSON")
		      End Try
		    End If
		    
		    // Load images.
		    For Each dbImg As DBMessageImage In dbMsg.Images
		      Var img As New LLMImage(dbImg.Base64Data, dbImg.Format)
		      msg.Images.Add(img)
		    Next dbImg
		    
		    mConversation.Messages.Add(msg)
		    
		    // Display in UI based on role.
		    Var timestamp As String = ""
		    If dbMsg.CreatedAt <> Nil Then
		      timestamp = dbMsg.CreatedAt.ToString("HH:mm")
		    Else
		      timestamp = DateTime.Now.ToString("HH:mm")
		    End If
		    
		    Select Case dbMsg.Role
		    Case "user"
		      Var escapedMsg As String = EscapeJSString(dbMsg.Content)
		      ConversationViewer.ExecuteJavaScript("appendUserMessage('" + escapedMsg + "', '" + timestamp + "');")
		      
		    Case "assistant"
		      // Display assistant message (use stored provider and model name if available).
		      Var escapedMsg As String = EscapeJSString(dbMsg.Content)
		      Var providerPrefix As String = If(dbMsg.ProviderName <> "", dbMsg.ProviderName + ": ", "")
		      Var escapedModel As String = EscapeJSString(providerPrefix + dbMsg.ModelName)
		      ConversationViewer.ExecuteJavaScript("startAssistantMessage('" + timestamp + "', '" + escapedModel + "');")
		      ConversationViewer.ExecuteJavaScript("appendToAssistantMessage('" + escapedMsg + "');")
		      
		      // Display thinking if present.
		      If dbMsg.Thinking <> "" Then
		        Var escapedThinking As String = EscapeJSString(dbMsg.Thinking)
		        ConversationViewer.ExecuteJavaScript("appendToThinkingBlock('" + escapedThinking + "');")
		      End If
		      
		      // Display tool calls if present.
		      For Each toolCall As LLMToolCall In msg.ToolCalls
		        Var escapedToolCallID As String = EscapeJSString(toolCall.ID)
		        Var escapedToolName As String = EscapeJSString(toolCall.FunctionName)
		        Var escapedParameters As String = ""
		        If toolCall.Arguments <> Nil Then
		          escapedParameters = EscapeJSString(toolCall.Arguments.ToString)
		        End If
		        ConversationViewer.ExecuteJavaScript("appendToolCallBlock('" + escapedToolCallID + _
		        "', '" + escapedToolName + "', '" + escapedParameters + "', 'completed');")
		      Next toolCall
		      
		      ConversationViewer.ExecuteJavaScript("finalizeAssistantMessage();")
		      
		    Case "tool"
		      // Update the tool call block with the result.
		      If dbMsg.ToolCallID <> "" Then
		        Var escapedToolCallID As String = EscapeJSString(dbMsg.ToolCallID)
		        Var escapedResult As String = EscapeJSString(dbMsg.Content)
		        ConversationViewer.ExecuteJavaScript("updateToolCallResult('" + escapedToolCallID + _
		        "', '" + escapedResult + "', 'completed');")
		      End If
		      
		    End Select
		  Next dbMsg
		  
		  // Update sidebar selection.
		  ConversationViewer.ExecuteJavaScript("selectConversation(" + conversationID.ToString + ");")
		  
		  // Check for project mismatch and show banner if needed.
		  If mOriginalProjectPath <> "" Then
		    // Conversation was created with a project - check if it matches current.
		    Var currentProjectPath As String = ""
		    If App.IDEClient <> Nil And App.IDEClient.CurrentState = IDEConnectionState.Connected Then
		      If App.IDEClient.SelectedProject <> Nil Then
		        currentProjectPath = App.IDEClient.SelectedProject.ShellPath
		      End If
		    End If
		    
		    // Show banner if the original project doesn't match current.
		    If currentProjectPath <> mOriginalProjectPath Then
		      Var escapedName As String = EscapeJSString(mOriginalProjectName)
		      ConversationViewer.ExecuteJavaScript("showProjectMismatchBanner('" + escapedName + "');")
		    End If
		  End If
		  
		  // Update the input placeholder to show the conversation's provider and model.
		  Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		  ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 48616E646C6573206E6F746966696361074696F6E7320706F73746564206279207468652004E6F746966696361074696F6E43656E74726052E
		Sub NotificationReceived(n As Notification)
		  /// Handles notifications posted by the NotificationCentre.
		  /// Implements the NotificationListener interface.
		  
		  Select Case n.Key
		  Case Notifications.THEME_CHANGED
		    // The theme has changed - update the chat UI colors live.
		    Var theme As Theme = ThemeManager.GetActiveTheme
		    Var cssVarsJSON As String = theme.GenerateCSSVarsJSON
		    ConversationViewer.ExecuteJavaScript("updateThemeColors(" + cssVarsJSON + ");")
		    
		  Case Notifications.MODEL_CHANGED
		    // The model or provider has changed in settings - update our client and title.
		    // If we were previously disconnected, attempt to reconnect.
		    Var wasDisconnected As Boolean = Not mHasValidProvider
		    
		    // Find the default provider from the list.
		    Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		    Var newProvider As ModelProviderDetails = Nil
		    For Each p As ModelProviderDetails In providers
		      If p.IsDefault Then
		        newProvider = p
		        Exit For p
		      End If
		    Next p
		    
		    If newProvider <> Nil Then
		      mProvider = newProvider
		      mModelName = newProvider.DefaultModel
		      mClient = LLMClientFactory.CreateClient(mProvider)
		      
		      // Invalidate the current conversation so it gets recreated with the new provider/client.
		      // Without this, mConversation would still reference the old provider and send requests
		      // to the wrong endpoint with the wrong model name.
		      mConversation = Nil
		      
		      If mClient <> Nil Then
		        // Client created successfully.
		        If wasDisconnected Then
		          // We were disconnected, now have a valid client - check connection.
		          CheckConnectionAsync
		        Else
		          // Already connected, just update the placeholder.
		          Var providerPrefix As String = If(mProvider <> Nil And mProvider.Name <> "", mProvider.Name + ": ", "")
		          ConversationViewer.ExecuteJavaScript("setInputPlaceholder('Ask " + providerPrefix + mModelName + "...');")
		        End If
		      Else
		        // Failed to create client (missing API key, etc).
		        Var errorMsg As String
		        Select Case mProvider.Name.Lowercase
		        Case "anthropic", "claude", "openai", "gemini", "google"
		          errorMsg = "API key missing for " + mProvider.Name + ". Configure in Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		        Else
		          errorMsg = "Failed to create client for " + mProvider.Name + ". Check Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,)."
		        End Select
		        DisableChatUI(errorMsg)
		      End If
		    Else
		      // No default provider found.
		      DisableChatUI("No provider configured. Open Settings (" + If(TargetMacOS, "Cmd", "Ctrl") + "+,) to configure.")
		    End If
		    
		  Case Notifications.IDE_CONNECTED, Notifications.IDE_DISCONNECTED, Notifications.IDE_ERROR
		    // IDE connection state changed - update the status indicator.
		    UpdateIDEStatusIndicator
		    
		  Case Notifications.IDE_PROJECT_SELECTED
		    // A project was selected/connected in the IDE.
		    HandleIDEProjectSelected(n.Data)
		    
		  Case Notifications.CONTEXT_WARNING
		    // Context usage is high - show warning banner.
		    HandleContextWarning(n.Data)
		    
		  End Select
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656672657368657320746865207369646562617220776974682072656365746E2074636F6E766572736174696F6E732066726F6D20746865206461746162617365
		Private Sub RefreshConversationsList()
		  /// Refreshes the sidebar with recent conversations from the database.
		  /// Sends conversation data to JavaScript for rendering in the HTML sidebar.
		  
		  Var conversations() As DBConversation = DatabaseManager.GetRecentConversations(CONVERSATION_DISPLAY_LIMIT)
		  
		  // Build JSON array of conversations.
		  Var json As New JSONItem("[]")
		  For Each conv As DBConversation In conversations
		    Var item As New JSONItem
		    item.Value("id") = conv.ID
		    
		    // Display title or "Untitled" with date.
		    If conv.Title <> "" Then
		      item.Value("title") = conv.Title
		    Else
		      item.Value("title") = DatabaseManager.DefaultConversationTitle(conv.UpdatedAt)
		    End If
		    
		    If conv.UpdatedAt <> Nil Then
		      item.Value("updatedAt") = conv.UpdatedAt.ToString("yyyy-MM-dd HH:mm")
		    Else
		      item.Value("updatedAt") = ""
		    End If
		    
		    json.Add(item)
		  Next conv
		  
		  // Send to JavaScript sidebar.
		  ConversationViewer.ExecuteJavaScript("setConversationsList(" + json.ToString + ");")
		  
		  // Select current conversation if loaded.
		  If mConversationDBID > 0 Then
		    ConversationViewer.ExecuteJavaScript("selectConversation(" + mConversationDBID.ToString + ");")
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656E616D6573206120636F6E766572736174696F6E20696E207468652064617461626173652E
		Private Sub RenameConversation(conversationID As Integer, newTitle As String)
		  /// Renames a conversation in the database and updates the sidebar.
		  /// - conversationID: The ID of the conversation to rename.
		  /// - newTitle: The new title for the conversation.
		  
		  // Validate input.
		  Var trimmedTitle As String = newTitle.Trim
		  If trimmedTitle = "" Then
		    Return
		  End If
		  
		  // Update the database.
		  If DatabaseManager.UpdateConversationTitle(conversationID, trimmedTitle) Then
		    // Update the sidebar.
		    Var escapedTitle As String = EscapeJSString(trimmedTitle)
		    ConversationViewer.ExecuteJavaScript("updateConversationTitle(" + conversationID.ToString + ", """ + escapedTitle + """);")
		    
		    // If renaming the current conversation, update the stored title.
		    If conversationID = mConversationDBID Then
		      mConversationTitle = trimmedTitle
		    End If
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5361766573206120737069656366696320E6D657373616765207466F20746865206461746162617365
		Private Sub SaveMessageToDatabase(msg As LLMMessage)
		  /// Persists a single message to the database.
		  /// - msg: The LLMMessage to save.
		  
		  If mConversationDBID <= 0 Then Return
		  
		  // Serialize tool calls to JSON if present.
		  Var toolCallsJSON As String = ""
		  If msg.ToolCalls.Count > 0 Then
		    Var toolsArray As New JSONItem("[]")
		    For Each toolCall As LLMToolCall In msg.ToolCalls
		      toolsArray.Add(toolCall.ToJSON)
		    Next toolCall
		    toolCallsJSON = toolsArray.ToString
		  End If
		  
		  // Get the next sort order and save the message.
		  Var sortOrder As Integer = mNextSortOrder
		  mNextSortOrder = mNextSortOrder + 1
		  
		  // For assistant messages, record the model and provider that generated the response.
		  Var modelName As String = ""
		  Var providerName As String = ""
		  If msg.Role = "assistant" Then
		    modelName = mModelName
		    If mProvider <> Nil Then providerName = mProvider.Name
		  End If
		  
		  Var messageID As Integer = DatabaseManager.SaveMessage( _
		  mConversationDBID, _
		  msg.Role, _
		  msg.Content, _
		  msg.Thinking, _
		  msg.ThinkingSignature, _
		  msg.ToolCallID, _
		  toolCallsJSON, _
		  sortOrder, _
		  DateTime.Now, _
		  modelName, _
		  providerName)
		  
		  // Save any images attached to the message.
		  If messageID > 0 And msg.Images.Count > 0 Then
		    For Each img As LLMImage In msg.Images
		      Call DatabaseManager.SaveMessageImage(messageID, img.Base64Data, img.Format)
		    Next img
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656C65637473206120070726F6A65637420696E20746865204944452062792069747320696E64657
		Private Sub SelectIDEProject(index As Integer)
		  /// Selects a project in the IDE by its index.
		  ///
		  /// @param index The 0-based index of the project to select.
		  
		  If App.IDEClient = Nil Then Return
		  If App.IDEClient.CurrentState <> IDEConnectionState.Connected Then Return
		  
		  // Select the project - this will trigger IDE_PROJECT_SELECTED notification.
		  Call App.IDEClient.SelectProject(index)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53656E647320746865206C697374206F66206F70656E2049444520070726F6A6563747320746F20746865204A61766153637269707420554
		Private Sub SendIDEProjectsToUI()
		  /// Sends the list of open IDE projects to the JavaScript UI.
		  ///
		  /// Queries the IDEClient for open projects and sends them to the
		  /// popup menu via ExecuteJavaScript.
		  
		  Var state As String
		  Var projectsJSON As New JSONItem
		  
		  // Check if IDEClient is available.
		  If App.IDEClient = Nil Then
		    state = "disconnected"
		  Else
		    // Determine state and get projects if connected.
		    Select Case App.IDEClient.CurrentState
		    Case IDEConnectionState.Disconnected
		      state = "disconnected"
		      
		    Case IDEConnectionState.Connecting
		      state = "connecting"
		      
		    Case IDEConnectionState.Connected
		      state = "connected"
		      // Refresh the project list from the IDE.
		      Call App.IDEClient.RefreshOpenProjects
		      
		      // Build the projects array.
		      For Each project As IDEProject In App.IDEClient.OpenProjects
		        Var projectObj As New JSONItem
		        projectObj.Value("index") = project.Index
		        projectObj.Value("name") = project.DisplayName
		        projectObj.Value("isSelected") = project.IsSelected
		        projectsJSON.Add(projectObj)
		      Next project
		      
		    Case IDEConnectionState.Error
		      state = "error"
		      
		    Else
		      state = "disconnected"
		    End Select
		  End If
		  
		  // Send to JavaScript.
		  ConversationViewer.ExecuteJavaScript("setIDEProjects(" + projectsJSON.ToString + ", '" + state + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0
		Sub SetCopyResponsesAsMarkdown(enabled As Boolean)
		  ConversationViewer.ExecuteJavaScript( _
		  "setCopyResponsesAsMarkdown(" + enabled.ToString.Lowercase + ");" _
		  )
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53686F7773206120747261617069656E742073797374656D206E6F7469636520696E2074686520636861742055492E
		Private Sub ShowSystemNotice(message As String)
		  /// Shows a transient system notice in the chat UI.
		  /// System notices are displayed but not saved to the conversation or database.
		  /// - message: The notice text to display.
		  
		  Var escapedMessage As String = EscapeJSString(message)
		  ConversationViewer.ExecuteJavaScript("showSystemNotice('" + escapedMessage + "');")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5374617274732074686520636F6E766572736174696F6E20636F6D706163746E2070726F6365727373
		Sub StartCompaction()
		  /// Starts the conversation compaction process.
		  /// Creates a summarization request and sends it to the LLM.
		  
		  If mConversation = Nil Or mClient = Nil Then Return
		  
		  // Prevent concurrent compaction.
		  If mIsCompacting Then Return
		  mIsCompacting = True
		  
		  // Calculate how many messages to preserve.
		  Var preserveCount As Integer = ConversationCompactor.CountMessagesToPreserve(mConversation)
		  
		  // Build the summarization prompt.
		  Var summarizationPrompt As String = ConversationCompactor.BuildSummarizationPrompt(mConversation, preserveCount)
		  
		  If summarizationPrompt = "" Then
		    mIsCompacting = False
		    // This can happen if:
		    // 1. All messages are being preserved (preserveCount >= message count)
		    // 2. Messages to summarize have no extractable content
		    Var msgCount As Integer = mConversation.Messages.Count
		    Var errorMsg As String = "Cannot compact: only " + msgCount.ToString + " messages, preserving " + preserveCount.ToString + "."
		    ConversationViewer.ExecuteJavaScript("hideCompactionProgress(); showStreamError('" + EscapeJSString(errorMsg) + "');")
		    Return
		  End If
		  
		  // Show compaction progress and disable input.
		  ConversationViewer.ExecuteJavaScript("hideCompactionDialog(); showCompactionProgress('Summarising conversation...'); setCompactionMode(true);")
		  
		  // Post notification.
		  NotificationCentre.Send(Self, Notifications.COMPACTION_STARTED, Nil)
		  
		  // Create a new conversation for the summarization request.
		  Var summaryConversation As LLMConversation
		  
		  Select Case mConversation.Provider
		  Case LLMConversation.Providers.Anthropic
		    summaryConversation = New LLMConversation(mModelName, ClaudeClient(mClient))
		  Case LLMConversation.Providers.OpenAI
		    summaryConversation = New LLMConversation(mModelName, OpenAIClient(mClient))
		  Case LLMConversation.Providers.Gemini
		    summaryConversation = New LLMConversation(mModelName, GeminiClient(mClient))
		  Case LLMConversation.Providers.Ollama
		    summaryConversation = New LLMConversation(mModelName, OllamaClient(mClient))
		  Case LLMConversation.Providers.LMStudio
		    summaryConversation = New LLMConversation(mModelName, LMStudioClient(mClient))
		  End Select
		  
		  // Configure for summarization.
		  summaryConversation.SystemPrompt = ConversationCompactor.GetSummarizationSystemPrompt
		  summaryConversation.Temperature = 0.3 // Lower temperature for more consistent summaries.
		  summaryConversation.EnableThinking = False // No thinking needed for summarization.
		  summaryConversation.EnableStreaming = True
		  
		  // Add the summarization prompt as a user message.
		  summaryConversation.AddUserMessage(summarizationPrompt)
		  
		  // Create the compaction handler.
		  mCompactionHandler = New CompactionStreamHandler(Self, mConversationDBID, mConversation, preserveCount)
		  
		  // Send the request.
		  summaryConversation.Send(mCompactionHandler)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 5374617274732061206E6577206F6E766572736174696F6E2C20636C656172696E6720746865206375727272656E7420737461746520
		Private Sub StartNewConversation()
		  /// Clears the current conversation and starts fresh.
		  
		  // Reset state.
		  mConversationDBID = -1
		  mConversation = Nil
		  mStreamHandler = Nil
		  mNeedsTitleGeneration = True
		  mMessageCount = 0
		  mNextSortOrder = 0
		  mConversationTitle = ""
		  mOriginalProjectPath = ""
		  mOriginalProjectName = ""
		  
		  // Clear the UI.
		  ConversationViewer.ExecuteJavaScript("clearConversation();")
		  
		  // Clear any active search (skip callback to avoid recursion).
		  ConversationViewer.ExecuteJavaScript("clearSearch(true);")
		  
		  // Deselect in sidebar.
		  ConversationViewer.ExecuteJavaScript("clearConversationSelection();")
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 55706461746573207468652049444520636F6E6E656374696F6E207374617475732C696E64696361746F7220696E207468652073696465626172
		Private Sub UpdateIDEStatusIndicator()
		  /// Updates the IDE connection status indicator in the sidebar.
		  ///
		  /// Reads the current IDE connection state from App.IDEClient and
		  /// sends the appropriate status to the JavaScript UI.
		  
		  Var state As String
		  Var projectName As String = ""
		  Var projectPath As String = ""
		  
		  // Check if IDEClient is available.
		  If App.IDEClient = Nil Then
		    state = "disconnected"
		  Else
		    // Determine state based on IDEClient.
		    Select Case App.IDEClient.CurrentState
		    Case IDEConnectionState.Disconnected
		      state = "disconnected"
		      
		    Case IDEConnectionState.Connecting
		      state = "connecting"
		      
		    Case IDEConnectionState.Connected
		      state = "connected"
		      // Get project info if available.
		      If App.IDEClient.SelectedProject <> Nil Then
		        projectName = App.IDEClient.SelectedProject.DisplayName
		        projectPath = App.IDEClient.SelectedProject.ShellPath
		      End If
		      
		    Case IDEConnectionState.Error
		      state = "error"
		      
		    Else
		      state = "disconnected"
		    End Select
		  End If
		  
		  // Escape strings for JavaScript.
		  Var escapedProjectName As String = EscapeJSString(projectName)
		  Var escapedProjectPath As String = EscapeJSString(projectPath)
		  
		  // Update the JavaScript UI.
		  ConversationViewer.ExecuteJavaScript("updateIDEStatus('" + state + "', '" + _
		  escapedProjectName + "', '" + escapedProjectPath + "');")
		  
		End Sub
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 546865204C4C4D20636C69656E7420666F72207468652063757272656E742070726F76696465722E
		Private mClient As LLMClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520636F6D706163746E2073747265616D2068616E646C657220666F722073756D6D61726197A696E67206F6C646572206D657373616765732
		Private mCompactionHandler As CompactionStreamHandler
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657220666F72206173796E6368726F6E6F757320636F6E6E656374696F6E20636865636B696E672E
		Private mConnectionCheckTimer As Timer
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652063F6F6E6E656374696F6E206572726F72206D65737361676520746F20646973706C6179207768656E2070726F766964657220636F6E6E656374696F6E206661696C732
		Private mConnectionError As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520636F6E766572736174696F6E20696E7374616E636520666F72207468697320636861742073657373696F6E2E
		Private mConversation As LLMConversation
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206461746162617365204944206F66207468652063757272656E7420636F6E766572736174696F6E2C206F72202D3120696620756E73617665642E
		Private mConversationDBID As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520637572656E7420636F6E766572736174696F6E207469746C652028656D70747920756E74696C20736574206279204C4C4D292E
		Private mConversationTitle As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54727565206966207765206861766520612076616C69642070726F766964657220636F6E6E656374696F6E2E2046616C736520696620636F6E6E656374696F6E206661696C65642E
		Private mHasValidProvider As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5472756520696620636F6D706163746E20697320696E2070726F67726573732E
		Private mIsCompacting As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54727565206966206120726573706F6E7365206973206375727272656E746C792062656906E672073747265616D65642
		Private mIsStreaming As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206E756D626572206F66206D65737361676573206164646564202875736564F66206620666F72207469746C652067656E65726174696F6E2074696D696E67292
		Private mMessageCount As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206D6F64656C206E616D6520746F2075736520666F7220636F6E766572736174696F6E732E
		Private mModelName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 547275652069662077652073686F756C642067656E6572617465206120636F6E766572736174696F6E207469746C65206166746572207468652066697273742065786368616E67652E
		Private mNeedsTitleGeneration As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 436F756E746572206F6620F6D657373616765206F726572696E6720666F722074686520646174616261736
		Private mNextSortOrder As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2070726F6A656374206E616D65207768656E2074686520636F6E766572736174696F6E20737461727465
		Private mOriginalProjectName As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206F726967696E616C2070726F6A6563742070617468207768656E2074686520636F6E766572736174696F6E20737461727465
		Private mOriginalProjectPath As String
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652063757272656E74204C4C4D2070726F766964657220646574616914C732
		Private mProvider As ModelProviderDetails
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652073747265616D2068616E646C657220666F722070726F63657373696E67204C4C4D20726573706F6E7365732E
		Private mStreamHandler As ChatStreamHandler
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520776562207265736F7572636573666F6C64657220636F6E7461696E696E67204854544D4C2F4353532066696C65732E
		Private mWebFolder As FolderItem
	#tag EndProperty


	#tag Constant, Name = CONVERSATION_DISPLAY_LIMIT, Type = Double, Dynamic = False, Default = \"000000", Scope = Private, Description = 4D6178696D756D206E756D626572206F6620636F6E766572736174696F6E7320746F2073686F7720696E20746865207369646562617220616E642073656172636820726573756C74732E
	#tag EndConstant


#tag EndWindowCode

#tag Events ConversationViewer
	#tag Event
		Function JavaScriptRequest(method As String, parameters() as Variant) As String
		  /// Handles requests from JavaScript running in the HTMLViewer.
		  ///
		  /// This event is triggered when JavaScript calls the built-in executeInXojo()
		  /// or executeInXojoSync() functions. The method parameter identifies which
		  /// action to perform, and parameters contains any additional data.
		  ///
		  /// @param method The name of the method being called from JavaScript.
		  /// @param parameters Array of parameters passed from JavaScript.
		  /// @return String value (only received by synchronous JS calls).
		  
		  Select Case method
		  Case "sendMessage"
		    // User submitted a message from the chat input.
		    // First parameter is the message text.
		    If parameters.Count > 0 Then
		      Var message As String = parameters(0).StringValue
		      HandleSendMessage(message)
		    End If
		    
		  Case "newChat"
		    // User clicked the New Chat button in the sidebar.
		    StartNewConversation
		    
		  Case "selectConversation"
		    // User selected a conversation in the sidebar.
		    // First parameter is the conversation ID.
		    If parameters.Count > 0 Then
		      Var conversationID As Integer = parameters(0).IntegerValue
		      // Don't reload if already viewing this conversation.
		      If conversationID <> mConversationDBID Then
		        LoadConversationFromDatabase(conversationID)
		      End If
		    End If
		    
		  Case "deleteConversation"
		    // User confirmed deletion of a conversation.
		    // First parameter is the conversation ID.
		    If parameters.Count > 0 Then
		      Var conversationID As Integer = parameters(0).IntegerValue
		      DeleteConversation(conversationID)
		    End If
		    
		  Case "renameConversation"
		    // User confirmed renaming of a conversation.
		    // First parameter is the conversation ID, second is the new title.
		    If parameters.Count > 1 Then
		      Var conversationID As Integer = parameters(0).IntegerValue
		      Var newTitle As String = parameters(1).StringValue
		      RenameConversation(conversationID, newTitle)
		    End If
		    
		  Case "deleteConversations"
		    // User confirmed bulk deletion of conversations.
		    // First parameter is a JSON array of conversation IDs.
		    If parameters.Count > 0 Then
		      Var idsJson As String = parameters(0).StringValue
		      DeleteConversations(idsJson)
		    End If
		    
		  Case "requestIDEProjects"
		    // User clicked on the IDE status to see available projects.
		    SendIDEProjectsToUI
		    
		  Case "connectToIDE"
		    // User clicked the Connect button to attempt IDE connection.
		    ConnectToIDEFromUI
		    
		  Case "selectIDEProject"
		    // User selected a project from the popup.
		    // First parameter is the project index.
		    If parameters.Count > 0 Then
		      Var projectIndex As Integer = parameters(0).IntegerValue
		      SelectIDEProject(projectIndex)
		    End If
		    
		  Case "checkProjectSwitch"
		    // User wants to switch projects - check if warning is needed.
		    // First parameter is the project index.
		    If parameters.Count > 0 Then
		      Var projectIndex As Integer = parameters(0).IntegerValue
		      CheckProjectSwitch(projectIndex)
		    End If
		    
		  Case "disconnectFromIDE"
		    // User clicked the Disconnect button.
		    DisconnectFromIDEFromUI
		    
		  Case "projectConnectNewConversation"
		    // User chose to create new conversation for a newly connected project.
		    // First parameter is the project path, second is the project name.
		    
		    // Get project info from parameters.
		    Var projectPath As String = ""
		    Var projectName As String = ""
		    If parameters.Count > 0 Then projectPath = parameters(0).StringValue
		    If parameters.Count > 1 Then projectName = parameters(1).StringValue
		    
		    // Start new conversation.
		    StartNewConversation
		    
		    // Associate with the new project.
		    mOriginalProjectPath = projectPath
		    mOriginalProjectName = projectName
		    
		    // Update status indicator.
		    UpdateIDEStatusIndicator
		    
		  Case "stopStream"
		    // User clicked the Stop button to cancel the streaming response.
		    If mIsStreaming And mClient <> Nil And mStreamHandler <> Nil Then
		      mClient.CancelForDelegate(mStreamHandler)
		    End If
		    
		  Case "confirmCompaction"
		    // User clicked the Compact button to confirm conversation compaction.
		    StartCompaction
		    
		  Case "cancelCompaction"
		    // User dismissed the compaction dialog.
		    HideCompactionWarning
		    
		  Case "jsLog"
		    // JavaScript is sending a log message for debugging.
		    // First parameter is the log level, second is the message.
		    If parameters.Count > 1 Then
		      Var level As String = parameters(0).StringValue
		      Var msg As String = parameters(1).StringValue
		      Select Case level
		      Case "error"
		        LogKit.Error("JS: " + msg)
		        System.DebugLog("JS ERROR: " + msg)
		      Case "warn"
		        LogKit.Warning("JS: " + msg)
		        System.DebugLog("JS WARN: " + msg)
		      Else
		        LogKit.Normal("JS: " + msg)
		        System.DebugLog("JS INFO: " + msg)
		      End Select
		    End If
		    
		  Case "copyToClipboard"
		    // JavaScript is requesting to copy text to the clipboard.
		    // Used as fallback when navigator.clipboard is unavailable (Windows WebView2).
		    If parameters.Count > 0 Then
		      Var text As String = parameters(0).StringValue
		      Var c As New Clipboard
		      c.Text = text
		      c.Close
		    End If
		    
		  Case "openInBrowser"
		    // JavaScript is requesting to open a URL in the system's default browser.
		    If parameters.Count > 0 Then
		      Var url As String = parameters(0).StringValue
		      If url <> "" Then
		        System.GotoURL(url)
		      End If
		    End If
		    
		  Case "searchConversations"
		    // User is searching for conversations.
		    // First parameter is the search query.
		    If parameters.Count > 0 Then
		      Var query As String = parameters(0).StringValue
		      HandleSearchConversations(query)
		    End If
		    
		  Case "clearSearch"
		    // User cleared the search - restore the full conversation list.
		    RefreshConversationsList
		    
		  End Select
		  
		  Return ""
		  
		End Function
	#tag EndEvent
	#tag Event
		Sub DocumentComplete(url as String)
		  /// Called when the HTML document has finished loading.
		  ///
		  /// This triggers the asynchronous connection check so the window
		  /// can display immediately while the connection is verified in the background.
		  /// If no valid provider is configured, shows the error message instead.
		  ///
		  /// @param URL The URL that finished loading (not used).
		  
		  #Pragma Unused URL
		  
		  // Set the expand thinking preference from user settings.
		  Var expandThinking As Boolean = App.Preferences.ExpandThinkingByDefault
		  ConversationViewer.ExecuteJavaScript("setExpandThinkingDefault(" + If(expandThinking, "true", "false") + ");")
		  
		  // Set the expand tool calls preference from user settings.
		  Var expandToolCalls As Boolean = App.Preferences.ExpandToolCallsByDefault
		  ConversationViewer.ExecuteJavaScript("setExpandToolCallsDefault(" + If(expandToolCalls, "true", "false") + ");")
		  
		  // Set whether responses should be copied as their original Markdown source.
		  Me.ExecuteJavaScript("setCopyResponsesAsMarkdown(" + App.Preferences.CopyResponsesAsMarkdown.ToString.Lowercase + ");")
		  
		  // Check if we have a valid provider before attempting connection.
		  If mHasValidProvider And mClient <> Nil Then
		    // Have a valid provider - start the async connection check.
		    CheckConnectionAsync
		  Else
		    // No valid provider - show error message in the UI.
		    DisableChatUI(mConnectionError)
		  End If
		  
		  // Load recent conversations into the sidebar.
		  RefreshConversationsList
		  
		  // Set initial IDE connection status.
		  UpdateIDEStatusIndicator
		  
		End Sub
	#tag EndEvent
	#tag Event
		Function CancelLoad(URL as String) As Boolean
		  /// Intercepts link clicks and opens external URLs in the default browser.
		  ///
		  /// This prevents hyperlinks from navigating within the HTMLViewer, which would
		  /// replace the chat UI with no way to navigate back.
		  ///
		  /// @param URL The URL that the user clicked.
		  /// @return True to cancel navigation (external links), False to allow (internal).
		  
		  // Only intercept http:// and https:// URLs.
		  If URL.BeginsWith("http://") Or URL.BeginsWith("https://") Then
		    // Open the URL in the user's default browser.
		    System.GotoURL(URL)
		    // Cancel the navigation within the HTMLViewer.
		    Return True
		  End If
		  
		  // Allow other URLs (about:blank, data:, etc.) to load normally.
		  Return False
		  
		End Function
	#tag EndEvent
#tag EndEvents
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
		Name="Interfaces"
		Visible=true
		Group="ID"
		InitialValue=""
		Type="String"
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
		Name="Width"
		Visible=true
		Group="Size"
		InitialValue="600"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Height"
		Visible=true
		Group="Size"
		InitialValue="400"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MinimumWidth"
		Visible=true
		Group="Size"
		InitialValue="64"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MinimumHeight"
		Visible=true
		Group="Size"
		InitialValue="64"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MaximumWidth"
		Visible=true
		Group="Size"
		InitialValue="32000"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MaximumHeight"
		Visible=true
		Group="Size"
		InitialValue="32000"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Type"
		Visible=true
		Group="Frame"
		InitialValue="0"
		Type="Types"
		EditorType="Enum"
		#tag EnumValues
			"0 - Document"
			"1 - Movable Modal"
			"2 - Modal Dialog"
			"3 - Floating Window"
			"4 - Plain Box"
			"5 - Shadowed Box"
			"6 - Rounded Window"
			"7 - Global Floating Window"
			"8 - Sheet Window"
			"9 - Modeless Dialog"
		#tag EndEnumValues
	#tag EndViewProperty
	#tag ViewProperty
		Name="Title"
		Visible=true
		Group="Frame"
		InitialValue="Untitled"
		Type="String"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasCloseButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasMaximizeButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasMinimizeButton"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasFullScreenButton"
		Visible=true
		Group="Frame"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasTitleBar"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Resizeable"
		Visible=true
		Group="Frame"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="Composite"
		Visible=false
		Group="OS X (Carbon)"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MacProcID"
		Visible=false
		Group="OS X (Carbon)"
		InitialValue="0"
		Type="Integer"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="FullScreen"
		Visible=true
		Group="Behavior"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="DefaultLocation"
		Visible=true
		Group="Behavior"
		InitialValue="2"
		Type="Locations"
		EditorType="Enum"
		#tag EnumValues
			"0 - Default"
			"1 - Parent Window"
			"2 - Main Screen"
			"3 - Parent Window Screen"
			"4 - Stagger"
		#tag EndEnumValues
	#tag EndViewProperty
	#tag ViewProperty
		Name="Visible"
		Visible=true
		Group="Behavior"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="ImplicitInstance"
		Visible=true
		Group="Window Behavior"
		InitialValue="True"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="HasBackgroundColor"
		Visible=true
		Group="Background"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="BackgroundColor"
		Visible=true
		Group="Background"
		InitialValue="&cFFFFFF"
		Type="ColorGroup"
		EditorType="ColorGroup"
	#tag EndViewProperty
	#tag ViewProperty
		Name="Backdrop"
		Visible=true
		Group="Background"
		InitialValue=""
		Type="Picture"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MenuBar"
		Visible=true
		Group="Menus"
		InitialValue=""
		Type="DesktopMenuBar"
		EditorType=""
	#tag EndViewProperty
	#tag ViewProperty
		Name="MenuBarVisible"
		Visible=true
		Group="Deprecated"
		InitialValue="False"
		Type="Boolean"
		EditorType=""
	#tag EndViewProperty
#tag EndViewBehavior
