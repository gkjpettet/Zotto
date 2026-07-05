#tag Module
Protected Module ProjectParserHelper
	#tag Method, Flags = &h1, Description = 52657475726E73205472756520696620746865207370656369666965642070726F6A65637420706174682069732061205860A6F6A6F20584D4C2070726F6A65637420666F726D61742E
		Protected Function IsXMLProject(projectPath As String) As Boolean
		  /// Returns True if the specified project path is a Xojo XML project format.
		  ///
		  /// Detection is based on the file extension:
		  /// - .xojo_xml_project -> XML format (returns True)
		  /// - .xojo_project -> Text format (returns False)
		  ///
		  /// - projectPath: The path to the project file.
		  /// Returns True for XML format, False for text format.

		  If projectPath = "" Then Return False

		  Return projectPath.EndsWith(".xojo_xml_project")

		End Function
	#tag EndMethod

	#tag Method, Flags = &h1, Description = 506172736573206120586F6A6F2070726F6A6563742075736960E67207468652061707070726F707269617465207061727365722062617365640C6E2066696C6520666F726D61742E
		Protected Function ParseProject(projectPath As String, ByRef lastError As String, ByRef detectedFormat As Double) As XKProject
		  /// Parses a Xojo project using the appropriate parser based on file format.
		  ///
		  /// Automatically detects whether the project is in text format (.xojo_project)
		  /// or XML format (.xojo_xml_project) and uses the corresponding parser.
		  ///
		  /// - projectPath: The path to the project file.
		  /// - lastError: ByRef string that receives any error message on failure.
		  /// - detectedFormat: ByRef Double that receives the detected format
		  ///   (XojoProjectFormat.TextFormat, XojoProjectFormat.XMLFormat, or XojoProjectFormat.Unknown).
		  /// Returns the parsed XKProject or Nil if parsing fails.

		  // Default to unknown format.
		  detectedFormat = XojoProjectFormat.Unknown

		  If projectPath = "" Then
		    lastError = "Project path is empty."
		    Return Nil
		  End If

		  // Normalize the path by removing shell escaping.
		  // The IDE's ProjectShellPath command returns shell-escaped paths (e.g., "My\ Project")
		  // but FolderItem expects native paths without escaping.
		  Var normalizedPath As String = UnescapeShellPath(projectPath)

		  Var project As XKProject

		  If IsXMLProject(normalizedPath) Then
		    // Use the XML parser for .xojo_xml_project files.
		    detectedFormat = XojoProjectFormat.XMLFormat
		    Var xmlParser As New XKXMLParser
		    project = xmlParser.ParseProject(normalizedPath)
		    If project = Nil Then
		      lastError = xmlParser.LastError
		    End If
		  Else
		    // Use the text parser for .xojo_project files.
		    detectedFormat = XojoProjectFormat.TextFormat
		    Var textParser As New XKParser
		    project = textParser.ParseProject(normalizedPath)
		    If project = Nil Then
		      lastError = textParser.LastError
		    End If
		  End If

		  Return project

		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 52656D6F766573207368656C6C206573636170696E672066726F6D206120706174682E
		Private Function UnescapeShellPath(shellPath As String) As String
		  /// Removes shell escaping from a path.
		  ///
		  /// On macOS and Linux, shell paths escape special characters with backslashes
		  /// (e.g., "My\ Folder"). This method converts them to native paths (e.g., "My Folder").
		  ///
		  /// On Windows, backslashes are path separators so no unescaping is performed.
		  ///
		  /// - shellPath: The shell-escaped path.
		  /// Returns the unescaped native path.

		  If shellPath = "" Then Return ""

		  // On Windows, backslashes are path separators, not escape characters.
		  // Shell escaping is a Unix/macOS convention, so skip on Windows.
		  #If TargetWindows Then
		    Return shellPath
		  #Else
		    // Remove backslash escaping for common shell-escaped characters.
		    // The most common case is spaces: "\ " -> " "
		    Var result As String = shellPath

		    // Unescape spaces (most common).
		    result = result.ReplaceAll("\ ", " ")

		    // Unescape other common shell special characters.
		    result = result.ReplaceAll("\(", "(")
		    result = result.ReplaceAll("\)", ")")
		    result = result.ReplaceAll("\&", "&")
		    result = result.ReplaceAll("\'", "'")
		    result = result.ReplaceAll("\""", """")

		    Return result
		  #EndIf

		End Function
	#tag EndMethod


	#tag Note, Name = About
		ProjectParserHelper Module

		This module provides helper methods for parsing Xojo projects in Zotto.
		It abstracts the choice between XKParser (text format) and XKXMLParser (XML format)
		based on the project file extension.

		Supported Formats:
		- .xojo_project -> Text-based format (uses XKParser)
		- .xojo_xml_project -> XML format (uses XKXMLParser)

		Both formats produce the same XKProject AST structure, allowing the rest of
		the application to work with projects regardless of their storage format.

	#tag EndNote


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
