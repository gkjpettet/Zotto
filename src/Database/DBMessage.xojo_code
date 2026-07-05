#tag Class
Protected Class DBMessage
	#tag Note, Name = About
		Represents a message record from the database.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206D65737361676520746578742F626F647920636F6E74656E742E
		Content As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520666F726569676E206B65792072656665727269676E20746F2074686520636F6E766572736174696F6E2074686973206D6573736167652062656C6F6E677320746F2E
		ConversationID As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E2074686973206D65737361676520776173206372656174656420696E207468652064617461626173652E
		CreatedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520756E69717565206461746162617365206964656E746966696572206F662074686973206D6573736167652E
		ID As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 496D6167657320617474616368656420746F2074686973206D65737361676520286C6F61646564207365706172617465792066726F6D206D6573736167655F696D61676573207461626C65292E
		Images() As DBMessageImage
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D65737361676520726F6C65202822757365722C2022617373697374616E74222C202273797374656D222C206F722022746F6F6C22292E
		Role As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206F72646572696E67206F662074686973206D6573736167652077697468696E2074686520636F6E766572736174696F6E20286173656E64696E67292E
		SortOrder As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207468696E6B696E672F726561736F6E696E672074657874206966207468697320697320616E20617373697374616E74206D6573736167652E
		Thinking As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652063727970746F67726170686963207369676E6174757265206F66207468696E6B696E6720636F6E74656E74202872657175697265642062792074686520436C61756465204150492077686E2065636F696E67206261636B207468696E6B696E6720626C6F636B73292E
		ThinkingSignature As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 466F7220746F6F6C20726573706F6E7365206D657373616765732C20746865204944206F662074686520746F6F6C2063616C6C2074686973206973207265706C79696E6720746F2E
		ToolCallID As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 53657269616C697A656420746F6F6C2063616C6C73206173204A534F4E20286966207468697320697320616E20617373697374616E74206D657373616765207769746820746F6F6C2063616C6C73292E
		ToolCallsJSON As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E2074686973206D65737361676520776173206172636869766564202864757269676E206120636F6D706163746E206F7065726174696F6E292E
		ArchivedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 547275652069662074686973206D65737361676520697320612067656E657261746564207375 6D6D617279206F66206172636869766564206D657373616765732E
		IsSummary As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C207468617420676E657261746564207468697320617373697374616E74206D6573736167652E
		ModelName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F66207468652070726F766964657220666F7220746865206D6F64656C207468617420676E65726174656420746869732061737369737461746E206D6573736167652E
		ProviderName As String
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
			Name="ConversationID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Role"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Content"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Thinking"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingSignature"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ToolCallID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ToolCallsJSON"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="SortOrder"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsSummary"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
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
	#tag EndViewBehavior
End Class
#tag EndClass
