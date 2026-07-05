#tag Interface
Protected Interface OllamaEmbeddingDelegate
	#tag Method, Flags = &h0, Description = 43616C6C6564207768656E20616E20656D62656464696E67207265717565737420636F6D706C65746573207375636365737366756C6C792E202D20726573706F6E73653A20546865206561626564696E6720726573706F6E736520636F6E7461696E696E6720746865206576656374696F7273
		Sub OnEmbeddingComplete(response As OllamaEmbeddingResponse)
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 43616C6C656420696620616E206572726F72206F636375727320647572696E672074686520656D62656464696E67207265717565737420202D206572726F724D6573736167653A204465736372697074696F6E206F6620746865206572726F722E
		Sub OnEmbeddingError(errorMessage As String)
		  
		End Sub
	#tag EndMethod


	#tag Note, Name = About
		Interface for receiving asynchronous embedding callbacks.
		
		Implement this interface to handle embedding responses
		from OllamaClient.EmbedAsync().
		
	#tag EndNote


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
	#tag EndViewBehavior
End Interface
#tag EndInterface
