#tag Class
Protected Class OllamaRunningModel
Implements LLMRunningModel
	#tag Method, Flags = &h0, Description = 52657475726E732061206E657720696E7374616E6365206F6620616E204F6C6C616D6152756E6E696E674D6F64656C2066726F6D20612064696374696F6E61727920776869636820776173207061727365642066726F6D20746865204A534F4E2072657475726E65642062792074686520224C6973742052756E6E696E67204D6F64656C7322204F6C6C616D612041504920656E64706F696E742E
		Shared Function FromDictionary(dict As Dictionary) As OllamaRunningModel
		  /// Returns a new instance of an OllamaRunningModel from a dictionary which was parsed from 
		  /// the JSON returned by the "List Running Models" Ollama API endpoint.
		  ///
		  /// https://docs.ollama.com/api/ps#response-models-details
		  
		  Var model As New OllamaRunningModel
		  
		  model.Name = dict.Lookup("model", "")
		  model.Size = dict.Lookup("size", -1)
		  model.SizeInVRAM = dict.Lookup("size_vram", -1)
		  model.ContextLength = dict.Lookup("context_length", -1)
		  
		  // Parse `expires_at` timestamp if present.
		  Var expiresAtStr As String = dict.Lookup("expires_at", "")
		  If expiresAtStr <> "" Then
		    model.ExpiresAt = OllamaClient.ParseISO8601(expiresAtStr)
		  End If
		  
		  // ========================================================================
		  // Details object (defaults to empty dictionary if missing).
		  // ========================================================================
		  Var detailsDict As Dictionary = dict.Lookup("details", New Dictionary)
		  model.ParentModel = detailsDict.Lookup("parent_model", "")
		  model.Family = detailsDict.Lookup("family", "")
		  model.Format = detailsDict.Lookup("format", "")
		  model.ParameterSize = detailsDict.Lookup("parameter_size", "")
		  model.QuantizationLevel = detailsDict.Lookup("quantization_level", "")
		  
		  // Process families array (defaults to empty array if missing)
		  Var familiesVariant As Variant = detailsDict.Lookup("families", Nil)
		  If familiesVariant <> Nil And familiesVariant.IsArray Then
		    Var familiesArray() As Variant = familiesVariant
		    For Each fam As Variant In familiesArray
		      model.Families.Add(fam.StringValue)
		    Next fam
		  End If
		  
		  Return model
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Stores details about a currently running Ollama model.
		Returned by the `OllamaClient.GetRunningModels()` method.
		Note this has slightly different properties than the OllamaModel class.
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5468652063757272656E7420636F6E74657874206C656E67746820666F7220746869732072756E6E696E67206D6F64656C2E
		ContextLength As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652053484132353620646967657374206964656E746966696572206F6620746865206D6F64656C20636F6E74656E74732E
		Digest As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20746865206D6F64656C207761732077696C6C20626520756E6C6F6164656420627920746865204F6C6C616D61207365727665722E204D6179206265204E696C2E
		ExpiresAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 416C6C2066616D696C69657320746865206D6F64656C2062656C6F6E677320746F2C207768656E206170706C696361626C652E
		Families() As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207072696D617279206D6F64656C2066616D696C792028652E672E20226C6C616D6122292E
		Family As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C27732066696C6520666F726D61742028652E672E20226767756622292E
		Format As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C2E
		Name As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520617070726F78696D61746520706172616D657465722073697A652028652E672E20223742222C202231334222292E
		ParameterSize As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F66207468652062617365206D6F64656C2074686973206D6F64656C2077617320646572697665642066726F6D2C206966206170706C696361626C652E
		ParentModel As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207175616E74697A6174696F6E206C6576656C20757365642028652E672E202251345F3022292E
		QuantizationLevel As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652073697A65206F6620746865206D6F64656C206F6E206469736B20696E2062797465732E
		Size As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865205652414D20757361676520696E2062797465732E
		SizeInVRAM As Integer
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
			Name="Name"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Digest"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Family"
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
		#tag ViewProperty
			Name="ParameterSize"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ParentModel"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="QuantizationLevel"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Size"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ContextLength"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SizeInVRAM"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
