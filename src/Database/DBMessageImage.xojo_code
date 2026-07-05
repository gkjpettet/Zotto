#tag Class
Protected Class DBMessageImage
	#tag Note, Name = About
		Represents an image attached to a message in the database.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5468652062617365363420656E636F64656420696D61676520646174612E
		Base64Data As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520696D61676520666F726D6174202822706E67222C20226A7067222C2022676966222C202277656270222C20657463292E
		Format As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520756E69717565206461746162617365206964656E746966696572206F662074686973206D65737361676520696D6167652E
		ID As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520666F726569676E206B65792072656665727269676E20746F20746865206D6573736167652074686973206D656767616520696D6167652062656C6F6E677320746F2E
		MessageID As Integer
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
			Name="ID"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MessageID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Base64Data"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Format"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
