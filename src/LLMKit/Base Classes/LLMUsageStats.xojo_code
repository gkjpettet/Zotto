#tag Class
Protected Class LLMUsageStats
	#tag Method, Flags = &h0, Description = 4372656174657320612055736167655374617473207573696E6720436C61756465204150492072657370736F6E73652E
		Shared Function FromClaudeJSON(json As JSONItem) As LLMUsageStats
		  /// Creates a UsageStats instance from a Claude API JSON response.
		  /// - json: The JSONItem from the Claude response.
		  /// - Returns: A populated UsageStats instance.
		  ///
		  /// Claude format: { usage: { input_tokens, output_tokens } }
		  
		  Var stats As New LLMUsageStats
		  
		  Try
		    // Claude uses usage object with input_tokens and output_tokens
		    If json.HasKey("usage") Then
		      Var usage As JSONItem = json.Value("usage")
		      
		      If usage.HasKey("input_tokens") Then
		        stats.PromptTokens = usage.Value("input_tokens")
		      End If
		      
		      If usage.HasKey("output_tokens") Then
		        stats.ResponseTokens = usage.Value("output_tokens")
		      End If
		      
		      stats.TotalTokens = stats.PromptTokens + stats.ResponseTokens
		      
		      // Claude doesn't provide tokens_per_second or total_duration directly.
		      // These will be calculated locally by ClaudeStreamConnection if needed.
		    End If
		    
		  Catch
		    // If any parsing fails, return stats with default values
		  End Try
		  
		  Return stats
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061205573616765537461747320696E7374616E63652066726F6D20612047656D696E6920415049204A534F4E20726573706F6E73652E
		Shared Function FromGeminiJSON(json As JSONItem) As LLMUsageStats
		  /// Creates a UsageStats instance from a Gemini API JSON response.
		  /// - json: The JSONItem from the Gemini response.
		  /// - Returns: A populated UsageStats instance.
		  
		  Var stats As New LLMUsageStats
		  
		  Try
		    // Gemini uses usageMetadata object
		    If json.HasKey("usageMetadata") Then
		      Var usage As JSONItem = json.Value("usageMetadata")
		      
		      If usage.HasKey("promptTokenCount") Then
		        stats.PromptTokens = usage.Value("promptTokenCount")
		      End If
		      
		      If usage.HasKey("candidatesTokenCount") Then
		        stats.ResponseTokens = usage.Value("candidatesTokenCount")
		      End If
		      
		      If usage.HasKey("totalTokenCount") Then
		        stats.TotalTokens = usage.Value("totalTokenCount")
		      Else
		        stats.TotalTokens = stats.PromptTokens + stats.ResponseTokens
		      End If
		      
		      // Thinking tokens (Gemini 3 thinking models)
		      If usage.HasKey("thoughtsTokenCount") Then
		        stats.ThinkingTokens = usage.Value("thoughtsTokenCount")
		      End If
		      
		      // Gemini doesn't provide tokens_per_second or total_duration directly.
		      // These will be calculated locally by GeminiStreamConnection if needed.
		    End If
		    
		  Catch
		    // If any parsing fails, return stats with default values
		  End Try
		  
		  Return stats
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061205573616765537461747320696E7374616E63652066726F6D20616E204C4D2053747564696F206E617469766520415049204A534F4E20726573706F6E73652E
		Shared Function FromLMStudioJSON(json As JSONItem) As LLMUsageStats
		  /// Creates a UsageStats instance from an LM Studio native API JSON response.
		  /// - json: The JSONItem from the LM Studio response.
		  /// - Returns: A populated UsageStats instance.
		  
		  Var stats As New LLMUsageStats
		  
		  Try
		    // Usage object with token counts
		    If json.HasKey("usage") Then
		      Var usage As JSONItem = json.Value("usage")
		      
		      If usage.HasKey("prompt_tokens") Then
		        stats.PromptTokens = usage.Value("prompt_tokens")
		      End If
		      
		      If usage.HasKey("completion_tokens") Then
		        stats.ResponseTokens = usage.Value("completion_tokens")
		      End If
		      
		      If usage.HasKey("total_tokens") Then
		        stats.TotalTokens = usage.Value("total_tokens")
		      Else
		        stats.TotalTokens = stats.PromptTokens + stats.ResponseTokens
		      End If
		    End If
		    
		    // LM Studio native API stats object with performance metrics
		    If json.HasKey("stats") Then
		      Var apiStats As JSONItem = json.Value("stats")
		      
		      If apiStats.HasKey("tokens_per_second") Then
		        stats.TokensPerSecond = apiStats.Value("tokens_per_second")
		      End If
		      
		      If apiStats.HasKey("generation_time") Then
		        // LM Studio returns generation_time in seconds
		        stats.TotalDuration = apiStats.Value("generation_time")
		      End If
		    End If
		    
		  Catch
		    // If any parsing fails, return stats with default values
		  End Try
		  
		  Return stats
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061205573616765537461747320696E7374616E63652066726F6D20616E204F6C6C616D6120415049204A534F4E20726573706F6E73652E
		Shared Function FromOllamaJSON(json As JSONItem) As LLMUsageStats
		  /// Creates a UsageStats instance from an Ollama API JSON response.
		  /// - json: The JSONItem from the Ollama response.
		  /// - Returns: A populated UsageStats instance.
		  
		  Var stats As New LLMUsageStats
		  
		  Const NANOSECONDS_TO_SECONDS As Double = 1000000000.0
		  
		  Try
		    If json.HasKey("prompt_eval_count") Then
		      stats.PromptTokens = json.Value("prompt_eval_count")
		    End If
		    
		    If json.HasKey("eval_count") Then
		      stats.ResponseTokens = json.Value("eval_count")
		    End If
		    
		    stats.TotalTokens = stats.PromptTokens + stats.ResponseTokens
		    
		    // Convert total_duration from nanoseconds to seconds
		    If json.HasKey("total_duration") Then
		      Var totalDurationNs As Int64 = json.Value("total_duration")
		      stats.TotalDuration = totalDurationNs / NANOSECONDS_TO_SECONDS
		    End If
		    
		    // Calculate tokens per second from eval_duration (nanoseconds)
		    If json.HasKey("eval_duration") Then
		      Var evalDurationNs As Int64 = json.Value("eval_duration")
		      If evalDurationNs > 0 And stats.ResponseTokens > 0 Then
		        stats.TokensPerSecond = stats.ResponseTokens / (evalDurationNs / NANOSECONDS_TO_SECONDS)
		      End If
		    End If
		    
		  Catch
		    // If any parsing fails, return stats with default values
		  End Try
		  
		  Return stats
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732061205573616765537461747320696E7374616E63652066726F6D20616E204F70656E414920526573706F6E7365732041504920726573706F6E73652E
		Shared Function FromOpenAIJSON(json As JSONItem) As LLMUsageStats
		  /// Creates a UsageStats instance from an OpenAI Responses API JSON response.
		  /// - json: The JSONItem from the OpenAI response.
		  /// - Returns: A populated UsageStats instance.
		  ///
		  /// OpenAI Responses API format: { usage: { input_tokens, output_tokens, total_tokens } }
		  
		  Var stats As New LLMUsageStats
		  
		  Try
		    // OpenAI uses usage object with input_tokens and output_tokens
		    If json.HasKey("usage") Then
		      Var usage As JSONItem = json.Value("usage")
		      
		      If usage.HasKey("input_tokens") Then
		        stats.PromptTokens = usage.Value("input_tokens")
		      End If
		      
		      If usage.HasKey("output_tokens") Then
		        stats.ResponseTokens = usage.Value("output_tokens")
		      End If
		      
		      If usage.HasKey("total_tokens") Then
		        stats.TotalTokens = usage.Value("total_tokens")
		      Else
		        stats.TotalTokens = stats.PromptTokens + stats.ResponseTokens
		      End If
		      
		      // OpenAI Responses API may include reasoning tokens for o-series models
		      If usage.HasKey("output_tokens_details") Then
		        Var details As JSONItem = usage.Value("output_tokens_details")
		        If details.HasKey("reasoning_tokens") Then
		          stats.ThinkingTokens = details.Value("reasoning_tokens")
		        End If
		      End If
		      
		      // OpenAI doesn't provide tokens_per_second or total_duration directly.
		      // These will be calculated locally by OpenAIStreamConnection if needed.
		    End If
		    
		  Catch
		    // If any parsing fails, return stats with default values
		  End Try
		  
		  Return stats
		End Function
	#tag EndMethod


	#tag Note, Name = About
		Unified usage statistics class that provides a common interface for metrics
		available from multiple LLM backends (Ollama, LM Studio, Gemini, Claude).
		
		All time-related properties are standardised to seconds (Double).
		
		Property Sources:
		- PromptTokens: Ollama (prompt_eval_count), LM Studio (usage.prompt_tokens), Claude (usage.input_tokens)
		- ResponseTokens: Ollama (eval_count), LM Studio (usage.completion_tokens), Claude (usage.output_tokens)
		- TotalTokens: Computed or from API
		- TokensPerSecond: Ollama (computed), LM Studio (stats.tokens_per_second), Claude (computed locally)
		- TotalDuration: Ollama (total_duration converted to seconds), LM Studio (stats.generation_time), Claude (computed locally)
		
	#tag EndNote


	#tag Property, Flags = &h0, Description = 546865206E756D626572206F6620746F6B656E7320696E207468652070726F6D70742E
		PromptTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E756D626572206F6620746F6B656E7320696E2074686520726573706F6E73652E
		ResponseTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E756D626572206F66207468696E6B696E6720746F6B656E73207573656420286F6E6C7920666F72207468696E6B696E67206D6F64656C73292E
		ThinkingTokens As Integer = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546865206E756D626572206F6620746F6B656E732067656E65726174656420706572207365636F6E642E
		TokensPerSecond As Double = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546F74616C206475726174696F6E206F66207468652072657175657374020696E207365636F6E64732
		TotalDuration As Double = 0
	#tag EndProperty

	#tag Property, Flags = &h0, Description = 546F74616C20746F6B656E732075736564202870726F6D7074202B20726573706F6E7365292E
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
			Name="PromptTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ResponseTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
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
			Name="TokensPerSecond"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="TotalDuration"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Double"
			EditorType=""
		#tag EndViewProperty
		#tag ViewProperty
			Name="ThinkingTokens"
			Visible=false
			Group="Behavior"
			InitialValue="0"
			Type="Integer"
			EditorType=""
		#tag EndViewProperty
	#tag EndViewBehavior
End Class
#tag EndClass
