#tag Class
Protected Class OllamaEmbedding
	#tag Method, Flags = &h0, Description = 436F6E7374727563746F722E202D2076616C7565733A2054686520656D62656464696E6720766563746F722E
		Sub Constructor(values() As Double)
		  /// Constructor.
		  /// - values: The embedding vector.
		  
		  Self.Values = values
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520636F73696E652073696D696C6172697479206265747765656E207468697320656D62656464696E6720616E6420616E6F746865722E2052616E6765732066726F6D202D3120746F20312C207768657265203120696E646963617465732069642C656E746963616C20766563746F72732E
		Function CosineSimilarity(other As OllamaEmbedding) As Double
		  /// Returns the cosine similarity between this embedding and another.
		  /// Ranges from -1 to 1, where 1 indicates identical vectors.
		  ///
		  /// - other: The embedding to compare against.
		  /// - Returns: The cosine similarity value.
		  
		  If other = Nil Then Return 0.0
		  
		  Var dot As Double = DotProduct(other)
		  Var magA As Double = Magnitude
		  Var magB As Double = other.Magnitude
		  
		  If magA = 0.0 Or magB = 0.0 Then Return 0.0
		  
		  Return dot / (magA * magB)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520646F742070726F64756374206F66207468697320656D62656464696E6720776974682074686520606F746865726020656D62656464696E672E
		Function DotProduct(other As OllamaEmbedding) As Double
		  /// Returns the dot product of this embedding with the `other` embedding.
		  ///
		  /// - other: The embedding to compute the dot product with.
		  /// - Returns: The dot product value.
		  
		  If other = Nil Then Return 0.0
		  
		  Var minLen As Integer = Min(Values.Count, other.Values.Count)
		  Var result As Double = 0.0
		  
		  For i As Integer = 0 To minLen - 1
		    result = result + (Values(i) * other.Values(i))
		  Next i
		  
		  Return result
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732074686520457563696C6465616E2064697374616E6365206265747765656E207468697320656D62656464696E6720616E6420616E6F746865722E204C6F7765722076616C75657320696E646963617465206D6F72652073696D696C617220766563746F72732E
		Function EuclideanDistance(other As OllamaEmbedding) As Double
		  /// Returns the Euclidean distance between this embedding and another.
		  /// Lower values indicate more similar vectors.
		  ///
		  /// - other: The embedding to compare against.
		  /// - Returns: The Euclidean distance.
		  
		  If other = Nil Then Return 0.0
		  
		  Var minLen As Integer = Min(Values.Count, other.Values.Count)
		  Var sumSquares As Double = 0.0
		  
		  For i As Integer = 0 To minLen - 1
		    Var diff As Double = Values(i) - other.Values(i)
		    sumSquares = sumSquares + (diff * diff)
		  Next i
		  
		  Return Sqrt(sumSquares)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206E657720656D62656464696E672066726F6D2061204A534F4E206172726179206F66206E756D626572732E2052657475726E73204E696C206966207061727365206661696C732E
		Shared Function FromJSONArray(jsonArray As JSONItem) As OllamaEmbedding
		  /// Creates a new embedding from a JSON array of numbers.
		  /// Returns Nil if parse fails.
		  ///
		  /// - jsonArray: A JSONItem that is an array of numbers.
		  /// - Returns: A new OllamaEmbedding or Nil on failure.
		  
		  If jsonArray = Nil Or Not jsonArray.IsArray Then Return Nil
		  
		  Try
		    Var values() As Double
		    
		    For i As Integer = 0 To jsonArray.Count - 1
		      values.Add(jsonArray.ValueAt(i).DoubleValue)
		    Next i
		    
		    Return New OllamaEmbedding(values)
		    
		  Catch e As RuntimeException
		    System.DebugLog("OllamaEmbedding.FromJSONArray: Parse error - " + e.Message)
		    Return Nil
		  End Try
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E7320746865206D61676E6974756465202845756C636964656E616E206E6F726D29206F66207468697320656D62656464696E6720766563746F722E
		Function Magnitude() As Double
		  /// Returns the magnitude (Euclidean norm) of this embedding vector.
		  
		  Var sumSquares As Double = 0.0
		  
		  For Each v As Double In Values
		    sumSquares = sumSquares + (v * v)
		  Next v
		  
		  Return Sqrt(sumSquares)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E732061206E6577206E6F726D616C6973656420636F7079206F66207468697320656D62656464696E6720287363616C656420746F206D61676E6974756465206F662031292E
		Function Normalize() As OllamaEmbedding
		  /// Returns a new normalised copy of this embedding (scaled to magnitude of 1).
		  ///
		  /// - Returns: A new OllamaEmbedding with unit magnitude.
		  
		  Var mag As Double = Magnitude
		  
		  If mag = 0.0 Then
		    // Return a copy with zero values.
		    Var zeroes() As Double
		    zeroes.ResizeTo(Values.LastIndex)
		    Return New OllamaEmbedding(zeroes)
		  End If
		  
		  Var normalized() As Double
		  
		  For Each v As Double In Values
		    normalized.Add(v / mag)
		  Next v
		  
		  Return New OllamaEmbedding(normalized)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7665727473207468697320656D62656464696E6720746F2061204A534F4E206172726179206F66206E756D626572732E
		Function ToJSONArray() As JSONItem
		  /// Converts this embedding to a JSON array of numbers.
		  ///
		  /// - Returns: A JSONItem array containing the embedding values.
		  
		  Var json As New JSONItem
		  
		  For Each v As Double In Values
		    json.Add(v)
		  Next v
		  
		  Return json
		  
		End Function
	#tag EndMethod


	#tag Note, Name = Usage
		Here is a practical, but primitive, RAG (Retrieval-Augmented Generation) workflow using the embedding
		classes.
		
		  Workflow Overview
		
		  1. Embed your documents - Generate embeddings for each text file
		  2. Store embeddings - Keep them in memory (or database) with their source text
		  3. Query - Embed the user's question, find the most similar documents
		  4. Generate - Pass the relevant documents as context to the chat model
		
		  ---
		  Example Implementation
		
		  // === Step 1: Embed your documents ===
		
		  Var client As New OllamaClient
		  Var embeddingModel As String = "nomic-embed-text"
		
		  // Load your text files
		  Var documents() As String
		  Var filePaths() As String = Array( _
		"/path/to/doc1.txt", _
		"/path/to/doc2.txt", _
		"/path/to/doc3.txt", _
		"/path/to/doc4.txt", _
		"/path/to/doc5.txt" _
		  )
		
		  For Each path As String In filePaths
		Var tis As TextInputStream = TextInputStream.Open(New FolderItem(path))
		documents.Add(tis.ReadAll)
		tis.Close
		  Next
		
		  // Embed all documents in one batch request
		  Var response As OllamaEmbeddingResponse = client.EmbedBatch(embeddingModel, documents)
		
		  // Store the embeddings alongside their source text
		  Var docEmbeddings() As OllamaEmbedding = response.Embeddings
		
		
		  // === Step 2: Query - find relevant documents ===
		
		  Var userQuery As String = "What is the return policy?"
		
		  // Embed the query
		  Var queryVector() As Double = client.Embed(embeddingModel, userQuery)
		  Var queryEmbedding As New OllamaEmbedding(queryVector)
		
		  // Find the top 2 most similar documents
		  Var topK As Integer = 2
		  Var bestIndices() As Integer
		  Var bestScores() As Double
		
		  For i As Integer = 0 To docEmbeddings.LastIndex
		Var score As Double = queryEmbedding.CosineSimilarity(docEmbeddings(i))
		
		// Insert into sorted list (simple approach)
		If bestScores.Count < topK Or score > bestScores(bestScores.LastIndex) Then
		  bestIndices.Add(i)
		  bestScores.Add(score)
		
		  // Sort by score descending and keep only top K
		  // (simplified - you'd want a proper sort here)
		  If bestScores.Count > topK Then
		// Remove the lowest score
		Var minIdx As Integer = 0
		For j As Integer = 1 To bestScores.LastIndex
		  If bestScores(j) < bestScores(minIdx) Then minIdx = j
		Next
		bestScores.RemoveAt(minIdx)
		bestIndices.RemoveAt(minIdx)
		  End If
		End If
		  Next
		
		
		  // === Step 3: Build context and query the chat model ===
		
		  Var context As String = "Use the following documents to answer the question:" + EndOfLine + EndOfLine
		
		  For Each idx As Integer In bestIndices
		context = context + "---" + EndOfLine + documents(idx) + EndOfLine + EndOfLine
		  Next
		
		  // Create a conversation with context
		  Var conversation As New LLMConversation("llama3.2", client)
		  conversation.SystemPrompt = context
		  conversation.AddUserMessage(userQuery)
		
		  // Send to the model (assumes you have a delegate set up)
		  conversation.Send(myStreamDelegate)
		
		  ---
		  Practical Considerations
		
		  | Concern          | Solution                                                       |
		  |------------------|----------------------------------------------------------------|
		  | Persistence      | Store embeddings in SQLite using OllamaEmbedding.ToJSONArray() |
		  | Large documents  | Chunk text into ~500-1000 token segments before embedding      |
		  | Performance      | Embed documents once, store vectors, only re-embed on changes  |
		  | Better retrieval | Use a dedicated vector database or implement an index          |
		
		  ---
	#tag EndNote


	#tag ComputedProperty, Flags = &h0, Description = 546865206E756D626572206F662064696D656E73696F6E7320696E207468697320656D62656464696E6720766563746F722E
		#tag Getter
			Get
			  Return Values.Count
			End Get
		#tag EndGetter
		Dimensions As Integer
	#tag EndComputedProperty

	#tag Property, Flags = &h0, Description = 54686520696E64657820706F736974696F6E206F66207468697320656D62656464696E6720696E20612062617463682072657175657374202830206966206E6F7420706172742066206120626174636829
		Index As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 54686520656D62656464696E6720766563746F722076616C7565732E
		Values() As Double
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
			Name="Dimensions"
			Visible=false
			Group="Behavior"
			InitialValue=""
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
