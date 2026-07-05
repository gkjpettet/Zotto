#tag Class
Protected Class OpenAIRunningModel
Implements LLMRunningModel
	#tag Note, Name = About
		A placeholder class for interface compliance.
		
		OpenAI is a cloud-based service that doesn't have the concept of
		"running models" like local LLM servers do. This class exists
		only to satisfy the LLMRunningModel interface requirement.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C2E
		Name As String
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
