#tag Module
Protected Module XojoProjectFormat
	#tag Note, Name = About
		XojoProjectFormat Module

		Defines constants for Xojo project file formats.

		Used to track which format the currently parsed project uses,
		which is important for any future write operations.

	#tag EndNote


	#tag Constant, Name = TextFormat, Type = Double, Dynamic = False, Default = \"0", Scope = Public, Description = 546578742D6261736564202E786F6A6F5F70726F6A65637420666F726D617420776974682073657061726174652066696C65732E
	#tag EndConstant

	#tag Constant, Name = Unknown, Type = Double, Dynamic = False, Default = \"-1", Scope = Public, Description = 556E6B6E6F776E206F7220756E7061727365642070726F6A65637420666F726D61742E
	#tag EndConstant

	#tag Constant, Name = XMLFormat, Type = Double, Dynamic = False, Default = \"1", Scope = Public, Description = 584D4C2D6261736564202E786F6A6F5F786D6C5F70726F6A65637420666F726D617420287369676E6C652066696C65292E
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
