#tag Class
Protected Class DBConversation
	#tag Note, Name = About
		Represents a conversation record from the database.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5768656E207468697320636F6E766572736174696F6E2077617320736F66742D64656C657465642028656D7074792F4E696C206966206E6F742064656C65746564292E
		DeletedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520756E69717565206461746162617365206964656E746966696572206F662074686973206F6E766572736174696F6E2E
		ID As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C207573656420666F72207468697320636F6E766572736174696F6E2E
		ModelName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F66207468652070726F7669646572207573656420666F72207468697320636F6E766572736174696F6E2028652E672E2022416E7468726F706963222C20224F70656E414922292E
		ProviderName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206F7074696F6E616C206E616D65206F6620746865206C696E6B656420586F6A6F2070726F6A6563742E
		ProjectName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206F7074696F6E616C2070617468206F6620746865206C696E6B656420586F6A6F2070726F6A6563742E
		ProjectPath As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520746F6D70657261747572652073657474696E6720666F72207468697320636F6E766572736174696F6E2E
		Temperature As Double = 0.8
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520636F6E766572736174696F6E207469746C6520284C4C4D2D67656E657261746564206F72207573657220736574292E
		Title As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520746F6F6C7320636F6E66696720666F72207468697320636F6E766572736174696F6E2028737472696E676966696564204A534F4E206172726179206F6620656E61626C656420746F6F6C206E616D6573292E
		ToolsConfig As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E207468697320636F6E766572736174696F6E20776173206C617374207570646174656420286D657373616765206164646564292E
		UpdatedAt As DateTime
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
			Name="Title"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ModelName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ProviderName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Temperature"
			Visible=false
			Group="Behavior"
			InitialValue="0.8"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ToolsConfig"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ProjectPath"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ProjectName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
