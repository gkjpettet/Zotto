#tag Class
Protected Class DBTool
	#tag Note, Name = About
		Represents a tool configuration in the database.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686520636F6D6D616E64206C696E6520617267756D656E747320746F207061737320746F2074686520636F6D6D616E642E
		Arguments As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 57686574686572207468697320746F6F6C206973206275696C7420696E20746F20746865205A6F74746F206170702E
		BuiltIn As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973204D4350207365727665722063616E2062652064656C6574656420627920746865207573657220286275696C742D696E207365727665727320617265206E6F742064656C657461626C65292E
		CanDelete As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520636F6D6D616E6420746F2065786563757465202865672E20226E7078222C2022707974686F6E33222C20222F7573722F62696E2F6E6F646522292E
		Command As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E2074686973204D43502073657276657220776173206164646564
		CreatedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206275696C742D696E20746F6F6C2773206465736372697074696F6E206F722061206465736372697074696F6E206F6620746865204D4350207365727665722E204D435020736572766572206578706F73656420746F6F6C732068617665207468656972206465736372697074696F6E2070726F766964656420627920746865204D435020736572766572207768656E20717565726965642E
		Description As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 576865746865722074686973204D4350207365727665722069732063757272656E746C7920656E61626C65642E
		Enabled As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206461746162617365204944206F662074686973204D4350207365727665722E
		ID As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54727565206966207468697320746F6F6C2069732061204D4350207365727665722E204275696C742D696E20746F6F6C732061726520736F6D6574696D6573206A75737420586F6A6F2066756E6374696F6E732E
		IsMCPServer As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652075736572206465736372697074697665206E616D65206F662074686973204D435020736572766572202865672E202266696C6573797374656D222C2022676974687562222C20226272617665222C20657463292E
		Name As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 416E206172726179206F6620746F6F6C206E616D657320657870726F76696465642062792074686973204D4350207365727665722E20546869732069732070706F70756C61746564207768656E20746865207365727665722069732072756E6E696E672E
		ToolNames() As String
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
			Name="Arguments"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="CanDelete"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Command"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Enabled"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="BuiltIn"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Description"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="IsMCPServer"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
