#tag Module
Protected Module ThemeManager
	#tag Method, Flags = &h1, Description = 436C656172732074686520636163686564206163746976652074068656D652C20666F72636096E67206120726566726573682006F6E206E657874206163636573732
		Protected Sub ClearCache()
		  /// Clears the cached active theme, forcing a refresh on next access.
		  
		  mActiveTheme = Nil
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4372656174657320746865206406566617056C742044061726B207072657365742007468656D652E
		Protected Function CreateDarkTheme() As Theme
		  /// Creates the default Dark preset theme.
		  /// If the user has saved customizations, those are applied on top of the defaults.
		  
		  // Check for saved customizations first.
		  Var savedTheme As Theme = App.Preferences.GetPresetThemeOverride("Zotto Dark")
		  If savedTheme <> Nil Then
		    // Return the saved customizations but ensure it's marked as built-in.
		    savedTheme.IsBuiltIn = True
		    Return savedTheme
		  End If
		  
		  Var t As New Theme("Zotto Dark", True)
		  
		  // Theme colors - current defaults from chat.css
		  t.BgPrimary = &c1a1a1a
		  t.BgSecondary = &c242424
		  t.BgTertiary = &c2d2d2d
		  t.TextPrimary = &ce0e0e0
		  t.TextSecondary = &ca0a0a0
		  t.TextMuted = &c6a6a6a
		  t.Accent = &c7aa2f7
		  t.AiAccent = &c9ece6a
		  t.ToolAccent = &ce0af68
		  t.ThinkingAccent = &cbb9af7
		  t.Success = &c9ece6a // Green for completed, connected states
		  t.Failure = &ce06c75 // Red for errors, delete actions
		  t.BorderColor = &c3a3a3a
		  t.ButtonText = &cffffff // White text for buttons on accent backgrounds
		  t.InputBg = &c1a1a1a // Same as BgPrimary for the input field
		  
		  // Syntax highlighting (matches Xojo IDE Dark Theme)
		  t.SyntaxComment = &cFB4753
		  t.SyntaxPunctuation = &cFFFFFF
		  t.SyntaxNumber = &c2ECB46
		  t.SyntaxString = &cCF00EE
		  t.SyntaxOperator = &cFFFFFF
		  t.SyntaxKeyword = &c0E79FE
		  t.SyntaxFunction = &c0E79FE
		  t.SyntaxVariable = &cFFFFFF
		  
		  // Fonts - using system fonts for UI, monospace for code.
		  // "System" uses the platform's native UI font stack.
		  // "Consolas" is cross-platform (Windows native, fallback on Mac).
		  t.FontUIFamily = "System"
		  t.FontUISize = 13
		  t.FontSmallUIFamily = "System"
		  t.FontSmallUISize = 11
		  t.FontConversationFamily = "System"
		  t.FontConversationSize = 14
		  t.FontCodeFamily = "Consolas"
		  t.FontCodeSize = 13
		  
		  Return t
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4372656174657320746865204C69676874207072657365742007468656D652
		Protected Function CreateLightTheme() As Theme
		  /// Creates the Light preset theme.
		  /// If the user has saved customizations, those are applied on top of the defaults.
		  
		  // Check for saved customizations first.
		  Var savedTheme As Theme = App.Preferences.GetPresetThemeOverride("Zotto Light")
		  If savedTheme <> Nil Then
		    // Return the saved customizations but ensure it's marked as built-in.
		    savedTheme.IsBuiltIn = True
		    Return savedTheme
		  End If
		  
		  Var t As New Theme("Zotto Light", True)
		  
		  // Theme colors - light mode palette
		  t.BgPrimary = &cffffff
		  t.BgSecondary = &cf5f5f5
		  t.BgTertiary = &ce8e8e8
		  t.TextPrimary = &c1a1a1a
		  t.TextSecondary = &c555555
		  t.TextMuted = &c888888
		  t.Accent = &c2563eb
		  t.AiAccent = &c16a34a
		  t.ToolAccent = &cca8a04
		  t.ThinkingAccent = &c9333ea
		  t.Success = &c16a34a // Green for completed, connected states
		  t.Failure = &cdc2626 // Red for errors, delete actions
		  t.BorderColor = &cd1d5db
		  t.ButtonText = &cffffff // White text for buttons on accent backgrounds
		  t.InputBg = &cffffff // Same as BgPrimary for the input field
		  
		  // Syntax highlighting (matches Xojo IDE Light Theme)
		  t.SyntaxComment = &c7D0E17
		  t.SyntaxPunctuation = &c000000
		  t.SyntaxNumber = &c2FBF47
		  t.SyntaxString = &cBC00D8
		  t.SyntaxOperator = &c000000
		  t.SyntaxKeyword = &c0C6FFE
		  t.SyntaxFunction = &c0C6FFE
		  t.SyntaxVariable = &c000000
		  
		  // Fonts - using system fonts for UI, monospace for code.
		  // "System" uses the platform's native UI font stack.
		  // "Consolas" is cross-platform (Windows native, fallback on Mac).
		  t.FontUIFamily = "System"
		  t.FontUISize = 13
		  t.FontSmallUIFamily = "System"
		  t.FontSmallUISize = 11
		  t.FontConversationFamily = "System"
		  t.FontConversationSize = 14
		  t.FontCodeFamily = "Consolas"
		  t.FontCodeSize = 13
		  
		  Return t
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 44656C657465732061206307573746EFBFBDEFBFBD46EFBFBD56EFBFBD2062790206EFBFBD0D652E2052657475726E732054727565206966207468656D065207761732064656EFBFBD4656042E
		Protected Function DeleteCustomTheme(themeName As String) As Boolean
		  /// Deletes a custom theme by name. Returns True if theme was deleted.
		  
		  // Cannot delete preset themes
		  Var presets() As Theme = GetPresetThemes
		  For Each t As Theme In presets
		    If t.Name = themeName Then
		      Return False
		    End If
		  Next
		  
		  // Get existing custom themes
		  Var themes() As Theme = App.Preferences.GetCustomThemes()
		  
		  // Find and remove the theme
		  For i As Integer = themes.LastIndex DownTo 0
		    If themes(i).Name = themeName Then
		      themes.RemoveAt(i)
		      App.Preferences.SetCustomThemes(themes)
		      
		      // If this was the active theme, switch to Dark
		      If mActiveTheme <> Nil And mActiveTheme.Name = themeName Then
		        mActiveTheme = Nil
		        App.Preferences.ActiveThemeName = DEFAULT_THEME_NAME
		        NotificationCentre.Send(Nil, Notifications.THEME_CHANGED)
		      End If
		      
		      Return True
		    End If
		  Next
		  
		  Return False
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 43726561746573206120636F7079206F662061207468656D6520776974682061206E6577206E616D0652
		Protected Function DuplicateTheme(t As Theme, newName As String) As Theme
		  /// Creates a copy of a theme with a new name.
		  
		  If t = Nil Then Return Nil
		  
		  Var copy As Theme = t.Clone
		  copy.Name = newName
		  copy.IsBuiltIn = False
		  
		  Return copy
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 4578706F72747320612074068656D6520746F2061204A534F4E2066696C652E2052657475726E7320547275652069662073756363605737366756C2E
		Protected Function ExportTheme(t As Theme, file As FolderItem) As Boolean
		  /// Exports a theme to a JSON file. Returns True if successful.
		  
		  If t = Nil Or file = Nil Then Return False
		  
		  Try
		    Var json As JSONItem = t.ToJSON
		    Var output As TextOutputStream = TextOutputStream.Create(file)
		    output.Write(json.ToString)
		    output.Close
		    Return True
		    
		  Catch e As RuntimeException
		    LogKit.Error("ThemeManager.ExportTheme error: " + e.Message)
		    Return False
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E732074686520637507272656E746C7920616374697665207468656D652
		Protected Function GetActiveTheme() As Theme
		  /// Returns the currently active theme.
		  
		  // Return cached theme if available
		  If mActiveTheme <> Nil Then
		    Return mActiveTheme
		  End If
		  
		  // Get active theme name from preferences
		  Var themeName As String = App.Preferences.ActiveThemeName
		  
		  // First check preset themes
		  Var presets() As Theme = GetPresetThemes
		  For Each t As Theme In presets
		    If t.Name = themeName Then
		      mActiveTheme = t
		      Return mActiveTheme
		    End If
		  Next
		  
		  // Then check custom themes
		  Var customs() As Theme = GetCustomThemes
		  For Each t As Theme In customs
		    If t.Name = themeName Then
		      mActiveTheme = t
		      Return mActiveTheme
		    End If
		  Next
		  
		  // Fall back to Dark theme if not found
		  mActiveTheme = CreateDarkTheme
		  Return mActiveTheme
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320616C6C20617661696C61626C65207468656D65732028707265736574202B20637573746F6D292E
		Protected Function GetAllThemes() As Theme()
		  /// Returns all available themes (preset + custom).
		  /// Custom themes with the same name as preset themes are filtered out to prevent duplicates.
		  
		  Var themes() As Theme
		  
		  // Add presets first and build a set of preset names.
		  Var presets() As Theme = GetPresetThemes
		  Var presetNames As New Dictionary
		  For Each t As Theme In presets
		    themes.Add(t)
		    presetNames.Value(t.Name) = True
		  Next
		  
		  // Add custom themes, but skip any that have the same name as a preset.
		  // This handles legacy data where built-in themes were erroneously saved as custom themes.
		  Var customs() As Theme = GetCustomThemes
		  For Each t As Theme In customs
		    If Not presetNames.HasKey(t.Name) Then
		      themes.Add(t)
		    End If
		  Next
		  
		  Return themes
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320616E206172726179206F6620757365722D63726561746564020637573746F6D207468656D65732066726F6D207072656665726056E6365732E
		Protected Function GetCustomThemes() As Theme()
		  /// Returns an array of user-created custom themes from preferences.
		  
		  Return App.Preferences.GetCustomThemes()
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 52657475726E7320616E206172726179206F66206275696C742D696E207072657365742074068656D6573202840461726B2C204C696768074292
		Protected Function GetPresetThemes() As Theme()
		  /// Returns an array of built-in preset themes (Zotto Dark, Zotto Light).
		  
		  Var themes() As Theme
		  themes.Add(CreateDarkTheme)
		  themes.Add(CreateLightTheme)
		  Return themes
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 496D706F72747320612074068656D652066726F6D2061204A534F4E2066696C652E2052657475726E73204E696C206960620696D706F7274206661696C732E
		Protected Function ImportTheme(file As FolderItem) As Theme
		  /// Imports a theme from a JSON file. Returns Nil if import fails.
		  
		  If file = Nil Or Not file.Exists Then Return Nil
		  
		  Try
		    Var input As TextInputStream = TextInputStream.Open(file)
		    Var content As String = input.ReadAll
		    input.Close
		    
		    Var json As New JSONItem(content)
		    Return Theme.FromJSON(json)
		    
		  Catch e As RuntimeException
		    LogKit.Error("ThemeManager.ImportTheme error: " + e.Message)
		    Return Nil
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 53617665732061206307573746F6D207468656D6520746F207072656665726056E6365732E20557064617465732069662074068656D65206E616D6520616C7265616479206578697374732
		Protected Sub SaveCustomTheme(t As Theme)
		  /// Saves a custom theme to preferences. Updates if theme name already exists.
		  
		  If t = Nil Then Return
		  
		  // Ensure it's marked as not built-in
		  t.IsBuiltIn = False
		  
		  // Get existing custom themes
		  Var themes() As Theme = App.Preferences.GetCustomThemes()
		  
		  // Check if a theme with this name already exists
		  Var found As Boolean = False
		  For i As Integer = 0 To themes.LastIndex
		    If themes(i).Name = t.Name Then
		      themes(i) = t
		      found = True
		      Exit
		    End If
		  Next
		  
		  // Add if not found
		  If Not found Then
		    themes.Add(t)
		  End If
		  
		  // Save back to preferences
		  App.Preferences.SetCustomThemes(themes)
		  
		  // Clear cache if this is the active theme
		  If mActiveTheme <> Nil And mActiveTheme.Name = t.Name Then
		    mActiveTheme = t
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 536574732074686520616374697665207468656D06520616E6420706572736973747320697420746F207072656665726056E6365732E
		Protected Sub SetActiveTheme(t As Theme)
		  /// Sets the active theme and persists it to preferences.
		  
		  If t = Nil Then Return
		  
		  mActiveTheme = t
		  App.Preferences.ActiveThemeName = t.Name
		  
		  // Post notification so UI can update
		  NotificationCentre.Send(Nil, Notifications.THEME_CHANGED)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 436865636B7320696620612074068656D65206E616D6520616C7265616479200657869737473020287072657360574206F7220637573746F6D292E
		Protected Function ThemeNameExists(name As String) As Boolean
		  /// Checks if a theme name already exists (preset or custom).
		  
		  Var themes() As Theme = GetAllThemes
		  For Each t As Theme In themes
		    If t.Name = name Then
		      Return True
		    End If
		  Next
		  
		  Return False
		  
		End Function
	#tag EndMethod


	#tag Property, Flags = &h21, Description = 43616368656420616374697665207468656D652E
		Private mActiveTheme As Theme
	#tag EndProperty


	#tag Constant, Name = DEFAULT_THEME_NAME, Type = String, Dynamic = False, Default = \"Zotto Dark", Scope = Protected, Description = 5468652064656661756C74207468656D65206E616D652E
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
