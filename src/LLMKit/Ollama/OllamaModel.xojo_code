#tag Class
Protected Class OllamaModel
Implements LLMModel
	#tag Method, Flags = &h0, Description = 496E697469616C697365732061206E6577204F6C6C616D614D6F64656C206F626A65637420776974682064656661756C742076616C7565732E
		Sub Constructor()
		  /// Initialises a new OllamaModel object with default values.
		  
		  Self.Capabilities = New Dictionary
		  Self.ModifiedAt = DateTime.Now
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732061206E657720696E7374616E6365206F6620616E204F6C6C616D614D6F64656C2066726F6D20612064696374696F6E61727920776869636820776173207061727365642066726F6D20746865204A534F4E2072657475726E656420627920746865202253686F77204D6F64656C2044657461696C7322204F6C6C616D612041504920656E64706F696E742E
		Shared Function FromDictionaryWithNameAndDiskSize(modelName As String, sizeOnDisk As Integer, dict As Dictionary) As OllamaModel
		  /// Returns a new instance of an OllamaModel from a dictionary which was parsed from 
		  /// the JSON returned by the "Show Model Details" Ollama API endpoint.
		  ///
		  /// https://docs.ollama.com/api-reference/show-model-details
		  
		  Var model As New OllamaModel
		  
		  model.Name = modelName
		  model.Size = sizeOnDisk
		  
		  model.Parameters = dict.Lookup("parameters", "")
		  
		  model.License = dict.Lookup("license", "")
		  
		  model.Info = dict.Lookup("model_info", New Dictionary)
		  
		  // ========================================================================
		  // Extract the maximum context length from model_info.
		  // The key follows the pattern "<family>.context_length".
		  // ========================================================================
		  // Iterate through all keys looking for one ending in ".context_length".
		  For Each key As Variant In model.Info.Keys
		    Var keyStr As String = key.StringValue
		    If keyStr.EndsWith(".context_length") Then
		      // Found it - extract the value.
		      Var ctxValue As Variant = model.Info.Value(keyStr)
		      If ctxValue.Type = Variant.TypeInt32 Or ctxValue.Type = Variant.TypeInt64 Then
		        model.MaxContextLength = ctxValue.IntegerValue
		      End If
		      Exit // Only need the first match.
		    End If
		  Next key
		  
		  // Parse `modified_at` timestamp if present.
		  Var modifiedAtStr As String = dict.Lookup("modified_at", "")
		  If modifiedAtStr <> "" Then
		    Var dt As DateTime = OllamaClient.ParseISO8601(modifiedAtStr)
		    // If an error occurred parsing the date string, just return now as the time.
		    model.ModifiedAt = If(dt = Nil, DateTime.Now, dt)
		  End If
		  
		  // ========================================================================
		  // Capabilities array (defaults to empty array if missing).
		  // ========================================================================
		  Var capabilitiesVariant As Variant = dict.Lookup("capabilities", Nil)
		  If capabilitiesVariant <> Nil And capabilitiesVariant.IsArray Then
		    Var capabilitiesArray() As Variant = capabilitiesVariant
		    For Each capability As Variant In capabilitiesArray
		      model.Capabilities.Value(capability.StringValue) = Nil
		    Next capability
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

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686973206D6F64656C206973206F6E6C7920666F7220656D62656464696E67732028692E652E2069742063616E6E6F74206368617429
		Function IsEmbeddingOnly() As Boolean
		  /// Returns True if this model is only for embeddings (i.e. it cannot chat).
		  ///
		  /// Embedding-only models have the "embedding" capability but lack the "completion" capability.
		  /// These models should not be displayed to users as chat options.
		  
		  Return Capabilities.HasKey("embedding") And Not Capabilities.HasKey("completion")
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C2E
		Function Name() As String
		  /// The name of the model.
		  ///
		  /// Part of the LLMModel interface.
		  
		  Return mName
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C2E
		Sub Name(Assigns modelName As String)
		  /// The name of the model.
		  ///
		  /// Part of the LLMModel interface.
		  
		  mName = modelName
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Stores details about an Ollama model. Returned by the `OllamaClient.GetLocalModels()` method.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686973206D6F64656C2773206361706162696C69746965732028652E672E20227468696E6B696E67222C2022746F6F6C73222C2022636F6D706C6574696F6E22292E204B6579203D206361706162696C6974792C2056616C7565203D204E696C20286E6F742075736564292E
		Capabilities As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652053484132353620646967657374206964656E746966696572206F6620746865206D6F64656C20636F6E74656E74732E
		Digest As String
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

	#tag Property, Flags = &h0, Description = 412064696374696F6E61727920636F6E7461696E696E67206164646974696F6E616C2C20756E7374727563747572656420696E666F726D6174696F6E2061626F757420746865206D6F64656C2E
		Info As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520736F667477617265206C6963656E736520666F7220746865206D6F64656C2028652E672E2C20224D4954222C202241706163686520322E3022292E
		License As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20636F6E74657874206C656E67746820666F722074686973206D6F64656C2E
		MaxContextLength As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 546865206E616D65206F6620746865206D6F64656C2E
		Private mName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20746865206D6F64656C20776173206C617374206D6F6469666965642E
		ModifiedAt As DateTime
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4120737472696E672064657363726962696E6720736F6D65206F6620746865206D6F64656C277320706172616D65746572732C20696E2061207661726961626C6520666F726D61742E
		Parameters As String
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


	#tag ViewBehavior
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
			Name="License"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Parameters"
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
			Name="MaxContextLength"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
