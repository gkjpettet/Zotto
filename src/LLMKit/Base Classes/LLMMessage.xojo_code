#tag Class
Protected Class LLMMessage
	#tag Method, Flags = &h0, Description = 4164647320616E20696D61676520746F2074686973206D6573736167652E202D20696D6167653A20546865204C4C4D496D61676520746F206174746163682E
		Sub AddImage(image As LLMImage)
		  /// Adds an image to this message.
		  /// - image: The LLMImage to attach.
		  
		  Images.Add(image)
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F7220666F72206120746578742D6F6E6C79206D6573736167652E202D20726F6C653A20546865206D65737361676520726F6C652028757365722C20617373697374616E742C2073797374656D2C20746F6F6C292E202D20636F6E74656E743A20546865206D65737361676520636F6E74656E742E
		Sub Constructor(role As String, content As String)
		  /// Constructor for a text-only message.
		  /// - role: The message role (user, assistant, system, tool).
		  /// - content: The message content.
		  
		  Self.Role = role
		  Self.Content = content
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Represents a single message in a conversation.
		This is a pure data container - serialisation is handled by conversation classes.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865207465787420636F6E74656E74206F6620746865206D6573736167652E
		Content As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4F7074696F6E616C20696D6167657320617474616368656420746F2074686973206D65737361676520286F7220206D756C74696D6F64616C206D6F64656C73292E
		Images() As LLMImage
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5472756520696620746869732069732061206661696C656420746F6F6C20726573706F6E7365202866726F6D204D4350206973457272726F72206669656C64292E
		IsError As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D65737361676520726F6C653A202275736572222C2022617373697374616E74222C202273797374656D222C206F722022746F6F6C222E
		Role As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 49662074686973207761732061207468696E6B696E67206D6573736167652C207468697320697320746865207468696E6B696E6720636F6E74656E742E
		Thinking As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652073696E676174757265206F66207468696E6B696E67206360F6E74656E7420287265717569726564206279203436C61756465292E
		ThinkingSignature As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4F7074696F6E616C20746F6F6C2063616C6C204944207768656E2074686973206973206120746F6F6C20726573706F6E73652E
		ToolCallID As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4F7074696F6E616C20746F6F6C2063616C6C73206D6164652062792074686520617373697374616E742E
		ToolCalls() As LLMToolCall
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520746F6F6C2F66756E6374696F6E206E616D65207768656E2074686973206973206120746F6F6C20726573706F6E7365202872657175697265642062792047656D696E69292E
		ToolName As String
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
			Name="ToolCallID"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ToolName"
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
			Name="IsError"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
