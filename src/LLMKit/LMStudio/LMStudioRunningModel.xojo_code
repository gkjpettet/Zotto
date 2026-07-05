#tag Class
Protected Class LMStudioRunningModel
Implements LLMRunningModel
	#tag Method, Flags = &h0, Description = 52657475726E732061206E657720696E7374616E6365206F6620616E204C4D53747564696F52756E6E696E674D6F64656C2066726F6D2061204A534F4E206F626A65637420726507475726E656420627920746865204C4D2053747564696F204150492
		Shared Function FromJSON(json As JSONItem) As LMStudioRunningModel
		  /// Returns a new instance of an LMStudioRunningModel from a JSON object
		  /// returned by the LM Studio API.
		  
		  Var model As New LMStudioRunningModel
		  
		  Try
		    If json.HasKey("id") Then
		      model.Name = json.Value("id")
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
		    
		    If json.HasKey("max_context_length") Then
		      model.MaxContextLength = json.Value("max_context_length")
		    End If
		    
		    // State should be "loaded" for running models
		    If json.HasKey("state") Then
		      model.State = json.Value("state")
		    Else
		      model.State = "loaded"
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have
		  End Try
		  
		  Return model
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Stores details about a currently running/loaded LM Studio model.
		In LM Studio, loaded models have state="loaded" in the API response.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206D6F64656C206172636869746563747572652028652E672E20226C6C616D6122292E
		Architecture As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652066696C6520666F726D61742074797065202865672E2022676775066222C20226D6C7822292
		CompatibilityType As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20636F6E74657874206C656E67746820666F722074686973206D6F64656C2E
		MaxContextLength As Integer
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C207479706520282206C6C6D222C2022766C6D222C206F722022656D62656464696E677322292
		ModelType As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Name As String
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
			InitialValue=""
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
