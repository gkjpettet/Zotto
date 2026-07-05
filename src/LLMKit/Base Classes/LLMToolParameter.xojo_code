#tag Class
Protected Class LLMToolParameter
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D206E616D653A2054686520706172616D65746572206E616D652E202D20747970653A2054686520706172616D6574657220747970652E202D206465736372697074696F6E3A20576861742074686520706172616D6574657220697320666F722E202D2072657175697265643A20576865746865722074686520706172616D657465722069732072657175697265642E205468652044656661756C7456616C75652070726F70657274792077696C6C206265204E696C2062792064656661756C74
		Sub Constructor(name As String, type As String, description As String, required As Boolean)
		  /// Constructor.
		  /// - name: The parameter name.
		  /// - type: The parameter type.
		  /// - description: What the parameter is for.
		  /// - required: Whether the parameter is required.
		  /// The DefaultValue property will be Nil by default.
		  
		  Self.Name = name
		  Self.Type = type
		  Self.Description = description
		  Self.Required = required
		  
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Internal class to represent a tool parameter.
		
		This is a common implementation used by both Ollama and LM Studio.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5468652064656661756C742076616C756520666F72207468697320706172616D657465722E204D6179206265204E696C2E
		DefaultValue As Variant
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 41206465736372697074696F6E206F66207468697320706172616D657465722075736564207479206F20696E666F726D20746865206D6F64656C206F662069747320707572706F73652E
		Description As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468697320706172616D657465722773206E616D652E
		Name As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 57686574686572207468697320706172616D6574657220697320726571756972656420666F722074686520746F6F6C2063616C6C2E
		Required As Boolean
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468697320706172616D65746572277320747970652028652E672E2022737472696E67222C20226E756D626572222C2022626F6F6C65616E222C20226F626A656374222C2022617272617922292E
		Type As String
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
			Name="Description"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Type"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Required"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
