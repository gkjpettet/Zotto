#tag Class
Protected Class OllamaEmbeddingRequest
	#tag Method, Flags = &h0, Description = 4164647320612074657874206974656D20746F2074686520696E707574206172726179
		Sub AddInput(text As String)
		  /// Adds a text item to the input array.
		  ///
		  /// - text: The text to add for embedding.
		  
		  mInputs.Add(text)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563747320612072657175657374207769746820616E206172726179206F6620696E707574732E
		Sub Constructor(model As String, inputs() As String)
		  /// Constructs a request with an array of inputs.
		  ///
		  /// - model: The embedding model name (e.g., "nomic-embed-text").
		  /// - inputs: The texts to embed.
		  
		  Self.Model = model
		  
		  For Each input As String In inputs
		    mInputs.Add(input)
		  Next input
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563747320612072657175657374207769746820612073696E676C6520696E7075742E
		Sub Constructor(model As String, input As String)
		  /// Constructs a request with a single input.
		  ///
		  /// - model: The embedding model name (e.g., "nomic-embed-text").
		  /// - input: The text to embed.
		  
		  Self.Model = model
		  mInputs.Add(input)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73207468652061727261729206696E70757420746578747320746F20656D6265642E
		Function Inputs() As String()
		  /// Returns the array of input texts to embed.
		  ///
		  /// - Returns: Array of input strings.
		  
		  Return mInputs
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E76657274732074686973207265717565737420746F2061204A534F4E4974656D20666F7220746865204150492063616C6C2E
		Function ToJSON() As JSONItem
		  /// Converts this request to a JSONItem for the API call.
		  ///
		  /// - Returns: A JSONItem representing the request.
		  
		  Var json As New JSONItem
		  
		  json.Value("model") = Model
		  
		  // Build the input - single string or array depending on count.
		  If mInputs.Count = 1 Then
		    json.Value("input") = mInputs(0)
		  Else
		    Var inputArray As New JSONItem
		    For Each input As String In mInputs
		      inputArray.Add(input)
		    Next input
		    json.Value("input") = inputArray
		  End If
		  
		  // Truncate parameter - Ollama server defaults to True, but our implementation defaults to False
		  // to prevent silent data loss. Always send explicitly.
		  json.Value("truncate") = Truncate
		  
		  If Dimensions > 0 Then
		    json.Value("dimensions") = Dimensions
		  End If
		  
		  If KeepAlive <> "" Then
		    json.Value("keep_alive") = KeepAlive
		  End If
		  
		  // Build options object if any options are set.
		  Var options As New JSONItem
		  
		  If Seed >= 0 Then
		    options.Value("seed") = Seed
		  End If
		  
		  If Temperature >= 0.0 Then
		    options.Value("temperature") = Temperature
		  End If
		  
		  If TopK >= 0 Then
		    options.Value("top_k") = TopK
		  End If
		  
		  If TopP >= 0.0 Then
		    options.Value("top_p") = TopP
		  End If
		  
		  If MinP >= 0.0 Then
		    options.Value("min_p") = MinP
		  End If
		  
		  If NumCtx > 0 Then
		    options.Value("num_ctx") = NumCtx
		  End If
		  
		  // Only include options if we have any.
		  If options.Count > 0 Then
		    json.Value("options") = options
		  End If
		  
		  Return json
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents a request to the Ollama /api/embed endpoint.
		
		Supports both single and batch embedding requests.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 4E756D626572206F662064696D656E73696F6E7320746F2067656E657261746520656D62656464696E677320666F722E202D3120746F20757365206D6F64656C2064656661756C742E
		Dimensions As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 486F77206C6F6E6720746F206B65657020746865206D6F64656C206C6F6164656420286520672E2022356D222C2022316822292E20456D70747920666F722064656661756C742E
		KeepAlive As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D696E696D756D2070726F626162696C697479207468726573686F6C6420666F7220746F6B656E2073656C656374696F6E2E202D3120746F20757365206D6F64656C2064656661756C742E
		MinP As Double = -1.0
	#tag EndProperty

	#tag Property, Flags = &h21, Description = 54686520746578747320746F20656D6265642E
		Private mInputs() As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F662074686520656D62656464696E67206D6F64656C20746F207573652028652E672E20226E6F6D69632D656D6265642D7465787422292E
		Model As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 436F6E74657874206C656E67746820286E756D626572206F6620746F6B656E73292E203020746F20757365206D6F64656C2064656661756C742E
		NumCtx As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 52616E646F6D207365656420666F7220726570726F6475636962696C6974792E202D3120746F20757365206D6F64656C2064656661756C742E
		Seed As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 436F6E74726F6C732072616E646F6D6E65737320696E2067656E65726174696F6E2E202D3120746F20757365206D6F64656C2064656661756C742E
		Temperature As Double = -1.0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4C696D697473206E65787420746F6B656E2073656C656374696F6E20746F204B206D6F7374206C696B656C7920746F6B656E732E202D3120746F20757365206D6F64656C2064656661756C742E
		TopK As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 43756D756C617469766520070726F626162696C697479207468726573686F6C6420666F72206E75636C6575732073616D706C696E672E202D3120746F20757365206D6F64656C2064656661756C742
		TopP As Double = -1.0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768656E20547275652C20747275636E6174657320696E707574732074686174206578636565642074686520636F6E74657874206C656E6774682E205768656E2046616C73652C2072657475726E7320616E206572726F722E2044656661756C74206973202046616C736520746F2070726576656E742073696C656E7420646174612F6C6F73732E
		Truncate As Boolean = False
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
			Name="Model"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Truncate"
			Visible=false
			Group="Behavior"
			InitialValue="False"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Dimensions"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="KeepAlive"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
		#tag ViewProperty
			Name="Seed"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Temperature"
			Visible=false
			Group="Behavior"
			InitialValue="-1.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TopK"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TopP"
			Visible=false
			Group="Behavior"
			InitialValue="-1.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MinP"
			Visible=false
			Group="Behavior"
			InitialValue="-1.0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="NumCtx"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
