#tag Class
Protected Class AppPreferences
	#tag Method, Flags = &h0, Description = 4275696C64732074686520737973746562D2070726F6D707420666F7220746865204C4C4D206261736564206F6E207468652075736572277320707265666572666036573
		Function BuildSystemPrompt(projectName As String = "", ideConnected As Boolean = False) As String
		  /// Builds the system prompt for the LLM based on the user's preferences.
		  ///
		  /// Parameters:
		  /// - projectName: The name of the connected project (if any).
		  /// - ideConnected: Whether the IDE is currently connected.
		  ///
		  /// Returns a token-efficient system prompt tailored to the user's coding preferences.
		  
		  Var lines() As String
		  
		  // Core identity (user-customizable).
		  lines.Add(BaseSystemPrompt)
		  lines.Add("")
		  lines.Add("CODING RULES:")
		  
		  // API version rule.
		  Select Case ApiVersion
		  Case CodeStyleOptions.ApiVersionAllowDeprecated
		    lines.Add("- Prefer API 2.0 but use deprecated framework methods when needed.")
		  Else // ApiVersionApi2Only (default)
		    lines.Add("- Use API 2.0 exclusively (Var not Dim, modern method names).")
		  End Select
		  
		  // Comment style rule.
		  Select Case CommentStyle
		  Case CodeStyleOptions.CommentApostrophe
		    lines.Add("- Use ' comments (classic Xojo style).")
		  Case CodeStyleOptions.CommentMinimal
		    lines.Add("- Minimize comments; code should be self-documenting.")
		  Else // CommentDoubleSlash (default)
		    lines.Add("- Use // comments.")
		  End Select
		  
		  // Method documentation rule.
		  Select Case MethodDocs
		  Case CodeStyleOptions.MethodDocsWhenComplex
		    lines.Add("- Add /// docs only for non-trivial methods.")
		  Case CodeStyleOptions.MethodDocsNever
		    lines.Add("- Do not add method documentation comments.")
		  Else // MethodDocsAlways (default)
		    lines.Add("- Start every method with a /// documentation comment.")
		  End Select
		  
		  // Pattern matching guidance.
		  lines.Add("- Match existing patterns in the user's project.")
		  
		  // IDE connection context.
		  If ideConnected And projectName <> "" Then
		    lines.Add("")
		    lines.Add("Project """ + projectName + """ is connected. Use exploration tools before modifying code.")
		  End If
		  
		  // Custom instructions (if any).
		  If CustomInstructions.Trim <> "" Then
		    lines.Add("")
		    lines.Add(CustomInstructions.Trim)
		  End If
		  
		  Return String.FromArray(lines, EndOfLine)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436C6561727320616E79207361766564206F766572726964657320666F722061207072657365742074068656D652
		Sub ClearPresetThemeOverride(themeName As String)
		  /// Clears any saved overrides for a preset theme.
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  If Not appearance.HasKey(KEY_PRESET_THEME_OVERRIDES) Then
		    Return
		  End If
		  
		  Var overrides As Variant = appearance.Value(KEY_PRESET_THEME_OVERRIDES)
		  If Not (overrides IsA Dictionary) Then
		    Return
		  End If
		  
		  Var overridesDict As Dictionary = overrides
		  
		  If overridesDict.HasKey(themeName) Then
		    overridesDict.Remove(themeName)
		    appearance.Value(KEY_PRESET_THEME_OVERRIDES) = overridesDict
		    Save
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E657720707265666572656E63657320696E7374616E63652066726F6D207468652070617373656420544F4D4C2066696C652E20496620707265667346696C6520646F65736E2774206578697374207468656E20697420697320637265617465642E204D617920726169736520616E20496E76616C6964417267756D656E74457863657074696F6E206966207468657265277320616E206973737565207769746820746865207061737365642070726566732066696C652E
		Sub Constructor(prefsFile As FolderItem)
		  /// Creates a new preferences instance from the passed TOML file.
		  /// If prefsFile doesn't exist then it is created.
		  /// May raise an InvalidArgumentException if there's an issue with the passed prefs file.
		  
		  // Keep a reference to this file.
		  mFile = prefsFile
		  
		  // A couple of sanity checks.
		  If mFile = Nil Then
		    Raise New InvalidArgumentException("Cannot create a preferences instance from a Nil object.")
		  End If
		  If mFile.IsFolder Then
		    Raise New InvalidArgumentException("The preferences file should be a file, not a folder.")
		  End If
		  
		  // If the passed file doesn't exist then we'll create a new one and exit.
		  If Not mFile.Exists Then
		    Try
		      Var tout As TextOutputStream = TextOutputStream.Create(prefsFile)
		      tout.Close
		      CreateNew
		      Return
		    Catch e As IOException
		      Raise New InvalidArgumentException("Could not create a new empty preferences file.")
		    End Try
		  End If
		  
		  // Assert that the file passed in is read/writeable.
		  If Not (mFile.IsReadable And mFile.IsWriteable) Then
		    Raise New InvalidArgumentException("The preferences file is not read/writeable.")
		  End If
		  
		  // Load the passed preferences file.
		  Load
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 496E7465726E616C207573652E2043616C6C65642066726F6D2074686520636F6E7374727563746F72207768656E206372656174696E672061206E657720707265666572656E6365732066696C652E20417373756D657320606D46696C656020697320616E20656D70747920746578742066696C652E
		Private Sub CreateNew()
		  /// Internal use. Called from the constructor when creating a new preferences file.
		  /// Assumes `mFile` is an empty text file.
		  ///
		  /// NB: ParseJSON("{}") is a hack to create a case-sensitive dictionary.
		  
		  // This is the root dictionary.
		  mRoot = ParseJSON("{}")
		  
		  // ------------------------------------------
		  // GENERAL
		  // ------------------------------------------
		  Var general As Dictionary = ParseJSON("{}")
		  general.Value(KEY_DATABASE_PATH) = DatabaseManager.DefaultDatabasePath
		  mRoot.Value(KEY_GENERAL) = general
		  
		  // ------------------------------------------
		  // PROVIDERS
		  // ------------------------------------------
		  Var defaultProviders() As Dictionary = Self.DefaultProviders
		  mRoot.Value(KEY_PROVIDERS) = defaultProviders
		  
		  // Pre-populate the cache BEFORE Save() corrupts mRoot.
		  // GetProviders() will use this cache instead of reading from mRoot.
		  For Each providerDict As Dictionary In defaultProviders
		    Try
		      mCachedProviders.Add(ModelProviderDetails.FromDictionary(providerDict))
		    Catch e As InvalidArgumentException
		      // Skip invalid entries (shouldn't happen with defaults).
		    End Try
		  Next providerDict
		  
		  Save
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E73207468652064656661756C742070726F76696465727320617320612064696374696F6E6172792E
		Private Function DefaultProviders() As Dictionary()
		  /// Returns the default providers as a dictionary.
		  
		  Var providers() As Dictionary
		  
		  Var anthropic As New ModelProviderDetails( _
		  "Anthropic", "claude-sonnet-4-20250514", False, True)
		  
		  Var gemini As New ModelProviderDetails( _
		  "Gemini", "gemini-flash-latest", False, True)
		  
		  Var ollama As New ModelProviderDetails( _
		  "Ollama", "", False, True, "http://localhost:11434", "")
		  
		  Var lms As New ModelProviderDetails( _
		  "LM Studio", "", True, True, "http://localhost:1234", "")
		  
		  Var openai As New ModelProviderDetails( _
		  "OpenAI", "gpt-5", False, True)
		  
		  providers.Add(anthropic.ToDictionary)
		  providers.Add(gemini.ToDictionary)
		  providers.Add(ollama.ToDictionary)
		  providers.Add(lms.ToDictionary)
		  providers.Add(openai.ToDictionary)
		  
		  Return providers
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320746865205B617070656172616E63655D2073656374696F6E2064696374696F6E6172792C206372656174696E6720697420696620697420646F65736E2774206578697374
		Private Function GetAppearanceDict() As Dictionary
		  /// Returns the [appearance] section dictionary, creating it if it doesn't exist.
		  
		  If mRoot = Nil Then
		    mRoot = ParseJSON("{}")
		  End If
		  
		  If Not mRoot.HasKey(KEY_APPEARANCE) Then
		    mRoot.Value(KEY_APPEARANCE) = ParseJSON("{}")
		  End If
		  
		  Return mRoot.Value(KEY_APPEARANCE)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52657475726E7320746865205B636F64655374796C655D2073656374696F6E2064696374696F6E6172792C206372656174696E6720697420696620697420646F65736E2774206578697374
		Private Function GetCodeStyleDict() As Dictionary
		  /// Returns the [codeStyle] section dictionary, creating it if it doesn't exist.
		  
		  If mRoot = Nil Then
		    mRoot = ParseJSON("{}")
		  End If
		  
		  If Not mRoot.HasKey(KEY_CODE_STYLE) Then
		    mRoot.Value(KEY_CODE_STYLE) = ParseJSON("{}")
		  End If
		  
		  Return mRoot.Value(KEY_CODE_STYLE)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E206172726179206F6620757365722D637265617465642063757374206F6D207468656D65732E
		Function GetCustomThemes() As Theme()
		  /// Returns an array of user-created custom themes.
		  /// Returns an empty array if no custom themes exist.
		  ///
		  /// NOTE: We use a cached array because TKGenerator.EncodeDictionary corrupts
		  /// the internal mRoot dictionary values when generating TOML. The cache flag
		  /// ensures we return the cache even when it's empty (after deleting all themes).
		  
		  // Return cached themes if the cache has been initialized (even if empty).
		  If mCustomThemesCacheInitialized Then
		    Return mCachedCustomThemes
		  End If
		  
		  Var result() As Theme
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  If Not appearance.HasKey(KEY_CUSTOM_THEMES) Then
		    // Mark cache as initialized even with empty result.
		    mCachedCustomThemes = result
		    mCustomThemesCacheInitialized = True
		    Return result
		  End If
		  
		  // Get the raw value - could be Variant(), Dictionary(), or a TOMLKit type.
		  Var rawValue As Variant = appearance.Value(KEY_CUSTOM_THEMES)
		  Var themesArray() As Variant
		  
		  If rawValue.IsArray Then
		    themesArray = rawValue
		  Else
		    // Not a native array - likely a TOMLKit type from [[customThemes]] syntax.
		    // Log the type for debugging but don't lose the themes.
		    LogKit.Warning("AppPreferences.GetCustomThemes: customThemes is not a native array, type=" + Str(rawValue.Type))
		    
		    // Try to iterate if it's an object with array-like behavior.
		    // Unfortunately we can't easily handle TOMLKit's internal types here.
		    // The themes will need to be re-imported or the TOML manually fixed.
		    mCachedCustomThemes = result
		    mCustomThemesCacheInitialized = True
		    Return result
		  End If
		  
		  For Each item As Variant In themesArray
		    If item IsA Dictionary Then
		      Try
		        result.Add(Theme.FromDictionary(Dictionary(item)))
		      Catch e As RuntimeException
		        LogKit.Error("AppPreferences.GetCustomThemes: Skipping invalid theme - " + e.Message)
		      End Try
		    End If
		  Next item
		  
		  // Cache the result and mark as initialized.
		  mCachedCustomThemes = result
		  mCustomThemesCacheInitialized = True
		  
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320616E79207361766564206F76657272696465730666F722061207072657365742074068656D652C206F72204E696C206966206E6F6E652065786973742E
		Function GetPresetThemeOverride(themeName As String) As Theme
		  /// Returns any saved overrides for a preset theme, or Nil if none exist.
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  If Not appearance.HasKey(KEY_PRESET_THEME_OVERRIDES) Then
		    Return Nil
		  End If
		  
		  Var overrides As Variant = appearance.Value(KEY_PRESET_THEME_OVERRIDES)
		  If Not (overrides IsA Dictionary) Then
		    Return Nil
		  End If
		  
		  Var overridesDict As Dictionary = overrides
		  
		  If Not overridesDict.HasKey(themeName) Then
		    Return Nil
		  End If
		  
		  Var themeData As Variant = overridesDict.Value(themeName)
		  If Not (themeData IsA Dictionary) Then
		    Return Nil
		  End If
		  
		  Try
		    Return Theme.FromDictionary(Dictionary(themeData))
		  Catch e As RuntimeException
		    LogKit.Error("AppPreferences.GetPresetThemeOverride: Failed to parse theme - " + e.Message)
		    Return Nil
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520636F6E6669677572656420617272617920706F662070726F766964657273206F7220616E20656D707479206172726179206966206E6F6E6520617265207365742E
		Function GetProviders() As ModelProviderDetails()
		  /// Returns the configured array of providers or an empty array if none are set.
		  /// Ensures there is always a default provider (LM Studio if none specified).
		  ///
		  /// NOTE: We use a cached array (mCachedProviders) because TKGenerator.EncodeDictionary
		  /// corrupts the internal mRoot dictionary values when generating TOML. Reading from
		  /// mRoot after Save() causes a TypeMismatchException.
		  
		  // If we have cached providers, return them.
		  If mCachedProviders.Count > 0 Then
		    Return mCachedProviders
		  End If
		  
		  // No cache - need to load from mRoot (this only happens on first call or after Load).
		  Var result() As ModelProviderDetails
		  
		  If mRoot = Nil Then Return result
		  
		  If Not mRoot.HasKey(KEY_PROVIDERS) Then
		    mRoot.Value(KEY_PROVIDERS) = DefaultProviders
		    Save
		  End If
		  
		  // Get the raw value and check if it's a native array.
		  Var rawValue As Variant = mRoot.Value(KEY_PROVIDERS)
		  Var providersArray() As Variant
		  
		  If rawValue.IsArray Then
		    providersArray = rawValue
		  Else
		    // Not a native array (likely a TOMLKit type from [[providers]] syntax).
		    // Reset to defaults and populate providersArray directly.
		    LogKit.Error("AppPreferences.GetProviders: Providers is not an array. Resetting to defaults.")
		    Var defaults() As Dictionary = DefaultProviders
		    mRoot.Value(KEY_PROVIDERS) = defaults
		    Save
		    For Each d As Dictionary In defaults
		      providersArray.Add(d)
		    Next d
		  End If
		  
		  For Each providerDict As Variant In providersArray
		    If providerDict IsA Dictionary Then
		      Try
		        result.Add(ModelProviderDetails.FromDictionary(Dictionary(providerDict)))
		      Catch e As InvalidArgumentException
		        // Skip invalid provider entries.
		        LogKit.Error("AppPreferences.GetProviders: Skipping invalid provider entry - " + e.Message)
		      End Try
		    End If
		  Next providerDict
		  
		  // Ensure there is always a default provider.
		  Var hasDefault As Boolean = False
		  For Each p As ModelProviderDetails In result
		    If p.IsDefault Then
		      hasDefault = True
		      Exit
		    End If
		  Next p
		  
		  If Not hasDefault And result.Count > 0 Then
		    // No default found - set LM Studio as default, or first provider if LM Studio not found.
		    Var defaultSet As Boolean = False
		    For Each p As ModelProviderDetails In result
		      If p.Name = DEFAULT_FALLBACK_PROVIDER Then
		        p.IsDefault = True
		        defaultSet = True
		        Exit
		      End If
		    Next p
		    
		    // If LM Studio not found, use the first provider.
		    If Not defaultSet Then
		      result(0).IsDefault = True
		    End If
		    
		    // Save the updated providers (this will also update the cache).
		    SetProviders(result)
		    Return mCachedProviders
		  End If
		  
		  // Cache the result for future calls.
		  mCachedProviders = result
		  
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662061207072657365742074068656D6520686173207361766564206F766572726964657320286375073746F6D697A6174696F6E73292E
		Function HasPresetThemeOverride(themeName As String) As Boolean
		  /// Returns True if a preset theme has saved overrides (customizations).
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  If Not appearance.HasKey(KEY_PRESET_THEME_OVERRIDES) Then
		    Return False
		  End If
		  
		  Var overrides As Variant = appearance.Value(KEY_PRESET_THEME_OVERRIDES)
		  If Not (overrides IsA Dictionary) Then
		    Return False
		  End If
		  
		  Var overridesDict As Dictionary = overrides
		  
		  Return overridesDict.HasKey(themeName)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 496E7465726E616C207573652E2043616C6C65642066726F6D2074686520636F6E7374727563746F72207768656E206C6F6164696E67206120707265666572656E6365732066696C652E20417373756D657320606D46696C656020697320612076616C69642066696C65206F6E206469736B2E204974206D6179206E6F7420626520612076616C696420707265666572656E63652066696C6520686F77657665722E2E2E
		Private Sub Load()
		  /// Internal use.
		  /// Called from the constructor when loading a preferences file.
		  /// Assumes `mFile` is a valid file on disk. It may not be a valid preference file however...
		  
		  Var toml As String
		  
		  Try
		    Var tin As TextInputStream = TextInputStream.Open(mFile)
		    toml = tin.ReadAll
		    tin.Close
		  Catch e As IOException
		    e.Message = "Unable to open the preferences file for reading: " + e.Message
		    Raise e
		  End Try
		  
		  Try
		    mRoot = ParseTOML(toml)
		  Catch e As TOMLKit.TKException
		    e.Message = "Unable to parse the preferences file TOML: " + e.Message
		    Raise e
		  End Try
		  
		  // Pre-populate caches immediately after parsing, BEFORE any Save()
		  // can corrupt mRoot. Getters will use these caches instead of reading from mRoot.
		  PopulateProvidersCache
		  PopulateCustomThemesCache
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 506F70756C6174657320746865206D436163686564437573746F6D5468656D65732061727261792066726F6D206D526F6F742E2043616C6C656420696D6D6564696174656C79206166746572206C6F6164696E6720746F2063617074757265206461746120626566F726520536176652829206973206361C6C65642E
		Private Sub PopulateCustomThemesCache()
		  /// Populates the mCachedCustomThemes array from mRoot.
		  /// Called immediately after loading to capture data before Save() corrupts mRoot.
		  
		  If mRoot = Nil Then
		    mCustomThemesCacheInitialized = True
		    Return
		  End If
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  If Not appearance.HasKey(KEY_CUSTOM_THEMES) Then
		    mCustomThemesCacheInitialized = True
		    Return
		  End If
		  
		  // Clear existing cache.
		  mCachedCustomThemes.RemoveAll
		  
		  // Get the raw value - could be Variant(), Dictionary(), or a TOMLKit type.
		  Var rawValue As Variant = appearance.Value(KEY_CUSTOM_THEMES)
		  
		  // Check if it's a native array we can iterate.
		  If rawValue.IsArray Then
		    Var arr() As Variant = rawValue
		    For Each item As Variant In arr
		      If item IsA Dictionary Then
		        Try
		          mCachedCustomThemes.Add(Theme.FromDictionary(Dictionary(item)))
		        Catch e As RuntimeException
		          LogKit.Error("PopulateCustomThemesCache: Skipping invalid theme - " + e.Message)
		        End Try
		      End If
		    Next item
		  Else
		    // Not a native array - likely a TOMLKit type from [[customThemes]] syntax.
		    // Log the type for debugging.
		    LogKit.Warning("PopulateCustomThemesCache: customThemes is not an array, type=" + Str(rawValue.Type))
		  End If
		  
		  mCustomThemesCacheInitialized = True
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 506F70756C6174657320746865206D43616368656450726F7669646572732061727261792066726F6D206D526F6F742E2043616C6C656420696D6D6564696174656C79206166746572206C6F6164696E6720746F206361706875726520646174612062666F726520536176652829206973206361C6C65642
		Private Sub PopulateProvidersCache()
		  /// Populates the mCachedProviders array from mRoot.
		  /// Called immediately after loading to capture data before Save() corrupts mRoot.
		  
		  If mRoot = Nil Then Return
		  If Not mRoot.HasKey(KEY_PROVIDERS) Then Return
		  
		  // Clear existing cache.
		  mCachedProviders.RemoveAll
		  
		  // Get the raw value - could be Variant(), Dictionary(), or a TOMLKit type.
		  Var rawValue As Variant = mRoot.Value(KEY_PROVIDERS)
		  
		  // Check if it's a native array we can iterate.
		  If rawValue.IsArray Then
		    Var arr() As Variant = rawValue
		    For Each item As Variant In arr
		      If item IsA Dictionary Then
		        Try
		          mCachedProviders.Add(ModelProviderDetails.FromDictionary(Dictionary(item)))
		        Catch e As InvalidArgumentException
		          LogKit.Error("PopulateProvidersCache: Skipping invalid provider - " + e.Message)
		        End Try
		      End If
		    Next item
		  Else
		    // Not a native array - likely a TOMLKit type from [[providers]] syntax.
		    // Log the type for debugging and let GetProviders handle the reset to defaults.
		    LogKit.Error("PopulateProvidersCache: providers is not an array, type=" + Str(rawValue.Type))
		  End If
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 53617665732074686520707265666572656E63657320746F206469736B2E20417373756D65732074686520696E7465726E616C20606D46696C656020707265666572656E6365732066696C652069732076616C69642E
		Sub Save()
		  /// Saves the preferences to disk.
		  /// Assumes the internal `mFile` preferences file is valid.
		  
		  // Write the internal data dictionary to the preferences file (overwriting any existing content).
		  Var toml As String
		  Try
		    toml = GenerateTOML(mRoot)
		  Catch e As TOMLKit.TKException
		    e.Message = "An error occurred whilst generating the preferences TOML: " + e.Message
		    Raise e
		  End Try
		  
		  Try
		    Var tout As TextOutputStream = TextOutputStream.Create(mFile)
		    tout.Write(toml)
		    tout.Close
		  Catch e As IOException
		    e.Message = "Unable to write the preferences TOML to disk: " + e.Message
		    Raise e
		  End Try
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 5365747320746865206172726179206F6620757365722D6372656174656420637573746F6D207468656D65732E
		Sub SetCustomThemes(themes() As Theme)
		  /// Sets the array of user-created custom themes.
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  Var themesArray() As Dictionary
		  For Each t As Theme In themes
		    themesArray.Add(t.ToDictionary)
		  Next t
		  
		  appearance.Value(KEY_CUSTOM_THEMES) = themesArray
		  
		  Save
		  
		  // Update the cache and mark as initialized.
		  // NOTE: We cache AFTER Save() because GenerateTOML corrupts mRoot's internal arrays.
		  // By caching here, subsequent GetCustomThemes calls will use the cache instead of mRoot.
		  mCachedCustomThemes = themes
		  mCustomThemesCacheInitialized = True
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 536176657320637573746F6D697A6174696F6E730666F722061207072657365742074068656D652E
		Sub SetPresetThemeOverride(theme As Theme)
		  /// Saves customizations for a preset theme.
		  
		  If theme = Nil Then Return
		  
		  Var appearance As Dictionary = GetAppearanceDict
		  
		  // Get or create the overrides dictionary.
		  Var overridesDict As Dictionary
		  If appearance.HasKey(KEY_PRESET_THEME_OVERRIDES) Then
		    Var existing As Variant = appearance.Value(KEY_PRESET_THEME_OVERRIDES)
		    If existing IsA Dictionary Then
		      overridesDict = existing
		    Else
		      overridesDict = New Dictionary
		    End If
		  Else
		    overridesDict = New Dictionary
		  End If
		  
		  // Store the theme data under its name.
		  overridesDict.Value(theme.Name) = theme.ToDictionary
		  
		  appearance.Value(KEY_PRESET_THEME_OVERRIDES) = overridesDict
		  
		  Save
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 536176657320746865207370656369666965642070726F76696465727320617272617920746F2074686520707265666572656E6365732E
		Sub SetProviders(providers() As ModelProviderDetails)
		  /// Saves the specified providers array to the preferences.
		  
		  If mRoot = Nil Then Return
		  
		  Var providersArray() As Dictionary
		  For Each provider As ModelProviderDetails In providers
		    providersArray.Add(provider.ToDictionary)
		  Next provider
		  
		  mRoot.Value(KEY_PROVIDERS) = providersArray
		  
		  Save
		  
		  // Update the cache with the new providers.
		  // NOTE: We cache AFTER Save() because GenerateTOML corrupts mRoot's internal arrays.
		  // By caching here, subsequent GetProviders calls will use the cache instead of mRoot.
		  mCachedProviders = providers
		  
		End Sub
	#tag EndMethod


	#tag ComputedProperty, Flags = &h0, Description = 546865206E616D65206F662074686520637507272656E746C7920616374697665207468656D652
		#tag Getter
			Get
			  /// Returns the name of the currently active theme.
			  /// Defaults to "Zotto Dark" if not set.
			  
			  Var appearance As Dictionary = GetAppearanceDict
			  
			  If Not appearance.HasKey(KEY_ACTIVE_THEME) Then
			    Return DEFAULT_THEME_NAME
			  End If
			  
			  Var value As String = appearance.Value(KEY_ACTIVE_THEME)
			  If value.Trim = "" Then
			    Return DEFAULT_THEME_NAME
			  End If
			  
			  Return value
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the name of the active theme.
			  
			  Var appearance As Dictionary = GetAppearanceDict
			  appearance.Value(KEY_ACTIVE_THEME) = value
			  Save
			  
			End Set
		#tag EndSetter
		ActiveThemeName As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 415049C2076657273696F6E2070726566657272656E63652E2055736520436F64655374796C654F7074696F6E73206C696E73746E7473C2E
		#tag Getter
			Get
			  /// Returns the API version preference.
			  /// Defaults to CodeStyleOptions.ApiVersionApi2Only.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  
			  If Not codeStyle.HasKey(KEY_API_VERSION) Then
			    codeStyle.Value(KEY_API_VERSION) = CodeStyleOptions.ApiVersionApi2Only
			    Save
			  End If
			  
			  Return codeStyle.Value(KEY_API_VERSION)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the API version preference.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  codeStyle.Value(KEY_API_VERSION) = value
			  Save
			  
			End Set
		#tag EndSetter
		ApiVersion As Integer
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 5768657468657220746F206175746F6D617469636106C79636F6D706163742077686E207468726573686F6C64206973206578636565646564202877697468E6F75742070726F6D7074696E6720746865207573657229
		#tag Getter
			Get
			  /// Returns whether auto-compact is enabled.
			  /// Defaults to False if not set.
			  /// Writes the default to the preferences file if not present.
			  
			  If mRoot = Nil Then Return False
			  
			  // Ensure general section exists.
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  If Not general.HasKey(KEY_AUTO_COMPACT) Then
			    // Write the default value to the file.
			    general.Value(KEY_AUTO_COMPACT) = False
			    Save
			  End If
			  
			  Return general.Value(KEY_AUTO_COMPACT)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether auto-compact is enabled.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_AUTO_COMPACT) = value
			  Save
			  
			End Set
		#tag EndSetter
		AutoCompactEnabled As Boolean
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 5768657468657220746F206175746F6D61746963616C6C792073776974636820746865206D6573206261736564206F6E2074686520737973746D6520617070656172616E63652E
		#tag Getter
			Get
			  /// Returns whether automatic theme switching based on OS appearance is enabled.
			  /// Defaults to False if not set.
			  
			  Var appearance As Dictionary = GetAppearanceDict
			  
			  If Not appearance.HasKey(KEY_AUTO_SWITCH_APPEARANCE) Then
			    Return False
			  End If
			  
			  Return appearance.Value(KEY_AUTO_SWITCH_APPEARANCE)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether automatic theme switching based on OS appearance is enabled.
			  
			  Var appearance As Dictionary = GetAppearanceDict
			  appearance.Value(KEY_AUTO_SWITCH_APPEARANCE) = value
			  Save
			  
			End Set
		#tag EndSetter
		AutoSwitchAppearance As Boolean
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 54686520626173652073797374656D2070726F6D707420746578742E205468697320697320746865206F70656E696E67206C696E6528732920746861742064656669657320746865204C4C4D277320726F6C652E
		#tag Getter
			Get
			  /// Returns the base system prompt text.
			  /// Defaults to DEFAULT_BASE_SYSTEM_PROMPT if not set.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  
			  If Not codeStyle.HasKey(KEY_BASE_SYSTEM_PROMPT) Then
			    Return DEFAULT_BASE_SYSTEM_PROMPT
			  End If
			  
			  Var value As String = codeStyle.Value(KEY_BASE_SYSTEM_PROMPT)
			  If value.Trim = "" Then
			    Return DEFAULT_BASE_SYSTEM_PROMPT
			  End If
			  
			  Return value
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the base system prompt text.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  codeStyle.Value(KEY_BASE_SYSTEM_PROMPT) = value
			  Save
			  
			End Set
		#tag EndSetter
		BaseSystemPrompt As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 436F6D6D656E74207374796C652070726566657272656E63652E2055736520436F64655374796C654F7074696F6E7320636F6E7374616E74732E
		#tag Getter
			Get
			  /// Returns the comment style preference.
			  /// Defaults to CodeStyleOptions.CommentDoubleSlash.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  
			  If Not codeStyle.HasKey(KEY_COMMENT_STYLE) Then
			    codeStyle.Value(KEY_COMMENT_STYLE) = CodeStyleOptions.CommentDoubleSlash
			    Save
			  End If
			  
			  Return codeStyle.Value(KEY_COMMENT_STYLE)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the comment style preference.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  codeStyle.Value(KEY_COMMENT_STYLE) = value
			  Save
			  
			End Set
		#tag EndSetter
		CommentStyle As Integer
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 4E756D626572206F6620726563656E74207573657220F617373697374616E7420706169727320746F20707265736572766520647572696E6720636F6D706163746E2E2044656661756C747320746F20362
		#tag Getter
			Get
			  /// Returns the number of recent message pairs to preserve during compaction.
			  /// Defaults to 6 if not set.
			  
			  If mRoot = Nil Then Return 6
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then Return 6
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  If Not general.HasKey(KEY_COMPACTION_PRESERVE_COUNT) Then
			    general.Value(KEY_COMPACTION_PRESERVE_COUNT) = 6
			    Return 6
			  End If
			  
			  Return general.Value(KEY_COMPACTION_PRESERVE_COUNT)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the number of recent message pairs to preserve during compaction.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_COMPACTION_PRESERVE_COUNT) = value
			  Save
			  
			End Set
		#tag EndSetter
		CompactionPreserveCount As Integer
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 54686520636F6E746578742075736E676520706572636E746167652028302E30202D20312E302920617420776869636820746F2073686F7720746865636F6D706163746E207761726E696E672E2044656661756C747320746F20302E382028383025292E
		#tag Getter
			Get
			  /// Returns the compaction warning threshold (0.0 - 1.0).
			  /// Defaults to ConversationCompactor.DEFAULT_WARNING_THRESHOLD if not set.
			  /// Writes the default to the preferences file if not present.
			  
			  If mRoot = Nil Then Return ConversationCompactor.DEFAULT_WARNING_THRESHOLD
			  
			  // Ensure general section exists.
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  If Not general.HasKey(KEY_COMPACTION_THRESHOLD) Then
			    // Write the default value to the file.
			    general.Value(KEY_COMPACTION_THRESHOLD) = ConversationCompactor.DEFAULT_WARNING_THRESHOLD
			    Save
			  End If
			  
			  Return general.Value(KEY_COMPACTION_THRESHOLD)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the compaction warning threshold (0.0 - 1.0).
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_COMPACTION_THRESHOLD) = value
			  Save
			  
			End Set
		#tag EndSetter
		CompactionWarningThreshold As Double
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 5768657468657220746F206175746F6D617469636106C79636EFBFBDEFBFBD1637420776EFBFBDEFBFBD46EFBFBD265736EFBFBDEFBFBDEFBFBD06EFBFBD320657EFBFBD36565646564202EFBFBD76EFBFBD46EFBFBD6F75742070726F6D7074696E6720746865207573657229
		#tag Getter
			Get
			  /// Returns whether copy responses as markdown is enabled.
			  /// Defaults to False if not set.
			  /// Writes the default to the preferences file if not present.
			  
			  If mRoot = Nil Then Return False
			  
			  // Ensure general section exists.
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  If Not general.HasKey(KEY_COPY_RESPONSES_AS_MARKDOWN) Then
			    // Write the default value to the file.
			    general.Value(KEY_COPY_RESPONSES_AS_MARKDOWN) = False
			    Save
			  End If
			  
			  Return general.Value(KEY_COPY_RESPONSES_AS_MARKDOWN)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether copy responses as markdown is enabled.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_COPY_RESPONSES_AS_MARKDOWN) = value
			  Save
			  
			End Set
		#tag EndSetter
		CopyResponsesAsMarkdown As Boolean
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 437573746F6D20696E737472756374696F6E7320746F20617070656E6420746F207468652073797374656D2070726F6D7074
		#tag Getter
			Get
			  /// Returns custom instructions to append to the system prompt.
			  /// Defaults to empty string.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  
			  If Not codeStyle.HasKey(KEY_CUSTOM_INSTRUCTIONS) Then
			    Return ""
			  End If
			  
			  Return codeStyle.Value(KEY_CUSTOM_INSTRUCTIONS)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets custom instructions to append to the system prompt.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  codeStyle.Value(KEY_CUSTOM_INSTRUCTIONS) = value
			  Save
			  
			End Set
		#tag EndSetter
		CustomInstructions As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 546865206E6174697665207061746820746F207468652061707027732064617461626173652066696C652E2053657474696E6720746869732070726F70657274792077696C6C20736176652074686520707265666572656E6365732E
		#tag Getter
			Get
			  If mRoot = Nil Then Return DatabaseManager.DefaultDatabasePath
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then Return DatabaseManager.DefaultDatabasePath
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  
			  If general.HasKey(KEY_DATABASE_PATH) = False Then
			    general.Value(KEY_DATABASE_PATH) = DatabaseManager.DefaultDatabasePath
			  End If
			  
			  Return general.Value(KEY_DATABASE_PATH)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  If mRoot = Nil Then Return
			  If Not mRoot.HasKey(KEY_GENERAL) Then Return
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_DATABASE_PATH) = value
			  
			  Save
			  
			End Set
		#tag EndSetter
		DatabasePath As String
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 576865746865722074686892696E6B696E6720626C6F636B732073686F756C64206265206578706E61646564206279206465666175C6C7420666F72206E657720636F6E766572736174696F6E732E2044656661756C747320746F2046616C73652028636F6C6C6170736564292
		#tag Getter
			Get
			  /// Returns whether thinking blocks should be expanded by default.
			  /// Defaults to False (collapsed) if not set.
			  
			  If mRoot = Nil Then Return False
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then Return False
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  
			  // If the key doesn't exist, create it with the default value (False).
			  If Not general.HasKey(KEY_EXPAND_THINKING) Then
			    general.Value(KEY_EXPAND_THINKING) = False
			    Save
			  End If
			  
			  Return general.Value(KEY_EXPAND_THINKING)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether thinking blocks should be expanded by default.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_EXPAND_THINKING) = value
			  
			  Save
			  
			End Set
		#tag EndSetter
		ExpandThinkingByDefault As Boolean
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 576865746865722074C6F6F6C2063616C6C20626C6F636B732073686F756C64206265206578706E61646564206279206465666175C6C7420666F72206E657720636F6E766572736174696F6E732E2044656661756C747320746F2046616C73652028636F6C6C6170736564292E
		#tag Getter
			Get
			  /// Returns whether tool call blocks should be expanded by default.
			  /// Defaults to False (collapsed) if not set.
			  
			  If mRoot = Nil Then Return False
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then Return False
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  
			  // If the key doesn't exist, create it with the default value (False).
			  If Not general.HasKey(KEY_EXPAND_TOOL_CALLS) Then
			    general.Value(KEY_EXPAND_TOOL_CALLS) = False
			    Save
			  End If
			  
			  Return general.Value(KEY_EXPAND_TOOL_CALLS)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether tool call blocks should be expanded by default.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_EXPAND_TOOL_CALLS) = value
			  
			  Save
			  
			End Set
		#tag EndSetter
		ExpandToolCallsByDefault As Boolean
	#tag EndComputedProperty

	#tag ComputedProperty, Flags = &h0, Description = 5768657468657220746865206170702068617320657665722073756363657373667574C6C7920636F6E6E656374656420746F20616E204C4C4D2070726F76696465722E205573656420666F722066697273742D6C61756E636820646574656374696F6E2
		#tag Getter
			Get
			  /// Returns True if the app has ever successfully connected to an LLM provider.
			  /// Used for first-launch detection.
			  
			  If mRoot = Nil Then Return False
			  
			  // Ensure general section exists.
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    Return False
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  If Not general.HasKey(KEY_HAS_LAUNCHED) Then
			    Return False
			  End If
			  
			  Return general.Value(KEY_HAS_LAUNCHED)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets whether the app has successfully launched before.
			  /// Called after first successful provider connection.
			  
			  If mRoot = Nil Then Return
			  
			  If Not mRoot.HasKey(KEY_GENERAL) Then
			    mRoot.Value(KEY_GENERAL) = ParseJSON("{}")
			  End If
			  
			  Var general As Dictionary = mRoot.Value(KEY_GENERAL)
			  general.Value(KEY_HAS_LAUNCHED) = value
			  Save
			  
			End Set
		#tag EndSetter
		HasLaunchedBefore As Boolean
	#tag EndComputedProperty

	#tag Property, Flags = &h21, Description = 4361636865642061727261792006F6620637573746F6D207468656D65732
		Private mCachedCustomThemes() As Theme
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 436163686564206172726179206F662070726F7669646572732E20557365642062656361757365205467474E657261746F7220636F7272757074732074686520696E7465726E616C206D526F6F7420646174612077686566206765656E657261746967205F544D4C2E
		Private mCachedProviders() As ModelProviderDetails
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54727565206966207468652063757374E6F6D207468656D657320636163686520686173206265656E20696E697469616C697A6564202865E76656E20696620656D707479292E
		Private mCustomThemesCacheInitialized As Boolean = False
	#tag EndProperty

	#tag ComputedProperty, Flags = &h0, Description = 4D6574686F6420646F63756D656E746174696F6E2070726566657272656E63652E2055736520436F64655374796C654F7074696F6E7320636F6E7374616E74732E
		#tag Getter
			Get
			  /// Returns the method documentation preference.
			  /// Defaults to CodeStyleOptions.MethodDocsAlways.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  
			  If Not codeStyle.HasKey(KEY_METHOD_DOCS) Then
			    codeStyle.Value(KEY_METHOD_DOCS) = CodeStyleOptions.MethodDocsAlways
			    Save
			  End If
			  
			  Return codeStyle.Value(KEY_METHOD_DOCS)
			  
			End Get
		#tag EndGetter
		#tag Setter
			Set
			  /// Sets the method documentation preference.
			  
			  Var codeStyle As Dictionary = GetCodeStyleDict
			  codeStyle.Value(KEY_METHOD_DOCS) = value
			  Save
			  
			End Set
		#tag EndSetter
		MethodDocs As Integer
	#tag EndComputedProperty

	#tag Property, Flags = &h21, Description = 54686520707265666572656E6365732066696C65206F6E206469736B2E
		Private mFile As FolderItem
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 5468652061637475616C20707265666572656E636573206172652073746F7265642061732064696374696F6E617279206B65797320746F206D616B652069742065617369657220746F206C6F61642F736176652066726F6D2F746F20544F4D4C2E
		Private mRoot As Dictionary
	#tag EndProperty

	#tag Constant, Name = DEFAULT_BASE_SYSTEM_PROMPT, Type = String, Dynamic = False, Default = \"You are a Xojo development assistant. Help write\x2C debug\x2C and explain Xojo code. Always answer in Markdown utilising code fences (with \xE2\x80\x9C```xojo\xE2\x80\x9D as the language attribute for Xojo code) unless you are using a tool to insert code directly into a project. If you use a Markdown codefence\x2C always specify the language.\n\nIf you output any URLs\x2C please provide absolute URLs (i.e. make sure they are prefixed either with https or http for the web).\n\nThe base URL for Xojo documentation on the web is `https://documentation.xojo.com`. It is no longer `docs.xojo.com`\n\n", Scope = Private, Description = 44656661756C74206261736520737973746D652070726F6D707420746578742E
	#tag EndConstant

	#tag Constant, Name = DEFAULT_FALLBACK_PROVIDER, Type = String, Dynamic = False, Default = \"LM Studio", Scope = Private, Description = 546865206E616D65206F66207468652070726F766964657220746F2075736520617320746865206661D6C6C6261636B2064656661756C74206966206E6F6E65206973207370656369666965642
	#tag EndConstant

	#tag Constant, Name = DEFAULT_PROVIDER, Type = String, Dynamic = False, Default = \"anthropic", Scope = Public, Description = 5468652064656661756C742070726F766964657220746F2075736520666F7220636F6E766572736174696F6E732E
	#tag EndConstant

	#tag Constant, Name = DEFAULT_THEME_NAME, Type = String, Dynamic = False, Default = \"Zotto Dark", Scope = Private, Description = 5468652064656661756C74207468656D65206E616D652E
	#tag EndConstant

	#tag Constant, Name = KEY_ACTIVE_THEME, Type = String, Dynamic = False, Default = \"activeTheme", Scope = Private, Description = 4B657920666F722074686520616374697665207468656D65206E616D652E
	#tag EndConstant

	#tag Constant, Name = KEY_API_VERSION, Type = String, Dynamic = False, Default = \"apiVersion", Scope = Private, Description = 4B657920666F7220415049207665727369C6F6E207072656665726C636520286170693220F7220616C6C6F774465707265636174656429
	#tag EndConstant

	#tag Constant, Name = KEY_APPEARANCE, Type = String, Dynamic = False, Default = \"appearance", Scope = Private, Description = 54686520696E7465726E616C206B657920666F722074686520617070656172616E63652073657474696E67732064696374696F6E6172792E
	#tag EndConstant

	#tag Constant, Name = KEY_AUTO_COMPACT, Type = String, Dynamic = False, Default = \"autoCompactEnabled", Scope = Private, Description = 4B657920666F722077686574686572206175746F2D636F6D706163746E20697320656E61626C6564
	#tag EndConstant

	#tag Constant, Name = KEY_AUTO_SWITCH_APPEARANCE, Type = String, Dynamic = False, Default = \"autoSwitchAppearance", Scope = Private, Description = 4B657920666F7220617574C6F6D617469632007468656D652073776974636869C6E67206261736564206F6E204F5320617070656172616E63652
	#tag EndConstant

	#tag Constant, Name = KEY_BASE_SYSTEM_PROMPT, Type = String, Dynamic = False, Default = \"baseSystemPrompt", Scope = Private, Description = 4B657920666F7220746865206261736520737973746D652070726F6D707420746578742E
	#tag EndConstant

	#tag Constant, Name = KEY_CODE_STYLE, Type = String, Dynamic = False, Default = \"codeStyle", Scope = Private, Description = 54686520696E7465726E616C206B657920666F722074686520636F6465207374796C652073657474696E67732064696374696F6E6172792E
	#tag EndConstant

	#tag Constant, Name = KEY_COMMENT_STYLE, Type = String, Dynamic = False, Default = \"commentStyle", Scope = Private, Description = 4B657920666F7220636F6D6D656E74207374796C65207072656665726C636520286466F75626C65536C617368206F7220617C6F7374726F7068652
	#tag EndConstant

	#tag Constant, Name = KEY_COMPACTION_PRESERVE_COUNT, Type = String, Dynamic = False, Default = \"compactionPreserveCount", Scope = Private, Description = 4B657920666F72206E756D626572206F66206D65737361676573020746F20707265736572766520647572696E6720636F6D706163746
	#tag EndConstant

	#tag Constant, Name = KEY_COMPACTION_THRESHOLD, Type = String, Dynamic = False, Default = \"compactionWarningThreshold", Scope = Private, Description = 4B657920666F722074686520636F6D706163746E207761726E696E67207468726573686F6C64202830202D203129
	#tag EndConstant

	#tag Constant, Name = KEY_COPY_RESPONSES_AS_MARKDOWN, Type = String, Dynamic = False, Default = \"copyResponsesAsMarkdown", Scope = Private, Description = 4B657920666F722077686574686572206175746F2D636F6D706163746E20697320656E61626C6564
	#tag EndConstant

	#tag Constant, Name = KEY_CUSTOM_INSTRUCTIONS, Type = String, Dynamic = False, Default = \"customInstructions", Scope = Private, Description = 4B657920666F72206375736F746D20696E737472756374696F6E7320746F20617070656E6420746F2073797374656D2070726F6D70742E
	#tag EndConstant

	#tag Constant, Name = KEY_CUSTOM_THEMES, Type = String, Dynamic = False, Default = \"customThemes", Scope = Private, Description = 4B657920666F72207468652061727261792006F6620637573746F6D207468656D65732
	#tag EndConstant

	#tag Constant, Name = KEY_DATABASE_PATH, Type = String, Dynamic = False, Default = \"databasePath", Scope = Private, Description = 54686520696E7465726E616C206B657920666F7220746865206E6174697665207061746820746F207468652061707027732064617461626173652E
	#tag EndConstant

	#tag Constant, Name = KEY_EXPAND_THINKING, Type = String, Dynamic = False, Default = \"expandThinkingByDefault", Scope = Private, Description = 54686520696E7465726E616C206B657920666F7220746865206578706E616420746869696E6B696E67206279206465666175C6C7420626F6F6C65616E2
	#tag EndConstant

	#tag Constant, Name = KEY_EXPAND_TOOL_CALLS, Type = String, Dynamic = False, Default = \"expandToolCallsByDefault", Scope = Private, Description = 54686520696E7465726E616C206B657920666F7220746865206578706E61642074C6F6F6C2063616C6C73206279206465666175C6C7420626F6F6C65616E2E
	#tag EndConstant

	#tag Constant, Name = KEY_GENERAL, Type = String, Dynamic = False, Default = \"general", Scope = Private, Description = 54686520696E7465726E616C206B657920666F72207468652067656E6572616C2073657474696E67732064696374696F6E6172792E
	#tag EndConstant

	#tag Constant, Name = KEY_HAS_LAUNCHED, Type = String, Dynamic = False, Default = \"hasLaunchedBefore", Scope = Private, Description = 4B657920666F7220747261636B696E672069662074686520617070206861732073756363657373667574C6C7920636F6E6E656374656420746F20612070726F766964657220626566F7265
	#tag EndConstant

	#tag Constant, Name = KEY_METHOD_DOCS, Type = String, Dynamic = False, Default = \"methodDocs", Scope = Private, Description = 4B657920666F72206D6574686F6420646F63756D656E746174696F6E207072656665726C63652028616C776179732C207768656E436F6D706C65782C206E6576657229
	#tag EndConstant

	#tag Constant, Name = KEY_PRESET_THEME_OVERRIDES, Type = String, Dynamic = False, Default = \"presetThemeOverrides", Scope = Private, Description = 4B657920666F722073746F72696E6720637573746F6D697A6174696F6E7320746F207072657365742074068656D65732
	#tag EndConstant

	#tag Constant, Name = KEY_PROVIDERS, Type = String, Dynamic = False, Default = \"providers", Scope = Private, Description = 54686520696E7465726E616C206B657920666F72207468652070726F7669646572732073657474696E67732064696374696F6E6172792E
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
			Name="DatabasePath"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ExpandThinkingByDefault"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ExpandToolCallsByDefault"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ApiVersion"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="CommentStyle"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MethodDocs"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="CustomInstructions"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="BaseSystemPrompt"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ActiveThemeName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="AutoSwitchAppearance"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="CompactionWarningThreshold"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AutoCompactEnabled"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="CompactionPreserveCount"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="HasLaunchedBefore"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
