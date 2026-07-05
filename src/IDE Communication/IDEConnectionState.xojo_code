#tag Module
Protected Module IDEConnectionState
	#tag Note, Name = About
		Module containing constants representing the various states of the IDE connection.
		
		
	#tag EndNote


	#tag Constant, Name = Connected, Type = Double, Dynamic = False, Default = \"2", Scope = Public, Description = 54686520636C69656E7420697320636F6E6E656374656420746F20746865204944452E
	#tag EndConstant

	#tag Constant, Name = Connecting, Type = Double, Dynamic = False, Default = \"1", Scope = Public, Description = 54686520636C69656E7420697320617474656D7074696E6720746F20636F6E6E65637420746F20746865204944452E
	#tag EndConstant

	#tag Constant, Name = Disconnected, Type = Double, Dynamic = False, Default = \"0", Scope = Public, Description = 54686520636C69656E74206973206E6F7420636F6E6E656374656420746F20746865204944452E
	#tag EndConstant

	#tag Constant, Name = Error, Type = Double, Dynamic = False, Default = \"3", Scope = Public, Description = 416E206572726F72206F636375727265642077697468207468652049444520636F6E6E656374696F6E2E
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
