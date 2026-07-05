#tag Class
Protected Class LMStudioModel
Implements LLMModel
	#tag Method, Flags = &h0, Description = 496E697469616C697365732061206E6577204C4D53747564696F4D6F64656C206F626A65637420776974682064656661756C742076616C7565732E
		Sub Constructor()
		  /// Initialises a new LMStudioModel object with default values.
		  
		  Self.Capabilities = New Dictionary
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732061206E657720696E7374616E6365206F6620616E204C4D53747564696F4D6F64656C2066726F6D2061204A534F4E206F626A6563742072657475726E6564206279204C4D2053747564696F2773206E617469766520415049202F6170692F76302F6D6F64656C7320656E64706F696E742E
		Shared Function FromJSON(json As JSONItem) As LMStudioModel
		  /// Returns a new instance of an LMStudioModel from a JSON object
		  /// returned by LM Studio's native API /api/v0/models endpoint.
		  
		  Var model As New LMStudioModel
		  
		  Try
		    If json.HasKey("id") Then
		      model.Name = json.Value("id")
		    End If
		    
		    If json.HasKey("object") Then
		      model.ObjectType = json.Value("object")
		    End If
		    
		    If json.HasKey("type") Then
		      model.ModelType = json.Value("type")
		    End If
		    
		    If json.HasKey("publisher") Then
		      model.Publisher = json.Value("publisher")
		    End If
		    
		    If json.HasKey("arch") Then
		      model.Architecture = json.Value("arch")
		    End If
		    
		    If json.HasKey("compatibility_type") Then
		      model.CompatibilityType = json.Value("compatibility_type")
		    End If
		    
		    If json.HasKey("quantization") Then
		      model.QuantizationLevel = json.Value("quantization")
		    End If
		    
		    If json.HasKey("state") Then
		      model.State = json.Value("state")
		    End If
		    
		    If json.HasKey("max_context_length") Then
		      model.MaxContextLength = json.Value("max_context_length")
		    End If
		    
		    // Parse capabilities array (added in LM Studio 0.3.16).
		    // Example: ["tool_use", "vision"]
		    If json.HasKey("capabilities") Then
		      Var capabilitiesArray As JSONItem = json.Value("capabilities")
		      For i As Integer = 0 To capabilitiesArray.Count - 1
		        model.Capabilities.Value(capabilitiesArray(i).StringValue) = Nil
		      Next i
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return model
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686973206D6F64656C206973206F6E6C7920666F7220656D62656464696E67732028692E652E2069742063616E6E6F74206368617429
		Function IsEmbeddingOnly() As Boolean
		  /// Returns True if this model is only for embeddings (i.e. it cannot chat).
		  ///
		  /// In LM Studio, models with type "embeddings" are embedding-only models.
		  /// These models should not be displayed to users as chat options.
		  
		  Return ModelType = "embeddings"
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Function Name() As String
		  /// The unique identifier for the model.
		  ///
		  /// Part of the LLMModel interface.
		  
		  Return mName
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Sub Name(Assigns theName As String)
		  /// The unique identifier for the model.
		  ///
		  /// Part of the LLMModel interface.
		  
		  mName = theName
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686973206D6F64656C20737570706F72747320746F6F6C2063616C6C696E672E
		Function SupportsTools() As Boolean
		  /// Returns True if this model supports tool calling.
		  ///
		  /// LM Studio reports tool support via the "tool_use" capability (added in v0.3.16).
		  /// Returns False if capabilities are unknown (older LM Studio versions).
		  
		  Return Capabilities.HasKey("tool_use")
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Stores details about an LM Studio model.
		Based on the LM Studio native REST API /api/v0/models endpoint response.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206D6F64656C206172636869746563747572652028652E672E20226C6C616D6122292E
		Architecture As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686973206D6F64656C2773206361706162696C69746965732028652E672E2022746F6F6C5F757365222C20227669736956E6E22292E204B6579203D206361706162696C6974792C2056616C7565203D204E696C2
		Capabilities As Dictionary
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652066696C6520666F726D61742074797065202865672E2022676775066222C20226D6C7822292
		CompatibilityType As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20636F6E74657874206C656E67746820666F722074686973206D6F64656C2E
		MaxContextLength As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h1, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Protected mName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C207479706520282206C6C6D222C2022766C6D222C206F722022656D62656464696E677322292
		ModelType As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206F626A65637420747970652028616C77617973202206D6F64656C22292
		ObjectType As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C207075626C69736865722F6F7267616E697A6174696F6E2E
		Publisher As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865207175616E74697A6174696F6E206C6576656C20757365642028652E672E202251345F4B5F4D22292E
		QuantizationLevel As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C206C6F616420737461746520028226C6F6164656422206F7220226E6F742D6C6F6164656422292
		State As String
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
			Name="MaxContextLength"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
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
			Name="ObjectType"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="ModelType"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Publisher"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Architecture"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="CompatibilityType"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="State"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
