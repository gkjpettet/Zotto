#tag Class
Protected Class OllamaChunkedEmbeddingResult
	#tag Method, Flags = &h0, Description = 52657475726E7320746865206368076E6B207465787420617420746865207370656369666965642696E6465782C206F7220656D70747920737472696E6720696620696E6465782069732069766E616C69642
		Function ChunkAt(index As Integer) As String
		  /// Returns the chunk text at the specified index, or empty string if index is invalid.
		  ///
		  /// - index: The chunk index.
		  /// - Returns: The chunk text or empty string.
		  
		  If index >= 0 And index <= Chunks.LastIndex Then
		    Return Chunks(index)
		  End If
		  
		  Return ""
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520656D62656464696E6720617420746865207370656369666965642696E6465782C206F72204E696C20696620696E6465782069732069766E616C69642
		Function EmbeddingAt(index As Integer) As OllamaEmbedding
		  /// Returns the embedding at the specified index, or Nil if index is invalid.
		  ///
		  /// - index: The embedding index.
		  /// - Returns: The embedding or Nil.
		  
		  If index >= 0 And index <= Embeddings.LastIndex Then
		    Return Embeddings(index)
		  End If
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 46696E647320746865206D6F73742073696D696C6172206368756E6B7320746F206120717565727920656D62656464696E672E
		Function FindSimilar(queryEmbedding As OllamaEmbedding, topK As Integer = 3) As Pair()
		  /// Finds the most similar chunks to a query embedding.
		  /// Returns pairs of (chunkIndex As Integer, similarity As Double).
		  ///
		  /// - queryEmbedding: The embedding to compare against.
		  /// - topK: Number of top results to return.
		  /// - Returns: Array of Pairs (index : similarity score).
		  
		  Var results() As Pair
		  
		  If queryEmbedding = Nil Or Embeddings.Count = 0 Then
		    Return results
		  End If
		  
		  // Calculate similarity for each chunk.
		  Var scores() As Pair
		  For i As Integer = 0 To Embeddings.LastIndex
		    Var similarity As Double = queryEmbedding.CosineSimilarity(Embeddings(i))
		    scores.Add(i : similarity)
		  Next i
		  
		  // Sort by similarity descending (simple bubble sort for small arrays).
		  For i As Integer = 0 To scores.LastIndex - 1
		    For j As Integer = i + 1 To scores.LastIndex
		      If scores(j).Right.DoubleValue > scores(i).Right.DoubleValue Then
		        Var temp As Pair = scores(i)
		        scores(i) = scores(j)
		        scores(j) = temp
		      End If
		    Next j
		  Next i
		  
		  // Return top K results.
		  Var limit As Integer = Min(topK, scores.Count)
		  For i As Integer = 0 To limit - 1
		    results.Add(scores(i))
		  Next i
		  
		  Return results
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73207468652073696D696C6172206368756E6B7320617320746578742073747269676E732E
		Function FindSimilarChunks(queryEmbedding As OllamaEmbedding, topK As Integer = 3) As String()
		  /// Returns the similar chunks as text strings.
		  ///
		  /// - queryEmbedding: The embedding to compare against.
		  /// - topK: Number of top results to return.
		  /// - Returns: Array of chunk texts, most similar first.
		  
		  Var result() As String
		  Var similar() As Pair = FindSimilar(queryEmbedding, topK)
		  
		  For Each p As Pair In similar
		    Var idx As Integer = p.Left
		    result.Add(Chunks(idx))
		  Next p
		  
		  Return result
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		OllamaChunkedEmbeddingResult holds the results of chunking and embedding a large text.
		
		It contains:
		- The original text chunks
		- The embedding for each chunk
		- Success/error status
		- Token count information
		
		Use FindSimilar() or FindSimilarChunks() to retrieve the most relevant chunks
		for a query embedding.
		
		Example:
		
		  Var chunker As New OllamaTextChunker(4000, OllamaTextChunker.ChunkMode.Code)
		  Var result As OllamaChunkedEmbeddingResult = client.EmbedChunked(model, codeFile, chunker)
		
		  If result.Success Then
		    // Later, find relevant chunks for a query
		    Var queryResponse As OllamaEmbeddingResponse = client.EmbedSingle(model, "How does authentication work?")
		    If queryResponse.Success Then
		      Var relevantChunks() As String = result.FindSimilarChunks(queryResponse.FirstEmbedding, 3)
		      // Use relevantChunks as context for LLM
		    End If
		  End If
		
	#tag EndNote


	#tag ComputedProperty, Flags = &h0, Description = 4E756D626572206F66206368756E6B7320696E20746865207265737574
		#tag Getter
			Get
			  Return Chunks.Count
			End Get
		#tag EndGetter
		ChunkCount As Integer
	#tag EndComputedProperty

	#tag Property, Flags = &h0, Description = 546865206F726967696E616C2074657874206368076E6B732E
		Chunks() As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520656D62656464696E677320666F7220656163682063687506E6B2C20696E207468652073616D65206F726465722
		Embeddings() As OllamaEmbedding
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4572726F72206D65737361676520696620537563636573732069732046616C73652E
		ErrorMessage As String
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 496E646578206F6620746865206368756E6B20746861742066696C656420746F20656D6265642C206F72202D3120696620616C6C207375636365656465642E
		FailedChunkIndex As Integer = -1
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 5472756520696620616C6C206368756E6B732077657206520656D626564646564207375636365737366756C6C792
		Success As Boolean = False
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546F74616C206E756D626572206F6620746F6B656E7320656D6265646465642061637F737320616C6C206368756E6B732E
		TotalTokens As Integer = 0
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
			Name="Success"
			Visible=false
			Group="Behavior"
			InitialValue="False"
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
		#tag ViewProperty
			Name="FailedChunkIndex"
			Visible=false
			Group="Behavior"
			InitialValue="-1"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TotalTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ChunkCount"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
