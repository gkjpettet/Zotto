#tag Class
Protected Class App
Inherits CustomApp
	#tag Event
		Sub MenuBarSelected()
		  EditSettings.Shortcut = "Cmd-,"
		End Sub
	#tag EndEvent

	#tag Event
		Sub NotificationReceived(n As Notification)
		  /// Handles incoming notifications.
		  
		  Select Case n.Key
		  Case Notifications.IDE_PROJECT_SELECTED
		    // A project was selected in the IDE - parse it.
		    If n.Data IsA IDEProject Then
		      ParseSelectedProject(IDEProject(n.Data))
		    End If
		    // Note: The chat window is already shown at startup.
		    // Project parsing happens in the background.
		    
		  Case Notifications.APPEARANCE_CHANGED
		    // The OS appearance changed (light/dark mode).
		    // If automatic switching is enabled, switch to the appropriate theme.
		    HandleAppearanceChanged
		    
		  End Select
		  
		End Sub
	#tag EndEvent

	#tag Event , Description = 54686520617070206973206F70656E696E672E200A54686520604F70656E696E6760206576656E7420697320746865206669727374206576656E742063616C6C6564207768656E20796F757220617070207374617274732E0A546865206041637469766174656460206576656E742069732063616C6C65642061667465722074686520604F70656E696E6760206576656E742E
		Sub Opening()
		  Self.Name = "Zotto"
		  
		  InitialiseFilesAndFolders
		  
		  Try
		    DatabaseManager.DatabaseFile = _
		    New FolderItem(Preferences.DatabasePath, FolderItem.PathModes.Native)
		  Catch e As RuntimeException
		    DatabaseManager.DatabaseFile = Nil
		  End Try
		  
		  If Not DatabaseManager.Connect Then
		    MessageBox("Unable to connect to database. The database file in your preferences is `" + _
		    Preferences.DatabasePath + "`")
		    Quit
		  End If
		  
		  DefineAvailableTools
		  
		  // Listen for notifications.
		  Self.ListenForKey(Notifications.IDE_PROJECT_SELECTED)
		  Self.ListenForKey(Notifications.APPEARANCE_CHANGED)
		  
		  // Check if automatic theme switching is needed based on current OS appearance.
		  // This handles the case where the OS appearance changed while Zotto was not running.
		  HandleAppearanceChanged
		  
		  // Show the chat window immediately so the user sees the app is responsive.
		  ShowChatWindow
		  
		  // Defer IDE connection to happen asynchronously after the window is visible.
		  // This prevents blocking the UI during startup.
		  mIDEInitTimer = New Timer
		  mIDEInitTimer.Period = 100 // Short delay to let window draw.
		  mIDEInitTimer.RunMode = Timer.RunModes.Single
		  AddHandler mIDEInitTimer.Action, AddressOf IDEInitTimerAction
		  mIDEInitTimer.Enabled = True
		  
		End Sub
	#tag EndEvent

	#tag Event
		Function UnhandledException(error As RuntimeException) As Boolean
		  /// Logs unhandled exceptions via LogKit for post-mortem analysis.
		  /// Returns False to allow the default Xojo error dialog to appear.
		  
		  // Build a comprehensive error log entry.
		  Var errorType As String = Introspection.GetType(error).Name
		  Var errorMessage As String = If(error.Message <> "", error.Message, "(no message)")
		  Var stackTrace As String = String.FromArray(error.Stack, EndOfLine)
		  
		  // Log the exception details.
		  Try
		    LogKit.Error("UNHANDLED EXCEPTION: " + errorType + " - " + errorMessage)
		    If stackTrace <> "" Then
		      LogKit.Error("Stack trace:" + EndOfLine + stackTrace)
		    End If
		  Catch
		    // If logging fails, there's nothing more we can do.
		  End Try
		  
		  // Return False to show the default Xojo error dialog.
		  Return False
		  
		End Function
	#tag EndEvent


	#tag MenuHandler
		Function EditSettings() As Boolean Handles EditSettings.Action
		  WinSettings.Show
		  
		  Return True
		  
		End Function
	#tag EndMenuHandler

	#tag MenuHandler
		Function HelpAbout() As Boolean Handles HelpAbout.Action
		  /// Shows the About window.
		  WinAbout.Show
		  Return True
		End Function
	#tag EndMenuHandler

	#tag MenuHandler
		Function WindowChatWindow() As Boolean Handles WindowChatWindow.Action
		  /// Shows the chat window, creating it if necessary.
		  ///
		  /// If a WinChat window already exists, it is brought to the front.
		  /// Otherwise, a new WinChat window is created and shown.
		  
		  // Check if there's already a WinChat window open.
		  For i As Integer = 0 To WindowCount - 1
		    If WindowAt(i) IsA WinChat Then
		      // Already have a chat window - bring it to front.
		      WindowAt(i).Show
		      Return True
		    End If
		  Next i
		  
		  // No WinChat window exists - create a new one.
		  ShowChatWindow
		  
		  Return True
		  
		End Function
	#tag EndMenuHandler


	#tag Method, Flags = &h0, Description = 417474656D70747320746F20636F6E6E65637420746F2074686520586F6A6F204944452E2052657475726E73205472756520696620636F6E6E656374696F6E20737563636565646564206F7220494445207761732072756E6E696E672E
		Function ConnectToIDE() As Boolean
		  /// Attempts to connect to the Xojo IDE.
		  /// Does not show any dialogs - the sidebar UI handles connection status display.
		  /// Returns True if connection succeeded, False otherwise.
		  
		  // Create the IDE client.
		  Self.IDEClient = New IDEClient
		  
		  // Check if the IDE is running.
		  If Not Self.IDEClient.IsIDERunning Then
		    // IDE not running - leave IDEClient as Nil, sidebar will show disconnected state.
		    LogKit.Normal("App.ConnectToIDE: IDE is not running.")
		    IDEClient = Nil
		    Return False
		  End If
		  
		  // The IDE is running - attempt to connect.
		  If Not IDEClient.Connect Then
		    LogKit.Error("App.ConnectToIDE: Unable to connect to the IDE.")
		    IDEClient = Nil
		    Return False
		  End If
		  
		  // Get a list of open projects.
		  If Not IDEClient.RefreshOpenProjects Then
		    LogKit.Error("App.ConnectToIDE: Connected to IDE but failed to query open projects.")
		    Return True // Still connected, just couldn't get projects.
		  End If
		  
		  // Get the projects currently open in the Xojo IDE.
		  Var projects() As IDEProject = IDEClient.OpenProjects
		  
		  Select Case projects.Count
		  Case 0
		    // No projects open - that's OK, the user can open one later.
		    LogKit.Normal("IDE connected but no projects are open.")
		    
		  Case 1
		    // Single project - auto-select it.
		    If IDEClient.SelectProject(0) Then
		      LogKit.Normal("Auto-selected project: " + projects(0).DisplayName)
		    End If
		    
		  Else
		    // Multiple projects open - don't auto-select any.
		    // The user can pick from the IDE status popup in the chat window sidebar.
		    LogKit.Normal("IDE connected with " + projects.Count.ToString + " projects open. User can select from sidebar.")
		  End Select
		  
		  Return True
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4C6F61647320616E642072656769737465727320616C6C20656E61626C6564204D435020736572766572732066726F6D207468652064617461626173652E
		Private Sub DefineAvailableTools()
		  /// Loads and registers all enabled MCP servers from the database.
		  
		  MCPRegistry.RefreshServersFromDatabase
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 48616E646C657320617574C6F6D617469632074068656D652073776974636869C6E67207768656E204F5320617070656172616E6365206368616E6765732
		Private Sub HandleAppearanceChanged()
		  /// Handles automatic theme switching when OS appearance changes.
		  ///
		  /// If the user has enabled automatic theme switching, this method switches
		  /// to Zotto Dark when the OS is in dark mode, or Zotto Light when in light mode.
		  /// User customizations to preset themes are preserved.
		  
		  // Check if automatic switching is enabled.
		  If Not Preferences.AutoSwitchAppearance Then
		    Return
		  End If
		  
		  // Determine the target theme based on OS appearance.
		  Var targetThemeName As String
		  If Color.IsDarkMode Then
		    targetThemeName = "Zotto Dark"
		  Else
		    targetThemeName = "Zotto Light"
		  End If
		  
		  // Only switch if the current theme is different.
		  If Preferences.ActiveThemeName = targetThemeName Then
		    Return
		  End If
		  
		  // Find and activate the target theme.
		  Var themes() As Theme = ThemeManager.GetAllThemes
		  For Each t As Theme In themes
		    If t.Name = targetThemeName Then
		      ThemeManager.SetActiveTheme(t)
		      Exit
		    End If
		  Next t
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 54696D65722068616E646C657220666F72206465666572726564204944452069C6E697469616C697A6174696F6E2
		Private Sub IDEInitTimerAction(sender As Timer)
		  /// Timer handler for deferred IDE initialization.
		  ///
		  /// This runs after the chat window is visible, preventing the IDE connection
		  /// process from blocking the initial window display.
		  ///
		  /// @param sender The timer that triggered this event.
		  
		  #Pragma Unused sender
		  
		  // Clean up the timer.
		  If mIDEInitTimer <> Nil Then
		    RemoveHandler mIDEInitTimer.Action, AddressOf IDEInitTimerAction
		    mIDEInitTimer = Nil
		  End If
		  
		  // Now initialise the IDE connection.
		  InitialiseIDEConnection
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 496E697469616C69736573207468652072657175697265642066696C657320616E6420666F6C646572732028696E636C7564696E6720707265666572656E6365732920746861742074686520617070206E6565647320746F2066756E6374696F6E2E
		Private Sub InitialiseFilesAndFolders()
		  /// Initialises the required files and folders (including preferences) that the 
		  /// app needs to function.
		  
		  // Application data folder.
		  AppData = SpecialFolder.ApplicationData.Child(App.Name)
		  If Not AppData.Exists Then AppData.CreateFolder
		  
		  // Enable logging.
		  Var logFile As FolderItem = AppData.Child("log.db")
		  LogKit.Open(logFile)
		  
		  // Preferences.
		  Self.Preferences = New AppPreferences(AppData.Child("preferences.toml"))
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 417474656D70747320746F20636F6E6E65637420746F2074686520586F6A6F204944452E2053686F777320617070726F707269617465206469616C6F6773206261736564206F6E2049444520737461746520616E64206E756D626572206F66206F70656E2070726F6A656374732E
		Private Sub InitialiseIDEConnection()
		  /// Attempts to connect to the Xojo IDE.
		  /// Does not show any dialogs - the sidebar UI handles connection status display.
		  ///
		  /// Note: The chat window is already visible when this method is called.
		  /// IDE connection happens in the background after window display.
		  
		  // Delegate to the public method that can also be called from WinChat.
		  Call ConnectToIDE()
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 50617273657320746865207370656369666965642070726F6A65637420696E746F20616E20696E2D6D656D6F72792041535420616E642073746F72657320697420696E206050617273656450726F6A656374602E
		Private Sub ParseSelectedProject(project As IDEProject)
		  /// Parses the specified project into an in-memory AST and stores it in `ParsedProject`.
		  ///
		  /// This method is called when a project is selected in the IDE.
		  /// Supports both .xojo_project (text) and .xojo_xml_project (XML) formats.
		  /// The detected format is stored in `ParsedProjectFormat`.
		  
		  // Validate the project has a path.
		  If project = Nil Or project.ShellPath = "" Then
		    LogKit.Error("App.ParseSelectedProject: No project path available.")
		    Self.ParsedProject = Nil
		    Self.ParsedProjectFormat = XojoProjectFormat.Unknown
		    Return
		  End If
		  
		  // Parse the project using the appropriate parser based on format.
		  Var lastError As String
		  Var detectedFormat As Double
		  Self.ParsedProject = ProjectParserHelper.ParseProject(project.ShellPath, lastError, detectedFormat)
		  Self.ParsedProjectFormat = detectedFormat
		  
		  If Self.ParsedProject = Nil Then
		    LogKit.Error("App.ParseSelectedProject: Failed to parse project - " + lastError)
		  Else
		    Var formatName As String = If(detectedFormat = XojoProjectFormat.XMLFormat, "XML", "Text")
		    LogKit.Normal("App.ParseSelectedProject: Successfully parsed " + formatName + " project '" + _
		    Self.ParsedProject.Name + "' with " + Self.ParsedProject.AllItems.Count.ToString + " items.")
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53686F777320746865206D61696E206368617420696E746572666163652E
		Private Sub ShowChatWindow()
		  /// Shows the main chat interface.
		  ///
		  /// This method creates and displays a new WinChat window. If there's an error
		  /// connecting to the LLM provider, WinChat will handle it and close itself.
		  
		  Var chatWindow As New WinChat
		  chatWindow.Show
		  
		End Sub
	#tag EndMethod

	#tag Property, Flags = &h0, Description = 546865206170702773206461746120666F6C646572202877697468696E20746865204F53204170706C69636174696F6E4461746120666F6C646572292E
		AppData As FolderItem
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652049444520636C69656E7420666F7220636F6D6D756E69636174696E6720776974682074686520586F6A6F204944452E204D6179206265204E696C2E
		IDEClient As IDEClient
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54696D657220666F72206465666572726564204944452069C6E697469616C697A6174696F6E2
		Private mIDEInitTimer As Timer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652070617273656420415354206F66207468652063757272656E746C792073656C65637465642070726F6A6563742E204E696C206966206E6F2070726F6A656374206973206C6F616465642E
		ParsedProject As XKProject
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520666F726D6174206F66207468652063757272656E746C792070617273656420707206F6A65637420285860F6A6F50726F6A656374466F726D61742E54657874466F726D6174206F7220584D4C466F726D6174292E
		ParsedProjectFormat As Double = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520707265666572656E63657320666F7220746865206170702E
		Preferences As AppPreferences
	#tag EndProperty


	#tag Constant, Name = kEditClear, Type = String, Dynamic = False, Default = \"&Delete", Scope = Public
		#Tag Instance, Platform = Windows, Language = Default, Definition  = \"&Delete"
		#Tag Instance, Platform = Linux, Language = Default, Definition  = \"&Delete"
	#tag EndConstant

	#tag Constant, Name = kFileClose, Type = String, Dynamic = False, Default = \"Close", Scope = Public
	#tag EndConstant

	#tag Constant, Name = kFileCloseShortcut, Type = String, Dynamic = False, Default = \"", Scope = Public
		#Tag Instance, Platform = Mac OS, Language = Default, Definition  = \"Cmd+W"
		#Tag Instance, Platform = Windows, Language = Default, Definition  = \"Ctrl+W"
		#Tag Instance, Platform = Linux, Language = Default, Definition  = \"Ctrl+W"
	#tag EndConstant

	#tag Constant, Name = kFileQuit, Type = String, Dynamic = False, Default = \"&Quit", Scope = Public
		#Tag Instance, Platform = Windows, Language = Default, Definition  = \"E&xit"
	#tag EndConstant

	#tag Constant, Name = kFileQuitShortcut, Type = String, Dynamic = False, Default = \"", Scope = Public
		#Tag Instance, Platform = Mac OS, Language = Default, Definition  = \"Cmd+Q"
		#Tag Instance, Platform = Linux, Language = Default, Definition  = \"Ctrl+Q"
	#tag EndConstant


	#tag ViewBehavior
		#tag ViewProperty
			Name="Name"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Index"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Super"
			Visible=false
			Group="ID"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Left"
			Visible=false
			Group="Position"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Top"
			Visible=false
			Group="Position"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowAutoQuit"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AllowHiDPI"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BugVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Copyright"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Description"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="LastWindowIndex"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MajorVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MinorVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="NonReleaseVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="RegionCode"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="StageCode"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Version"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="string"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="_CurrentEventTime"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ProcessID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ParsedProjectFormat"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
