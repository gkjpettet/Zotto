#tag Class
Protected Class Theme
	#tag Method, Flags = &h0, Description = 52657475726E732061206465657020636F7079206F66207468697320746865206D6520666F722065646974206906E672
		Function Clone() As Theme
		  /// Returns a deep copy of this theme for editing.
		  
		  Var t As New Theme
		  
		  t.Name = Self.Name
		  t.IsBuiltIn = False // Clones are never built-in
		  
		  // Theme colors
		  t.BgPrimary = Self.BgPrimary
		  t.BgSecondary = Self.BgSecondary
		  t.BgTertiary = Self.BgTertiary
		  t.TextPrimary = Self.TextPrimary
		  t.TextSecondary = Self.TextSecondary
		  t.TextMuted = Self.TextMuted
		  t.Accent = Self.Accent
		  t.AiAccent = Self.AiAccent
		  t.ToolAccent = Self.ToolAccent
		  t.ThinkingAccent = Self.ThinkingAccent
		  t.Success = Self.Success
		  t.Failure = Self.Failure
		  t.BorderColor = Self.BorderColor
		  t.ButtonText = Self.ButtonText
		  t.InputBg = Self.InputBg

		  // Syntax highlighting
		  t.SyntaxComment = Self.SyntaxComment
		  t.SyntaxPunctuation = Self.SyntaxPunctuation
		  t.SyntaxNumber = Self.SyntaxNumber
		  t.SyntaxString = Self.SyntaxString
		  t.SyntaxOperator = Self.SyntaxOperator
		  t.SyntaxKeyword = Self.SyntaxKeyword
		  t.SyntaxFunction = Self.SyntaxFunction
		  t.SyntaxVariable = Self.SyntaxVariable

		  // Fonts
		  t.FontUIFamily = Self.FontUIFamily
		  t.FontUISize = Self.FontUISize
		  t.FontSmallUIFamily = Self.FontSmallUIFamily
		  t.FontSmallUISize = Self.FontSmallUISize
		  t.FontConversationFamily = Self.FontConversationFamily
		  t.FontConversationSize = Self.FontConversationSize
		  t.FontCodeFamily = Self.FontCodeFamily
		  t.FontCodeSize = Self.FontCodeSize

		  Return t

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E76657274732061204306F6C6F7220746F206120686578207374726096E6720280652E672E202223666630303030022292E
		Private Shared Function ColorToHex(c As Color) As String
		  /// Converts a Color to a hex string (e.g. "#ff0000").

		  Var rHex As String = "0" + Hex(c.Red)
		  Var gHex As String = "0" + Hex(c.Green)
		  Var bHex As String = "0" + Hex(c.Blue)

		  Return "#" + rHex.Right(2) + gHex.Right(2) + bHex.Right(2)

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E76657274732061666F6E7420666C616D696C79206E616D6520746F20612043535320666F6E742066616D696C792076616C75652E
		Private Function FontFamilyToCSS(fontFamily As String) As String
		  /// Converts a font family name to a CSS font-family value.
		  /// Wraps the name in quotes and adds appropriate fallbacks.
		  ///
		  /// Special values:
		  /// - Empty string or "System": Uses the system UI font stack.
		  /// - Font names containing "mono", "consolas", "courier", "menlo", etc.:
		  ///   Treated as monospace with appropriate fallbacks.

		  // Handle empty or "System" - use system UI font stack.
		  If fontFamily = "" Or fontFamily.Lowercase = "system" Then
		    Return "system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif"
		  End If

		  // Wrap the font name in quotes and add fallbacks based on font type.
		  Var lowered As String = fontFamily.Lowercase

		  // Check if this looks like a monospace font.
		  If lowered.Contains("mono") Or lowered.Contains("consolas") Or _
		    lowered.Contains("courier") Or lowered.Contains("menlo") Or _
		    lowered.Contains("fira code") Or lowered.Contains("source code") Or _
		    lowered.Contains("jetbrains") Then
		    // Use cross-platform fonts first (Consolas on Windows, then Mac-specific, then generic).
		    Return "'" + fontFamily + "', Consolas, 'SF Mono', Menlo, 'Courier New', monospace"
		  Else
		    // Assume it's a sans-serif font - add system font fallbacks.
		    Return "'" + fontFamily + "', system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif"
		  End If

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 456D70747920636F6E7374727563746F722E
		Sub Constructor()
		  /// Empty constructor.
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E6577207468656D6520776974682061206E616D6520616E64206275696C742D696E20666C61672E
		Sub Constructor(name As String, isBuiltIn As Boolean)
		  /// Creates a new theme with a name and built-in flag.
		  
		  Self.Name = name
		  Self.IsBuiltIn = isBuiltIn
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4372656174657320612054068656D652066726F6D20612064696374696F6E6172792028666F7220544F4D4C206465736057269616C697A6174696F6E292E
		Shared Function FromDictionary(d As Dictionary) As Theme
		  /// Creates a Theme from a dictionary (for TOML deserialization).
		  
		  If d = Nil Then
		    Raise New InvalidArgumentException("Cannot instantiate a Theme from a Nil dictionary.")
		  End If
		  
		  Var t As New Theme
		  
		  If d.HasKey("name") Then
		    t.Name = d.Value("name")
		  End If
		  
		  If d.HasKey("isBuiltIn") Then
		    t.IsBuiltIn = d.Value("isBuiltIn")
		  End If
		  
		  // Theme colors
		  If d.HasKey("bgPrimary") Then
		    t.BgPrimary = HexToColor(d.Value("bgPrimary"))
		  End If
		  
		  If d.HasKey("bgSecondary") Then
		    t.BgSecondary = HexToColor(d.Value("bgSecondary"))
		  End If
		  
		  If d.HasKey("bgTertiary") Then
		    t.BgTertiary = HexToColor(d.Value("bgTertiary"))
		  End If
		  
		  If d.HasKey("textPrimary") Then
		    t.TextPrimary = HexToColor(d.Value("textPrimary"))
		  End If
		  
		  If d.HasKey("textSecondary") Then
		    t.TextSecondary = HexToColor(d.Value("textSecondary"))
		  End If
		  
		  If d.HasKey("textMuted") Then
		    t.TextMuted = HexToColor(d.Value("textMuted"))
		  End If
		  
		  If d.HasKey("accent") Then
		    t.Accent = HexToColor(d.Value("accent"))
		  End If

		  If d.HasKey("aiAccent") Then
		    t.AiAccent = HexToColor(d.Value("aiAccent"))
		  End If

		  If d.HasKey("toolAccent") Then
		    t.ToolAccent = HexToColor(d.Value("toolAccent"))
		  End If

		  If d.HasKey("thinkingAccent") Then
		    t.ThinkingAccent = HexToColor(d.Value("thinkingAccent"))
		  End If

		  If d.HasKey("success") Then
		    t.Success = HexToColor(d.Value("success"))
		  End If

		  If d.HasKey("failure") Then
		    t.Failure = HexToColor(d.Value("failure"))
		  End If

		  If d.HasKey("borderColor") Then
		    t.BorderColor = HexToColor(d.Value("borderColor"))
		  End If

		  If d.HasKey("buttonText") Then
		    t.ButtonText = HexToColor(d.Value("buttonText"))
		  End If

		  If d.HasKey("inputBg") Then
		    t.InputBg = HexToColor(d.Value("inputBg"))
		  End If

		  // Syntax highlighting
		  If d.HasKey("syntaxComment") Then
		    t.SyntaxComment = HexToColor(d.Value("syntaxComment"))
		  End If
		  
		  If d.HasKey("syntaxPunctuation") Then
		    t.SyntaxPunctuation = HexToColor(d.Value("syntaxPunctuation"))
		  End If
		  
		  If d.HasKey("syntaxNumber") Then
		    t.SyntaxNumber = HexToColor(d.Value("syntaxNumber"))
		  End If
		  
		  If d.HasKey("syntaxString") Then
		    t.SyntaxString = HexToColor(d.Value("syntaxString"))
		  End If
		  
		  If d.HasKey("syntaxOperator") Then
		    t.SyntaxOperator = HexToColor(d.Value("syntaxOperator"))
		  End If
		  
		  If d.HasKey("syntaxKeyword") Then
		    t.SyntaxKeyword = HexToColor(d.Value("syntaxKeyword"))
		  End If
		  
		  If d.HasKey("syntaxFunction") Then
		    t.SyntaxFunction = HexToColor(d.Value("syntaxFunction"))
		  End If
		  
		  If d.HasKey("syntaxVariable") Then
		    t.SyntaxVariable = HexToColor(d.Value("syntaxVariable"))
		  End If

		  // Fonts
		  If d.HasKey("fontUIFamily") Then
		    t.FontUIFamily = d.Value("fontUIFamily")
		  End If

		  If d.HasKey("fontUISize") Then
		    t.FontUISize = d.Value("fontUISize")
		  End If

		  If d.HasKey("fontSmallUIFamily") Then
		    t.FontSmallUIFamily = d.Value("fontSmallUIFamily")
		  End If

		  If d.HasKey("fontSmallUISize") Then
		    t.FontSmallUISize = d.Value("fontSmallUISize")
		  End If

		  If d.HasKey("fontConversationFamily") Then
		    t.FontConversationFamily = d.Value("fontConversationFamily")
		  End If

		  If d.HasKey("fontConversationSize") Then
		    t.FontConversationSize = d.Value("fontConversationSize")
		  End If

		  If d.HasKey("fontCodeFamily") Then
		    t.FontCodeFamily = d.Value("fontCodeFamily")
		  End If

		  If d.HasKey("fontCodeSize") Then
		    t.FontCodeSize = d.Value("fontCodeSize")
		  End If

		  Return t

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061205468656D652066726F6D20612004A534F4E206F626A65637420286066F722066696C6520696D706F7274292E
		Shared Function FromJSON(json As JSONItem) As Theme
		  /// Creates a Theme from a JSON object (for file import).
		  
		  If json = Nil Then
		    Raise New InvalidArgumentException("Cannot instantiate a Theme from Nil JSON.")
		  End If
		  
		  Var t As New Theme
		  
		  If json.HasKey("name") Then
		    t.Name = json.Value("name")
		  End If
		  
		  // Imported themes are never built-in
		  t.IsBuiltIn = False
		  
		  // Theme colors
		  If json.HasKey("colors") Then
		    Var colors As JSONItem = json.Value("colors")
		    
		    If colors.HasKey("bgPrimary") Then
		      t.BgPrimary = HexToColor(colors.Value("bgPrimary"))
		    End If
		    
		    If colors.HasKey("bgSecondary") Then
		      t.BgSecondary = HexToColor(colors.Value("bgSecondary"))
		    End If
		    
		    If colors.HasKey("bgTertiary") Then
		      t.BgTertiary = HexToColor(colors.Value("bgTertiary"))
		    End If
		    
		    If colors.HasKey("textPrimary") Then
		      t.TextPrimary = HexToColor(colors.Value("textPrimary"))
		    End If
		    
		    If colors.HasKey("textSecondary") Then
		      t.TextSecondary = HexToColor(colors.Value("textSecondary"))
		    End If
		    
		    If colors.HasKey("textMuted") Then
		      t.TextMuted = HexToColor(colors.Value("textMuted"))
		    End If
		    
		    If colors.HasKey("accent") Then
		      t.Accent = HexToColor(colors.Value("accent"))
		    End If

		    If colors.HasKey("aiAccent") Then
		      t.AiAccent = HexToColor(colors.Value("aiAccent"))
		    End If

		    If colors.HasKey("toolAccent") Then
		      t.ToolAccent = HexToColor(colors.Value("toolAccent"))
		    End If

		    If colors.HasKey("thinkingAccent") Then
		      t.ThinkingAccent = HexToColor(colors.Value("thinkingAccent"))
		    End If

		    If colors.HasKey("success") Then
		      t.Success = HexToColor(colors.Value("success"))
		    End If

		    If colors.HasKey("failure") Then
		      t.Failure = HexToColor(colors.Value("failure"))
		    End If

		    If colors.HasKey("borderColor") Then
		      t.BorderColor = HexToColor(colors.Value("borderColor"))
		    End If

		    If colors.HasKey("buttonText") Then
		      t.ButtonText = HexToColor(colors.Value("buttonText"))
		    End If

		    If colors.HasKey("inputBg") Then
		      t.InputBg = HexToColor(colors.Value("inputBg"))
		    End If
		  End If

		  // Syntax highlighting
		  If json.HasKey("syntax") Then
		    Var syntax As JSONItem = json.Value("syntax")
		    
		    If syntax.HasKey("comment") Then
		      t.SyntaxComment = HexToColor(syntax.Value("comment"))
		    End If
		    
		    If syntax.HasKey("punctuation") Then
		      t.SyntaxPunctuation = HexToColor(syntax.Value("punctuation"))
		    End If
		    
		    If syntax.HasKey("number") Then
		      t.SyntaxNumber = HexToColor(syntax.Value("number"))
		    End If
		    
		    If syntax.HasKey("string") Then
		      t.SyntaxString = HexToColor(syntax.Value("string"))
		    End If
		    
		    If syntax.HasKey("operator") Then
		      t.SyntaxOperator = HexToColor(syntax.Value("operator"))
		    End If
		    
		    If syntax.HasKey("keyword") Then
		      t.SyntaxKeyword = HexToColor(syntax.Value("keyword"))
		    End If
		    
		    If syntax.HasKey("function") Then
		      t.SyntaxFunction = HexToColor(syntax.Value("function"))
		    End If
		    
		    If syntax.HasKey("variable") Then
		      t.SyntaxVariable = HexToColor(syntax.Value("variable"))
		    End If
		  End If

		  // Fonts
		  If json.HasKey("fonts") Then
		    Var fonts As JSONItem = json.Value("fonts")

		    If fonts.HasKey("uiFamily") Then
		      t.FontUIFamily = fonts.Value("uiFamily")
		    End If

		    If fonts.HasKey("uiSize") Then
		      t.FontUISize = fonts.Value("uiSize")
		    End If

		    If fonts.HasKey("smallUIFamily") Then
		      t.FontSmallUIFamily = fonts.Value("smallUIFamily")
		    End If

		    If fonts.HasKey("smallUISize") Then
		      t.FontSmallUISize = fonts.Value("smallUISize")
		    End If

		    If fonts.HasKey("conversationFamily") Then
		      t.FontConversationFamily = fonts.Value("conversationFamily")
		    End If

		    If fonts.HasKey("conversationSize") Then
		      t.FontConversationSize = fonts.Value("conversationSize")
		    End If

		    If fonts.HasKey("codeFamily") Then
		      t.FontCodeFamily = fonts.Value("codeFamily")
		    End If

		    If fonts.HasKey("codeSize") Then
		      t.FontCodeSize = fonts.Value("codeSize")
		    End If
		  End If

		  Return t

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320435353206375073746F6D2070726F70657274696573202083A726F6F74207661726961626C657329020666F7220746869732070468656D652E
		Function GenerateCSS() As String
		  /// Generates CSS custom properties (:root variables) for this theme.
		  
		  Var lines() As String
		  
		  lines.Add(":root {")
		  
		  // Theme colors
		  lines.Add("  --bg-primary: " + ColorToHex(BgPrimary) + ";")
		  lines.Add("  --bg-secondary: " + ColorToHex(BgSecondary) + ";")
		  lines.Add("  --bg-tertiary: " + ColorToHex(BgTertiary) + ";")
		  lines.Add("  --text-primary: " + ColorToHex(TextPrimary) + ";")
		  lines.Add("  --text-secondary: " + ColorToHex(TextSecondary) + ";")
		  lines.Add("  --text-muted: " + ColorToHex(TextMuted) + ";")
		  lines.Add("  --accent: " + ColorToHex(Accent) + ";")
		  lines.Add("  --ai-accent: " + ColorToHex(AiAccent) + ";")
		  lines.Add("  --tool-accent: " + ColorToHex(ToolAccent) + ";")
		  lines.Add("  --thinking-accent: " + ColorToHex(ThinkingAccent) + ";")
		  lines.Add("  --success: " + ColorToHex(Success) + ";")
		  lines.Add("  --failure: " + ColorToHex(Failure) + ";")
		  lines.Add("  --border-color: " + ColorToHex(BorderColor) + ";")
		  lines.Add("  --button-text: " + ColorToHex(ButtonText) + ";")
		  lines.Add("  --input-bg: " + ColorToHex(InputBg) + ";")

		  // Syntax highlighting
		  lines.Add("  --syntax-comment: " + ColorToHex(SyntaxComment) + ";")
		  lines.Add("  --syntax-punctuation: " + ColorToHex(SyntaxPunctuation) + ";")
		  lines.Add("  --syntax-number: " + ColorToHex(SyntaxNumber) + ";")
		  lines.Add("  --syntax-string: " + ColorToHex(SyntaxString) + ";")
		  lines.Add("  --syntax-operator: " + ColorToHex(SyntaxOperator) + ";")
		  lines.Add("  --syntax-keyword: " + ColorToHex(SyntaxKeyword) + ";")
		  lines.Add("  --syntax-function: " + ColorToHex(SyntaxFunction) + ";")
		  lines.Add("  --syntax-variable: " + ColorToHex(SyntaxVariable) + ";")

		  // Fonts
		  lines.Add("  --font-ui: " + FontFamilyToCSS(FontUIFamily) + ";")
		  lines.Add("  --font-ui-size: " + Str(FontUISize) + "px;")
		  lines.Add("  --font-small-ui: " + FontFamilyToCSS(FontSmallUIFamily) + ";")
		  lines.Add("  --font-small-ui-size: " + Str(FontSmallUISize) + "px;")
		  lines.Add("  --font-conversation: " + FontFamilyToCSS(FontConversationFamily) + ";")
		  lines.Add("  --font-conversation-size: " + Str(FontConversationSize) + "px;")
		  lines.Add("  --font-code: " + FontFamilyToCSS(FontCodeFamily) + ";")
		  lines.Add("  --font-code-size: " + Str(FontCodeSize) + "px;")

		  lines.Add("}")
		  
		  Return String.FromArray(lines, EndOfLine.UNIX)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 47656E65726174657320612004A534F4E206F626A6563742077697468207468656D6520636F6C6F727320666F72204A617661536372697074206096E6A656374696F6E2E
		Function GenerateCSSVarsJSON() As String
		  /// Generates a JSON object with theme colors for JavaScript injection.
		  
		  Var json As New JSONItem
		  
		  // Theme colors
		  json.Value("--bg-primary") = ColorToHex(BgPrimary)
		  json.Value("--bg-secondary") = ColorToHex(BgSecondary)
		  json.Value("--bg-tertiary") = ColorToHex(BgTertiary)
		  json.Value("--text-primary") = ColorToHex(TextPrimary)
		  json.Value("--text-secondary") = ColorToHex(TextSecondary)
		  json.Value("--text-muted") = ColorToHex(TextMuted)
		  json.Value("--accent") = ColorToHex(Accent)
		  json.Value("--ai-accent") = ColorToHex(AiAccent)
		  json.Value("--tool-accent") = ColorToHex(ToolAccent)
		  json.Value("--thinking-accent") = ColorToHex(ThinkingAccent)
		  json.Value("--success") = ColorToHex(Success)
		  json.Value("--failure") = ColorToHex(Failure)
		  json.Value("--border-color") = ColorToHex(BorderColor)
		  json.Value("--button-text") = ColorToHex(ButtonText)
		  json.Value("--input-bg") = ColorToHex(InputBg)

		  // Syntax highlighting
		  json.Value("--syntax-comment") = ColorToHex(SyntaxComment)
		  json.Value("--syntax-punctuation") = ColorToHex(SyntaxPunctuation)
		  json.Value("--syntax-number") = ColorToHex(SyntaxNumber)
		  json.Value("--syntax-string") = ColorToHex(SyntaxString)
		  json.Value("--syntax-operator") = ColorToHex(SyntaxOperator)
		  json.Value("--syntax-keyword") = ColorToHex(SyntaxKeyword)
		  json.Value("--syntax-function") = ColorToHex(SyntaxFunction)
		  json.Value("--syntax-variable") = ColorToHex(SyntaxVariable)

		  // Fonts
		  json.Value("--font-ui") = FontFamilyToCSS(FontUIFamily)
		  json.Value("--font-ui-size") = Str(FontUISize) + "px"
		  json.Value("--font-small-ui") = FontFamilyToCSS(FontSmallUIFamily)
		  json.Value("--font-small-ui-size") = Str(FontSmallUISize) + "px"
		  json.Value("--font-conversation") = FontFamilyToCSS(FontConversationFamily)
		  json.Value("--font-conversation-size") = Str(FontConversationSize) + "px"
		  json.Value("--font-code") = FontFamilyToCSS(FontCodeFamily)
		  json.Value("--font-code-size") = Str(FontCodeSize) + "px"

		  Return json.ToString

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 436F6E7665727473206120686578207374072696E672028652E672E2022236666303003030222920746F206120436F6C6F722E
		Private Shared Function HexToColor(hexStr As String) As Color
		  /// Converts a hex string (e.g. "#ff0000") to a Color.
		  
		  // Remove leading # if present
		  If hexStr.Left(1) = "#" Then
		    hexStr = hexStr.Middle(1)
		  End If
		  
		  // Ensure we have 6 characters
		  If hexStr.Length < 6 Then
		    Return Color.Black
		  End If
		  
		  Var r As Integer = Val("&h" + hexStr.Middle(0, 2))
		  Var g As Integer = Val("&h" + hexStr.Middle(2, 2))
		  Var b As Integer = Val("&h" + hexStr.Middle(4, 2))
		  
		  Return Color.RGB(r, g, b)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320612064696374696F6E61727920726570726573656E746174696F6E206F6620746869732007468656D6520666F7220544F4D4C2073657269616C6097A6174696F6E2E
		Function ToDictionary() As Dictionary
		  /// Returns a dictionary representation of this theme for TOML serialization.
		  
		  Var d As New Dictionary
		  
		  d.Value("name") = Name
		  d.Value("isBuiltIn") = IsBuiltIn
		  
		  // Theme colors
		  d.Value("bgPrimary") = ColorToHex(BgPrimary)
		  d.Value("bgSecondary") = ColorToHex(BgSecondary)
		  d.Value("bgTertiary") = ColorToHex(BgTertiary)
		  d.Value("textPrimary") = ColorToHex(TextPrimary)
		  d.Value("textSecondary") = ColorToHex(TextSecondary)
		  d.Value("textMuted") = ColorToHex(TextMuted)
		  d.Value("accent") = ColorToHex(Accent)
		  d.Value("aiAccent") = ColorToHex(AiAccent)
		  d.Value("toolAccent") = ColorToHex(ToolAccent)
		  d.Value("thinkingAccent") = ColorToHex(ThinkingAccent)
		  d.Value("success") = ColorToHex(Success)
		  d.Value("failure") = ColorToHex(Failure)
		  d.Value("borderColor") = ColorToHex(BorderColor)
		  d.Value("buttonText") = ColorToHex(ButtonText)
		  d.Value("inputBg") = ColorToHex(InputBg)

		  // Syntax highlighting
		  d.Value("syntaxComment") = ColorToHex(SyntaxComment)
		  d.Value("syntaxPunctuation") = ColorToHex(SyntaxPunctuation)
		  d.Value("syntaxNumber") = ColorToHex(SyntaxNumber)
		  d.Value("syntaxString") = ColorToHex(SyntaxString)
		  d.Value("syntaxOperator") = ColorToHex(SyntaxOperator)
		  d.Value("syntaxKeyword") = ColorToHex(SyntaxKeyword)
		  d.Value("syntaxFunction") = ColorToHex(SyntaxFunction)
		  d.Value("syntaxVariable") = ColorToHex(SyntaxVariable)

		  // Fonts
		  d.Value("fontUIFamily") = FontUIFamily
		  d.Value("fontUISize") = FontUISize
		  d.Value("fontSmallUIFamily") = FontSmallUIFamily
		  d.Value("fontSmallUISize") = FontSmallUISize
		  d.Value("fontConversationFamily") = FontConversationFamily
		  d.Value("fontConversationSize") = FontConversationSize
		  d.Value("fontCodeFamily") = FontCodeFamily
		  d.Value("fontCodeSize") = FontCodeSize

		  Return d

		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320610204A534F4E206F626A65637420666F7220066696C65206578706F72742E
		Function ToJSON() As JSONItem
		  /// Returns a JSON object for file export.
		  
		  Var json As New JSONItem
		  
		  json.Value("version") = 1
		  json.Value("name") = Name
		  
		  // Theme colors
		  Var colors As New JSONItem
		  colors.Value("bgPrimary") = ColorToHex(BgPrimary)
		  colors.Value("bgSecondary") = ColorToHex(BgSecondary)
		  colors.Value("bgTertiary") = ColorToHex(BgTertiary)
		  colors.Value("textPrimary") = ColorToHex(TextPrimary)
		  colors.Value("textSecondary") = ColorToHex(TextSecondary)
		  colors.Value("textMuted") = ColorToHex(TextMuted)
		  colors.Value("accent") = ColorToHex(Accent)
		  colors.Value("aiAccent") = ColorToHex(AiAccent)
		  colors.Value("toolAccent") = ColorToHex(ToolAccent)
		  colors.Value("thinkingAccent") = ColorToHex(ThinkingAccent)
		  colors.Value("success") = ColorToHex(Success)
		  colors.Value("failure") = ColorToHex(Failure)
		  colors.Value("borderColor") = ColorToHex(BorderColor)
		  colors.Value("buttonText") = ColorToHex(ButtonText)
		  colors.Value("inputBg") = ColorToHex(InputBg)
		  json.Value("colors") = colors

		  // Syntax highlighting
		  Var syntax As New JSONItem
		  syntax.Value("comment") = ColorToHex(SyntaxComment)
		  syntax.Value("punctuation") = ColorToHex(SyntaxPunctuation)
		  syntax.Value("number") = ColorToHex(SyntaxNumber)
		  syntax.Value("string") = ColorToHex(SyntaxString)
		  syntax.Value("operator") = ColorToHex(SyntaxOperator)
		  syntax.Value("keyword") = ColorToHex(SyntaxKeyword)
		  syntax.Value("function") = ColorToHex(SyntaxFunction)
		  syntax.Value("variable") = ColorToHex(SyntaxVariable)
		  json.Value("syntax") = syntax

		  // Fonts
		  Var fonts As New JSONItem
		  fonts.Value("uiFamily") = FontUIFamily
		  fonts.Value("uiSize") = FontUISize
		  fonts.Value("smallUIFamily") = FontSmallUIFamily
		  fonts.Value("smallUISize") = FontSmallUISize
		  fonts.Value("conversationFamily") = FontConversationFamily
		  fonts.Value("conversationSize") = FontConversationSize
		  fonts.Value("codeFamily") = FontCodeFamily
		  fonts.Value("codeSize") = FontCodeSize
		  json.Value("fonts") = fonts

		  Return json

		End Function
	#tag EndMethod


	#tag Property, Flags = &h0, Description = 5072696D61727920616363656E7420636F6C6F7220666F7220627574746F6E732C206C696E6B732C20616E642055492068696768E69676874732E
		Accent As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 416363656E7420636F6C6F7220666F722041492F617373697374616E74206D657373616765732E
		AiAccent As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 537563636573732073746174657320636F6C6F75722028636F6D706C657465642C20636F6E6E6563746564292E
		Success As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4661696C7572652073746174657320636F6C6F7572202865726F72732C2064656C657465206163746F6E73292E
		Failure As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 416363656E7420636F6C6F7220666F72207468696E6B696E6720626C6F636B732E
		ThinkingAccent As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 416363656E7420636F6C6F7220666F7220746F6F6C2063616C6C20626C6F636B732E
		ToolAccent As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5072696D617279206261636B67726F756E6420636F6C6F7220280232316131613161292E
		BgPrimary As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5365636F6E64617279206261636B67726F756E6420636F6C6F72202823323432343234292E
		BgSecondary As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54657274696172792006261636B67726F756E6420636F6C6F72202823326432643264292
		BgTertiary As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 426F7264657220636F6C6F72202823336133613361292E
		BorderColor As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54657874206336F6C6F7220666F7220627574746F6E7320776974682061636365E7420626163676B726F756E64732E
		ButtonText As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4261636B67726F756E6420636F6C6F7220666F722074686520696E707574206669656C6420776865726520757365727320747970652E
		InputBg As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54727565206966207468697320697320061207072657365742007468656D652002840461726B2C204C696768742902
		IsBuiltIn As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207468656D65206E616D6520280652E672E20224461726B222C202240C69676874222C20224D79205468656D6522292E
		Name As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F7220636F6D6D656E74732
		SyntaxComment As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F722066756E6374696F6E732F636C61737365732
		SyntaxFunction As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F72206B6579776F7264732
		SyntaxKeyword As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F72206E756D6265727032F636F6E7374616E74732E
		SyntaxNumber As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F72206F70657261746F72732
		SyntaxOperator As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F722070756E63747561746096F6E2E
		SyntaxPunctuation As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F7220737472696E67732
		SyntaxString As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53796E74617820686967686C696768074696E6720636F6C6F7220666F72207661726961626C65732F72656765782
		SyntaxVariable As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D75746564207465787420636F6C6F72202823366136613661292E
		TextMuted As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5072696D617279207465787420636F06C6F72202823653065306530292
		TextPrimary As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5365636F6E64617279207465787420636F6C6F72202823613061306130292E
		TextSecondary As Color
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E74206661E6C79020666F7220636F6465627C6F636B7320616E642073796E7461782068696768696768746E670E
		FontCodeFamily As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420736974652066F7220636F6465206B626C6F636B7320616E642073796E7461782068696768E696768746E672E
		FontCodeSize As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420066616D696C792066F72206D6F6064656C20726573706F6E73657320616E64207573657220206D657373616765732E
		FontConversationFamily As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420736974652066F72206D6F64656C20726573706F6E73657320616E6420757365722006D657373616765732E
		FontConversationSize As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420666EFBFBDEFBFBD6E79020666F72207E6D616C6C205549656C656D656E7473206C696B65206D6574616461746E2E
		FontSmallUIFamily As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420736974652066F7220736D616C6C20554920656C656D656E7473206C696B65206D6574616461EFBFBD22E
		FontSmallUISize As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E74206661E6C7920666F72206275747466F6E732C207369646562E7220746578742C20616E64206F746865722067656E6572616C2055492E
		FontUIFamily As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F6E7420736974652066F7220627574746F6E732C207369646562617220746578742C20616E64206F746865722067656E6572616C205549E
		FontUISize As Integer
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
			Name="IsBuiltIn"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BgPrimary"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BgSecondary"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BgTertiary"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TextPrimary"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TextSecondary"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TextMuted"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Accent"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="AiAccent"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingAccent"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ToolAccent"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Success"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Failure"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BorderColor"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ButtonText"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="InputBg"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxComment"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxPunctuation"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxNumber"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxString"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxOperator"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxKeyword"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxFunction"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SyntaxVariable"
			Visible=false
			Group="Behavior"
			InitialValue="&c000000"
			Type="Color"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
