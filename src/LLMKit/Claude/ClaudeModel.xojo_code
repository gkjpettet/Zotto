#tag Class
Protected Class ClaudeModel
Implements LLMModel
	#tag Method, Flags = &h0, Description = 496E697469616C697365732061206E657720436C617564654D6F64656C206F626A6563742077697468206465666661756C742076616C7565732E
		Sub Constructor()
		  /// Initialises a new ClaudeModel object with default values.
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320547275652069662074686973206D6F64656C206973206F6E6C7920666F7220656D62656464696E67732E
		Function IsEmbeddingOnly() As Boolean
		  /// Returns True if this model is only for embeddings (i.e. it cannot chat).
		  ///
		  /// Claude models are all chat-capable, no embedding-only models.
		  
		  Return False
		  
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
		Stores details about a Claude model.
		
		Since Claude doesn't provide a model details API, this class
		is populated with known values based on model name.
		
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5468652068756D616E2D7265616461626C65206E616D6520666F7220746865206D6F64656C2E
		DisplayName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D20636F6E74657874206C656E67746820666F722074686973206D6F64656C20286E70757420746F6B656E73292E
		MaxContextLength As Integer = 200000
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206D6178696D756D206E756D626572206F66206F757470757420746F6B656E732074686973206D6F64656C2063616E2067656E65726174652E
		MaxOutputTokens As Integer = 8192
	#tag EndProperty

	#tag Property, Flags = &h1, Description = 54686520756E69717565206964656E74696669657220666F7220746865206D6F64656C2E
		Protected mName As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768657468657220746869532066206D6F64656C20737570706F727473206578746564656420746869746E6B696E672E
		SupportsThinking As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 57686574686572207468697320206D6F64656C20737570706F72747320746F6F6C2063616C6C732E
		SupportsTools As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5768657468657220746869732020206D6F64656C20737570706F7274732076697369696F6E20286D616765733229
		SupportsVision As Boolean = True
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
			InitialValue="200000"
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
			Name="MaxOutputTokens"
			Visible=false
			Group="Behavior"
			InitialValue="8192"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SupportsThinking"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SupportsTools"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="SupportsVision"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
