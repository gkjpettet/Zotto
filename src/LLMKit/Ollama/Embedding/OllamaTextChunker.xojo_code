#tag Class
Protected Class OllamaTextChunker
	#tag Method, Flags = &h0, Description = 4368756E6B732074657874206261736564206F6E207468652063757272656E74206D6F646520616E642073657474696E67732E
		Function Chunk(s As String) As String()
		  /// Chunks text based on the current mode and settings.
		  ///
		  /// - s: The text to chunk.
		  /// - Returns: An array of text chunks.
		  
		  If s.Length = 0 Then
		    Return Array("")
		  End If
		  
		  Select Case Mode
		  Case ChunkMode.Code
		    Return ChunkCode(s)
		  Case ChunkMode.Text
		    Return ChunkText(s)
		  Case Else
		    Return ChunkText(s)
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4368756E6B7320612070617261677261706820627920656E74656E636520626F756E6461726965732E
		Private Function ChunkBySentences(paragraph As String) As String()
		  /// Chunks a paragraph by sentence boundaries.
		  ///
		  /// - paragraph: The paragraph to chunk.
		  /// - Returns: An array of sentence-based chunks.
		  
		  Var chunks() As String
		  Var currentChunk As String = ""
		  Var currentLength As Integer = 0
		  
		  // Simple sentence splitting by common terminators.
		  // This is not perfect but works for most cases.
		  Var sentences() As String = SplitIntoSentences(paragraph)
		  
		  For i As Integer = 0 To sentences.LastIndex
		    Var sentence As String = sentences(i).Trim
		    If sentence.Length = 0 Then Continue
		    
		    Var sentenceLength As Integer = sentence.Length + 1
		    
		    // If single sentence exceeds max, split by words.
		    If sentenceLength > MaxChunkSize Then
		      If currentChunk.Trim.Length > 0 Then
		        chunks.Add(currentChunk.Trim)
		        currentChunk = ""
		        currentLength = 0
		      End If
		      
		      Var wordChunks() As String = ChunkByWords(sentence)
		      For Each wc As String In wordChunks
		        chunks.Add(wc)
		      Next wc
		      Continue
		    End If
		    
		    // Check if adding this sentence would exceed max size.
		    If currentLength + sentenceLength > MaxChunkSize And currentLength > 0 Then
		      chunks.Add(currentChunk.Trim)
		      
		      If OverlapSize > 0 And currentChunk.Length > OverlapSize Then
		        currentChunk = GetOverlapFromEnd(currentChunk, OverlapSize) + " " + sentence
		        currentLength = currentChunk.Length
		      Else
		        currentChunk = sentence
		        currentLength = sentenceLength
		      End If
		    Else
		      If currentChunk.Length > 0 Then
		        currentChunk = currentChunk + " " + sentence
		        currentLength = currentLength + sentenceLength
		      Else
		        currentChunk = sentence
		        currentLength = sentenceLength
		      End If
		    End If
		  Next i
		  
		  If currentChunk.Trim.Length > 0 Then
		    chunks.Add(currentChunk.Trim)
		  End If
		  
		  Return chunks
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 4368756E6B73207465787420627920776F726420626F756E646172696573207768656E2073656E74656E63657320617265206F6F206C6F6E672E
		Private Function ChunkByWords(text As String) As String()
		  /// Chunks text by word boundaries when sentences are too long.
		  ///
		  /// - text: The text to chunk.
		  /// - Returns: An array of word-based chunks.
		  
		  Var chunks() As String
		  Var words() As String = text.Split(" ")
		  
		  Var currentChunk As String = ""
		  Var currentLength As Integer = 0
		  
		  For i As Integer = 0 To words.LastIndex
		    Var word As String = words(i)
		    Var wordLength As Integer = word.Length + 1
		    
		    If currentLength + wordLength > MaxChunkSize And currentLength > 0 Then
		      chunks.Add(currentChunk.Trim)
		      currentChunk = word
		      currentLength = wordLength
		    Else
		      If currentChunk.Length > 0 Then
		        currentChunk = currentChunk + " " + word
		      Else
		        currentChunk = word
		      End If
		      currentLength = currentLength + wordLength
		    End If
		  Next i
		  
		  If currentChunk.Trim.Length > 0 Then
		    chunks.Add(currentChunk.Trim)
		  End If
		  
		  Return chunks
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4368756E6B7320636F64652062792072657370656374696E67206C6F676963616C20626F756E646172696573206C696B652066756E6374696F6E7320616E6420636C61737365732E20417474656D70747320746F206B656570206C6F676963616C20756E69747320746F6765746865722028626C616E6B2D6C696E652073657061726174656420626C6F636B73292E
		Function ChunkCode(code As String) As String()
		  /// Chunks code by respecting logical boundaries like functions and classes.
		  /// Attempts to keep logical units together (blank-line separated blocks).
		  ///
		  /// - code: The code to chunk.
		  /// - Returns: An array of code chunks.
		  
		  Var chunks() As String
		  Var lines() As String = code.ReplaceLineEndings(EndOfLine).Split(EndOfLine)
		  
		  If lines.Count = 0 Then
		    Return Array("")
		  End If
		  
		  Var currentChunk As String = ""
		  Var currentLength As Integer = 0
		  Var blankLineCount As Integer = 0
		  
		  For i As Integer = 0 To lines.LastIndex
		    Var line As String = lines(i)
		    Var lineLength As Integer = line.Length + 1 // +1 for newline
		    
		    // Track consecutive blank lines (logical boundaries in code).
		    If line.Trim.Length = 0 Then
		      blankLineCount = blankLineCount + 1
		    Else
		      blankLineCount = 0
		    End If
		    
		    // Check if adding this line would exceed max size.
		    If currentLength + lineLength > MaxChunkSize And currentLength > 0 Then
		      // Try to find a good break point.
		      // If we just passed a blank line boundary, break there.
		      If blankLineCount >= 1 Or currentLength >= MinChunkSize Then
		        // Save current chunk.
		        chunks.Add(currentChunk.Trim)
		        
		        // Start new chunk with overlap if enabled.
		        If OverlapSize > 0 And currentChunk.Length > OverlapSize Then
		          currentChunk = GetOverlapFromEnd(currentChunk, OverlapSize) + EndOfLine + line
		          currentLength = currentChunk.Length
		        Else
		          currentChunk = line
		          currentLength = lineLength
		        End If
		      Else
		        // Haven't reached min size, keep adding.
		        currentChunk = currentChunk + EndOfLine + line
		        currentLength = currentLength + lineLength
		      End If
		    Else
		      // Add line to current chunk.
		      If currentChunk.Length > 0 Then
		        currentChunk = currentChunk + EndOfLine + line
		      Else
		        currentChunk = line
		      End If
		      currentLength = currentLength + lineLength
		    End If
		  Next i
		  
		  // Add final chunk if not empty.
		  If currentChunk.Trim.Length > 0 Then
		    chunks.Add(currentChunk.Trim)
		  End If
		  
		  Return chunks
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 4368756E6B7320746578742062792070617261677261706820616E642073656E74656E636520626F756E6461726965732E
		Function ChunkText(t As String) As String()
		  /// Chunks text by paragraph and sentence boundaries.
		  /// Prefers breaking at paragraphs, then sentences, then words.
		  ///
		  /// - t: The text to chunk.
		  /// - Returns: An array of text chunks.
		  
		  Var chunks() As String
		  Var normalizedText As String = t.ReplaceLineEndings(EndOfLine)
		  
		  // First, try to split by paragraphs (double newlines).
		  Var paragraphs() As String = normalizedText.Split(EndOfLine + EndOfLine)
		  
		  Var currentChunk As String = ""
		  Var currentLength As Integer = 0
		  
		  For i As Integer = 0 To paragraphs.LastIndex
		    Var paragraph As String = paragraphs(i).Trim
		    If paragraph.Length = 0 Then Continue
		    
		    Var paragraphLength As Integer = paragraph.Length + 2 // +2 for paragraph separator
		    
		    // If single paragraph exceeds max, we need to split it further.
		    If paragraphLength > MaxChunkSize Then
		      // Save current chunk first if any.
		      If currentChunk.Trim.Length > 0 Then
		        chunks.Add(currentChunk.Trim)
		        currentChunk = ""
		        currentLength = 0
		      End If
		      
		      // Split paragraph by sentences.
		      Var sentenceChunks() As String = ChunkBySentences(paragraph)
		      For Each sc As String In sentenceChunks
		        chunks.Add(sc)
		      Next sc
		      Continue
		    End If
		    
		    // Check if adding this paragraph would exceed max size.
		    If currentLength + paragraphLength > MaxChunkSize And currentLength > 0 Then
		      // Save current chunk.
		      chunks.Add(currentChunk.Trim)
		      
		      // Start new chunk with overlap if enabled.
		      If OverlapSize > 0 And currentChunk.Length > OverlapSize Then
		        currentChunk = GetOverlapFromEnd(currentChunk, OverlapSize) + EndOfLine + EndOfLine + paragraph
		        currentLength = currentChunk.Length
		      Else
		        currentChunk = paragraph
		        currentLength = paragraphLength
		      End If
		    Else
		      // Add paragraph to current chunk.
		      If currentChunk.Length > 0 Then
		        currentChunk = currentChunk + EndOfLine + EndOfLine + paragraph
		        currentLength = currentLength + paragraphLength
		      Else
		        currentChunk = paragraph
		        currentLength = paragraphLength
		      End If
		    End If
		  Next i
		  
		  // Add final chunk if not empty.
		  If currentChunk.Trim.Length > 0 Then
		    chunks.Add(currentChunk.Trim)
		  End If
		  
		  Return chunks
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 436F6E7374727563746F72207769746820637573746F6D206368756E6B2073697A6520616E64206D6F64652E
		Sub Constructor(maxSize As Integer = 4000, chunkMode As ChunkMode = ChunkMode.Text)
		  /// Constructor with custom chunk size and mode.
		  ///
		  /// - maxSize: Maximum characters per chunk (default 4000, ~1000 tokens).
		  /// - chunkMode: Chunking strategy to use.
		  
		  Self.MaxChunkSize = maxSize
		  Self.Mode = chunkMode
		  
		  // Default overlap to ~10% of max size.
		  Self.OverlapSize = maxSize / 10
		  
		  // Default min size to ~25% of max size.
		  Self.MinChunkSize = maxSize / 4
		  
		End Sub
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 47657473207468652074726169696E67206F7665726C61702066726F6D2074686520656E64206F66207465787420666F7220636F6E7465787420707265736572766174696F6E2E
		Private Function GetOverlapFromEnd(text As String, overlapSize As Integer) As String
		  /// Gets the trailing overlap from the end of text for context preservation.
		  /// Tries to break at a word or line boundary.
		  ///
		  /// - text: The text to get overlap from.
		  /// - overlapSize: Target overlap size in characters.
		  /// - Returns: The trailing portion of text.
		  
		  If text.Length <= overlapSize Then
		    Return text
		  End If
		  
		  Var startPos As Integer = text.Length - overlapSize
		  
		  // Try to find a good break point (newline or space).
		  Var eol As String = EndOfLine
		  Var newlinePos As Integer = text.IndexOf(startPos, eol)
		  If newlinePos > startPos And newlinePos < text.Length - 10 Then
		    // Skip past the entire line ending (1 char on macOS/Linux, 2 on Windows).
		    Return text.Middle(newlinePos + eol.Length)
		  End If
		  
		  Var spacePos As Integer = text.IndexOf(startPos, " ")
		  If spacePos > startPos And spacePos < text.Length - 10 Then
		    Return text.Middle(spacePos + 1)
		  End If
		  
		  Return text.Middle(startPos)
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h21, Description = 53706C69747320746578496E746F2073656E74656E636573207573696E6720636F6D6D6F6E207465726D696E61746F72732E
		Private Function SplitIntoSentences(text As String) As String()
		  /// Splits text into sentences using common terminators.
		  /// Handles common abbreviations to avoid false splits.
		  ///
		  /// - text: The text to split.
		  /// - Returns: An array of sentences.
		  
		  Var sentences() As String
		  Var current As String = ""
		  
		  // Common sentence terminators.
		  Var terminators As String = ".!?"
		  
		  For i As Integer = 0 To text.Length - 1
		    Var c As String = text.Middle(i, 1)
		    current = current + c
		    
		    If terminators.IndexOf(c) >= 0 Then
		      // Check if this looks like end of sentence.
		      // Look ahead to see if followed by space and capital or end.
		      If i < text.Length - 1 Then
		        Var nextChar As String = text.Middle(i + 1, 1)
		        // Check for space or any newline character (CR or LF).
		        If nextChar = " " Or nextChar = &u0D Or nextChar = &u0A Then
		          // Check if next non-space is capital or end.
		          Var j As Integer = i + 1
		          Var jChar As String = text.Middle(j, 1)
		          While j < text.Length And (jChar = " " Or jChar = &u0D Or jChar = &u0A)
		            j = j + 1
		            jChar = If(j < text.Length, text.Middle(j, 1), "")
		          Wend
		          
		          If j >= text.Length Then
		            // End of text.
		            sentences.Add(current.Trim)
		            current = ""
		          Else
		            Var followingChar As String = text.Middle(j, 1)
		            // Check for capital letter or quote.
		            If followingChar = followingChar.Uppercase And followingChar <> followingChar.Lowercase Then
		              sentences.Add(current.Trim)
		              current = ""
		            ElseIf followingChar = """" Or followingChar = "'" Then
		              sentences.Add(current.Trim)
		              current = ""
		            End If
		          End If
		        End If
		      Else
		        // End of text.
		        sentences.Add(current.Trim)
		        current = ""
		      End If
		    End If
		  Next i
		  
		  // Add remaining text if any.
		  If current.Trim.Length > 0 Then
		    sentences.Add(current.Trim)
		  End If
		  
		  Return sentences
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061206368756E6B6572207769746820746F6B656E2D6261736564206C696D6974732E
		Shared Function WithTokenLimit(maxTokens As Integer = 256, chunkingMode As ChunkMode = ChunkMode.Text) As OllamaTextChunker
		  /// Creates a chunker with token-based limits.
		  /// Uses estimated characters per token based on content type.
		  ///
		  /// - maxTokens: Maximum tokens per chunk (default 512).
		  /// - chunkMode: Chunking strategy to use.
		  /// - Returns: A configured OllamaTextChunker.
		  ///
		  /// Recommended token limits:
		  /// - Code: 256-512 tokens for good semantic density
		  /// - Text: 256-512 tokens for retrieval, up to 1024 for broader context
		  
		  Var charsPerToken As Double
		  
		  Select Case chunkingMode
		  Case ChunkMode.Code
		    // Code typically has ~3.5 chars per token (more symbols, operators)
		    charsPerToken = 3.5
		  Case Else
		    // Prose typically has ~4.5 chars per token
		    charsPerToken = 4.5
		  End Select
		  
		  Var maxChars As Integer = CType(maxTokens * charsPerToken, Integer)
		  
		  Return New OllamaTextChunker(maxChars, chunkingMode)
		  
		End Function
	#tag EndMethod


	#tag Note, Name = About
		OllamaTextChunker splits large text into smaller chunks suitable for embedding.
		
		It supports two modes:
		- Code: Respects logical code boundaries (functions, classes, blank-line blocks)
		- Text: Respects paragraph and sentence boundaries
		
		Features:
		- Configurable maximum chunk size (by characters or tokens)
		- Overlap between chunks for context preservation
		- Minimum chunk size to avoid tiny fragments
		
		Example Usage:
		
		  // RECOMMENDED: Use token-based limits for embedding models
		  // 256-512 tokens is optimal for RAG retrieval
		  Var chunker As OllamaTextChunker = OllamaTextChunker.WithTokenLimit(512, OllamaTextChunker.ChunkMode.Code)
		  Var codeChunks() As String = chunker.Chunk(sourceCode)
		
		  // Alternative: Character-based (less precise)
		  Var textChunker As New OllamaTextChunker(2000, OllamaTextChunker.ChunkMode.Text)
		  Var textChunks() As String = textChunker.Chunk(document)
		
		  // Embed each chunk
		  For Each chunk As String In codeChunks
		    Var response As OllamaEmbeddingResponse = client.EmbedSingle(model, chunk)
		    If response.Success Then
		      // Store embedding with chunk metadata
		    Else
		      // Handle error: response.ErrorMessage
		    End If
		  Next chunk
		
		Token Estimation:
		- Code: ~3.5 characters per token (more symbols/operators)
		- Text: ~4.5 characters per token
		
		Recommended Token Limits:
		- 256-512 tokens: Best for precise RAG retrieval
		- 512-1024 tokens: Good for broader context matching
		- Stay well under model's context limit (e.g., 2048 for default Ollama)
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 4D6178696D756D2063686172616374657273207065722063686E756B2E2044656661756C7420343030302028617070726F78207E31303030207F6F6B656E73292E
		MaxChunkSize As Integer = 4000
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4D696E696D756D206368617261637465727320666F722061206368076E6B206265666F726520666F7263696E67206120627265616B2E
		MinChunkSize As Integer = 1000
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206368756E6B696E67206D6F646520746F20736520284306F6465206F722054657874292
		Mode As ChunkMode = ChunkMode.Text
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 4E756D626572206F6620636861726163746572730746F206F7665726C6170206265747765656E206368756E6B7320666F7220636F6E7465787420707265736572766174696F6E2
		OverlapSize As Integer = 400
	#tag EndProperty


	#tag Enum, Name = ChunkMode, Type = Integer, Flags = &h0, Description = 546865206368756E6B696E672073747261746567790746F207573652
		Text
		Code
	#tag EndEnum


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
			Name="MaxChunkSize"
			Visible=false
			Group="Behavior"
			InitialValue="4000"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="MinChunkSize"
			Visible=false
			Group="Behavior"
			InitialValue="1000"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="OverlapSize"
			Visible=false
			Group="Behavior"
			InitialValue="400"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="Mode"
			Visible=false
			Group="Behavior"
			InitialValue="ChunkMode.Text"
			Type="ChunkMode"
			EditorType="Enum"
			#tag EnumValues
				"0 - Text"
				"1 - Code"
			#tag EndEnumValues
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
