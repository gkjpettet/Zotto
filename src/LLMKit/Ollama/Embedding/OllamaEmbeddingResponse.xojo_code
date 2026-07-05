#tag Class
Protected Class OllamaEmbeddingResponse
	#tag Method, Flags = &h0, Description = 437265617465732061206661696C656420726573706F6E7365207769746820746865207370656369666965642065726F72206D6573736167652E
		Shared Function CreateError(message As String) As OllamaEmbeddingResponse
		  /// Creates a failed response with the specified error message.
		  ///
		  /// - message: The error message describing what went wrong.
		  /// - Returns: An OllamaEmbeddingResponse with Success = False.
		  
		  Var response As New OllamaEmbeddingResponse
		  response.Success = False
		  response.ErrorMessage = message
		  Return response
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520666972737420656D62656464696E672C206F72204E696C206966206E6F206D626564696E67732065786973742E20436F6E76656E69656E6365206D6574686F6420666F722073696E676C652D696E707574207265717565737473
		Function FirstEmbedding() As OllamaEmbedding
		  /// Returns the first embedding, or Nil if no embeddings exist.
		  /// Convenience method for single-input requests.
		  ///
		  /// - Returns: The first OllamaEmbedding or Nil.
		  
		  If Embeddings.Count > 0 Then
		    Return Embeddings(0)
		  End If
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520666972737420656D62656464696E6720617320612072617720446F75626C65206172726179206F72204E696C206966206E6F6E652065786973742E
		Function FirstValues() As Double()
		  /// Returns the first embedding as a raw Double array or Nil if none exist.
		  ///
		  /// - Returns: The first embedding vector or Nil.
		  
		  Var embedding As OllamaEmbedding = FirstEmbedding
		  
		  If embedding <> Nil Then
		    Return embedding.Values
		  End If
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E6577204F6C6C616D61456D62656464696E67526573706F6E73652066726F6D2061204A534F4E4974656D2E2052657475726E7320616E206572726F7220726573706F6E7365206966207061727365206661696C73206F72204150492072657475726E656420616E206572726F722E
		Shared Function FromJSON(json As JSONItem) As OllamaEmbeddingResponse
		  /// Creates a new OllamaEmbeddingResponse from a JSONItem.
		  /// Returns an error response if parse fails or API returned an error.
		  ///
		  /// - json: The JSON response from the Ollama API.
		  /// - Returns: A new OllamaEmbeddingResponse (check Success property).
		  
		  If json = Nil Then
		    Return CreateError("Response JSON is Nil.")
		  End If
		  
		  Try
		    Var response As New OllamaEmbeddingResponse
		    
		    // Check for API error response first.
		    If json.HasKey("error") Then
		      response.Success = False
		      response.ErrorMessage = json.Value("error").StringValue
		      Return response
		    End If
		    
		    // Parse model name.
		    If json.HasKey("model") Then
		      response.Model = json.Value("model").StringValue
		    End If
		    
		    // Parse embeddings array.
		    If json.HasKey("embeddings") And json.Value("embeddings") IsA JSONItem Then
		      Var embeddingsArray As JSONItem = json.Value("embeddings")
		      
		      If embeddingsArray.IsArray Then
		        For i As Integer = 0 To embeddingsArray.Count - 1
		          Var embeddingJSON As JSONItem = embeddingsArray.ValueAt(i)
		          Var embedding As OllamaEmbedding = OllamaEmbedding.FromJSONArray(embeddingJSON)
		          
		          If embedding <> Nil Then
		            embedding.Index = i
		            response.Embeddings.Add(embedding)
		          End If
		        Next i
		      End If
		    End If
		    
		    // If no embeddings were parsed, that's an error condition.
		    If response.Embeddings.Count = 0 Then
		      response.Success = False
		      response.ErrorMessage = "No embeddings returned. Possible causes: input exceeds context length, model doesn't support embeddings, or empty input."
		      Return response
		    End If
		    
		    // Parse timing information.
		    If json.HasKey("total_duration") Then
		      response.TotalDuration = json.Value("total_duration")
		    End If
		    
		    If json.HasKey("load_duration") Then
		      response.LoadDuration = json.Value("load_duration")
		    End If
		    
		    If json.HasKey("prompt_eval_count") Then
		      response.PromptEvalCount = json.Value("prompt_eval_count")
		    End If
		    
		    response.Success = True
		    Return response
		    
		  Catch e As RuntimeException
		    Return CreateError("JSON parse error: " + e.Message)
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73207468652074696D652074616B656E20746F206C6F616420746865206D6F64656C20696E207365636F6E64732E
		Function LoadDurationSeconds() As Double
		  /// Returns the time taken to load the model in seconds.
		  ///
		  /// - Returns: Load duration in seconds.
		  
		  Return LoadDuration / 1000000000.0
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520746F74616C2074696D6520746F2067656E6572617465207468652065626D656464696E677320696E207365636F6E64732E
		Function TotalDurationSeconds() As Double
		  /// Returns the total time to generate the embeddings in seconds.
		  ///
		  /// - Returns: Total duration in seconds.
		  
		  Return TotalDuration / 1000000000.0
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Represents the response from the Ollama /api/embed endpoint.
		
		Contains the embeddings and timing information.
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 5468652061727261796F6620656D62656464696E67732072657475726E65642062792074686520726573706F6E73652E
		Embeddings() As OllamaEmbedding
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4572726F72206D6573736167652069662074686520726571756573742066696C65642E20456D70747920696620737563636573736675
		ErrorMessage As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54696D652074616B656E20746F206C6F616420746865206D6F64656C20286E616E6F7365636F6E6473292E
		LoadDuration As Int64 = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E616D65206F6620746865206D6F64656C207468617420676E65726174656420746865656D62656464696E67732E
		Model As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4E756D626572206F6620696E70757420746F6B656E732070726F6365737365642E
		PromptEvalCount As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 547275652069662074686520415049207265717565737420776173207375636365737366756C2E
		Success As Boolean = True
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546F74616C2074696D6520746F2067656E65726174652074686520656D62656464696E6773206E616E6F7365636F6E6473292E
		TotalDuration As Int64 = 0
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
			Name="TotalDuration"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Int64"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="LoadDuration"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Int64"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="PromptEvalCount"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Success"
			Visible=false
			Group="Behavior"
			InitialValue="True"
			Type="Boolean"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ErrorMessage"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="String"
			EditorType="MultiLineEditor"
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
