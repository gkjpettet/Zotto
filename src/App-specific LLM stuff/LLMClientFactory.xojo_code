#tag Module
Protected Module LLMClientFactory
	#tag Method, Flags = &h0, Description = 437265617465732074686520617070726F707269617465204C4C4D20636C69656E74206261736564206F6E207468652070726F7669646572206E616D6520616E64206F7074696F6E616C20636F6E66696775726174696F6E2E
		Function CreateClient(provider As ModelProviderDetails) As LLMClient
		  /// Creates the appropriate LLM client based on the provider details.
		  ///
		  /// - provider: The provider details containing name, API key, endpoint, etc.
		  /// - Returns: An LLMClient instance for the specified provider, or Nil if the provider is unknown.
		  
		  If provider = Nil Then Return Nil
		  
		  // Normalise the provider name for comparison.
		  Var providerName As String = provider.Name.Lowercase
		  
		  Select Case providerName
		  Case "anthropic", "claude"
		    // Claude/Anthropic requires an API key.
		    If provider.APIKey = "" Then Return Nil
		    
		    If provider.Endpoint <> "" Then
		      Return New ClaudeClient(provider.APIKey, provider.Endpoint)
		    Else
		      Return New ClaudeClient(provider.APIKey)
		    End If
		    
		  Case "openai"
		    // OpenAI requires an API key.
		    If provider.APIKey = "" Then Return Nil
		    
		    If provider.Endpoint <> "" Then
		      Return New OpenAIClient(provider.APIKey, provider.Endpoint)
		    Else
		      Return New OpenAIClient(provider.APIKey)
		    End If
		    
		  Case "gemini", "google"
		    // Gemini requires an API key.
		    If provider.APIKey = "" Then Return Nil
		    
		    If provider.Endpoint <> "" Then
		      Return New GeminiClient(provider.APIKey, provider.Endpoint)
		    Else
		      Return New GeminiClient(provider.APIKey)
		    End If
		    
		  Case "ollama"
		    // Ollama doesn't require an API key.
		    If provider.Endpoint <> "" Then
		      Return New OllamaClient(provider.Endpoint)
		    Else
		      Return New OllamaClient
		    End If
		    
		  Case "lm studio", "lmstudio"
		    // LM Studio doesn't require an API key.
		    If provider.Endpoint <> "" Then
		      Return New LMStudioClient(provider.Endpoint)
		    Else
		      Return New LMStudioClient
		    End If
		    
		  Else
		    // Treat unknown providers as OpenAI-compatible.
		    If provider.APIKey = "" Then Return Nil
		    
		    If provider.Endpoint <> "" Then
		      Return New OpenAIClient(provider.APIKey, provider.Endpoint)
		    Else
		      Return New OpenAIClient(provider.APIKey)
		    End If
		    
		  End Select
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 437265617465732074686520617070726F707269617465204C4C4D20636C69656E74206261736564206F6E20746865206E616D6564206D6F64656C2070726F76696465722066726F6D2070726566657272656E6365732E
		Function CreateClientByName(providerName As String) As LLMClient
		  /// Creates the appropriate LLM client based on the named model provider from preferences.
		  ///
		  /// - providerName: The name of the provider (e.g., "Anthropic", "Ollama").
		  /// - Returns: An LLMClient instance for the specified provider, or Nil if not found.
		  
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  Var lowerName As String = providerName.Lowercase
		  
		  For Each provider As ModelProviderDetails In providers
		    If provider.Name.Lowercase = lowerName Then
		      Return CreateClient(provider)
		    End If
		  Next provider
		  
		  Return Nil
		  
		End Function
	#tag EndMethod

	#tag Method, Flags = &h0, Description = 52657475726E73207468652064656661756C742070726F76696465722066726F6D2074686520617070277320707265666572656E6365732C206F72204E696C206966206E6F6E6520666F756E642E
		Function GetDefaultProvider() As ModelProviderDetails
		  /// Returns the default provider from the app's preferences, or Nil if none found.
		  
		  Var providers() As ModelProviderDetails = App.Preferences.GetProviders
		  
		  For Each provider As ModelProviderDetails In providers
		    If provider.IsDefault Then
		      Return provider
		    End If
		  Next provider
		  
		  // No default found - return the first provider if any exist.
		  If providers.Count > 0 Then
		    Return providers(0)
		  End If
		  
		  Return Nil
		  
		End Function
	#tag EndMethod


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
End Module
#tag EndModule
