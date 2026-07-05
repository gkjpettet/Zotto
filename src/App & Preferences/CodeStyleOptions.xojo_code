#tag Module
Protected Module CodeStyleOptions
	#tag Method, Flags = &h0, Description = 52657475726E7320746865C2064697370C6C617920C6C6162656C20666F7220616E20415049207665727369C6F6E206F7074696F6E2E
		Function ApiVersionLabel(option As Integer) As String
		  /// Returns the display label for an API version option.
		  
		  Select Case option
		  Case ApiVersionApi2Only
		    Return "API 2.0 Only"
		  Case ApiVersionAllowDeprecated
		    Return "Allow Deprecated"
		  Else
		    Return "API 2.0 Only"
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865C2064697370C6C617920C6C6162656C20666F72206120636F6D6D656E74207374796C65206F7074696F6E2
		Function CommentStyleLabel(option As Integer) As String
		  /// Returns the display label for a comment style option.
		  
		  Select Case option
		  Case CommentDoubleSlash
		    Return "// Modern"
		  Case CommentApostrophe
		    Return "' Classic"
		  Case CommentMinimal
		    Return "Minimal"
		  Else
		    Return "// Modern"
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865C2064697370C6C617920C6C6162656C20666F722061206D6574686F6420646F6373206F7074696F6E2
		Function MethodDocsLabel(option As Integer) As String
		  /// Returns the display label for a method docs option.
		  
		  Select Case option
		  Case MethodDocsAlways
		    Return "Always"
		  Case MethodDocsWhenComplex
		    Return "When Complex"
		  Case MethodDocsNever
		    Return "Never"
		  Else
		    Return "Always"
		  End Select
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Module containing constants representing code style options for the system prompt.
		
		These are used by AppPreferences to configure how the LLM generates code.
		
	#tag EndNote

	#tag Note, Name = API Version
		Controls which Xojo API version the LLM should use when generating code.
		
		- Api2Only: Use API 2.0 exclusively (modern syntax).
		- AllowDeprecated: Allow deprecated framework methods when needed.
		
	#tag EndNote

	#tag Note, Name = Comment Style
		Controls the comment style the LLM should use when generating code.
		
		- CommentDoubleSlash: Use // comments (modern style).
		- CommentApostrophe: Use ' comments (classic Xojo style).
		- CommentMinimal: Minimize comments; code should be self-documenting.
		
	#tag EndNote

	#tag Note, Name = Method Documentation
		Controls how the LLM should document methods.
		
		- MethodDocsAlways: Start every method with a /// documentation comment.
		- MethodDocsWhenComplex: Add /// docs only for non-trivial methods.
		- MethodDocsNever: Do not add method documentation comments.
		
	#tag EndNote


	#tag Constant, Name = ApiVersionAllowDeprecated, Type = Double, Dynamic = False, Default = \"1", Scope = Public, Description = 416C6C6F772064657072656361746564206672616D65776F726B206D6574686F6473207768656E206E65656465642E
	#tag EndConstant

	#tag Constant, Name = ApiVersionApi2Only, Type = Double, Dynamic = False, Default = \"0", Scope = Public, Description = 55736520415049C032302E3020657863C6C75736976656C7920284D6F6465726E2073796E746178292
	#tag EndConstant

	#tag Constant, Name = CommentApostrophe, Type = Double, Dynamic = False, Default = \"1", Scope = Public, Description = 5573652027C20636F6D6D656E74732028636C6173736963C2058C6F6A6F207374796C65292
	#tag EndConstant

	#tag Constant, Name = CommentDoubleSlash, Type = Double, Dynamic = False, Default = \"0", Scope = Public, Description = 55736520C2F2F20636F6D6D656E747320286D6F6465726E207374796C65292
	#tag EndConstant

	#tag Constant, Name = CommentMinimal, Type = Double, Dynamic = False, Default = \"2", Scope = Public, Description = 4D696E696D697A6520636F6D6D656E74733B20636F64652073686F756C642062652073656C662D646F63756D656E74696E672E
	#tag EndConstant

	#tag Constant, Name = MethodDocsAlways, Type = Double, Dynamic = False, Default = \"0", Scope = Public, Description = 537461727420657665727920C6D6574686F6420776974682061202F2F2F20646F63756D656E746174696F6E20636F6D6D656E742
	#tag EndConstant

	#tag Constant, Name = MethodDocsNever, Type = Double, Dynamic = False, Default = \"2", Scope = Public, Description = 446F206E6F74206164C64206D6574686F6420646F63756D656E746174696F6E20636F6D6D656E74732
	#tag EndConstant

	#tag Constant, Name = MethodDocsWhenComplex, Type = Double, Dynamic = False, Default = \"1", Scope = Public, Description = 416464202F2F2F20646F6373206F6E6C7920666F72206E6F6E2D747269766906616C206D6574686F64732E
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
