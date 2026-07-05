#tag Class
Protected Class GeminiModel
Implements LLMModel
	#tag Method, Flags = &h0, Description = 496E697469616C697365732061206E65772047656D696E694D6F64656C206F626A65637420776974682064656661756C742076616C7565732E
		Sub Constructor()
		  /// Initialises a new GeminiModel object with default values.
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732061206E657720696E7374616E6365206F6620612047656D696E694D6F64656C2066726F6D2061204A534F4E206F626A6563742072657475726E656420627920476F6F676C6527732047656D696E69204150492E
		Shared Function FromJSON(json As JSONItem) As GeminiModel
		  /// Returns a new instance of a GeminiModel from a JSON object
		  /// returned by Google's Gemini API.
		  
		  Var model As New GeminiModel
		  
		  Try
		    If json.HasKey("name") Then
		      Var fullName As String = json.Value("name")
		      // Remove "models/" prefix for consistency.
		      If fullName.BeginsWith("models/") Then
		        model.Name = fullName.Middle(7)
		      Else
		        model.Name = fullName
		      End If
		    End If
		    
		    If json.HasKey("displayName") Then
		      model.DisplayName = json.Value("displayName")
		    End If
		    
		    If json.HasKey("description") Then
		      model.Description = json.Value("description")
		    End If
		    
		    If json.HasKey("version") Then
		      model.Version = json.Value("version")
		    End If
		    
		    If json.HasKey("inputTokenLimit") Then
		      model.InputTokenLimit = json.Value("inputTokenLimit")
		    End If
		    
		    If json.HasKey("outputTokenLimit") Then
		      model.OutputTokenLimit = json.Value("outputTokenLimit")
		    End If
		    
		    // Calculate MaxContextLength as input + output token limits.
		    model.MaxContextLength = model.InputTokenLimit + model.OutputTokenLimit
		    
		    If json.HasKey("supportedGenerationMethods") Then
		      Var methods As JSONItem = json.Value("supportedGenerationMethods")
		      For i As Integer = 0 To methods.Count - 1
		        model.SupportedGenerationMethods.Add(methods(i).StringValue)
		      Next i
		    End If
		    
		    If json.HasKey("temperature") Then
		      model.DefaultTemperature = json.Value("temperature")
		    End If
		    
		    If json.HasKey("maxTemperature") Then
		      model.MaxTemperature = json.Value("maxTemperature")
		    End If
		    
		    If json.HasKey("topP") Then
		      model.DefaultTopP = json.Value("topP")
		    End If
		    
		    If json.HasKey("topK") Then
		      model.DefaultTopK = json.Value("topK")
		    End If
		    
		  Catch e As JSONException
		    // If parsing fails, return what we have.
		  End Try
		  
		  Return model
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686973206D6F64656C206973206F6E6C7920666F7220656D62656464696E67732028692E652E2069742063616E6E6F74206368617429
		Function IsEmbeddingOnly() As Boolean
		  /// Returns True if this model is only for embeddings (i.e. it cannot chat).
		  ///
		  /// In Gemini, embedding models only support "embedContent" generation method.
		  /// Chat-capable models support "generateContent".
		  
		  // Check if the model only supports embedding-related methods.
		  If SupportedGenerationMethods.Count = 0 Then
		    // If we have no methods info, check the name.
		    Return mName.Lowercase.Contains("embedding")
		  End If
		  
		  // Check if "generateContent" is NOT in the supported methods.
		  For Each method As String In SupportedGenerationMethods
		    If method = "generateContent" Or method = "streamGenerateContent" Then
		      Return False // Can chat.
		    End If
		  Next method
		  
		  Return True // Embedding only.
		  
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


	#tag Note, Name = About
		Stores details about a Gemini model.
		Based on the Google Gemini API /models endpoint response.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 54686520647266661756C742074656D70657261747572652073657474696E6720666F72207468697320206D6F64656C2
		DefaultTemperature As Double = 0.0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652064656661756C7420746F705F6B2073657474696E6720666F72207468697320206D6F64656C2E
		DefaultTopK As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652064656661756C7420746F705F702073657474696E6720666F72207468697320206D6F64656C2E
		DefaultTopP As Double = 0.0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4120646573637269707469766F6E206F6620746865206D6F64656C2E
		Description As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5468652068756D616E2D7265616461626C65206E616D6520666F7220746865206D6F64656C2E
		DisplayName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D206E756D626572206F6620696E70757420746F6B656E732074686973206D6F64656C2063616E2070726F636573732E
		InputTokenLimit As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20636F6E74657874206C656E67746820666F72207468697320206D6F64656C2028696E707574202B206F757470757420746F6B656E73292E
		MaxContextLength As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D2074656D706572617475726520616C6C6F77656420666F722074686973206D6F64656C2E
		MaxTemperature As Double = 2.0
	#tag EndProperty

	#tag Property, Flags = &h1, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Protected mName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D206E756D626572206F66206F757470757420746F6B656E732074686973206D6F64656C2063616E2067656E65726174652E
		OutputTokenLimit As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520636F6E7465616E742067656E65726174696F6E206D6574686F647320737570706F727465642062792074686973206D6F64656C2E
		SupportedGenerationMethods() As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6F64656C2076657273696F6E20737472696E672E
		Version As String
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
			Name="DisplayName"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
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
			Name="Version"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="InputTokenLimit"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="OutputTokenLimit"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultTemperature"
			Visible=false
			Group="Behavior"
			InitialValue="0.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MaxTemperature"
			Visible=false
			Group="Behavior"
			InitialValue="2.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultTopP"
			Visible=false
			Group="Behavior"
			InitialValue="0.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="DefaultTopK"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
